// GENERATED from src/features/fortune/control/bazi-zpqz-seal-food.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v101_bazi_zpqz_seal_food_layers = <dynamic>["year", "month", "day", "hour"];
dynamic v101_bazi_zpqz_seal_food_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v101_bazi_zpqz_seal_food_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v101_bazi_zpqz_seal_food_elements = "木火土金水";
dynamic v101_bazi_zpqz_seal_food_sealGods = <dynamic>["正印", "偏印"];
dynamic v101_bazi_zpqz_seal_food_outputGods = <dynamic>["食神", "伤官"];
dynamic v101_bazi_zpqz_seal_food_wealthGods = <dynamic>["正财", "偏财"];
dynamic v101_bazi_zpqz_seal_food_sourceHeavySealCases = construct(setFn, <dynamic>[
  <dynamic>["zhang", "zhu", "li", "mao", "wang", "niu", "jia-ji-seal", "lin-sen-you", "lin-sen-shen"],
]);
dynamic v101_bazi_zpqz_seal_food_valid = (dynamic self, List argv) {
  dynamic $p = arg(argv, 0);
  return both(
    both(
      both(
        both((kindOf($p) == "string"), () => (get($p, "length") == 2)),
        () => invoke(v101_bazi_zpqz_seal_food_stems, "includes", <dynamic>[get($p, keyOf(0))]),
      ),
      () => invoke(v101_bazi_zpqz_seal_food_branches, "includes", <dynamic>[get($p, keyOf(1))]),
    ),
    () =>
        (remainder(invoke(v101_bazi_zpqz_seal_food_stems, "indexOf", <dynamic>[get($p, keyOf(0))]), 2) ==
        remainder(invoke(v101_bazi_zpqz_seal_food_branches, "indexOf", <dynamic>[get($p, keyOf(1))]), 2)),
  );
};
dynamic v101_bazi_zpqz_seal_food_zpqzSealFoodPolicy = <String, dynamic>{
  "profile": "zpqz-seal-output-exposure-targets-v1",
  "generalRemedy": "zpqz-general-remedy-premises-v1",
  "source": "volume4-visible-concealed-output-rescue-and-seal-luck-diagrams",
  "contacts": "named-stem-elements-and-column-geometry-not-effective-protection",
  "roots": "same-element-hidden-qi-with-exact-stem-separated-not-weighted",
  "visibility": "no-exposed-output-not-no-hidden-output; Mao-hidden-food-and-wealth-explicit",
  "diagrams": "literal-columns-with-separate-year-month-day-hour-stem-consistency",
};
dynamic v101_bazi_zpqz_seal_food_zpqzFanSealPillars = <dynamic>["丁丑", "壬寅", "己巳", "丙寅"];
dynamic v101_bazi_zpqz_seal_food_zpqzWuSealPillars = <dynamic>["丁亥", "丙午", "壬寅", "己酉"];
dynamic v101_bazi_zpqz_seal_food_zpqzHurtWealthCases = <dynamic>[
  <String, dynamic>{
    "id": "wealth-heavy",
    "name": "都统制财印例",
    "pillars": <dynamic>["丁酉", "己酉", "戊子", "壬子"],
  },
  <String, dynamic>{
    "id": "seal-heavy",
    "name": "丞相财印例",
    "pillars": <dynamic>["壬戌", "己酉", "戊午", "丁巳"],
  },
];
dynamic v101_bazi_zpqz_seal_food_zpqzSealFoodCases = <dynamic>[
  <String, dynamic>{
    "id": "zhang",
    "name": "张参政",
    "pillars": <dynamic>["丙寅", "戊戌", "辛酉", "戊子"],
  },
  <String, dynamic>{
    "id": "zhu",
    "name": "朱尚书",
    "pillars": <dynamic>["丙戌", "戊戌", "辛未", "壬辰"],
  },
  <String, dynamic>{
    "id": "linhuai",
    "name": "临淮侯",
    "pillars": <dynamic>["乙亥", "己卯", "丁酉", "壬寅"],
  },
  <String, dynamic>{
    "id": "li",
    "name": "李状元",
    "pillars": <dynamic>["戊戌", "乙卯", "丙午", "己亥"],
  },
  <String, dynamic>{
    "id": "mao",
    "name": "毛状元",
    "pillars": <dynamic>["己巳", "癸酉", "癸未", "庚申"],
  },
  <String, dynamic>{
    "id": "ma",
    "name": "马参政",
    "pillars": <dynamic>["壬寅", "戊申", "壬辰", "壬寅"],
  },
  <String, dynamic>{
    "id": "wang",
    "name": "汪侍郎",
    "pillars": <dynamic>["辛酉", "丙申", "壬申", "辛亥"],
  },
  <String, dynamic>{
    "id": "wealth-seal",
    "name": "某富翁子",
    "pillars": <dynamic>["庚申", "丙寅", "丙申", "乙未"],
  },
  <String, dynamic>{
    "id": "officer-killer-seal",
    "name": "官杀印例",
    "pillars": <dynamic>["辛亥", "庚子", "甲辰", "乙亥"],
  },
  <String, dynamic>{
    "id": "cold-bing",
    "name": "湿木丙火例",
    "pillars": <dynamic>["壬子", "癸卯", "丙子", "己亥"],
  },
  <String, dynamic>{
    "id": "niu",
    "name": "牛监薄",
    "pillars": <dynamic>["庚寅", "乙酉", "癸亥", "丙辰"],
  },
  <String, dynamic>{
    "id": "jia-ji-seal",
    "name": "甲己合原图",
    "pillars": <dynamic>["己未", "甲戌", "辛未", "癸巳"],
  },
  <String, dynamic>{
    "id": "light-seal-wealth",
    "name": "财旺煞印弱原图",
    "pillars": <dynamic>["庚戌", "戊子", "甲戌", "乙亥"],
  },
  <String, dynamic>{
    "id": "lin-sen-you",
    "name": "林森酉时图",
    "pillars": <dynamic>["戊辰", "甲寅", "丁卯", "己酉"],
  },
  <String, dynamic>{
    "id": "lin-sen-shen",
    "name": "林森申时异文",
    "pillars": <dynamic>["戊辰", "甲寅", "丁卯", "戊申"],
  },
  <String, dynamic>{
    "id": "wealthy-son-wu-yin",
    "name": "浙西富翁子戊寅异文",
    "pillars": <dynamic>["庚申", "戊寅", "丙申", "乙未"],
  },
];
dynamic v101_bazi_zpqz_seal_food_zpqzColumnStemCheck(dynamic self, List argv) {
  dynamic $pillars = arg(argv, 0);
  if ((truth((get($pillars, "length") != 4)) ||
      truth(
        invoke($pillars, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $p = arg(argv, 0);
            return (!truth(callFn(v101_bazi_zpqz_seal_food_valid, <dynamic>[$p])));
          },
        ]),
      ))) {
    throw construct(errorFn, <dynamic>["Invalid source diagram"]);
  }
  final temp1 = valuesOf($pillars).toList();
  dynamic $year = arg(temp1, 0);
  dynamic $month = arg(temp1, 1);
  dynamic $day = arg(temp1, 2);
  dynamic $hour = arg(temp1, 3);
  dynamic $monthOffset = remainder(
    plus((invoke(v101_bazi_zpqz_seal_food_branches, "indexOf", <dynamic>[get($month, keyOf(1))]) - 2), 12),
    12,
  );
  dynamic $expectedMonthStem = get(
    v101_bazi_zpqz_seal_food_stems,
    keyOf(
      remainder(
        plus(
          plus(
            (remainder(invoke(v101_bazi_zpqz_seal_food_stems, "indexOf", <dynamic>[get($year, keyOf(0))]), 5) * 2),
            2,
          ),
          $monthOffset,
        ),
        10,
      ),
    ),
  );
  dynamic $expectedHourStem = get(
    v101_bazi_zpqz_seal_food_stems,
    keyOf(
      remainder(
        plus(
          (remainder(invoke(v101_bazi_zpqz_seal_food_stems, "indexOf", <dynamic>[get($day, keyOf(0))]), 5) * 2),
          invoke(v101_bazi_zpqz_seal_food_branches, "indexOf", <dynamic>[get($hour, keyOf(1))]),
        ),
        10,
      ),
    ),
  );
  return <String, dynamic>{
    "yearMonthCompatible": (get($month, keyOf(0)) == $expectedMonthStem),
    "expectedMonthStem": $expectedMonthStem,
    "dayHourCompatible": (get($hour, keyOf(0)) == $expectedHourStem),
    "expectedHourStem": $expectedHourStem,
  };
  return absent;
}

dynamic v101_bazi_zpqz_seal_food_baziZpqzSealFood(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $timeKnown = arg(argv, 1);
  dynamic $luckPillar = arg(argv, 2);
  if ((truth(
        invoke(
          invoke(v101_bazi_zpqz_seal_food_layers, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $p = arg(argv, 0);
              return either(($p != "hour"), () => $timeKnown);
            },
          ]),
          "some",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $p = arg(argv, 0);
              return (!truth(callFn(v101_bazi_zpqz_seal_food_valid, <dynamic>[get($natal, keyOf($p))])));
            },
          ],
        ),
      ) ||
      !truth(callFn(v101_bazi_zpqz_seal_food_valid, <dynamic>[$luckPillar])))) {
    throw construct(errorFn, <dynamic>["Invalid seal-output pillars"]);
  }
  dynamic $native = invoke(v101_bazi_zpqz_seal_food_layers, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $position = arg(argv, 0);
      dynamic $index = arg(argv, 1);
      return ((truth(($position == "hour")) && !truth($timeKnown))
          ? <dynamic>[]
          : <dynamic>[
              <String, dynamic>{
                "position": $position,
                "index": $index,
                ...fields(
                  callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
                    get($natal, keyOf($position)),
                    get(get($natal, "day"), keyOf(0)),
                  ]),
                ),
              },
            ]);
    },
  ]);
  dynamic $luck = callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
    $luckPillar,
    get(get($natal, "day"), keyOf(0)),
  ]);
  dynamic $exposed = invoke($native, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "position") != "day");
    },
  ]);
  dynamic $witness = (dynamic self, List argv) {
    dynamic $p = arg(argv, 0);
    return <String, dynamic>{
      "position": get($p, "position"),
      "index": get($p, "index"),
      "pillar": get($p, "pillar"),
      "stem": get($p, "stem"),
      "branch": get($p, "branch"),
      "god": get($p, "tenGod"),
      "element": get($p, "stemElement"),
      "kind": "透干",
    };
  };
  dynamic $seen = (dynamic self, List argv) {
    dynamic $yes = arg(argv, 0);
    return (truth($yes) ? true : (truth($timeKnown) ? false : absent));
  };
  dynamic $visibleRows = invoke($exposed, "map", <dynamic>[$witness]);
  dynamic $hiddenRows = invoke($native, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return invoke(get($p, "hiddenStems"), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $h = arg(argv, 0);
          return <String, dynamic>{
            "position": get($p, "position"),
            "index": get($p, "index"),
            "pillar": get($p, "pillar"),
            "branch": get($p, "branch"),
            "stem": get($h, "stem"),
            "god": get($h, "tenGod"),
            "element": get($h, "element"),
            "kind": "支藏",
          };
        },
      ]);
    },
  ]);
  dynamic $gods = invoke(
    <dynamic>["比肩", "劫财", "食神", "伤官", "偏财", "正财", "七杀", "正官", "偏印", "正印"],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $god = arg(argv, 0);
        return <String, dynamic>{
          "god": $god,
          "exposed": callFn($seen, <dynamic>[
            invoke($visibleRows, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $r = arg(argv, 0);
                return (get($r, "god") == $god);
              },
            ]),
          ]),
          "hidden": callFn($seen, <dynamic>[
            invoke($hiddenRows, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $r = arg(argv, 0);
                return (get($r, "god") == $god);
              },
            ]),
          ]),
          "exposedRows": invoke($visibleRows, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $r = arg(argv, 0);
              return (get($r, "god") == $god);
            },
          ]),
          "hiddenRows": invoke($hiddenRows, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $r = arg(argv, 0);
              return (get($r, "god") == $god);
            },
          ]),
        };
      },
    ],
  );
  dynamic $anyExposed = (dynamic self, List argv) {
    dynamic $group = arg(argv, 0);
    return callFn($seen, <dynamic>[
      invoke($visibleRows, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $r = arg(argv, 0);
          return invoke($group, "includes", <dynamic>[get($r, "god")]);
        },
      ]),
    ]);
  };
  dynamic $anyHidden = (dynamic self, List argv) {
    dynamic $group = arg(argv, 0);
    return callFn($seen, <dynamic>[
      invoke($hiddenRows, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $r = arg(argv, 0);
          return invoke($group, "includes", <dynamic>[get($r, "god")]);
        },
      ]),
    ]);
  };
  dynamic $present = (dynamic self, List argv) {
    dynamic $group = arg(argv, 0);
    return callFn($seen, <dynamic>[
      invoke(
        <dynamic>[...valuesOf($visibleRows), ...valuesOf($hiddenRows)],
        "some",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $r = arg(argv, 0);
            return invoke($group, "includes", <dynamic>[get($r, "god")]);
          },
        ],
      ),
    ]);
  };
  dynamic $all = <dynamic>[...valuesOf($visibleRows), ...valuesOf($hiddenRows)];
  dynamic $contacts = (dynamic self, List argv) {
    dynamic $fromGods = arg(argv, 0);
    dynamic $toGods = arg(argv, 1);
    dynamic $step = arg(argv, 2);
    return invoke(
      invoke($all, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $r = arg(argv, 0);
          return invoke($fromGods, "includes", <dynamic>[get($r, "god")]);
        },
      ]),
      "flatMap",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $from = arg(argv, 0);
          return invoke(
            invoke($all, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $to = arg(argv, 0);
                return both(
                  invoke($toGods, "includes", <dynamic>[get($to, "god")]),
                  () =>
                      (remainder(
                        plus(
                          invoke(v101_bazi_zpqz_seal_food_elements, "indexOf", <dynamic>[get($from, "element")]),
                          $step,
                        ),
                        5,
                      ) ==
                      invoke(v101_bazi_zpqz_seal_food_elements, "indexOf", <dynamic>[get($to, "element")])),
                );
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $to = arg(argv, 0);
                return <String, dynamic>{
                  "from": $from,
                  "to": $to,
                  "columnDistance": invoke(mathClass, "abs", <dynamic>[(get($from, "index") - get($to, "index"))]),
                  "bothExposed": both((get($from, "kind") == "透干"), () => (get($to, "kind") == "透干")),
                  "between": invoke(
                    invoke($native, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $p = arg(argv, 0);
                        return both(
                          relation(
                            invoke(mathClass, "min", <dynamic>[get($from, "index"), get($to, "index")]),
                            "<",
                            get($p, "index"),
                          ),
                          () => relation(
                            get($p, "index"),
                            "<",
                            invoke(mathClass, "max", <dynamic>[get($from, "index"), get($to, "index")]),
                          ),
                        );
                      },
                    ]),
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $p = arg(argv, 0);
                        return <String, dynamic>{
                          "position": get($p, "position"),
                          "pillar": get($p, "pillar"),
                          "stem": get($p, "stem"),
                        };
                      },
                    ],
                  ),
                };
              },
            ],
          );
        },
      ],
    );
  };
  dynamic $sealsPresent = callFn($present, <dynamic>[v101_bazi_zpqz_seal_food_sealGods]);
  dynamic $sealsExposed = callFn($anyExposed, <dynamic>[v101_bazi_zpqz_seal_food_sealGods]);
  dynamic $sealsHidden = callFn($anyHidden, <dynamic>[v101_bazi_zpqz_seal_food_sealGods]);
  dynamic $hurtExposed = callFn($anyExposed, <dynamic>[
    <dynamic>["伤官"],
  ]);
  dynamic $hurtHidden = callFn($anyHidden, <dynamic>[
    <dynamic>["伤官"],
  ]);
  dynamic $outputsExposed = callFn($anyExposed, <dynamic>[v101_bazi_zpqz_seal_food_outputGods]);
  dynamic $foodHidden = callFn($anyHidden, <dynamic>[
    <dynamic>["食神"],
  ]);
  dynamic $conjunction = (dynamic self, List argv) {
    dynamic $values = argv.skip(0).toList();
    return (truth(invoke($values, "includes", <dynamic>[false]))
        ? false
        : (truth(invoke($values, "includes", <dynamic>[absent])) ? absent : true));
  };
  dynamic $not = (dynamic self, List argv) {
    dynamic $value = arg(argv, 0);
    return (truth(($value == absent)) ? absent : (!truth($value)));
  };
  dynamic $stemOrder = callFn(v100_bazi_zpqz_stems_baziZpqzStemOrder, <dynamic>[$natal, $timeKnown, $luckPillar]);
  dynamic $zhaoSourceMonthSealNotTaken = callFn($seen, <dynamic>[
    (get($stemOrder, "natalPillarSequence") == "丙午庚寅丙午癸巳"),
  ]);
  dynamic $autumnWood = both(
    both($timeKnown, () => invoke("甲乙", "includes", <dynamic>[get(get($natal, "day"), keyOf(0))])),
    () => invoke("申酉", "includes", <dynamic>[get(get($natal, "month"), keyOf(1))]),
  );
  dynamic $autumnWoodRoots = (truth($autumnWood)
      ? invoke($hiddenRows, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $root = arg(argv, 0);
            return both(
              both(
                (get($root, "position") != "month"),
                () => either((get($root, "element") == "木"), () => (get($root, "element") == "水")),
              ),
              () => (!truth(
                invoke($native, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (invoke(mathClass, "abs", <dynamic>[
                          (invoke(v101_bazi_zpqz_seal_food_branches, "indexOf", <dynamic>[get($row, "branch")]) -
                              invoke(v101_bazi_zpqz_seal_food_branches, "indexOf", <dynamic>[get($root, "branch")])),
                        ]) ==
                        6);
                  },
                ]),
              )),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $rootedAutumnWoodStems = (truth($autumnWood)
      ? invoke($visibleRows, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $stem = arg(argv, 0);
            if (((truth((get($stem, "element") != "木")) && truth((get($stem, "element") != "水"))) ||
                truth(
                  invoke(get($stemOrder, "natalFivePairs"), "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $pair = arg(argv, 0);
                      return either(
                        (get(get($pair, "first"), "position") == get($stem, "position")),
                        () => (get(get($pair, "second"), "position") == get($stem, "position")),
                      );
                    },
                  ]),
                ))) {
              return <dynamic>[];
            }
            dynamic $roots = invoke($autumnWoodRoots, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $root = arg(argv, 0);
                return (get($root, "stem") == get($stem, "stem"));
              },
            ]);
            return (truth(get($roots, "length"))
                ? <dynamic>[
                    <String, dynamic>{"stem": $stem, "roots": $roots},
                  ]
                : <dynamic>[]);
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $autumnWoodSupport =
      (((truth(
                invoke(
                  <dynamic>["year", "day", "hour"],
                  "every",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $position = arg(argv, 0);
                      return invoke($autumnWoodRoots, "some", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $root = arg(argv, 0);
                          return (get($root, "position") == $position);
                        },
                      ]);
                    },
                  ],
                ),
              ) &&
              truth(
                invoke($rootedAutumnWoodStems, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get(get($row, "stem"), "element") == "木");
                  },
                ]),
              )) &&
          truth(
            invoke($rootedAutumnWoodStems, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get(get($row, "stem"), "element") == "水");
              },
            ]),
          ))
      ? <String, dynamic>{"roots": $autumnWoodRoots, "stems": $rootedAutumnWoodStems}
      : absent);
  dynamic $nativeStem = (dynamic self, List argv) {
    dynamic $stem = arg(argv, 0);
    return callFn($seen, <dynamic>[
      invoke($exposed, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $p = arg(argv, 0);
          return (get($p, "stem") == $stem);
        },
      ]),
    ]);
  };
  dynamic $shenZiChen = invoke(
    <dynamic>[...valuesOf("申子辰")],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $branch = arg(argv, 0);
        return <String, dynamic>{
          "branch": $branch,
          "natalPositions": invoke(
            invoke($native, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $p = arg(argv, 0);
                return (get($p, "branch") == $branch);
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $p = arg(argv, 0);
                return get($p, "position");
              },
            ],
          ),
          "luckPresent": (get($luck, "branch") == $branch),
        };
      },
    ],
  );
  dynamic $groupComplete =
      (truth(
        invoke($shenZiChen, "every", <dynamic>[
          (dynamic self, List argv) {
            dynamic $r = arg(argv, 0);
            return either(get(get($r, "natalPositions"), "length"), () => get($r, "luckPresent"));
          },
        ]),
      )
      ? true
      : (truth($timeKnown) ? false : absent));
  dynamic $nativeGroupComplete =
      (truth(
        invoke($shenZiChen, "every", <dynamic>[
          (dynamic self, List argv) {
            dynamic $r = arg(argv, 0);
            return get(get($r, "natalPositions"), "length");
          },
        ]),
      )
      ? true
      : (truth($timeKnown) ? false : absent));
  dynamic $month = invoke($native, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "position") == "month");
    },
  ]);
  dynamic $day = invoke($native, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "position") == "day");
    },
  ]);
  dynamic $dayComponent = <String, dynamic>{
    "position": "day",
    "pillar": get($day, "pillar"),
    "stem": get($day, "stem"),
    "god": "日元",
    "element": get($day, "stemElement"),
    "kind": "日干",
  };
  dynamic $remedyMovingComponents = <dynamic>[
    <String, dynamic>{
      "position": "decadal",
      "pillar": $luckPillar,
      "stem": get($luck, "stem"),
      "god": get($luck, "tenGod"),
      "element": get($luck, "stemElement"),
      "kind": "运干",
    },
    ...valuesOf(
      invoke(get($luck, "hiddenStems"), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $h = arg(argv, 0);
          return <String, dynamic>{
            "position": "decadal",
            "pillar": $luckPillar,
            "stem": get($h, "stem"),
            "god": get($h, "tenGod"),
            "element": get($h, "element"),
            "kind": "运支藏干",
          };
        },
      ]),
    ),
  ];
  dynamic $directedContacts = (dynamic self, List argv) {
    dynamic $from = arg(argv, 0);
    dynamic $to = arg(argv, 1);
    return invoke($from, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $a = arg(argv, 0);
        return invoke($to, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $b = arg(argv, 0);
            dynamic $step = remainder(
              plus(
                (invoke(v101_bazi_zpqz_seal_food_elements, "indexOf", <dynamic>[get($b, "element")]) -
                    invoke(v101_bazi_zpqz_seal_food_elements, "indexOf", <dynamic>[get($a, "element")])),
                5,
              ),
              5,
            );
            return ((truth(($step == 1)) || truth(($step == 2)))
                ? <dynamic>[
                    <String, dynamic>{"from": $a, "to": $b, "relation": (truth(($step == 1)) ? "生" : "克")},
                  ]
                : <dynamic>[]);
            return absent;
          },
        ]);
      },
    ]);
  };
  dynamic $liSkeleton = callFn($conjunction, <dynamic>[
    both((get($natal, "day") == "丙午"), () => (get($natal, "month") == "乙卯")),
    callFn($nativeStem, <dynamic>["戊"]),
    callFn($nativeStem, <dynamic>["己"]),
  ]);
  dynamic $maoSkeleton = callFn($conjunction, <dynamic>[
    both((get(get($natal, "day"), keyOf(0)) == "癸"), () => (get(get($natal, "month"), keyOf(1)) == "酉")),
    callFn($nativeStem, <dynamic>["己"]),
    callFn($nativeStem, <dynamic>["庚"]),
    callFn($not, <dynamic>[$outputsExposed]),
  ]);
  dynamic $maSkeleton = callFn($conjunction, <dynamic>[
    both((get(get($natal, "day"), keyOf(0)) == "壬"), () => (get(get($natal, "month"), keyOf(1)) == "申")),
    callFn($nativeStem, <dynamic>["戊"]),
    callFn($seen, <dynamic>[
      invoke($native, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $p = arg(argv, 0);
          return (get($p, "branch") == "辰");
        },
      ]),
    ]),
  ]);
  dynamic $printedCases = invoke(v101_bazi_zpqz_seal_food_zpqzSealFoodCases, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $c = arg(argv, 0);
      return <String, dynamic>{
        ...fields($c),
        "stemCheck": callFn(v101_bazi_zpqz_seal_food_zpqzColumnStemCheck, <dynamic>[get($c, "pillars")]),
        "matches":
            (truth(
              invoke(v101_bazi_zpqz_seal_food_layers, "every", <dynamic>[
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
  dynamic $namedHeavySeal = invoke($printedCases, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        (get($row, "matches") == true),
        () => invoke(v101_bazi_zpqz_seal_food_sourceHeavySealCases, "has", <dynamic>[get($row, "id")]),
      );
    },
  ]);
  dynamic $wealthySonVariant = callFn($matches, <dynamic>["wealthy-son-wu-yin"]);
  dynamic $namedLightSeal = either(callFn($matches, <dynamic>["light-seal-wealth"]), () => $wealthySonVariant);
  dynamic $remedyMovingContacts = callFn($directedContacts, <dynamic>[
    $remedyMovingComponents,
    <dynamic>[...valuesOf($all), $dayComponent],
  ]);
  dynamic $remedyNatalContacts = callFn($directedContacts, <dynamic>[$all, $remedyMovingComponents]);
  final temp2 = valuesOf($remedyMovingComponents).toList();
  dynamic $movingStem = arg(temp2, 0);
  dynamic $mainQi = arg(temp2, 1);
  dynamic $leadingLuck = invoke($remedyMovingComponents, "slice", <dynamic>[0, 2]);
  dynamic $movingWealth = invoke($leadingLuck, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(v101_bazi_zpqz_seal_food_wealthGods, "includes", <dynamic>[get($row, "god")]);
    },
  ]);
  dynamic $monthSeals = invoke($hiddenRows, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        (get($row, "position") == "month"),
        () => invoke(v101_bazi_zpqz_seal_food_sealGods, "includes", <dynamic>[get($row, "god")]),
      );
    },
  ]);
  dynamic $officers = invoke($visibleRows, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "god") == "正官");
    },
  ]);
  dynamic $sealOutputContacts = callFn($contacts, <dynamic>[
    v101_bazi_zpqz_seal_food_sealGods,
    v101_bazi_zpqz_seal_food_outputGods,
    2,
  ]);
  dynamic $wealthSealContacts = callFn($contacts, <dynamic>[
    v101_bazi_zpqz_seal_food_wealthGods,
    v101_bazi_zpqz_seal_food_sealGods,
    2,
  ]);
  dynamic $sealDayContacts = callFn($directedContacts, <dynamic>[
    invoke($all, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return invoke(v101_bazi_zpqz_seal_food_sealGods, "includes", <dynamic>[get($row, "god")]);
      },
    ]),
    <dynamic>[$dayComponent],
  ]);
  dynamic $generates = (dynamic self, List argv) {
    dynamic $links = arg(argv, 0);
    dynamic $from = arg(argv, 1);
    dynamic $to = arg(argv, 2);
    return invoke($links, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $link = arg(argv, 0);
        return both(
          both((get($link, "from") == $from), () => (get($link, "to") == $to)),
          () => (get($link, "relation") == "生"),
        );
      },
    ]);
  };
  dynamic $controls = (dynamic self, List argv) {
    dynamic $links = arg(argv, 0);
    dynamic $from = arg(argv, 1);
    dynamic $to = arg(argv, 2);
    return invoke($links, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $link = arg(argv, 0);
        return both(
          both((get($link, "from") == $from), () => (get($link, "to") == $to)),
          () => (get($link, "relation") == "克"),
        );
      },
    ]);
  };
  dynamic $wealthControlling = (dynamic self, List argv) {
    dynamic $seal = arg(argv, 0);
    return invoke($movingWealth, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return callFn($controls, <dynamic>[$remedyMovingContacts, $row, $seal]);
      },
    ]);
  };
  dynamic $originalSealPositions = invoke($sealDayContacts, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $link = arg(argv, 0);
      return get($link, "from");
    },
  ]);
  dynamic $arrivingRobbery = invoke($leadingLuck, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "god") == "劫财");
    },
  ]);
  dynamic $robberyAgainstSealWealth = ((truth($timeKnown) && truth(get($originalSealPositions, "length")))
      ? invoke($arrivingRobbery, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $robbery = arg(argv, 0);
            return <String, dynamic>{
              "robbery": $robbery,
              "seals": $originalSealPositions,
              "natalWealthPaths": invoke(
                invoke($wealthSealContacts, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $link = arg(argv, 0);
                    return both(
                      invoke($originalSealPositions, "includes", <dynamic>[get($link, "to")]),
                      () => callFn($controls, <dynamic>[$remedyMovingContacts, $robbery, get($link, "from")]),
                    );
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $link = arg(argv, 0);
                    return <String, dynamic>{"wealth": get($link, "from"), "seal": get($link, "to")};
                  },
                ],
              ),
              "movingWealthPaths": invoke($movingWealth, "flatMap", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $wealth = arg(argv, 0);
                  return (truth(
                        callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                          get($robbery, "stem"),
                          get($wealth, "stem"),
                        ]),
                      )
                      ? invoke(
                          invoke($originalSealPositions, "filter", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $seal = arg(argv, 0);
                              return callFn($controls, <dynamic>[$remedyMovingContacts, $wealth, $seal]);
                            },
                          ]),
                          "map",
                          <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $seal = arg(argv, 0);
                              return <String, dynamic>{"wealth": $wealth, "seal": $seal};
                            },
                          ],
                        )
                      : <dynamic>[]);
                },
              ]),
            };
          },
        ])
      : <dynamic>[]);
  dynamic $wuSourceWealthTooStrong = both(
    $timeKnown,
    () => invoke(v101_bazi_zpqz_seal_food_layers, "every", <dynamic>[
      (dynamic self, List argv) {
        dynamic $position = arg(argv, 0);
        dynamic $index = arg(argv, 1);
        return (get($natal, keyOf($position)) == get(v101_bazi_zpqz_seal_food_zpqzWuSealPillars, keyOf($index)));
      },
    ]),
  );
  dynamic $hasWuSourceRobberyProtectingSeal = both(
    $wuSourceWealthTooStrong,
    () => invoke($robberyAgainstSealWealth, "some", <dynamic>[
      (dynamic self, List argv) {
        final temp3 = arg(argv, 0);
        dynamic $robbery = get(temp3, "robbery");
        dynamic $natalWealthPaths = get(temp3, "natalWealthPaths");
        return both(
          both((get($robbery, "kind") == "运干"), () => (get($robbery, "stem") == "癸")),
          () => invoke($natalWealthPaths, "some", <dynamic>[
            (dynamic self, List argv) {
              final temp4 = arg(argv, 0);
              dynamic $wealth = get(temp4, "wealth");
              dynamic $seal = get(temp4, "seal");
              return both(
                both(
                  both(
                    both(
                      (get($wealth, "kind") == "透干"),
                      () => invoke(<dynamic>["year", "month"], "includes", <dynamic>[get($wealth, "position")]),
                    ),
                    () => (get($seal, "position") == "hour"),
                  ),
                  () => (get($seal, "kind") == "支藏"),
                ),
                () => (get($seal, "stem") == "辛"),
              );
            },
          ]),
        );
      },
    ]),
  );
  dynamic $changSourceSealInUse = (get($stemOrder, "natalPillarSequence") == "辛卯辛卯癸酉己未");
  dynamic $changSourceRobberyProtectingSeal = (truth($timeKnown)
      ? both(
          both($changSourceSealInUse, () => ($luckPillar == "丁亥")),
          () => invoke($robberyAgainstSealWealth, "some", <dynamic>[
            (dynamic self, List argv) {
              final temp5 = arg(argv, 0);
              dynamic $robbery = get(temp5, "robbery");
              dynamic $natalWealthPaths = get(temp5, "natalWealthPaths");
              return both(
                both(($robbery == $mainQi), () => (get($robbery, "stem") == "壬")),
                () => invoke(
                  <dynamic>["year", "month"],
                  "every",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $position = arg(argv, 0);
                      return invoke($natalWealthPaths, "some", <dynamic>[
                        (dynamic self, List argv) {
                          final temp6 = arg(argv, 0);
                          dynamic $wealth = get(temp6, "wealth");
                          dynamic $seal = get(temp6, "seal");
                          return both(
                            both(
                              both(
                                both(
                                  both((get($wealth, "position") == "hour"), () => (get($wealth, "kind") == "支藏")),
                                  () => (get($wealth, "stem") == "丁"),
                                ),
                                () => (get($seal, "position") == $position),
                              ),
                              () => (get($seal, "kind") == "透干"),
                            ),
                            () => (get($seal, "stem") == "辛"),
                          );
                        },
                      ]);
                    },
                  ],
                ),
              );
            },
          ]),
        )
      : absent);
  dynamic $wealthPressesHurtSeal = ((truth($timeKnown) && truth(get($movingWealth, "length")))
      ? invoke($sealOutputContacts, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp7 = arg(argv, 0);
            dynamic $seal = get(temp7, "from");
            dynamic $hurt = get(temp7, "to");
            if ((truth((get($hurt, "god") != "伤官")) ||
                !truth(invoke($originalSealPositions, "includes", <dynamic>[$seal])))) {
              return <dynamic>[];
            }
            dynamic $wealth = invoke(callFn($wealthControlling, <dynamic>[$seal]), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $moving = arg(argv, 0);
                return callFn($generates, <dynamic>[$remedyNatalContacts, $hurt, $moving]);
              },
            ]);
            return (truth(get($wealth, "length"))
                ? <dynamic>[
                    <String, dynamic>{
                      "hurt": $hurt,
                      "seal": $seal,
                      "wealth": $wealth,
                      "monthHurt": both((get($hurt, "position") == "month"), () => (get($hurt, "kind") == "支藏")),
                    },
                  ]
                : <dynamic>[]);
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $liEarthOutputSourceDiagram = (get($stemOrder, "natalPillarSequence") == "戊戌己未丙子庚寅");
  dynamic $liEarthOutputSourceWealth = both(
    both($liEarthOutputSourceDiagram, () => invoke(<dynamic>["庚申", "辛酉"], "includes", <dynamic>[$luckPillar])),
    () => invoke($wealthPressesHurtSeal, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return both(
          both(
            both(
              both(
                both(
                  both(
                    both(
                      (get(get($path, "hurt"), "position") == "month"),
                      () => (get(get($path, "hurt"), "kind") == "透干"),
                    ),
                    () => (get(get($path, "hurt"), "stem") == "己"),
                  ),
                  () => (get(get($path, "seal"), "position") == "hour"),
                ),
                () => (get(get($path, "seal"), "kind") == "支藏"),
              ),
              () => (get(get($path, "seal"), "stem") == "甲"),
            ),
            () => invoke(get($path, "wealth"), "includes", <dynamic>[$movingStem]),
          ),
          () => invoke(get($path, "wealth"), "includes", <dynamic>[$mainQi]),
        );
      },
    ]),
  );
  dynamic $zhouSourceDiagram = (get($stemOrder, "natalPillarSequence") == "戊戌甲子丁未庚戌");
  dynamic $zhouRobbery = (truth($zhouSourceDiagram)
      ? (truth(($luckPillar == "丙寅")) ? $movingStem : (truth(($luckPillar == "己巳")) ? $mainQi : absent))
      : absent);
  dynamic $zhouRobberyPair = (truth((maybeGet($zhouRobbery, "stem") == "丙"))
      ? maybeInvoke(
          maybeGet(
            invoke($robberyAgainstSealWealth, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "robbery") == $zhouRobbery);
              },
            ]),
            "natalWealthPaths",
          ),
          "find",
          <dynamic>[
            (dynamic self, List argv) {
              final temp8 = arg(argv, 0);
              dynamic $wealth = get(temp8, "wealth");
              dynamic $seal = get(temp8, "seal");
              return both(
                both(
                  both(
                    both(
                      both((get($wealth, "position") == "hour"), () => (get($wealth, "kind") == "透干")),
                      () => (get($wealth, "stem") == "庚"),
                    ),
                    () => (get($seal, "position") == "month"),
                  ),
                  () => (get($seal, "kind") == "透干"),
                ),
                () => (get($seal, "stem") == "甲"),
              );
            },
          ],
        )
      : absent);
  dynamic $zhouSourceRobberyDispute = ((truth($zhouRobbery) && truth($zhouRobberyPair))
      ? <String, dynamic>{"robbery": $zhouRobbery, ...fields($zhouRobberyPair)}
      : absent);
  dynamic $zhouWealthOutput = ((truth($zhouSourceDiagram) && truth(($luckPillar == "庚午")))
      ? invoke($wealthPressesHurtSeal, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                both(
                  both(
                    both(
                      both(
                        (get(get($path, "hurt"), "position") == "year"),
                        () => (get(get($path, "hurt"), "kind") == "透干"),
                      ),
                      () => (get(get($path, "hurt"), "stem") == "戊"),
                    ),
                    () => (get(get($path, "seal"), "position") == "month"),
                  ),
                  () => (get(get($path, "seal"), "kind") == "透干"),
                ),
                () => (get(get($path, "seal"), "stem") == "甲"),
              ),
              () => invoke(get($path, "wealth"), "includes", <dynamic>[$movingStem]),
            );
          },
        ])
      : absent);
  dynamic $zhouSourceWealthOutput = (truth($zhouWealthOutput)
      ? <String, dynamic>{
          "hurt": get($zhouWealthOutput, "hurt"),
          "wealth": $movingStem,
          "seal": get($zhouWealthOutput, "seal"),
        }
      : absent);
  dynamic $qianSourceSealInUse = (get($stemOrder, "natalPillarSequence") == "丙午癸巳甲子丙寅");
  dynamic $qianWealthSeal = ((truth($qianSourceSealInUse) && truth(($luckPillar == "戊戌")))
      ? invoke($wealthPressesHurtSeal, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                both(
                  both(
                    both(
                      both(
                        both(
                          (get(get($path, "hurt"), "position") == "year"),
                          () => (get(get($path, "hurt"), "kind") == "支藏"),
                        ),
                        () => (get(get($path, "hurt"), "stem") == "丁"),
                      ),
                      () => (get(get($path, "seal"), "position") == "month"),
                    ),
                    () => (get(get($path, "seal"), "kind") == "透干"),
                  ),
                  () => (get(get($path, "seal"), "stem") == "癸"),
                ),
                () => invoke(get($path, "wealth"), "includes", <dynamic>[$movingStem]),
              ),
              () => invoke(get($path, "wealth"), "includes", <dynamic>[$mainQi]),
            );
          },
        ])
      : absent);
  dynamic $qianSealRoot = both(
    $qianWealthSeal,
    () => invoke($hiddenRows, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          (get($row, "position") == "day"),
          () => (get($row, "stem") == get(get($qianWealthSeal, "seal"), "stem")),
        );
      },
    ]),
  );
  dynamic $qianWealthSealCombination = both(
    $qianWealthSeal,
    () => invoke(get($stemOrder, "movingFivePairs"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return both(
          both(
            (get(get($pair, "moving"), "stem") == get($movingStem, "stem")),
            () => (get(get($pair, "target"), "position") == get(get($qianWealthSeal, "seal"), "position")),
          ),
          () => (get(get($pair, "target"), "stem") == get(get($qianWealthSeal, "seal"), "stem")),
        );
      },
    ]),
  );
  dynamic $qianSourceWealthSealPressure =
      (((truth($qianWealthSeal) && truth($qianSealRoot)) && truth($qianWealthSealCombination))
      ? <String, dynamic>{...fields($qianWealthSeal), "root": $qianSealRoot, "combination": $qianWealthSealCombination}
      : absent);
  dynamic $hasQianSourceWealthSealPressure = callFn($seen, <dynamic>[
    callFn(booleanFn, <dynamic>[$qianSourceWealthSealPressure]),
  ]);
  dynamic $boluoSourceSealInUse =
      (((truth((get($natal, "year") == "壬申")) && truth((get($natal, "month") == "丙午"))) &&
          truth((get($natal, "day") == "甲午")))
      ? (truth($timeKnown) ? (get($natal, "hour") == "壬申") : absent)
      : false);
  dynamic $boluoWealthHitsBothExposedSeals = (dynamic self, List argv) {
    dynamic $wealth = arg(argv, 0);
    return invoke(
      <dynamic>["year", "hour"],
      "every",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $position = arg(argv, 0);
          return invoke($wealthPressesHurtSeal, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $path = arg(argv, 0);
              return both(
                both(
                  both(
                    both(
                      both(get($path, "monthHurt"), () => (get(get($path, "hurt"), "stem") == "丁")),
                      () => (get(get($path, "seal"), "position") == $position),
                    ),
                    () => (get(get($path, "seal"), "kind") == "透干"),
                  ),
                  () => (get(get($path, "seal"), "stem") == "壬"),
                ),
                () => invoke(get($path, "wealth"), "includes", <dynamic>[$wealth]),
              );
            },
          ]);
        },
      ],
    );
  };
  dynamic $boluoSourceXuWealthPressure = both(
    both(both(($boluoSourceSealInUse == true), () => ($luckPillar == "庚戌")), () => (get($mainQi, "stem") == "戊")),
    () => callFn($boluoWealthHitsBothExposedSeals, <dynamic>[$mainQi]),
  );
  dynamic $fanSourceSealInUse =
      (truth(
        invoke(v101_bazi_zpqz_seal_food_layers, "every", <dynamic>[
          (dynamic self, List argv) {
            dynamic $position = arg(argv, 0);
            dynamic $index = arg(argv, 1);
            return either(
              both(($position == "hour"), () => (!truth($timeKnown))),
              () => (get($natal, keyOf($position)) == get(v101_bazi_zpqz_seal_food_zpqzFanSealPillars, keyOf($index))),
            );
          },
        ]),
      )
      ? (truth($timeKnown) ? true : absent)
      : false);
  dynamic $arrivingSeals = invoke($leadingLuck, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        invoke(v101_bazi_zpqz_seal_food_sealGods, "includes", <dynamic>[get($row, "god")]),
        () => callFn($generates, <dynamic>[$remedyMovingContacts, $row, $dayComponent]),
      );
    },
  ]);
  dynamic $arrivingOfficers = invoke($leadingLuck, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(<dynamic>["正官", "七杀"], "includes", <dynamic>[get($row, "god")]);
    },
  ]);
  dynamic $monthOfficers = invoke($hiddenRows, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "position") == "month"), () => (get($row, "god") == "正官"));
    },
  ]);
  dynamic $exceptionLuck = invoke($leadingLuck, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(<dynamic>["比肩", "劫财", "伤官"], "includes", <dynamic>[get($row, "god")]);
    },
  ]);
  dynamic $officerHurtGuards = (truth($timeKnown)
      ? invoke($sealOutputContacts, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp9 = arg(argv, 0);
            dynamic $seal = get(temp9, "from");
            dynamic $hurt = get(temp9, "to");
            if (truth((get($hurt, "god") != "伤官"))) {
              return <dynamic>[];
            }
            return invoke(
              invoke(
                <dynamic>[...valuesOf($officers), ...valuesOf($monthOfficers)],
                "filter",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $officer = arg(argv, 0);
                    return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                      get($hurt, "stem"),
                      get($officer, "stem"),
                    ]);
                  },
                ],
              ),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $officer = arg(argv, 0);
                  return <String, dynamic>{"seal": $seal, "hurt": $hurt, "officer": $officer};
                },
              ],
            );
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $exposedOfficerWealthSeal = (truth(get($exceptionLuck, "length"))
      ? invoke($officerHurtGuards, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $guard = arg(argv, 0);
            if ((truth((get(get($guard, "officer"), "kind") != "透干")) ||
                !truth(
                  callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                    get(get($guard, "officer"), "stem"),
                    get(get($guard, "seal"), "stem"),
                  ]),
                ))) {
              return <dynamic>[];
            }
            dynamic $wealth = invoke(
              invoke($wealthSealContacts, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $link = arg(argv, 0);
                  return both(
                    (get($link, "to") == get($guard, "seal")),
                    () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                      get(get($link, "from"), "stem"),
                      get(get($guard, "officer"), "stem"),
                    ]),
                  );
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $link = arg(argv, 0);
                  return <String, dynamic>{
                    "source": get($link, "from"),
                    "between": get($link, "between"),
                    "bothExposed": get($link, "bothExposed"),
                  };
                },
              ],
            );
            dynamic $moving = invoke($exceptionLuck, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $component = arg(argv, 0);
                return <String, dynamic>{
                  "component": $component,
                  "checksOfficer": callFn($controls, <dynamic>[
                    $remedyMovingContacts,
                    $component,
                    get($guard, "officer"),
                  ]),
                  "checksWealth": invoke(
                    invoke($wealth, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $link = arg(argv, 0);
                        return callFn($controls, <dynamic>[$remedyMovingContacts, $component, get($link, "source")]);
                      },
                    ]),
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $link = arg(argv, 0);
                        return get($link, "source");
                      },
                    ],
                  ),
                  "sameElementAsDay": (get($component, "element") == get($dayComponent, "element")),
                };
              },
            ]);
            return (truth(get($wealth, "length"))
                ? <dynamic>[
                    <String, dynamic>{...fields($guard), "wealth": $wealth, "moving": $moving},
                  ]
                : <dynamic>[]);
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $convertedWealthPrintedExample =
      (((truth((get($natal, "year") == "甲子")) && truth((get($natal, "month") == "壬申"))) &&
          truth((get($natal, "day") == "己亥")))
      ? (truth($timeKnown) ? (get($natal, "hour") == "辛未") : absent)
      : false);
  dynamic $namedHurtingOfficerPeerEvidence =
      (((truth($timeKnown) && truth((get($stemOrder, "natalPillarSequence") == "戊申甲子庚午丁丑"))) &&
          truth(($luckPillar == "庚午")))
      ? invoke($exposedOfficerWealthSeal, "find", <dynamic>[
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
                            (get(get($path, "seal"), "position") == "year"),
                            () => (get(get($path, "seal"), "stem") == "戊"),
                          ),
                          () => (get(get($path, "seal"), "kind") == "透干"),
                        ),
                        () => (get(get($path, "hurt"), "position") == "month"),
                      ),
                      () => (get(get($path, "hurt"), "stem") == "癸"),
                    ),
                    () => (get(get($path, "officer"), "position") == "hour"),
                  ),
                  () => (get(get($path, "officer"), "stem") == "丁"),
                ),
                () => invoke(get($path, "wealth"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    final temp10 = arg(argv, 0);
                    dynamic $source = get(temp10, "source");
                    return both(
                      both((get($source, "position") == "month"), () => (get($source, "stem") == "甲")),
                      () => (get($source, "kind") == "透干"),
                    );
                  },
                ]),
              ),
              () => invoke(get($path, "moving"), "some", <dynamic>[
                (dynamic self, List argv) {
                  final temp11 = arg(argv, 0);
                  dynamic $component = get(temp11, "component");
                  return both((get($component, "kind") == "运干"), () => (get($component, "god") == "比肩"));
                },
              ]),
            );
          },
        ])
      : absent);
  dynamic $sealHiddenHurtExposed = both(($hurtExposed == true), () => ($sealsExposed == false));
  dynamic $sealExposedHurtHidden = both(($sealsExposed == true), () => ($hurtExposed == false));
  dynamic $monthOfficerSealLuck = invoke($officerHurtGuards, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $guard = arg(argv, 0);
      if (!truth(invoke($monthOfficers, "includes", <dynamic>[get($guard, "officer")]))) {
        return <dynamic>[];
      }
      dynamic $exposedSeal = both(
        both($sealExposedHurtHidden, () => (get(get($guard, "seal"), "kind") == "透干")),
        () => (get(get($guard, "hurt"), "kind") == "支藏"),
      );
      dynamic $hiddenSeal = both(
        both($sealHiddenHurtExposed, () => (get(get($guard, "seal"), "kind") == "支藏")),
        () => (get(get($guard, "hurt"), "kind") == "透干"),
      );
      if ((!truth($exposedSeal) && !truth($hiddenSeal))) {
        return <dynamic>[];
      }
      dynamic $officersFeedingSeal = invoke($arrivingOfficers, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return callFn($generates, <dynamic>[$remedyMovingContacts, $row, get($guard, "seal")]);
        },
      ]);
      dynamic $sealsFacingHurt = invoke($arrivingSeals, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return callFn($controls, <dynamic>[$remedyMovingContacts, $row, get($guard, "hurt")]);
        },
      ]);
      dynamic $wealthFacingSeal = (truth($hiddenSeal)
          ? callFn($wealthControlling, <dynamic>[get($guard, "seal")])
          : <dynamic>[]);
      return (((truth(get($officersFeedingSeal, "length")) || truth(get($sealsFacingHurt, "length"))) ||
              truth(get($wealthFacingSeal, "length")))
          ? <dynamic>[
              <String, dynamic>{
                ...fields($guard),
                "exposedSeal": $exposedSeal,
                "officersFeedingSeal": $officersFeedingSeal,
                "sealsFacingHurt": $sealsFacingHurt,
                "wealthFacingSeal": $wealthFacingSeal,
              },
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  dynamic $officerSealExposureRoutes = invoke(
    <dynamic>[
      both(
        invoke($monthOfficerSealLuck, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              get($path, "exposedSeal"),
              () => relation(get(get($path, "officersFeedingSeal"), "length"), ">", 0),
            );
          },
        ]),
        () => "shown-seal-hidden-hurt-authority",
      ),
      both(
        invoke($monthOfficerSealLuck, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              (!truth(get($path, "exposedSeal"))),
              () => relation(get(get($path, "officersFeedingSeal"), "length"), ">", 0),
            );
          },
        ]),
        () => "shown-hurt-hidden-seal-authority",
      ),
      both(
        invoke($monthOfficerSealLuck, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              (!truth(get($path, "exposedSeal"))),
              () => relation(get(get($path, "wealthFacingSeal"), "length"), ">", 0),
            );
          },
        ]),
        () => "shown-hurt-hidden-seal-wealth",
      ),
    ],
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $route = arg(argv, 0);
        return (kindOf($route) == "string");
      },
    ],
  );
  dynamic $monthWealth = invoke($hiddenRows, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        (get($row, "position") == "month"),
        () => invoke(v101_bazi_zpqz_seal_food_wealthGods, "includes", <dynamic>[get($row, "god")]),
      );
    },
  ]);
  dynamic $originalHiddenFood = invoke($hiddenRows, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "god") == "食神");
    },
  ]);
  dynamic $originalExposedOutput = invoke($visibleRows, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(v101_bazi_zpqz_seal_food_outputGods, "includes", <dynamic>[get($row, "god")]);
    },
  ]);
  dynamic $sunSourceShape = both($timeKnown, () => (get($stemOrder, "natalPillarSequence") == "乙丑辛巳己巳庚午"));
  dynamic $sunSeal = (truth($sunSourceShape)
      ? invoke($monthSeals, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "stem") == "丙"), () => invoke($originalSealPositions, "includes", <dynamic>[$row]));
          },
        ])
      : absent);
  dynamic $sunKiller =
      ((truth($sunSeal) &&
          !truth(
            invoke($hiddenRows, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "element") == "木");
              },
            ]),
          ))
      ? invoke($visibleRows, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both((get($row, "position") == "year"), () => (get($row, "stem") == "乙")),
              () => (get($row, "god") == "七杀"),
            );
          },
        ])
      : absent);
  dynamic $sunOutput = (truth($sunKiller)
      ? invoke($originalExposedOutput, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "position") == "hour"), () => (get($row, "stem") == "庚"));
          },
        ])
      : absent);
  dynamic $sunJiaOfficerCombination =
      (((truth($sunOutput) && truth(($luckPillar == "甲戌"))) && truth((get($movingStem, "god") == "正官")))
      ? invoke(get($stemOrder, "movingFivePairs"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return both(
              both((get(get($pair, "moving"), "stem") == "甲"), () => get($pair, "targetIsDayMaster")),
              () => (get(get($pair, "target"), "stem") == "己"),
            );
          },
        ])
      : absent);
  dynamic $sunSourceSealReview = (((truth($sunSeal) && truth($sunKiller)) && truth($sunOutput))
      ? <String, dynamic>{
          "seal": $sunSeal,
          "killer": $sunKiller,
          "output": $sunOutput,
          "movingWealth": invoke(callFn($wealthControlling, <dynamic>[$sunSeal]), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $wealth = arg(argv, 0);
              return <String, dynamic>{
                "wealth": $wealth,
                "fedByOutput": invoke($originalExposedOutput, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return callFn($generates, <dynamic>[$remedyNatalContacts, $row, $wealth]);
                  },
                ]),
              };
            },
          ]),
          "jiaOfficerCombination": $sunJiaOfficerCombination,
        }
      : absent);
  dynamic $foodKillerSourceReading = ((truth($timeKnown) && truth(($sealsPresent == false)))
      ? (truth((get($stemOrder, "natalPillarSequence") == "癸酉辛酉己卯乙亥"))
            ? "liu-weak-day"
            : (truth((get($stemOrder, "natalPillarSequence") == "戊戌壬戌丙子戊戌")) ? "hu-overcontrol" : absent))
      : absent);
  dynamic $liuSealComponents =
      ((truth(($foodKillerSourceReading == "liu-weak-day")) &&
          truth(invoke(<dynamic>["己未", "戊午", "丁巳", "丙辰"], "includes", <dynamic>[$luckPillar])))
      ? invoke($remedyMovingComponents, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              invoke(v101_bazi_zpqz_seal_food_sealGods, "includes", <dynamic>[get($row, "god")]),
              () => callFn($generates, <dynamic>[$remedyMovingContacts, $row, $dayComponent]),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $supportedSecondarySeals = invoke(invoke($remedyMovingComponents, "slice", <dynamic>[2]), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        both(
          invoke(v101_bazi_zpqz_seal_food_sealGods, "includes", <dynamic>[get($row, "god")]),
          () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($movingStem, "stem"), get($row, "stem")]),
        ),
        () => callFn($generates, <dynamic>[$remedyMovingContacts, $row, $dayComponent]),
      );
    },
  ]);
  dynamic $wealthKillerContacts = callFn($contacts, <dynamic>[
    v101_bazi_zpqz_seal_food_wealthGods,
    <dynamic>["七杀"],
    1,
  ]);
  dynamic $liuSourceWealthSeparation = (truth(($foodKillerSourceReading == "liu-weak-day"))
      ? invoke($wealthKillerContacts, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return both(
              both(
                both(
                  both(
                    both(get($link, "bothExposed"), () => (get(get($link, "from"), "position") == "year")),
                    () => (get(get($link, "from"), "stem") == "癸"),
                  ),
                  () => (get(get($link, "to"), "position") == "hour"),
                ),
                () => (get(get($link, "to"), "stem") == "乙"),
              ),
              () =>
                  (invoke(
                    invoke(get($link, "between"), "map", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return get($row, "stem");
                      },
                    ]),
                    "join",
                    <dynamic>[""],
                  ) ==
                  "辛己"),
            );
          },
        ])
      : absent);
  dynamic $foodKillerContacts = callFn($contacts, <dynamic>[
    <dynamic>["食神"],
    <dynamic>["七杀"],
    2,
  ]);
  dynamic $foodKillerRemedyPaths = (truth($timeKnown)
      ? invoke($foodKillerContacts, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp12 = arg(argv, 0);
            dynamic $food = get(temp12, "from");
            dynamic $killer = get(temp12, "to");
            dynamic $monthFoodWithExposedKiller = both(
              both((get($food, "position") == "month"), () => (get($food, "kind") == "支藏")),
              () => (get($killer, "kind") == "透干"),
            );
            dynamic $monthKillerWithFood = both(
              (get($killer, "position") == "month"),
              () => (get($killer, "kind") == "支藏"),
            );
            if ((!truth($monthFoodWithExposedKiller) && !truth($monthKillerWithFood))) {
              return <dynamic>[];
            }
            dynamic $sealChecksFood = (dynamic self, List argv) {
              dynamic $seal = arg(argv, 0);
              return both(
                callFn($controls, <dynamic>[$remedyMovingContacts, $seal, $food]),
                () => callFn($generates, <dynamic>[$remedyNatalContacts, $killer, $seal]),
              );
            };
            dynamic $sealsFacingFood = invoke($arrivingSeals, "filter", <dynamic>[$sealChecksFood]);
            dynamic $seals = (truth($monthFoodWithExposedKiller) ? $sealsFacingFood : <dynamic>[]);
            dynamic $secondarySeals = (truth($monthFoodWithExposedKiller)
                ? invoke(invoke($supportedSecondarySeals, "filter", <dynamic>[$sealChecksFood]), "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $seal = arg(argv, 0);
                      return <String, dynamic>{"source": $movingStem, "seal": $seal};
                    },
                  ])
                : <dynamic>[]);
            dynamic $liuSourceSeals =
                ((((truth($monthFoodWithExposedKiller) && truth((get($food, "stem") == "辛"))) &&
                        truth((get($killer, "position") == "hour"))) &&
                    truth((get($killer, "stem") == "乙")))
                ? invoke($liuSealComponents, "filter", <dynamic>[$sealChecksFood])
                : <dynamic>[]);
            dynamic $owls = (truth($monthKillerWithFood)
                ? invoke($sealsFacingFood, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $seal = arg(argv, 0);
                      return (get($seal, "god") == "偏印");
                    },
                  ])
                : <dynamic>[]);
            dynamic $outputs = (truth($monthFoodWithExposedKiller)
                ? invoke($leadingLuck, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return both(
                        invoke(v101_bazi_zpqz_seal_food_outputGods, "includes", <dynamic>[get($row, "god")]),
                        () => callFn($controls, <dynamic>[$remedyMovingContacts, $row, $killer]),
                      );
                    },
                  ])
                : <dynamic>[]);
            dynamic $wealth = (truth($monthFoodWithExposedKiller)
                ? invoke($movingWealth, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return both(
                        callFn($generates, <dynamic>[$remedyNatalContacts, $food, $row]),
                        () => callFn($generates, <dynamic>[$remedyMovingContacts, $row, $killer]),
                      );
                    },
                  ])
                : <dynamic>[]);
            if (!(((((truth(get($seals, "length")) || truth(get($secondarySeals, "length"))) ||
                            truth(get($owls, "length"))) ||
                        truth(get($outputs, "length"))) ||
                    truth(get($wealth, "length"))) ||
                truth(get($liuSourceSeals, "length")))) {
              return <dynamic>[];
            }
            dynamic $monthComponent = (truth($monthFoodWithExposedKiller) ? $food : $killer);
            dynamic $hiddenIndex = invoke(get($month, "hiddenStems"), "findIndex", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "stem") == get($monthComponent, "stem"));
              },
            ]);
            dynamic $monthSource = <String, dynamic>{
              "role": get($monthComponent, "god"),
              "stem": get($monthComponent, "stem"),
              "hiddenOrder": plus($hiddenIndex, 1),
              "mainQi": ($hiddenIndex == 0),
              "exposedSameStem": invoke($visibleRows, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "stem") == get($monthComponent, "stem"));
                },
              ]),
            };
            return <dynamic>[
              <String, dynamic>{
                "food": $food,
                "killer": $killer,
                "monthSource": $monthSource,
                "seals": $seals,
                "secondarySeals": $secondarySeals,
                "owls": $owls,
                "outputs": $outputs,
                "wealth": $wealth,
                "liuSourceSeals": $liuSourceSeals,
              },
            ];
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $rootedFoodKillerPaths =
      ((((truth(($sealsPresent == false)) &&
                  truth(
                    (callFn($present, <dynamic>[
                          <dynamic>["正官"],
                        ]) ==
                        false),
                  )) &&
              !truth(
                invoke($remedyMovingComponents, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return invoke(v101_bazi_zpqz_seal_food_sealGods, "includes", <dynamic>[get($row, "god")]);
                  },
                ]),
              )) &&
          truth(
            invoke($hiddenRows, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "stem") == get($day, "stem"));
              },
            ]),
          ))
      ? invoke($foodKillerRemedyPaths, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both((get(get($path, "monthSource"), "role") == "食神"), () => get(get($path, "monthSource"), "mainQi")),
              () => invoke($hiddenRows, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $root = arg(argv, 0);
                  return (get($root, "stem") == get(get($path, "killer"), "stem"));
                },
              ]),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $hasRootedFoodKillerOutput = invoke($rootedFoodKillerPaths, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $path = arg(argv, 0);
      return relation(get(get($path, "outputs"), "length"), ">", 0);
    },
  ]);
  dynamic $hasRootedFoodKillerWealth = invoke($rootedFoodKillerPaths, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $path = arg(argv, 0);
      return relation(get(get($path, "wealth"), "length"), ">", 0);
    },
  ]);
  dynamic $foodKillerRemedyRoutes = invoke(
    <dynamic>[
      both(
        invoke($foodKillerRemedyPaths, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return relation(get(get($path, "seals"), "length"), ">", 0);
          },
        ]),
        () => "seal-checks-food",
      ),
      both(
        invoke($foodKillerRemedyPaths, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return relation(get(get($path, "secondarySeals"), "length"), ">", 0);
          },
        ]),
        () => "stem-feeds-secondary-seal",
      ),
      both(
        invoke($foodKillerRemedyPaths, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return relation(get(get($path, "outputs"), "length"), ">", 0);
          },
        ]),
        () => "output-checks-killer",
      ),
      both(
        invoke($foodKillerRemedyPaths, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return relation(get(get($path, "wealth"), "length"), ">", 0);
          },
        ]),
        () => "wealth-feeds-killer",
      ),
      both(
        invoke($foodKillerRemedyPaths, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return relation(get(get($path, "owls"), "length"), ">", 0);
          },
        ]),
        () => "owl-checks-month-killer-food",
      ),
    ],
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $route = arg(argv, 0);
        return (kindOf($route) == "string");
      },
    ],
  );
  dynamic $wealthWithArrivingKiller =
      ((truth($timeKnown) &&
          (truth(get($originalHiddenFood, "length")) || truth(get($originalExposedOutput, "length"))))
      ? invoke($monthWealth, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $wealth = arg(argv, 0);
            dynamic $hiddenFoodFeedingWealth = invoke($originalHiddenFood, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $food = arg(argv, 0);
                return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($food, "stem"), get($wealth, "stem")]);
              },
            ]);
            return invoke(
              invoke($arrivingOfficers, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $killer = arg(argv, 0);
                  return both(
                    both(
                      (get($killer, "god") == "七杀"),
                      () => callFn($generates, <dynamic>[$remedyNatalContacts, $wealth, $killer]),
                    ),
                    () => callFn($controls, <dynamic>[$remedyMovingContacts, $killer, $dayComponent]),
                  );
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $killer = arg(argv, 0);
                  return <String, dynamic>{
                    "wealth": $wealth,
                    "killer": $killer,
                    "hiddenFoodFeedingWealth": $hiddenFoodFeedingWealth,
                    "hiddenFoodFacingKiller": invoke($originalHiddenFood, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $food = arg(argv, 0);
                        return callFn($controls, <dynamic>[$remedyNatalContacts, $food, $killer]);
                      },
                    ]),
                    "exposedOutputFacingKiller": invoke($originalExposedOutput, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $output = arg(argv, 0);
                        return callFn($controls, <dynamic>[$remedyNatalContacts, $output, $killer]);
                      },
                    ]),
                  };
                },
              ],
            );
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $officerToMonthSeal =
      invoke(callFn($directedContacts, <dynamic>[$officers, $monthSeals]), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $link = arg(argv, 0);
          return (get($link, "relation") == "生");
        },
      ]);
  dynamic $wealthControlsMonthSeal = invoke($monthSeals, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $seal = arg(argv, 0);
      return invoke(callFn($wealthControlling, <dynamic>[$seal]), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $moving = arg(argv, 0);
          return <String, dynamic>{"from": $moving, "to": $seal};
        },
      ]);
    },
  ]);
  dynamic $dayFeedsMovingOutput = (truth(get($monthSeals, "length"))
      ? invoke(
          callFn($directedContacts, <dynamic>[
            <dynamic>[$dayComponent],
            invoke($leadingLuck, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return invoke(v101_bazi_zpqz_seal_food_outputGods, "includes", <dynamic>[get($row, "god")]);
              },
            ]),
          ]),
          "filter",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return (get($link, "relation") == "生");
            },
          ],
        )
      : <dynamic>[]);
  dynamic $officerMonthSealRelays = invoke(
    invoke($officerToMonthSeal, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $link = arg(argv, 0);
        return invoke($sealDayContacts, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $reach = arg(argv, 0);
            return both((get($reach, "from") == get($link, "to")), () => (get($reach, "relation") == "生"));
          },
        ]);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $link = arg(argv, 0);
        return <String, dynamic>{
          "officer": get($link, "from"),
          "seal": get($link, "to"),
          "day": $dayComponent,
          "incomingWealth": invoke(
            invoke($wealthControlsMonthSeal, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $hit = arg(argv, 0);
                return (get($hit, "to") == get($link, "to"));
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $hit = arg(argv, 0);
                return get($hit, "from");
              },
            ],
          ),
          "incomingOutput": invoke($dayFeedsMovingOutput, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $hit = arg(argv, 0);
              return get($hit, "to");
            },
          ]),
        };
      },
    ],
  );
  dynamic $zhangOutput = (truth(callFn($matches, <dynamic>["zhang"]))
      ? invoke($hiddenRows, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both((get($row, "position") == "hour"), () => (get($row, "stem") == "癸")),
              () => (get($row, "god") == "食神"),
            );
          },
        ])
      : absent);
  dynamic $zhangDayRoot = both(
    $zhangOutput,
    () => invoke($hiddenRows, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          both((get($row, "position") == "day"), () => (get($row, "stem") == get($dayComponent, "stem"))),
          () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($row, "stem"), get($zhangOutput, "stem")]),
        );
      },
    ]),
  );
  dynamic $zhangSourceOutputInsteadOfSeal = (truth($timeKnown) ? callFn(booleanFn, <dynamic>[$zhangDayRoot]) : absent);
  dynamic $zhangPeer = both(
    both((!!truth($zhangDayRoot)), () => ($luckPillar == "辛丑")),
    () => (get($movingStem, "god") == "比肩"),
  );
  dynamic $zhangReviewedOutput = both(
    (!!truth($zhangDayRoot)),
    () => invoke(<dynamic>["己亥", "庚子", "辛丑", "壬寅", "癸卯", "甲辰"], "includes", <dynamic>[$luckPillar]),
  );
  dynamic $zhangReviewedRelays = (truth($zhangReviewedOutput)
      ? invoke($officerMonthSealRelays, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                (get(get($path, "officer"), "position") == "year"),
                () => (get(get($path, "officer"), "stem") == "丙"),
              ),
              () => (get(get($path, "seal"), "stem") == "戊"),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $zhangReviewedWealth = invoke($zhangReviewedRelays, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $path = arg(argv, 0);
      return relation(get(get($path, "incomingWealth"), "length"), ">", 0);
    },
  ]);
  dynamic $hasZhangReviewedPeerSupport = callFn($seen, <dynamic>[
    both($zhangPeer, () => relation(get($zhangReviewedRelays, "length"), ">", 0)),
  ]);
  dynamic $zhangReviewedOutputSupport = both(
    invoke(<dynamic>["己亥", "庚子"], "includes", <dynamic>[$luckPillar]),
    () => invoke($zhangReviewedRelays, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return invoke(get($path, "incomingOutput"), "includes", <dynamic>[$mainQi]);
      },
    ]),
  );
  dynamic $zhangNativeFire = both(
    $zhangOutput,
    () => invoke($visibleRows, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both((get($row, "position") == "year"), () => (get($row, "stem") == "丙"));
      },
    ]),
  );
  dynamic $zhangWarmth = (truth($zhangNativeFire)
      ? <String, dynamic>{
          "natalFire": $zhangNativeFire,
          "month": <String, dynamic>{
            "position": get($month, "position"),
            "pillar": get($month, "pillar"),
            "branch": get($month, "branch"),
          },
          "movingFire": invoke($leadingLuck, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "element") == "火");
            },
          ]),
        }
      : absent);
  dynamic $exposedGuards = (truth(get($monthSeals, "length"))
      ? invoke(
          invoke($sealOutputContacts, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return get($link, "bothExposed");
            },
          ]),
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return invoke(
                invoke(
                  callFn($directedContacts, <dynamic>[
                    <dynamic>[get($link, "to")],
                    $officers,
                  ]),
                  "filter",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $pressure = arg(argv, 0);
                      return (get($pressure, "relation") == "克");
                    },
                  ],
                ),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $pressure = arg(argv, 0);
                    return <String, dynamic>{
                      "seal": get($link, "from"),
                      "hurt": get($link, "to"),
                      "officer": get($pressure, "to"),
                      "between": get($link, "between"),
                    };
                  },
                ],
              );
            },
          ],
        )
      : <dynamic>[]);
  dynamic $wealthControlsGuard = invoke($exposedGuards, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $guard = arg(argv, 0);
      return invoke(callFn($wealthControlling, <dynamic>[get($guard, "seal")]), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $moving = arg(argv, 0);
          return <String, dynamic>{
            ...fields($guard),
            "moving": $moving,
            "hurtFeedsWealth": callFn($generates, <dynamic>[$remedyNatalContacts, get($guard, "hurt"), $moving]),
            "wealthFeedsOfficer": callFn($generates, <dynamic>[$remedyMovingContacts, $moving, get($guard, "officer")]),
          };
        },
      ]);
    },
  ]);
  dynamic $zhuNamedHeavyGuard = callFn($matches, <dynamic>["zhu"]);
  dynamic $linhuaiNamedGuard = callFn($matches, <dynamic>["linhuai"]);
  dynamic $zhuGuardRoots = (truth($zhuNamedHeavyGuard)
      ? invoke($exposedGuards, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $guard = arg(argv, 0);
            return <String, dynamic>{
              "seal": get($guard, "seal"),
              "roots": invoke($hiddenRows, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "element") == get(get($guard, "seal"), "element"));
                },
              ]),
            };
          },
        ])
      : <dynamic>[]);
  dynamic $zhuChecksMovingOutput =
      ((truth($zhuNamedHeavyGuard) && truth(invoke(<dynamic>["己亥", "庚子"], "includes", <dynamic>[$luckPillar])))
      ? invoke(
          invoke($exposedGuards, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $guard = arg(argv, 0);
              return both(
                both(
                  invoke(v101_bazi_zpqz_seal_food_outputGods, "includes", <dynamic>[get($mainQi, "god")]),
                  () => callFn($controls, <dynamic>[$remedyNatalContacts, get($guard, "seal"), $mainQi]),
                ),
                () => callFn($controls, <dynamic>[$remedyMovingContacts, $mainQi, get($guard, "officer")]),
              );
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $guard = arg(argv, 0);
              return <String, dynamic>{...fields($guard), "moving": $mainQi};
            },
          ],
        )
      : <dynamic>[]);
  dynamic $linhuaiGuard = both(
    $linhuaiNamedGuard,
    () => invoke($exposedGuards, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $guard = arg(argv, 0);
        return both(
          both((get(get($guard, "seal"), "position") == "year"), () => (get(get($guard, "hurt"), "god") == "食神")),
          () => (get(get($guard, "officer"), "position") == "hour"),
        );
      },
    ]),
  );
  dynamic $linhuaiSealRoots = (truth($linhuaiGuard)
      ? invoke($hiddenRows, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              (get($row, "element") == get(get($linhuaiGuard, "seal"), "element")),
              () => either(
                either(
                  both((get($row, "position") == "year"), () => (get($row, "branch") == "亥")),
                  () => both((get($row, "position") == "month"), () => (get($row, "branch") == "卯")),
                ),
                () => both((get($row, "position") == "hour"), () => (get($row, "branch") == "寅")),
              ),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $linhuaiSourceSealStanding =
      (((truth($linhuaiGuard) && truth((get(get($linhuaiGuard, "seal"), "stem") == "乙"))) &&
          truth((get($linhuaiSealRoots, "length") == 3)))
      ? <String, dynamic>{"seal": get($linhuaiGuard, "seal"), "roots": $linhuaiSealRoots}
      : absent);
  dynamic $linhuaiGuardComparison = (truth($linhuaiGuard)
      ? <String, dynamic>{
          ...fields($linhuaiGuard),
          "sealOfficerDistance":
              (invoke($native, "findIndex", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "position") == get(get($linhuaiGuard, "officer"), "position"));
                },
              ]) -
              get(get($linhuaiGuard, "seal"), "index")),
          "sourceSealStanding": $linhuaiSourceSealStanding,
          "movingOutputAtOfficer": invoke($leadingLuck, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                invoke(v101_bazi_zpqz_seal_food_outputGods, "includes", <dynamic>[get($row, "god")]),
                () => callFn($controls, <dynamic>[$remedyMovingContacts, $row, get($linhuaiGuard, "officer")]),
              );
            },
          ]),
          "movingAuthorityAtSeal": invoke($arrivingOfficers, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn($generates, <dynamic>[$remedyMovingContacts, $row, get($linhuaiGuard, "seal")]);
            },
          ]),
          "movingSealAtFood": invoke($arrivingSeals, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn($controls, <dynamic>[$remedyMovingContacts, $row, get($linhuaiGuard, "hurt")]);
            },
          ]),
          "chouYou": (truth((get($luck, "branch") == "丑"))
              ? <String, dynamic>{
                  "day": get($day, "pillar"),
                  "luck": $luckPillar,
                  "hiddenWealth": invoke($remedyMovingComponents, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return both(
                        (get($row, "kind") == "运支藏干"),
                        () => invoke(v101_bazi_zpqz_seal_food_wealthGods, "includes", <dynamic>[get($row, "god")]),
                      );
                    },
                  ]),
                  "missingSi": (!truth(
                    invoke($native, "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return (get($row, "branch") == "巳");
                      },
                    ]),
                  )),
                  "maoYouClash": invoke(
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
                    "find",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $pair = arg(argv, 0);
                        return both(
                          both(
                            (get($pair, "kind") == "六冲"),
                            () => invoke(get($pair, "members"), "includes", <dynamic>["month"]),
                          ),
                          () => invoke(get($pair, "members"), "includes", <dynamic>["day"]),
                        );
                      },
                    ],
                  ),
                }
              : absent),
        }
      : absent);
  dynamic $liMonthSeal = (truth(($liSkeleton == true))
      ? invoke($monthSeals, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "stem") == "乙");
          },
        ])
      : absent);
  dynamic $liExposedSeal = (truth(($liSkeleton == true))
      ? invoke($visibleRows, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "position") == "month"), () => (get($row, "stem") == "乙"));
          },
        ])
      : absent);
  dynamic $liDayBlade = (truth(($liSkeleton == true))
      ? invoke($hiddenRows, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both((get($row, "position") == "day"), () => (get($row, "stem") == "丁")),
              () => (get($row, "god") == "劫财"),
            );
          },
        ])
      : absent);
  dynamic $liWaterLuck = both(($liSkeleton == true), () => (get($movingStem, "element") == "水"));
  dynamic $liSourceDiagram = invoke($printedCases, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "id") == "li");
    },
  ]);
  dynamic $liNamedChart = (maybeGet($liSourceDiagram, "matches") == true);
  dynamic $liLuck = (((truth($liMonthSeal) && truth($liExposedSeal)) && truth($liDayBlade))
      ? <String, dynamic>{
          "monthSeal": $liMonthSeal,
          "exposedSeal": $liExposedSeal,
          "dayBlade": $liDayBlade,
          "sourceDiagramExact": maybeGet($liSourceDiagram, "matches"),
          "originalOutput": invoke(
            callFn($directedContacts, <dynamic>[
              <dynamic>[$dayComponent],
              invoke($visibleRows, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return invoke(v101_bazi_zpqz_seal_food_outputGods, "includes", <dynamic>[get($row, "god")]);
                },
              ]),
            ]),
            "filter",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $link = arg(argv, 0);
                return (get($link, "relation") == "生");
              },
            ],
          ),
          "dayFeedsMovingOutput": $dayFeedsMovingOutput,
          "outputFeedsMovingWealth": invoke($remedyNatalContacts, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return both(
                both(
                  both(
                    (get(get($link, "from"), "kind") == "透干"),
                    () => invoke(v101_bazi_zpqz_seal_food_outputGods, "includes", <dynamic>[
                      get(get($link, "from"), "god"),
                    ]),
                  ),
                  () => invoke($movingWealth, "includes", <dynamic>[get($link, "to")]),
                ),
                () => (get($link, "relation") == "生"),
              );
            },
          ]),
          "wealthAtMonthSeal": callFn($wealthControlling, <dynamic>[$liMonthSeal]),
          "movingFire": invoke($leadingLuck, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "element") == get($dayComponent, "element"));
            },
          ]),
          "movingOtherFire": (truth($liNamedChart)
              ? invoke(invoke($remedyMovingComponents, "slice", <dynamic>[2]), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "element") == get($dayComponent, "element"));
                  },
                ])
              : absent),
          "fireGroup": invoke(
            <dynamic>[...valuesOf("寅午戌")],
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
                  "inLuck": (get($luck, "branch") == $branch),
                };
              },
            ],
          ),
          "guiFoodPairs": invoke(
            invoke(get($stemOrder, "movingFivePairs"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pair = arg(argv, 0);
                return both(
                  both(
                    both((get($luck, "stem") == "癸"), () => (!truth(get($pair, "targetIsDayMaster")))),
                    () => (get(get($pair, "target"), "stem") == "戊"),
                  ),
                  () => (get(get($pair, "target"), "tenGod") == "食神"),
                );
              },
            ]),
            "flatMap",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $pair = arg(argv, 0);
                return invoke(
                  invoke($visibleRows, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return both(
                        (get($row, "position") == get(get($pair, "target"), "position")),
                        () => (get($row, "stem") == get(get($pair, "target"), "stem")),
                      );
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $food = arg(argv, 0);
                      return <String, dynamic>{
                        "pair": $pair,
                        "food": $food,
                        "foodControlsGui": callFn($controls, <dynamic>[$remedyNatalContacts, $food, $movingStem]),
                        "guiControlsDay": callFn($controls, <dynamic>[
                          $remedyMovingContacts,
                          $movingStem,
                          $dayComponent,
                        ]),
                        "foodEarthRoots": invoke(
                          invoke($hiddenRows, "filter", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $row = arg(argv, 0);
                              return (get($row, "element") == get($food, "element"));
                            },
                          ]),
                          "map",
                          <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $root = arg(argv, 0);
                              return <String, dynamic>{
                                ...fields($root),
                                "sameStem": (get($root, "stem") == get($food, "stem")),
                              };
                            },
                          ],
                        ),
                      };
                    },
                  ],
                );
              },
            ],
          ),
          "renFeedsSeal": (truth((get($luck, "stem") == "壬"))
              ? invoke($remedyMovingContacts, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $link = arg(argv, 0);
                    return both(
                      both(
                        (get($link, "from") == $movingStem),
                        () => either((get($link, "to") == $liExposedSeal), () => (get($link, "to") == $liMonthSeal)),
                      ),
                      () => (get($link, "relation") == "生"),
                    );
                  },
                ])
              : <dynamic>[]),
          "renControlsDay": both(
            (get($luck, "stem") == "壬"),
            () => callFn($controls, <dynamic>[$remedyMovingContacts, $movingStem, $dayComponent]),
          ),
          "renRoots": (truth((get($luck, "stem") == "壬"))
              ? invoke(
                  invoke(get($luck, "hiddenStems"), "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get($row, "element") == get($movingStem, "element"));
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return get($row, "stem");
                    },
                  ],
                )
              : <dynamic>[]),
          "waterRootWitnesses": (truth($liWaterLuck)
              ? invoke(
                  invoke(
                    <dynamic>[
                      ...valuesOf($hiddenRows),
                      ...valuesOf(invoke($remedyMovingComponents, "slice", <dynamic>[1])),
                    ],
                    "filter",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return (get($row, "element") == get($movingStem, "element"));
                      },
                    ],
                  ),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $root = arg(argv, 0);
                      return <String, dynamic>{
                        "root": $root,
                        "sameStem": (get($root, "stem") == get($movingStem, "stem")),
                      };
                    },
                  ],
                )
              : <dynamic>[]),
          "bladeClashes": (truth($liWaterLuck)
              ? invoke(
                  get(
                    callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
                      <dynamic>[
                        ...valuesOf(
                          invoke($native, "map", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $row = arg(argv, 0);
                              return <String, dynamic>{"id": get($row, "position"), "pillar": get($row, "pillar")};
                            },
                          ]),
                        ),
                        <String, dynamic>{"id": "decadal", "pillar": $luckPillar},
                      ],
                    ]),
                    "pairs",
                  ),
                  "filter",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $pair = arg(argv, 0);
                      return both(
                        both(
                          (get($pair, "kind") == "六冲"),
                          () => invoke(get($pair, "members"), "includes", <dynamic>["day"]),
                        ),
                        () => invoke(get($pair, "values"), "includes", <dynamic>["午"]),
                      );
                    },
                  ],
                )
              : <dynamic>[]),
        }
      : absent);
  dynamic $killerSealChains = (dynamic self, List argv) {
    dynamic $killers = arg(argv, 0);
    dynamic $seals = arg(argv, 1);
    return invoke(
      invoke(callFn($directedContacts, <dynamic>[$killers, $seals]), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $link = arg(argv, 0);
          return (get($link, "relation") == "生");
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $link = arg(argv, 0);
          return <String, dynamic>{"killer": get($link, "from"), "seal": get($link, "to")};
        },
      ],
    );
  };
  dynamic $supportingRobberies = invoke($arrivingRobbery, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "element") == get($dayComponent, "element"));
    },
  ]);
  dynamic $incomingBodySupport = <dynamic>[...valuesOf($arrivingSeals), ...valuesOf($supportingRobberies)];
  dynamic $killerSealStructure =
      ((truth($timeKnown) && (truth(get($arrivingOfficers, "length")) || truth(get($incomingBodySupport, "length"))))
      ? invoke($sealDayContacts, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp13 = arg(argv, 0);
            dynamic $seal = get(temp13, "from");
            dynamic $killers = invoke($all, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  both(
                    (get($row, "god") == "七杀"),
                    () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                      get($row, "stem"),
                      get($dayComponent, "stem"),
                    ]),
                  ),
                  () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($row, "stem"), get($seal, "stem")]),
                );
              },
            ]);
            return (truth(get($killers, "length"))
                ? <dynamic>[
                    <String, dynamic>{"killers": $killers, "seal": $seal},
                  ]
                : <dynamic>[]);
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $killerSealPressure = invoke($killerSealStructure, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $chain = arg(argv, 0);
      dynamic $moving = invoke($arrivingOfficers, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both(
            callFn($generates, <dynamic>[$remedyMovingContacts, $row, get($chain, "seal")]),
            () => callFn($controls, <dynamic>[$remedyMovingContacts, $row, $dayComponent]),
          );
        },
      ]);
      return (truth(get($moving, "length"))
          ? <dynamic>[
              <String, dynamic>{...fields($chain), "moving": $moving},
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  dynamic $xiaMonthSeal = (truth((get($stemOrder, "natalPillarSequence") == "壬寅丁未丙寅壬辰"))
      ? invoke($monthSeals, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "stem") == "乙");
          },
        ])
      : absent);
  dynamic $xiaWaterRoot = both(
    $xiaMonthSeal,
    () => invoke($hiddenRows, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both((get($row, "position") == "hour"), () => (get($row, "stem") == "癸"));
      },
    ]),
  );
  dynamic $xiaWealth =
      ((truth($xiaMonthSeal) && truth(invoke(<dynamic>["庚戌", "辛亥"], "includes", <dynamic>[$luckPillar])))
      ? invoke($wealthPressesHurtSeal, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                both(get($path, "monthHurt"), () => (get(get($path, "hurt"), "stem") == "己")),
                () => (get($path, "seal") == $xiaMonthSeal),
              ),
              () => invoke(get($path, "wealth"), "includes", <dynamic>[$movingStem]),
            );
          },
        ])
      : absent);
  dynamic $xiaAuthority =
      ((truth($xiaMonthSeal) && truth(invoke(<dynamic>["辛亥", "壬子", "癸丑"], "includes", <dynamic>[$luckPillar])))
      ? invoke($killerSealPressure, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              (get($path, "seal") == $xiaMonthSeal),
              () => invoke(get($path, "killers"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both((get($row, "kind") == "透干"), () => (get($row, "stem") == "壬"));
                },
              ]),
            );
          },
        ])
      : absent);
  dynamic $xiaSourceWealthAuthority =
      (((truth($xiaMonthSeal) && truth($xiaWaterRoot)) && (truth($xiaWealth) || truth($xiaAuthority)))
      ? <String, dynamic>{
          "monthSeal": $xiaMonthSeal,
          "waterRoot": $xiaWaterRoot,
          "dingRenPairs": get($stemOrder, "natalFivePairs"),
          "wealthPressure": $xiaWealth,
          "authorityPressure": $xiaAuthority,
        }
      : absent);
  dynamic $xiaSourceFavorsArrivingWealth = callFn($seen, <dynamic>[
    callFn(booleanFn, <dynamic>[maybeGet($xiaSourceWealthAuthority, "wealthPressure")]),
  ]);
  dynamic $xiaSourceFavorsArrivingAuthority = callFn($seen, <dynamic>[
    callFn(booleanFn, <dynamic>[maybeGet($xiaSourceWealthAuthority, "authorityPressure")]),
  ]);
  dynamic $maSourceStrongDayLightSeal = (truth($timeKnown) ? callFn($matches, <dynamic>["ma"]) : absent);
  dynamic $maoSourceAuthorityToExposedSeal = (truth($timeKnown)
      ? both(
          callFn($matches, <dynamic>["mao"]),
          () => invoke($killerSealPressure, "some", <dynamic>[
            (dynamic self, List argv) {
              final temp14 = arg(argv, 0);
              dynamic $seal = get(temp14, "seal");
              return both(
                both((get($seal, "position") == "hour"), () => (get($seal, "kind") == "透干")),
                () => (get($seal, "stem") == "庚"),
              );
            },
          ]),
        )
      : absent);
  dynamic $boluoSourceAuthorityFeedsSeal = (truth($timeKnown)
      ? both(
          ($boluoSourceSealInUse == true),
          () => invoke($killerSealPressure, "some", <dynamic>[
            (dynamic self, List argv) {
              final temp15 = arg(argv, 0);
              dynamic $seal = get(temp15, "seal");
              dynamic $moving = get(temp15, "moving");
              return both(
                both((get($seal, "stem") == "壬"), () => (get($seal, "kind") == "透干")),
                () => invoke($moving, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (truth((get($row, "kind") == "运干"))
                        ? either((get($row, "stem") == "庚"), () => (get($row, "stem") == "辛"))
                        : either((get($luck, "branch") == "申"), () => (get($luck, "branch") == "酉")));
                  },
                ]),
              );
            },
          ]),
        )
      : absent);
  dynamic $boluoSourceXuWesternWealthAndSeal = callFn($seen, <dynamic>[
    both(
      both(
        both(($boluoSourceSealInUse == true), () => invoke(<dynamic>["戊申", "己酉"], "includes", <dynamic>[$luckPillar])),
        () => callFn($boluoWealthHitsBothExposedSeals, <dynamic>[$movingStem]),
      ),
      () => invoke(
        <dynamic>["year", "hour"],
        "every",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $position = arg(argv, 0);
            return invoke($killerSealPressure, "some", <dynamic>[
              (dynamic self, List argv) {
                final temp16 = arg(argv, 0);
                dynamic $seal = get(temp16, "seal");
                dynamic $moving = get(temp16, "moving");
                return both(
                  both(
                    both((get($seal, "position") == $position), () => (get($seal, "stem") == "壬")),
                    () => (get($seal, "kind") == "透干"),
                  ),
                  () => invoke($moving, "includes", <dynamic>[$mainQi]),
                );
              },
            ]);
          },
        ],
      ),
    ),
  ]);
  dynamic $changSourceAuthoritySealCompatible = (truth($timeKnown)
      ? both(
          both($changSourceSealInUse, () => invoke(<dynamic>["己丑", "戊子"], "includes", <dynamic>[$luckPillar])),
          () => invoke(
            <dynamic>["year", "month"],
            "every",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $position = arg(argv, 0);
                return invoke($killerSealPressure, "some", <dynamic>[
                  (dynamic self, List argv) {
                    final temp17 = arg(argv, 0);
                    dynamic $seal = get(temp17, "seal");
                    dynamic $killers = get(temp17, "killers");
                    dynamic $moving = get(temp17, "moving");
                    return both(
                      both(
                        both(
                          both((get($seal, "position") == $position), () => (get($seal, "kind") == "透干")),
                          () => (get($seal, "stem") == "辛"),
                        ),
                        () => invoke($killers, "some", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $row = arg(argv, 0);
                            return both(
                              both((get($row, "position") == "hour"), () => (get($row, "kind") == "透干")),
                              () => (get($row, "stem") == "己"),
                            );
                          },
                        ]),
                      ),
                      () => invoke($moving, "includes", <dynamic>[$movingStem]),
                    );
                  },
                ]);
              },
            ],
          ),
        )
      : absent);
  dynamic $heSourceAuthoritySeal =
      (((truth($timeKnown) && truth((get($stemOrder, "natalPillarSequence") == "丙寅戊戌壬戌辛丑"))) &&
          truth(invoke(<dynamic>["辛丑", "甲辰"], "includes", <dynamic>[$luckPillar])))
      ? get(
          invoke($killerSealPressure, "flatMap", <dynamic>[
            (dynamic self, List argv) {
              final temp18 = arg(argv, 0);
              dynamic $seal = get(temp18, "seal");
              dynamic $killers = get(temp18, "killers");
              dynamic $moving = get(temp18, "moving");
              dynamic $killer = invoke($killers, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both(
                    both((get($row, "position") == "month"), () => (get($row, "kind") == "透干")),
                    () => (get($row, "stem") == "戊"),
                  );
                },
              ]);
              if (((((!truth($killer) || truth((get($seal, "position") != "hour"))) ||
                          truth((get($seal, "kind") != "透干"))) ||
                      truth((get($seal, "stem") != "辛"))) ||
                  !truth(invoke($moving, "includes", <dynamic>[$mainQi])))) {
                return <dynamic>[];
              }
              return <dynamic>[
                <String, dynamic>{"killer": $killer, "seal": $seal, "incomingAuthority": $mainQi, "day": $dayComponent},
              ];
              return absent;
            },
          ]),
          keyOf(0),
        )
      : absent);
  dynamic $killerSealSupport = (truth(get($killerSealStructure, "length")) ? $incomingBodySupport : <dynamic>[]);
  dynamic $killerSealSupportPaths = (truth(get($killerSealSupport, "length"))
      ? invoke($killerSealStructure, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp19 = arg(argv, 0);
            dynamic $killers = get(temp19, "killers");
            dynamic $seal = get(temp19, "seal");
            return invoke(
              invoke($killers, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $killer = arg(argv, 0);
                  return (get($killer, "kind") == "透干");
                },
              ]),
              "flatMap",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $killer = arg(argv, 0);
                  dynamic $movingSeals = invoke($arrivingSeals, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return callFn($generates, <dynamic>[$remedyNatalContacts, $killer, $row]);
                    },
                  ]);
                  return ((truth(get($movingSeals, "length")) || truth(get($supportingRobberies, "length")))
                      ? <dynamic>[
                          <String, dynamic>{
                            "killer": $killer,
                            "seal": $seal,
                            "day": $dayComponent,
                            "movingSeals": $movingSeals,
                            "movingRobberies": $supportingRobberies,
                          },
                        ]
                      : <dynamic>[]);
                  return absent;
                },
              ],
            );
          },
        ])
      : <dynamic>[]);
  dynamic $wealthCutsKillerSeal = (dynamic self, List argv) {
    dynamic $chains = arg(argv, 0);
    return invoke($chains, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $chain = arg(argv, 0);
        return invoke(
          invoke(callFn($wealthControlling, <dynamic>[get($chain, "seal")]), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $moving = arg(argv, 0);
              return callFn($generates, <dynamic>[$remedyMovingContacts, $moving, get($chain, "killer")]);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $moving = arg(argv, 0);
              return <String, dynamic>{...fields($chain), "moving": $moving};
            },
          ],
        );
      },
    ]);
  };
  dynamic $exposedKillerSealChains =
      (((truth($timeKnown) && truth(get($monthSeals, "length"))) && truth(($outputsExposed == false)))
      ? invoke(
          callFn($killerSealChains, <dynamic>[
            invoke($visibleRows, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "god") == "七杀");
              },
            ]),
            invoke($visibleRows, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return invoke(v101_bazi_zpqz_seal_food_sealGods, "includes", <dynamic>[get($row, "god")]);
              },
            ]),
          ]),
          "filter",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $chain = arg(argv, 0);
              return both(
                callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                  get(get($chain, "killer"), "stem"),
                  get($dayComponent, "stem"),
                ]),
                () => callFn($generates, <dynamic>[$sealDayContacts, get($chain, "seal"), $dayComponent]),
              );
            },
          ],
        )
      : <dynamic>[]);
  dynamic $exposedKillerSealLuck = invoke($exposedKillerSealChains, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $chain = arg(argv, 0);
      return <String, dynamic>{
        ...fields($chain),
        "day": $dayComponent,
        "wealth": invoke(callFn($wealthControlling, <dynamic>[get($chain, "seal")]), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn($generates, <dynamic>[$remedyMovingContacts, $row, get($chain, "killer")]);
          },
        ]),
        "authority": invoke($arrivingOfficers, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              callFn($generates, <dynamic>[$remedyMovingContacts, $row, get($chain, "seal")]),
              () => callFn($controls, <dynamic>[$remedyMovingContacts, $row, $dayComponent]),
            );
          },
        ]),
        "foodCheckedBySeal": invoke($leadingLuck, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both(
                invoke(v101_bazi_zpqz_seal_food_outputGods, "includes", <dynamic>[get($row, "god")]),
                () => callFn($controls, <dynamic>[$remedyNatalContacts, get($chain, "seal"), $row]),
              ),
              () => callFn($controls, <dynamic>[$remedyMovingContacts, $row, get($chain, "killer")]),
            );
          },
        ]),
        "originalHiddenWealth": invoke(
          invoke($wealthSealContacts, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return both(
                both((get(get($link, "from"), "kind") == "支藏"), () => (get($link, "to") == get($chain, "seal"))),
                () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                  get(get($link, "from"), "stem"),
                  get(get($chain, "killer"), "stem"),
                ]),
              );
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return get($link, "from");
            },
          ],
        ),
      };
    },
  ]);
  dynamic $maSealChains = (truth(($maSkeleton == true))
      ? invoke(
          callFn($killerSealChains, <dynamic>[
            invoke($visibleRows, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "stem") == "戊");
              },
            ]),
            invoke($monthSeals, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "stem") == "庚");
              },
            ]),
          ]),
          "filter",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $chain = arg(argv, 0);
              return callFn($generates, <dynamic>[$sealDayContacts, get($chain, "seal"), $dayComponent]);
            },
          ],
        )
      : <dynamic>[]);
  dynamic $maWealth = callFn($wealthCutsKillerSeal, <dynamic>[$maSealChains]);
  dynamic $maZi = both(
    both(
      both(relation(get($maSealChains, "length"), ">", 0), () => (get($luck, "branch") == "子")),
      () => ($groupComplete == true),
    ),
    () => ($nativeGroupComplete == false),
  );
  dynamic $maOriginalOutput = (truth(get($maSealChains, "length"))
      ? invoke($all, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              invoke(v101_bazi_zpqz_seal_food_outputGods, "includes", <dynamic>[get($row, "god")]),
              () =>
                  callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($dayComponent, "stem"), get($row, "stem")]),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $maLuck = (truth(get($maSealChains, "length"))
      ? <String, dynamic>{
          "day": $dayComponent,
          "originalOutput": $maOriginalOutput,
          "movingOutput": invoke($dayFeedsMovingOutput, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return get($link, "to");
            },
          ]),
          "peersWithOriginalOutput": (truth(get($maOriginalOutput, "length"))
              ? invoke($leadingLuck, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "element") == get($dayComponent, "element"));
                  },
                ])
              : <dynamic>[]),
          "nativeWater": invoke(
            invoke($hiddenRows, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "element") == get($dayComponent, "element"));
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $root = arg(argv, 0);
                return <String, dynamic>{"root": $root, "sameStem": (get($root, "stem") == get($dayComponent, "stem"))};
              },
            ],
          ),
        }
      : absent);
  dynamic $nativeWealthToMonthSeal = invoke($wealthSealContacts, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $link = arg(argv, 0);
      return invoke($monthSeals, "includes", <dynamic>[get($link, "to")]);
    },
  ]);
  dynamic $lightSealWealthContrast = (truth(callFn($matches, <dynamic>["light-seal-wealth"]))
      ? invoke($nativeWealthToMonthSeal, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp20 = arg(argv, 0);
            dynamic $wealth = get(temp20, "from");
            dynamic $seal = get(temp20, "to");
            if ((truth((get($wealth, "position") != "month")) || truth((get($wealth, "kind") != "透干")))) {
              return <dynamic>[];
            }
            dynamic $robbery = invoke($visibleRows, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  both((get($row, "position") == "hour"), () => (get($row, "god") == "劫财")),
                  () =>
                      callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($row, "stem"), get($wealth, "stem")]),
                );
              },
            ]);
            dynamic $killer = invoke($visibleRows, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  both((get($row, "position") == "year"), () => (get($row, "god") == "七杀")),
                  () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($row, "stem"), get($seal, "stem")]),
                );
              },
            ]);
            return ((truth($robbery) && truth($killer))
                ? <dynamic>[
                    <String, dynamic>{
                      "robbery": $robbery,
                      "wealth": $wealth,
                      "killer": $killer,
                      "seal": $seal,
                      "incomingWealth": callFn($wealthControlling, <dynamic>[$seal]),
                    },
                  ]
                : <dynamic>[]);
            return absent;
          },
        ])
      : absent);
  dynamic $hasLightSealSourceWealthPressure = callFn($seen, <dynamic>[
    (maybeInvoke($lightSealWealthContrast, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return relation(get(get($path, "incomingWealth"), "length"), ">", 0);
          },
        ]) ==
        true),
  ]);
  dynamic $peerChecksWealth = invoke($nativeWealthToMonthSeal, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $link = arg(argv, 0);
      return invoke(
        invoke($leadingLuck, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $moving = arg(argv, 0);
            return both(
              either((get($moving, "god") == "比肩"), () => (get($moving, "god") == "劫财")),
              () => callFn($controls, <dynamic>[$remedyMovingContacts, $moving, get($link, "from")]),
            );
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $moving = arg(argv, 0);
            return <String, dynamic>{"moving": $moving, "wealth": get($link, "from"), "seal": get($link, "to")};
          },
        ],
      );
    },
  ]);
  dynamic $robberyChecksWealth = invoke($peerChecksWealth, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get(get($row, "moving"), "god") == "劫财");
    },
  ]);
  dynamic $companionChecksWealth = invoke($peerChecksWealth, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get(get($row, "moving"), "god") == "比肩");
    },
  ]);
  dynamic $sealsHelpWithWealth = (truth(get($nativeWealthToMonthSeal, "length"))
      ? invoke($arrivingSeals, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $moving = arg(argv, 0);
            return <String, dynamic>{
              "moving": $moving,
              "day": $dayComponent,
              "pressures": invoke($nativeWealthToMonthSeal, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $link = arg(argv, 0);
                  return callFn($controls, <dynamic>[$remedyNatalContacts, get($link, "from"), $moving]);
                },
              ]),
            };
          },
        ])
      : <dynamic>[]);
  dynamic $wealthFeedsLuckOfficer = invoke($nativeWealthToMonthSeal, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $link = arg(argv, 0);
      return invoke(
        invoke($arrivingOfficers, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $moving = arg(argv, 0);
            return both(
              callFn($generates, <dynamic>[$remedyNatalContacts, get($link, "from"), $moving]),
              () => callFn($generates, <dynamic>[$remedyMovingContacts, $moving, get($link, "to")]),
            );
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $moving = arg(argv, 0);
            return <String, dynamic>{"wealth": get($link, "from"), "moving": $moving, "seal": get($link, "to")};
          },
        ],
      );
    },
  ]);
  dynamic $nativeSealColumns = <dynamic>[
    ...valuesOf(
      construct(setFn, <dynamic>[
        invoke($originalSealPositions, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get($row, "position");
          },
        ]),
      ]),
    ),
  ];
  dynamic $movingOutputFeedsWealth = invoke($nativeWealthToMonthSeal, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $link = arg(argv, 0);
      return invoke(
        invoke($leadingLuck, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $moving = arg(argv, 0);
            return both(
              invoke(v101_bazi_zpqz_seal_food_outputGods, "includes", <dynamic>[get($moving, "god")]),
              () => callFn($generates, <dynamic>[$remedyMovingContacts, $moving, get($link, "from")]),
            );
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $moving = arg(argv, 0);
            return <String, dynamic>{"moving": $moving, "wealth": get($link, "from"), "seal": get($link, "to")};
          },
        ],
      );
    },
  ]);
  dynamic $multipleSealWealthPaths = (truth(relation(get($nativeSealColumns, "length"), ">=", 2))
      ? invoke(
          invoke($nativeWealthToMonthSeal, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return <String, dynamic>{
                "wealth": get($link, "from"),
                "seal": get($link, "to"),
                "movingWealth": invoke(
                  invoke($wealthControlsMonthSeal, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get($row, "to") == get($link, "to"));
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
                "movingOutput": invoke(
                  invoke($movingOutputFeedsWealth, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return both(
                        (get($row, "wealth") == get($link, "from")),
                        () => (get($row, "seal") == get($link, "to")),
                      );
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return get($row, "moving");
                    },
                  ],
                ),
              };
            },
          ]),
          "filter",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $path = arg(argv, 0);
              return either(get(get($path, "movingWealth"), "length"), () => get(get($path, "movingOutput"), "length"));
            },
          ],
        )
      : <dynamic>[]);
  dynamic $linSenVariant = (truth(callFn($matches, <dynamic>["lin-sen-you"]))
      ? "酉时"
      : (truth(callFn($matches, <dynamic>["lin-sen-shen"])) ? "申时异文" : absent));
  dynamic $sealDiagramRelations = ((truth($linSenVariant) || truth($wealthySonVariant))
      ? callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
          invoke($native, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return <String, dynamic>{"id": get($row, "position"), "pillar": get($row, "pillar")};
            },
          ]),
        ])
      : absent);
  dynamic $easternMeeting = maybeInvoke(maybeGet($sealDiagramRelations, "groups"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "kind") == "三会"), () => (get($row, "values") == "寅卯辰"));
    },
  ]);
  dynamic $clash = both(
    $linSenVariant,
    () => maybeInvoke(maybeGet($sealDiagramRelations, "pairs"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          both((get($row, "kind") == "六冲"), () => invoke(get($row, "members"), "includes", <dynamic>["hour"])),
          () =>
              invoke(get($row, "members"), "includes", <dynamic>[(truth(($linSenVariant == "酉时")) ? "day" : "month")]),
        );
      },
    ]),
  );
  dynamic $linSenWealth = both(
    $linSenVariant,
    () => invoke($nativeWealthToMonthSeal, "find", <dynamic>[
      (dynamic self, List argv) {
        final temp21 = arg(argv, 0);
        dynamic $from = get(temp21, "from");
        dynamic $to = get(temp21, "to");
        return both(
          both(
            both((get($from, "position") == "hour"), () => (get($from, "kind") == "支藏")),
            () => (get($from, "stem") == (truth(($linSenVariant == "酉时")) ? "辛" : "庚")),
          ),
          () => (get($to, "stem") == "甲"),
        );
      },
    ]),
  );
  dynamic $linSenExposedSeal = both(
    $linSenVariant,
    () => invoke($visibleRows, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both((get($row, "position") == "month"), () => (get($row, "stem") == "甲"));
      },
    ]),
  );
  dynamic $linSenSealComparison =
      (((((truth($linSenVariant) && truth($easternMeeting)) && truth($clash)) && truth($linSenWealth)) &&
          truth($linSenExposedSeal))
      ? <String, dynamic>{
          "variant": $linSenVariant,
          "easternMeeting": $easternMeeting,
          "clash": $clash,
          "wealth": get($linSenWealth, "from"),
          "seal": get($linSenWealth, "to"),
          "exposedSeal": $linSenExposedSeal,
          "incomingWealth": callFn($wealthControlling, <dynamic>[get($linSenWealth, "to")]),
        }
      : absent);
  dynamic $wealthySonMonthSeal = both(
    $wealthySonVariant,
    () => invoke($monthSeals, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "stem") == "甲");
      },
    ]),
  );
  dynamic $wealthySonClashes = (truth($wealthySonVariant)
      ? fallback(
          maybeInvoke(maybeGet($sealDiagramRelations, "pairs"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                both((get($row, "kind") == "六冲"), () => invoke(get($row, "members"), "includes", <dynamic>["month"])),
                () => either((get($row, "values") == "申寅"), () => (get($row, "values") == "寅申")),
              );
            },
          ]),
          () => <dynamic>[],
        )
      : <dynamic>[]);
  dynamic $wealthySonYiGeng = both(
    $wealthySonVariant,
    () => invoke(get($stemOrder, "natalFivePairs"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          both(
            both((get(get($row, "first"), "position") == "year"), () => (get(get($row, "first"), "stem") == "庚")),
            () => (get(get($row, "second"), "position") == "hour"),
          ),
          () => (get(get($row, "second"), "stem") == "乙"),
        );
      },
    ]),
  );
  dynamic $wealthySonMaoSeal = ((truth($wealthySonVariant) && truth(($luckPillar == "己卯")))
      ? invoke($arrivingSeals, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "kind") == "运支藏干"), () => (get($row, "stem") == "乙"));
          },
        ])
      : absent);
  dynamic $wealthySonMovingWealth =
      ((truth($wealthySonMonthSeal) && truth(invoke(<dynamic>["庚辰", "辛巳"], "includes", <dynamic>[$luckPillar])))
      ? callFn($wealthControlling, <dynamic>[$wealthySonMonthSeal])
      : <dynamic>[]);
  dynamic $wealthySonSealComparison =
      ((((truth($wealthySonMonthSeal) && truth($wealthySonYiGeng)) &&
              truth((get($wealthySonClashes, "length") == 2))) &&
          (truth($wealthySonMaoSeal) || truth(get($wealthySonMovingWealth, "length"))))
      ? <String, dynamic>{
          "seal": $wealthySonMonthSeal,
          "clashes": $wealthySonClashes,
          "yiGeng": $wealthySonYiGeng,
          "hiddenPeers": invoke($hiddenRows, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return either((get($row, "god") == "比肩"), () => (get($row, "god") == "劫财"));
            },
          ]),
          "incomingSeal": $wealthySonMaoSeal,
          "incomingWealth": $wealthySonMovingWealth,
        }
      : absent);
  dynamic $luckStemRoots = invoke(
    invoke(get($luck, "hiddenStems"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "element") == get($luck, "stemElement"));
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "stem");
      },
    ],
  );
  dynamic $wangNamedLightWealth = callFn($matches, <dynamic>["wang"]);
  dynamic $wangBingXin = (truth($wangNamedLightWealth)
      ? <String, dynamic>{
          "pairs": invoke(get($stemOrder, "natalFivePairs"), "filter", <dynamic>[
            (dynamic self, List argv) {
              final temp22 = arg(argv, 0);
              dynamic $first = get(temp22, "first");
              dynamic $second = get(temp22, "second");
              return either(
                both(
                  both(
                    both((get($first, "position") == "year"), () => (get($first, "stem") == "辛")),
                    () => (get($second, "position") == "month"),
                  ),
                  () => (get($second, "stem") == "丙"),
                ),
                () => both(
                  both(
                    both((get($first, "position") == "month"), () => (get($first, "stem") == "丙")),
                    () => (get($second, "position") == "hour"),
                  ),
                  () => (get($second, "stem") == "辛"),
                ),
              );
            },
          ]),
          "southeastLuck": (truth(invoke(<dynamic>["乙未", "甲午", "癸巳"], "includes", <dynamic>[$luckPillar]))
              ? invoke($remedyMovingComponents, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return either((get($row, "element") == "木"), () => (get($row, "element") == "火"));
                  },
                ])
              : <dynamic>[]),
        }
      : absent);
  dynamic $wangSiWealth =
      ((((truth($wangNamedLightWealth) && truth(($luckPillar == "癸巳"))) && truth((get($mainQi, "stem") == "丙"))) &&
          !truth(get($luckStemRoots, "length")))
      ? $mainQi
      : absent);
  dynamic $wangChenRoot =
      (((truth($wangNamedLightWealth) && truth(($luckPillar == "壬辰"))) &&
          truth(invoke($luckStemRoots, "includes", <dynamic>["癸"])))
      ? "癸"
      : absent);
  dynamic $wangNativeWealth = (truth($wangNamedLightWealth)
      ? invoke($nativeWealthToMonthSeal, "find", <dynamic>[
          (dynamic self, List argv) {
            final temp23 = arg(argv, 0);
            dynamic $from = get(temp23, "from");
            dynamic $to = get(temp23, "to");
            return both(
              both(
                both((get($from, "position") == "month"), () => (get($from, "kind") == "透干")),
                () => (get($from, "stem") == "丙"),
              ),
              () => (get($to, "stem") == "庚"),
            );
          },
        ])
      : absent);
  dynamic $wangWoodLuck =
      (((((truth($wangNativeWealth) && truth(invoke(<dynamic>["辛卯", "庚寅"], "includes", <dynamic>[$luckPillar]))) &&
                  truth((get($mainQi, "element") == "木"))) &&
              !truth(get($luckStemRoots, "length"))) &&
          truth(
            callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
              get($mainQi, "stem"),
              get(get($wangNativeWealth, "from"), "stem"),
            ]),
          ))
      ? $mainQi
      : absent);
  dynamic $wangWoodRelief = ((truth($wangWoodLuck) && truth($wangNativeWealth))
      ? <String, dynamic>{
          "output": $wangWoodLuck,
          "wealth": get($wangNativeWealth, "from"),
          "seal": get($wangNativeWealth, "to"),
        }
      : absent);
  dynamic $wangYiWeiWealth =
      (((truth($wangNativeWealth) && truth(($luckPillar == "乙未"))) && truth((get($mainQi, "stem") == "己")))
      ? invoke(invoke($remedyMovingComponents, "slice", <dynamic>[2]), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both(
                (get($row, "stem") == "丁"),
                () =>
                    callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($movingStem, "stem"), get($row, "stem")]),
              ),
              () => callFn($controls, <dynamic>[$remedyMovingContacts, $row, get($wangNativeWealth, "to")]),
            );
          },
        ])
      : absent);
  dynamic $wangYiWeiRelief = ((truth($wangYiWeiWealth) && truth($wangNativeWealth))
      ? <String, dynamic>{
          "output": $movingStem,
          "wealth": $wangYiWeiWealth,
          "seal": get($wangNativeWealth, "to"),
          "branchMainQi": $mainQi,
        }
      : absent);
  dynamic $wangSoutheast = both(
    $wangBingXin,
    () => (truth(($luckPillar == "癸巳"))
        ? callFn(booleanFn, <dynamic>[$wangSiWealth])
        : both(
            invoke(get($wangBingXin, "southeastLuck"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "element") == "木");
              },
            ]),
            () => invoke(get($wangBingXin, "southeastLuck"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "element") == "火");
              },
            ]),
          )),
  );
  dynamic $wangSourceWealthReduction =
      ((((truth($wangNativeWealth) && truth($wangSoutheast)) &&
              truth(
                invoke(callFn($wealthControlling, <dynamic>[get($wangNativeWealth, "to")]), "includes", <dynamic>[
                  $mainQi,
                ]),
              )) &&
          (((truth(($luckPillar == "甲午")) && truth((get($mainQi, "stem") == "丁"))) &&
                  truth(
                    callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                      get($movingStem, "stem"),
                      get($mainQi, "stem"),
                    ]),
                  )) ||
              truth(($wangSiWealth == $mainQi))))
      ? <String, dynamic>{
          "moving": $mainQi,
          "seal": get($wangNativeWealth, "to"),
          "originalWealth": get($wangNativeWealth, "from"),
        }
      : absent);
  dynamic $natalKillers = invoke($visibleRows, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "god") == "七杀");
    },
  ]);
  dynamic $authoritySealPaths =
      (((truth(get($monthSeals, "length")) && truth(get($officers, "length"))) && truth(get($natalKillers, "length")))
      ? invoke($originalSealPositions, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $seal = arg(argv, 0);
            dynamic $feedingOfficers = invoke($officers, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($row, "stem"), get($seal, "stem")]);
              },
            ]);
            dynamic $feedingKillers = invoke($natalKillers, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($row, "stem"), get($seal, "stem")]);
              },
            ]);
            if ((!truth(get($feedingOfficers, "length")) || !truth(get($feedingKillers, "length")))) {
              return <dynamic>[];
            }
            return <dynamic>[
              <String, dynamic>{
                "seal": $seal,
                "day": $dayComponent,
                "officers": $feedingOfficers,
                "killers": $feedingKillers,
                "moving": invoke($arrivingOfficers, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return callFn($generates, <dynamic>[$remedyMovingContacts, $row, $seal]);
                  },
                ]),
                "movingWealth": invoke(
                  invoke(callFn($wealthControlling, <dynamic>[$seal]), "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $wealth = arg(argv, 0);
                      return <String, dynamic>{
                        "wealth": $wealth,
                        "feeds": invoke(
                          <dynamic>[...valuesOf($feedingOfficers), ...valuesOf($feedingKillers)],
                          "filter",
                          <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $row = arg(argv, 0);
                              return callFn($generates, <dynamic>[$remedyMovingContacts, $wealth, $row]);
                            },
                          ],
                        ),
                      };
                    },
                  ]),
                  "filter",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return get(get($row, "feeds"), "length");
                    },
                  ],
                ),
              },
            ];
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $natalAuthoritySeal = invoke($authoritySealPaths, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $path = arg(argv, 0);
      return (get(get($path, "seal"), "kind") == "透干");
    },
  ]);
  dynamic $hasUnopposedAuthorityToExposedSeal = (truth($timeKnown)
      ? invoke($natalAuthoritySeal, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              relation(get(get($path, "moving"), "length"), ">", 0),
              () => (!truth(
                invoke($remedyMovingComponents, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return both(
                      invoke(v101_bazi_zpqz_seal_food_wealthGods, "includes", <dynamic>[get($row, "god")]),
                      () => callFn($controls, <dynamic>[$remedyMovingContacts, $row, get($path, "seal")]),
                    );
                  },
                ]),
              )),
            );
          },
        ])
      : absent);
  dynamic $natalAuthorityCombinations =
      (((truth(get($monthSeals, "length")) && truth(get($officers, "length"))) && truth(get($natalKillers, "length")))
      ? get($stemOrder, "natalKillPairs")
      : <dynamic>[]);
  dynamic $jiaChenMonthPaths = (truth(callFn($matches, <dynamic>["officer-killer-seal"]))
      ? invoke($authoritySealPaths, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              (get(get($path, "seal"), "position") == "month"),
              () => (get(get($path, "seal"), "kind") == "支藏"),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $jiaChenOutputPath =
      ((truth((get($originalExposedOutput, "length") == 0)) &&
          !truth(
            invoke($hiddenRows, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return invoke(v101_bazi_zpqz_seal_food_outputGods, "includes", <dynamic>[get($row, "god")]);
              },
            ]),
          ))
      ? invoke($jiaChenMonthPaths, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                (get(get($path, "seal"), "stem") == "癸"),
                () => invoke(get($path, "officers"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return both((get($row, "position") == "year"), () => (get($row, "stem") == "辛"));
                  },
                ]),
              ),
              () => invoke(get($path, "killers"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both((get($row, "position") == "month"), () => (get($row, "stem") == "庚"));
                },
              ]),
            );
          },
        ])
      : absent);
  dynamic $jiaChenOutputLuck = (truth($jiaChenOutputPath)
      ? invoke($dayFeedsMovingOutput, "map", <dynamic>[
          (dynamic self, List argv) {
            final temp24 = arg(argv, 0);
            dynamic $day = get(temp24, "from");
            dynamic $output = get(temp24, "to");
            return <String, dynamic>{
              "day": $day,
              "output": $output,
              "seal": get($jiaChenOutputPath, "seal"),
              "checksAuthority": invoke(
                <dynamic>[
                  ...valuesOf(get($jiaChenOutputPath, "officers")),
                  ...valuesOf(get($jiaChenOutputPath, "killers")),
                ],
                "filter",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $authority = arg(argv, 0);
                    return callFn($controls, <dynamic>[$remedyMovingContacts, $output, $authority]);
                  },
                ],
              ),
              "movingAuthorityToSameSeal": get($jiaChenOutputPath, "moving"),
            };
          },
        ])
      : <dynamic>[]);
  dynamic $jiaChenSupportingBranch =
      ((truth($jiaChenOutputPath) &&
          (truth((get($mainQi, "element") == get($dayComponent, "element"))) ||
              truth(callFn($generates, <dynamic>[$remedyMovingContacts, $mainQi, $dayComponent]))))
      ? <String, dynamic>{
          "day": $dayComponent,
          "seal": get($jiaChenOutputPath, "seal"),
          "branchQi": $mainQi,
          "assistingStems": invoke($leadingLuck, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                (get($row, "kind") == "运干"),
                () => either(
                  (get($row, "element") == get($dayComponent, "element")),
                  () => callFn($generates, <dynamic>[$remedyMovingContacts, $row, $dayComponent]),
                ),
              );
            },
          ]),
          "competingWealth": invoke(get($jiaChenOutputPath, "movingWealth"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "wealth");
            },
          ]),
          "competingAuthority": get($jiaChenOutputPath, "moving"),
        }
      : absent);
  dynamic $jiaChenAuthorityComparison = (truth(get($jiaChenMonthPaths, "length"))
      ? <String, dynamic>{
          "monthPaths": $jiaChenMonthPaths,
          "wuXu": ($luckPillar == "戊戌"),
          "outputLuck": $jiaChenOutputLuck,
          "supportingBranch": $jiaChenSupportingBranch,
        }
      : absent);
  dynamic $jiaChenWealthPressesMonthSeal = maybeInvoke(maybeGet($jiaChenOutputPath, "movingWealth"), "some", <dynamic>[
    (dynamic self, List argv) {
      final temp25 = arg(argv, 0);
      dynamic $feeds = get(temp25, "feeds");
      return both(
        invoke($feeds, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "god") == "正官");
          },
        ]),
        () => invoke($feeds, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "god") == "七杀");
          },
        ]),
      );
    },
  ]);
  dynamic $coldBingMonthPath = (truth(callFn($matches, <dynamic>["cold-bing"]))
      ? invoke($authoritySealPaths, "find", <dynamic>[
          (dynamic self, List argv) {
            final temp26 = arg(argv, 0);
            dynamic $seal = get(temp26, "seal");
            return both(
              both((get($seal, "position") == "month"), () => (get($seal, "kind") == "支藏")),
              () => (get($seal, "stem") == "乙"),
            );
          },
        ])
      : absent);
  dynamic $coldBingSourceSealInUse = (truth($timeKnown) ? callFn(booleanFn, <dynamic>[$coldBingMonthPath]) : absent);
  dynamic $coldBingSealComparison = (truth($coldBingMonthPath)
      ? <String, dynamic>{
          ...fields($coldBingMonthPath),
          "fireRoots": invoke($hiddenRows, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "element") == get($dayComponent, "element"));
            },
          ]),
          "nativeControl": invoke($all, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                both(
                  both((get($row, "position") == "hour"), () => (get($row, "kind") == "透干")),
                  () => (get($row, "stem") == "己"),
                ),
                () => invoke(
                  <dynamic>[
                    ...valuesOf(get($coldBingMonthPath, "officers")),
                    ...valuesOf(get($coldBingMonthPath, "killers")),
                  ],
                  "every",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $authority = arg(argv, 0);
                      return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                        get($row, "stem"),
                        get($authority, "stem"),
                      ]);
                    },
                  ],
                ),
              );
            },
          ]),
          "movingStemControl":
              ((truth(invoke(<dynamic>["戊", "己"], "includes", <dynamic>[get($movingStem, "stem")])) &&
                  truth(
                    invoke(
                      <dynamic>[
                        ...valuesOf(get($coldBingMonthPath, "officers")),
                        ...valuesOf(get($coldBingMonthPath, "killers")),
                      ],
                      "every",
                      <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $authority = arg(argv, 0);
                          return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                            get($movingStem, "stem"),
                            get($authority, "stem"),
                          ]);
                        },
                      ],
                    ),
                  ))
              ? $movingStem
              : absent),
          "movingAuthorityPressure": invoke(get($coldBingMonthPath, "moving"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn($controls, <dynamic>[$remedyMovingContacts, $row, $dayComponent]);
            },
          ]),
          "movingWealthPressure": invoke(get($coldBingMonthPath, "movingWealth"), "filter", <dynamic>[
            (dynamic self, List argv) {
              final temp27 = arg(argv, 0);
              dynamic $feeds = get(temp27, "feeds");
              return both(
                invoke($feeds, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "god") == "正官");
                  },
                ]),
                () => invoke($feeds, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "god") == "七杀");
                  },
                ]),
              );
            },
          ]),
        }
      : absent);
  dynamic $coldBingBranchAuthorityWithWealth = (truth($timeKnown)
      ? both(
          both(
            ($luckPillar == "辛亥"),
            () =>
                (maybeInvoke(maybeGet($coldBingSealComparison, "movingAuthorityPressure"), "includes", <dynamic>[
                  $mainQi,
                ]) ==
                true),
          ),
          () => invoke(get($coldBingSealComparison, "movingWealthPressure"), "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $path = arg(argv, 0);
              return (get($path, "wealth") == $movingStem);
            },
          ]),
        )
      : absent);
  dynamic $niuNamedHeavySeal = callFn($matches, <dynamic>["niu"]);
  dynamic $dayFeedsOriginalOutput =
      ((truth(get($monthSeals, "length")) &&
          (truth(get($wealthControlsMonthSeal, "length")) || truth($niuNamedHeavySeal)))
      ? invoke(
          callFn($directedContacts, <dynamic>[
            <dynamic>[$dayComponent],
            invoke($all, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return invoke(v101_bazi_zpqz_seal_food_outputGods, "includes", <dynamic>[get($row, "god")]);
              },
            ]),
          ]),
          "filter",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return (get($link, "relation") == "生");
            },
          ],
        )
      : <dynamic>[]);
  dynamic $outputWealthSealPaths = invoke($dayFeedsOriginalOutput, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $fromDay = arg(argv, 0);
      return invoke(
        invoke($wealthControlsMonthSeal, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return callFn($generates, <dynamic>[$remedyNatalContacts, get($fromDay, "to"), get($link, "from")]);
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return <String, dynamic>{
              "day": get($fromDay, "from"),
              "output": get($fromDay, "to"),
              "wealth": get($link, "from"),
              "seal": get($link, "to"),
            };
          },
        ],
      );
    },
  ]);
  dynamic $exposedOutputWealthToMonthSeal = invoke($outputWealthSealPaths, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $path = arg(argv, 0);
      return both(
        (get(get($path, "output"), "kind") == "透干"),
        () => (get(get($path, "seal"), "stem") == maybeGet(get(get($month, "hiddenStems"), keyOf(0)), "stem")),
      );
    },
  ]);
  dynamic $hasGuardOutputWealthToSeal = invoke($wealthControlsGuard, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $guard = arg(argv, 0);
      return both(
        both(get($guard, "hurtFeedsWealth"), () => get($guard, "wealthFeedsOfficer")),
        () => invoke($exposedOutputWealthToMonthSeal, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              (get($path, "output") == get($guard, "hurt")),
              () => (get($path, "wealth") == get($guard, "moving")),
            );
          },
        ]),
      );
    },
  ]);
  dynamic $niuWealth = both(
    $niuNamedHeavySeal,
    () => invoke($visibleRows, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both((get($row, "position") == "hour"), () => (get($row, "stem") == "丙"));
      },
    ]),
  );
  dynamic $niuSeal = both(
    $niuNamedHeavySeal,
    () => invoke($visibleRows, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both((get($row, "position") == "year"), () => (get($row, "stem") == "庚"));
      },
    ]),
  );
  dynamic $niuLuck = ((truth($niuWealth) && truth($niuSeal))
      ? <String, dynamic>{
          "foodWealth": invoke(
            callFn($directedContacts, <dynamic>[
              invoke($visibleRows, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both((get($row, "position") == "month"), () => (get($row, "stem") == "乙"));
                },
              ]),
              <dynamic>[$niuWealth],
            ]),
            "filter",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $link = arg(argv, 0);
                return (get($link, "relation") == "生");
              },
            ],
          ),
          "yiGeng": invoke(get($stemOrder, "natalFivePairs"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return (invoke(
                    invoke(
                      <dynamic>[get(get($pair, "first"), "stem"), get(get($pair, "second"), "stem")],
                      "sort",
                      <dynamic>[],
                    ),
                    "join",
                    <dynamic>[""],
                  ) ==
                  "乙庚");
            },
          ]),
          "wealthRoots": invoke(
            invoke($hiddenRows, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  (get($row, "position") == "year"),
                  () => (get($row, "element") == get($niuWealth, "element")),
                );
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $root = arg(argv, 0);
                return <String, dynamic>{
                  "source": $niuWealth,
                  "root": $root,
                  "sameStem": (get($root, "stem") == get($niuWealth, "stem")),
                };
              },
            ],
          ),
          "sealRoots": invoke(
            invoke($monthSeals, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "element") == get($niuSeal, "element"));
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $root = arg(argv, 0);
                return <String, dynamic>{
                  "source": $niuSeal,
                  "root": $root,
                  "sameStem": (get($root, "stem") == get($niuSeal, "stem")),
                };
              },
            ],
          ),
          "peerRoots": (truth(invoke(<dynamic>["亥", "子", "丑"], "includes", <dynamic>[get($luck, "branch")]))
              ? invoke(invoke($remedyMovingComponents, "slice", <dynamic>[1]), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "element") == get($dayComponent, "element"));
                  },
                ])
              : <dynamic>[]),
          "seals": $arrivingSeals,
          "incomingWealth": invoke($outputWealthSealPaths, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $path = arg(argv, 0);
              return both(
                (get(get($path, "output"), "position") == "month"),
                () => (get(get($path, "output"), "kind") == "透干"),
              );
            },
          ]),
        }
      : absent);
  dynamic $niuContrast = both(
    both($niuLuck, () => relation(get(get($niuLuck, "foodWealth"), "length"), ">", 0)),
    () => either(
      either(
        both(
          invoke(<dynamic>["戊子", "己丑"], "includes", <dynamic>[$luckPillar]),
          () => relation(get(get($niuLuck, "peerRoots"), "length"), ">", 0),
        ),
        () => both(
          both(($luckPillar == "丁亥"), () => relation(get(get($niuLuck, "peerRoots"), "length"), ">", 0)),
          () => relation(get(get($niuLuck, "incomingWealth"), "length"), ">", 0),
        ),
      ),
      () => both(
        both(
          invoke(<dynamic>["庚寅", "辛卯"], "includes", <dynamic>[$luckPillar]),
          () => relation(get(get($niuLuck, "seals"), "length"), ">", 0),
        ),
        () => invoke($dayFeedsMovingOutput, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return (get($link, "to") == $mainQi);
          },
        ]),
      ),
    ),
  );
  dynamic $hasNiuSourceFoodWealthReducingHeavySeal = callFn($seen, <dynamic>[
    callFn(booleanFn, <dynamic>[
      both(
        both($niuLuck, () => ($luckPillar == "丁亥")),
        () => invoke(get($niuLuck, "incomingWealth"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                both(
                  both((get(get($path, "output"), "stem") == "乙"), () => (get(get($path, "output"), "god") == "食神")),
                  () => (get($path, "wealth") == $movingStem),
                ),
                () => (get(get($path, "wealth"), "stem") == "丁"),
              ),
              () => (get(get($path, "seal"), "stem") == "辛"),
            );
          },
        ]),
      ),
    ]),
  ]);
  dynamic $sourceHurtWealthCase = (truth($timeKnown)
      ? invoke(v101_bazi_zpqz_seal_food_zpqzHurtWealthCases, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (invoke(get($row, "pillars"), "join", <dynamic>[""]) == get($stemOrder, "natalPillarSequence"));
          },
        ])
      : absent);
  dynamic $sourceHurtWealthPair = (truth($sourceHurtWealthCase)
      ? invoke($wealthSealContacts, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return both(
              both(
                both(get($pair, "bothExposed"), () => (get(get($pair, "from"), "stem") == "壬")),
                () => (get(get($pair, "to"), "stem") == "丁"),
              ),
              () => (get(get($pair, "between"), "length") == 2),
            );
          },
        ])
      : absent);
  dynamic $chancellorSourceWealth =
      (((truth((maybeGet($sourceHurtWealthCase, "id") == "seal-heavy")) && truth($sourceHurtWealthPair)) &&
          truth(invoke(<dynamic>["辛亥", "壬子", "癸丑"], "includes", <dynamic>[$luckPillar])))
      ? callFn($wealthControlling, <dynamic>[get($sourceHurtWealthPair, "to")])
      : <dynamic>[]);
  dynamic $sourceHurtWealthSeal = ((truth($sourceHurtWealthCase) && truth($sourceHurtWealthPair))
      ? <String, dynamic>{
          "name": get($sourceHurtWealthCase, "name"),
          "role": (truth((get($sourceHurtWealthCase, "id") == "wealth-heavy")) ? "separated" : "remedy"),
          "wealth": get($sourceHurtWealthPair, "from"),
          "seal": get($sourceHurtWealthPair, "to"),
          "between": get($sourceHurtWealthPair, "between"),
          "robberies": invoke(
            invoke($robberyAgainstSealWealth, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return invoke(get($row, "natalWealthPaths"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $path = arg(argv, 0);
                    return both(
                      (get($path, "wealth") == get($sourceHurtWealthPair, "from")),
                      () => (get($path, "seal") == get($sourceHurtWealthPair, "to")),
                    );
                  },
                ]);
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "robbery");
              },
            ],
          ),
          "printedSupport":
              ((truth((get($sourceHurtWealthCase, "id") == "wealth-heavy")) && truth(($luckPillar == "丁未")))
              ? invoke($remedyMovingComponents, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "stem") == "丁");
                  },
                ])
              : ((truth((get($sourceHurtWealthCase, "id") == "seal-heavy")) && truth(($luckPillar == "癸丑")))
                    ? invoke($remedyMovingComponents, "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return (get($row, "stem") == "癸");
                        },
                      ])
                    : $chancellorSourceWealth)),
        }
      : absent);
  dynamic $wealthHeavySourceHurtSealPressure = (truth($timeKnown)
      ? both(
          both(
            both((maybeGet($sourceHurtWealthSeal, "role") == "separated"), () => ($luckPillar == "癸卯")),
            () => (get($movingStem, "stem") == "癸"),
          ),
          () => invoke($wealthPressesHurtSeal, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $path = arg(argv, 0);
              return both(
                both(
                  both(get($path, "monthHurt"), () => (get(get($path, "hurt"), "stem") == "辛")),
                  () => (get($path, "seal") == get($sourceHurtWealthSeal, "seal")),
                ),
                () => invoke(get($path, "wealth"), "includes", <dynamic>[$movingStem]),
              );
            },
          ]),
        )
      : absent);
  dynamic $hasChancellorSourceRobberyToUsedWealth = both(
    both((maybeGet($sourceHurtWealthSeal, "role") == "remedy"), () => ($luckPillar == "癸丑")),
    () => invoke($robberyAgainstSealWealth, "some", <dynamic>[
      (dynamic self, List argv) {
        final temp28 = arg(argv, 0);
        dynamic $robbery = get(temp28, "robbery");
        dynamic $natalWealthPaths = get(temp28, "natalWealthPaths");
        dynamic $movingWealthPaths = get(temp28, "movingWealthPaths");
        return both(
          both(
            ($robbery == $mainQi),
            () => invoke($natalWealthPaths, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $path = arg(argv, 0);
                return both(
                  (get($path, "wealth") == get($sourceHurtWealthSeal, "wealth")),
                  () => (get($path, "seal") == get($sourceHurtWealthSeal, "seal")),
                );
              },
            ]),
          ),
          () => invoke($movingWealthPaths, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $path = arg(argv, 0);
              return both(
                (get($path, "wealth") == $movingStem),
                () => (get($path, "seal") == get($sourceHurtWealthSeal, "seal")),
              );
            },
          ]),
        );
      },
    ]),
  );
  dynamic $sourceWealthRole = (!truth($timeKnown)
      ? absent
      : fallback(
          maybeGet($sourceHurtWealthSeal, "role"),
          () => (((truth($linSenSealComparison) || truth($wangNamedLightWealth)) || truth($niuNamedHeavySeal))
              ? "remedy"
              : (((truth($namedLightSeal) || truth($wuSourceWealthTooStrong)) || truth($changSourceSealInUse))
                    ? "disease"
                    : "undetermined")),
        ));
  dynamic $sourceHurtSealUse = (!truth($timeKnown)
      ? absent
      : (truth($liEarthOutputSourceDiagram)
            ? "not-used"
            : (truth(($sourceWealthRole == "remedy"))
                  ? "reduce-seal"
                  : (((((truth($boluoSourceSealInUse) || truth($fanSourceSealInUse)) || truth($qianSourceSealInUse)) ||
                                truth($coldBingSourceSealInUse)) ||
                            truth(callFn($matches, <dynamic>["light-seal-wealth"])))
                        ? "used"
                        : "undetermined"))));
  dynamic $sealLuckRoutes = invoke(
    <dynamic>[
      both(
        both(
          both(
            both(
              both(
                both((!truth($zhangDayRoot)), () => (!truth($zhuNamedHeavyGuard))),
                () => (!truth($linhuaiNamedGuard)),
              ),
              () => (!truth($jiaChenOutputPath)),
            ),
            () => (!truth($coldBingMonthPath)),
          ),
          () => invoke($officerMonthSealRelays, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $path = arg(argv, 0);
              return either(
                get(get($path, "incomingWealth"), "length"),
                () => get(get($path, "incomingOutput"), "length"),
              );
            },
          ]),
        ),
        () => "officer-seal-wealth-output",
      ),
      both($zhangReviewedOutput, () => "zhang-reviewed-output"),
      both(relation(get($wealthControlsGuard, "length"), ">", 0), () => "wealth-controls-guard"),
      both(relation(get($zhuChecksMovingOutput, "length"), ">", 0), () => "zhu-seal-checks-output"),
      both(
        both(
          $liLuck,
          () => either(
            relation(get(get($liLuck, "dayFeedsMovingOutput"), "length"), ">", 0),
            () => relation(get(get($liLuck, "outputFeedsMovingWealth"), "length"), ">", 0),
          ),
        ),
        () => "li-wealth-output",
      ),
      both(
        both(both($liNamedChart, () => $liLuck), () => relation(get(get($liLuck, "movingFire"), "length"), ">", 0)),
        () => "li-named-fire",
      ),
      both(
        both(
          $liLuck,
          () => invoke(get($liLuck, "guiFoodPairs"), "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(get($row, "foodControlsGui"), () => get($row, "guiControlsDay"));
            },
          ]),
        ),
        () => "li-gui-combines-food",
      ),
      both(
        both(
          both($liLuck, () => relation(get(get($liLuck, "renFeedsSeal"), "length"), ">", 0)),
          () => get($liLuck, "renControlsDay"),
        ),
        () => "li-ren-feeds-seal",
      ),
      both(
        both(
          (callFn($anyExposed, <dynamic>[v101_bazi_zpqz_seal_food_wealthGods]) == false),
          () => invoke($exposedKillerSealLuck, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $chain = arg(argv, 0);
              return relation(get(get($chain, "wealth"), "length"), ">", 0);
            },
          ]),
        ),
        () => "wealth-cuts-exposed-killer-seal",
      ),
      both(
        both(
          (callFn($anyExposed, <dynamic>[v101_bazi_zpqz_seal_food_wealthGods]) == false),
          () => invoke($exposedKillerSealLuck, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $chain = arg(argv, 0);
              return either(
                relation(get(get($chain, "authority"), "length"), ">", 0),
                () => relation(get(get($chain, "foodCheckedBySeal"), "length"), ">", 0),
              );
            },
          ]),
        ),
        () => "authority-or-output-with-exposed-killer-seal",
      ),
      both(relation(get($maWealth, "length"), ">", 0), () => "ma-wealth-cuts-month-seal"),
      both($maZi, () => "ma-zi-completes"),
      both(
        both(
          $maLuck,
          () => either(
            get(get($maLuck, "movingOutput"), "length"),
            () => get(get($maLuck, "peersWithOriginalOutput"), "length"),
          ),
        ),
        () => "ma-output-or-peer",
      ),
      both(
        both(
          (!truth($namedHeavySeal)),
          () => either(
            either(
              relation(get($robberyChecksWealth, "length"), ">", 0),
              () => relation(get($sealsHelpWithWealth, "length"), ">", 0),
            ),
            () => relation(get($wealthFeedsLuckOfficer, "length"), ">", 0),
          ),
        ),
        () => "robbery-seal-or-authority-against-wealth",
      ),
      both(
        both(
          both((!truth($namedHeavySeal)), () => (!truth(get($wealthySonMovingWealth, "length")))),
          () => relation(get($companionChecksWealth, "length"), ">", 0),
        ),
        () => "companion-checks-natal-wealth",
      ),
      both(maybeGet($wealthySonSealComparison, "incomingSeal"), () => "wealthy-son-mao-helps-seal"),
      both(
        both(
          $wealthySonSealComparison,
          () => relation(get(get($wealthySonSealComparison, "incomingWealth"), "length"), ">", 0),
        ),
        () => "wealthy-son-wealth-presses-light-seal",
      ),
      both(
        both((!truth($namedLightSeal)), () => relation(get($multipleSealWealthPaths, "length"), ">", 0)),
        () => "wealth-reaches-multiple-seals",
      ),
      both(
        both(
          $linSenSealComparison,
          () => relation(get(get($linSenSealComparison, "incomingWealth"), "length"), ">", 0),
        ),
        () => "lin-sen-wealth-reduces-heavy-seal",
      ),
      both(either(either($wangChenRoot, () => $wangWoodLuck), () => $wangSoutheast), () => "wang-luck-contrast"),
      both(either($wangWoodLuck, () => $wangSoutheast), () => "wang-wealth-relief"),
      both(
        invoke($natalAuthoritySeal, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get(get($row, "moving"), "length");
          },
        ]),
        () => "officer-killer-feed-exposed-seal",
      ),
      both(
        invoke($natalAuthoritySeal, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get(get($row, "movingWealth"), "length");
          },
        ]),
        () => "wealth-presses-exposed-authority-seal",
      ),
      both(
        $jiaChenWealthPressesMonthSeal,
        () => (truth(maybeGet($jiaChenAuthorityComparison, "wuXu"))
            ? "jia-chen-wu-xu-hidden-seal"
            : "jia-chen-wealth-presses-month-seal"),
      ),
      both(relation(get($jiaChenOutputLuck, "length"), ">", 0), () => "jia-chen-output-drains-day"),
      both(
        both(
          both(
            $jiaChenSupportingBranch,
            () => (!truth(get(get($jiaChenSupportingBranch, "competingWealth"), "length"))),
          ),
          () => (!truth(get(get($jiaChenSupportingBranch, "competingAuthority"), "length"))),
        ),
        () => "jia-chen-supporting-branch",
      ),
      both(
        both(
          $coldBingSealComparison,
          () => relation(get(get($coldBingSealComparison, "movingAuthorityPressure"), "length"), ">", 0),
        ),
        () => "cold-bing-hidden-seal-authority",
      ),
      both(
        both(
          $coldBingSealComparison,
          () => relation(get(get($coldBingSealComparison, "movingWealthPressure"), "length"), ">", 0),
        ),
        () => "cold-bing-hidden-seal-wealth",
      ),
      both(
        both(
          both(
            both(
              both(
                both(
                  both((!truth($namedHeavySeal)), () => (!truth($linhuaiSourceSealStanding))),
                  () => (!truth($namedLightSeal)),
                ),
                () => (!truth($maSourceStrongDayLightSeal)),
              ),
              () => (!truth($coldBingMonthPath)),
            ),
            () => (!truth($fanSourceSealInUse)),
          ),
          () => relation(get($outputWealthSealPaths, "length"), ">", 0),
        ),
        () => "wealth-presses-seal-with-output",
      ),
      both($niuContrast, () => "niu-luck-contrast"),
    ],
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $route = arg(argv, 0);
        return (kindOf($route) == "string");
      },
    ],
  );
  return <String, dynamic>{
    "profile": get(v101_bazi_zpqz_seal_food_zpqzSealFoodPolicy, "profile"),
    "timeKnown": $timeKnown,
    "dayMaster": get(get($natal, "day"), keyOf(0)),
    "monthPillar": get($natal, "month"),
    "monthBranch": get(get($natal, "month"), keyOf(1)),
    "sourceDecisionProfile": get(v101_bazi_zpqz_seal_food_zpqzSealFoodPolicy, "generalRemedy"),
    "natalPillarSequence": get($stemOrder, "natalPillarSequence"),
    "zhaoSourceMonthSealNotTaken": $zhaoSourceMonthSealNotTaken,
    "dayPillar": get($natal, "day"),
    "natalPillars": invoke($native, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $p = arg(argv, 0);
        return <String, dynamic>{"position": get($p, "position"), "pillar": get($p, "pillar")};
      },
    ]),
    "gods": $gods,
    "monthHiddenGods": invoke(get($month, "hiddenStems"), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $h = arg(argv, 0);
        return get($h, "tenGod");
      },
    ]),
    "monthSealCandidate": invoke(get($month, "hiddenStems"), "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $h = arg(argv, 0);
        return invoke(v101_bazi_zpqz_seal_food_sealGods, "includes", <dynamic>[get($h, "tenGod")]);
      },
    ]),
    "monthOfficerCandidate": invoke(get($month, "hiddenStems"), "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $h = arg(argv, 0);
        return (get($h, "tenGod") == "正官");
      },
    ]),
    "monthWealthCandidate": invoke(get($month, "hiddenStems"), "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $h = arg(argv, 0);
        return invoke(v101_bazi_zpqz_seal_food_wealthGods, "includes", <dynamic>[get($h, "tenGod")]);
      },
    ]),
    "monthFoodCandidate": invoke(get($month, "hiddenStems"), "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $h = arg(argv, 0);
        return (get($h, "tenGod") == "食神");
      },
    ]),
    "monthKillerCandidate": invoke(get($month, "hiddenStems"), "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $h = arg(argv, 0);
        return (get($h, "tenGod") == "七杀");
      },
    ]),
    "monthHurtCandidate": invoke(get($month, "hiddenStems"), "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $h = arg(argv, 0);
        return (get($h, "tenGod") == "伤官");
      },
    ]),
    "foodPresent": callFn($present, <dynamic>[
      <dynamic>["食神"],
    ]),
    "hurtPresent": callFn($present, <dynamic>[
      <dynamic>["伤官"],
    ]),
    "killerPresent": callFn($present, <dynamic>[
      <dynamic>["七杀"],
    ]),
    "killerExposed": callFn($anyExposed, <dynamic>[
      <dynamic>["七杀"],
    ]),
    "sealsPresent": $sealsPresent,
    "sealsExposed": $sealsExposed,
    "sealsHidden": $sealsHidden,
    "officerExposed": callFn($anyExposed, <dynamic>[
      <dynamic>["正官"],
    ]),
    "hurtExposed": $hurtExposed,
    "hurtHidden": $hurtHidden,
    "foodHidden": $foodHidden,
    "outputsExposed": $outputsExposed,
    "wealthPresent": callFn($present, <dynamic>[v101_bazi_zpqz_seal_food_wealthGods]),
    "wealthExposed": callFn($anyExposed, <dynamic>[v101_bazi_zpqz_seal_food_wealthGods]),
    "wealthHidden": callFn($anyHidden, <dynamic>[v101_bazi_zpqz_seal_food_wealthGods]),
    "sealExposedHurtOnlyHidden": callFn($conjunction, <dynamic>[
      $sealsExposed,
      $hurtHidden,
      callFn($not, <dynamic>[$hurtExposed]),
    ]),
    "hurtExposedSealOnlyHidden": callFn($conjunction, <dynamic>[
      $hurtExposed,
      $sealsHidden,
      callFn($not, <dynamic>[$sealsExposed]),
    ]),
    "hiddenFoodNoExposedOutputs": callFn($conjunction, <dynamic>[
      $foodHidden,
      callFn($not, <dynamic>[$outputsExposed]),
    ]),
    "exposedOfficerAndHurt": callFn($conjunction, <dynamic>[
      callFn($anyExposed, <dynamic>[
        <dynamic>["正官"],
      ]),
      $hurtExposed,
    ]),
    "exposedOfficerAndOutput": callFn($conjunction, <dynamic>[
      callFn($anyExposed, <dynamic>[
        <dynamic>["正官"],
      ]),
      $outputsExposed,
    ]),
    "hasOutput": callFn($present, <dynamic>[v101_bazi_zpqz_seal_food_outputGods]),
    "officerAndKillerPresent": callFn($conjunction, <dynamic>[
      callFn($present, <dynamic>[
        <dynamic>["正官"],
      ]),
      callFn($present, <dynamic>[
        <dynamic>["七杀"],
      ]),
    ]),
    "officerAndKillerExposed": callFn($conjunction, <dynamic>[
      callFn($anyExposed, <dynamic>[
        <dynamic>["正官"],
      ]),
      callFn($anyExposed, <dynamic>[
        <dynamic>["七杀"],
      ]),
    ]),
    "liSkeleton": $liSkeleton,
    "maoSkeleton": $maoSkeleton,
    "maSkeleton": $maSkeleton,
    "sealLuckRoutes": $sealLuckRoutes,
    "namedHeavySeal": $namedHeavySeal,
    "namedLightSeal": $namedLightSeal,
    "sourceWealthRole": $sourceWealthRole,
    "sourceHurtWealthSeal": $sourceHurtWealthSeal,
    "sourceHurtSealUse": $sourceHurtSealUse,
    "hasChancellorSourceRobberyToUsedWealth": $hasChancellorSourceRobberyToUsedWealth,
    "hasChancellorSourceWealthSupport": (truth($timeKnown)
        ? relation(get($chancellorSourceWealth, "length"), ">", 0)
        : absent),
    "hasWangSourceWealthReducingHeavySeal": (truth($timeKnown)
        ? callFn(booleanFn, <dynamic>[$wangSourceWealthReduction])
        : absent),
    "hasWangSourceYiWeiWoodFire": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[$wangYiWeiRelief]),
    ]),
    "hasWangSourceWoodFeedingWealth": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[$wangWoodRelief]),
    ]),
    "hasNiuSourceFoodWealthReducingHeavySeal": $hasNiuSourceFoodWealthReducingHeavySeal,
    "sunSourceSealReview": $sunSourceSealReview,
    "sunSourceSealInUse": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[$sunSourceSealReview]),
    ]),
    "sunSourceJiaOfficerCombinesDay": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[$sunJiaOfficerCombination]),
    ]),
    "maSourceStrongDayLightSeal": $maSourceStrongDayLightSeal,
    "maoSourceAuthorityToExposedSeal": $maoSourceAuthorityToExposedSeal,
    "boluoSourceAuthorityFeedsSeal": $boluoSourceAuthorityFeedsSeal,
    "zhuNamedHeavyGuard": $zhuNamedHeavyGuard,
    "linhuaiGuardComparison": $linhuaiGuardComparison,
    "jiaChenAuthorityComparison": $jiaChenAuthorityComparison,
    "coldBingSealComparison": $coldBingSealComparison,
    "coldBingSourceSealInUse": $coldBingSourceSealInUse,
    "coldBingBranchAuthorityWithWealth": $coldBingBranchAuthorityWithWealth,
    "linhuaiChouWealthComparison": callFn(booleanFn, <dynamic>[maybeGet($linhuaiGuardComparison, "chouYou")]),
    "linhuaiSourceSealStrong": (truth($timeKnown) ? callFn(booleanFn, <dynamic>[$linhuaiSourceSealStanding]) : absent),
    "sealLuckEvidence": (truth(get($monthSeals, "length"))
        ? <String, dynamic>{
            "officerToMonthSeal": $officerToMonthSeal,
            "wealthControlsMonthSeal": $wealthControlsMonthSeal,
            "dayFeedsMovingOutput": $dayFeedsMovingOutput,
            "zhangOutput": $zhangOutput,
            "zhangPeer": $zhangPeer,
            "wealthControlsGuard": $wealthControlsGuard,
            "officerMonthSealRelays": $officerMonthSealRelays,
            "zhangDayRoot": $zhangDayRoot,
            "zhangWarmth": $zhangWarmth,
            "zhuGuardRoots": $zhuGuardRoots,
            "zhuChecksMovingOutput": $zhuChecksMovingOutput,
            "liLuck": $liLuck,
            "exposedKillerSealLuck": $exposedKillerSealLuck,
            "maSealChains": $maSealChains,
            "maWealth": $maWealth,
            "maZi": $maZi,
            "maLuck": $maLuck,
            "robberyChecksWealth": $robberyChecksWealth,
            "companionChecksWealth": $companionChecksWealth,
            "sealsHelpWithWealth": $sealsHelpWithWealth,
            "wealthFeedsLuckOfficer": $wealthFeedsLuckOfficer,
            "originalSealPositions": $originalSealPositions,
            "nativeSealColumns": $nativeSealColumns,
            "movingOutputFeedsWealth": $movingOutputFeedsWealth,
            "multipleSealWealthPaths": $multipleSealWealthPaths,
            "wangNamedLightWealth": $wangNamedLightWealth,
            "lightSealWealthContrast": $lightSealWealthContrast,
            "linSenSealComparison": $linSenSealComparison,
            "wealthySonSealComparison": $wealthySonSealComparison,
            "wangBingXin": $wangBingXin,
            "wangSiWealth": $wangSiWealth,
            "wangChenRoot": $wangChenRoot,
            "wangWoodLuck": $wangWoodLuck,
            "wangWoodRelief": $wangWoodRelief,
            "wangYiWeiRelief": $wangYiWeiRelief,
            "wangSourceWealthReduction": $wangSourceWealthReduction,
            "natalAuthoritySeal": $natalAuthoritySeal,
            "natalAuthorityCombinations": $natalAuthorityCombinations,
            "dayFeedsOriginalOutput": $dayFeedsOriginalOutput,
            "outputWealthSealPaths": $outputWealthSealPaths,
            "niuLuck": $niuLuck,
          }
        : absent),
    "sealOutputContacts": $sealOutputContacts,
    "wealthSealContacts": $wealthSealContacts,
    "officerSealContacts": callFn($contacts, <dynamic>[
      <dynamic>["正官", "七杀"],
      v101_bazi_zpqz_seal_food_sealGods,
      1,
    ]),
    "roots": get($stemOrder, "roots"),
    "companionWealthContacts": callFn($contacts, <dynamic>[
      <dynamic>["比肩", "劫财"],
      v101_bazi_zpqz_seal_food_wealthGods,
      2,
    ]),
    "foodKillerContacts": $foodKillerContacts,
    "foodKillerRemedyPaths": $foodKillerRemedyPaths,
    "foodKillerRemedyRoutes": $foodKillerRemedyRoutes,
    "hasRootedFoodKillerOutput": $hasRootedFoodKillerOutput,
    "hasRootedFoodKillerWealth": $hasRootedFoodKillerWealth,
    "foodKillerSourceReading": $foodKillerSourceReading,
    "liuSourceWealthSeparation": $liuSourceWealthSeparation,
    "foodKillerLiuSeal": callFn(booleanFn, <dynamic>[
      both(
        $liuSourceWealthSeparation,
        () => invoke($foodKillerRemedyPaths, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return relation(get(get($path, "liuSourceSeals"), "length"), ">", 0);
          },
        ]),
      ),
    ]),
    "foodKillerNamedStrongExcluded": (truth($timeKnown)
        ? callFn(booleanFn, <dynamic>[$foodKillerSourceReading])
        : absent),
    "outputWealthContacts": callFn($contacts, <dynamic>[
      v101_bazi_zpqz_seal_food_outputGods,
      v101_bazi_zpqz_seal_food_wealthGods,
      1,
    ]),
    "wealthKillerContacts": $wealthKillerContacts,
    "sealDayContacts": $sealDayContacts,
    "remedyMovingComponents": $remedyMovingComponents,
    "robberyAgainstSealWealth": $robberyAgainstSealWealth,
    "hasRobberyWithSeal": relation(get($robberyAgainstSealWealth, "length"), ">", 0),
    "hasRobberyAgainstNatalSealWealth": invoke($robberyAgainstSealWealth, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return relation(get(get($path, "natalWealthPaths"), "length"), ">", 0);
      },
    ]),
    "hasGuardOutputWealthToSeal": $hasGuardOutputWealthToSeal,
    "hasExposedOutputWealthToMonthSeal": relation(get($exposedOutputWealthToMonthSeal, "length"), ">", 0),
    "hasZhangReviewedWealth": callFn($seen, <dynamic>[$zhangReviewedWealth]),
    "hasZhangReviewedOutputSupport": callFn($seen, <dynamic>[$zhangReviewedOutputSupport]),
    "hasZhangReviewedPeerSupport": $hasZhangReviewedPeerSupport,
    "zhangSourceOutputInsteadOfSeal": $zhangSourceOutputInsteadOfSeal,
    "hasLightSealSourceWealthPressure": $hasLightSealSourceWealthPressure,
    "hasWuSourceRobberyProtectingSeal": $hasWuSourceRobberyProtectingSeal,
    "changSourceRobberyProtectingSeal": $changSourceRobberyProtectingSeal,
    "changSourceAuthoritySealCompatible": $changSourceAuthoritySealCompatible,
    "heSourceAuthoritySealCompatible": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[$heSourceAuthoritySeal]),
    ]),
    "heSourceAuthoritySeal": $heSourceAuthoritySeal,
    "autumnWoodSourceNotWeak": (truth($timeKnown) ? callFn(booleanFn, <dynamic>[$autumnWoodSupport]) : absent),
    "autumnWoodSupport": $autumnWoodSupport,
    "wealthPressesHurtSeal": $wealthPressesHurtSeal,
    "hasWealthPressingHurtSeal": relation(get($wealthPressesHurtSeal, "length"), ">", 0),
    "liEarthOutputSourceWealth": $liEarthOutputSourceWealth,
    "zhouSourceRobberyDispute": $zhouSourceRobberyDispute,
    "hasZhouSourceRobberyDispute": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[$zhouSourceRobberyDispute]),
    ]),
    "zhouSourceWealthOutput": $zhouSourceWealthOutput,
    "hasZhouSourceWealthOutput": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[$zhouSourceWealthOutput]),
    ]),
    "xiaSourceWealthAuthority": $xiaSourceWealthAuthority,
    "xiaSourceFavorsArrivingWealth": $xiaSourceFavorsArrivingWealth,
    "xiaSourceFavorsArrivingAuthority": $xiaSourceFavorsArrivingAuthority,
    "qianSourceWealthSealPressure": $qianSourceWealthSealPressure,
    "hasQianSourceWealthSealPressure": $hasQianSourceWealthSealPressure,
    "boluoSourceSealInUse": $boluoSourceSealInUse,
    "fanSourceSealInUse": $fanSourceSealInUse,
    "wealthHeavySourceHurtSealPressure": $wealthHeavySourceHurtSealPressure,
    "boluoSourceXuWealthPressure": $boluoSourceXuWealthPressure,
    "boluoSourceXuWesternWealthAndSeal": $boluoSourceXuWesternWealthAndSeal,
    "hasUnopposedAuthorityToExposedSeal": $hasUnopposedAuthorityToExposedSeal,
    "hasWealthPressingMonthHurtSeal": invoke($wealthPressesHurtSeal, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return get($path, "monthHurt");
      },
    ]),
    "exposedOfficerWealthSeal": $exposedOfficerWealthSeal,
    "hasExposedOfficerWealthSeal": relation(get($exposedOfficerWealthSeal, "length"), ">", 0),
    "convertedWealthPrintedExample": $convertedWealthPrintedExample,
    "namedHurtingOfficerPeer": callFn(booleanFn, <dynamic>[$namedHurtingOfficerPeerEvidence]),
    "namedHurtingOfficerPeerEvidence": $namedHurtingOfficerPeerEvidence,
    "monthOfficerSealLuck": $monthOfficerSealLuck,
    "officerSealExposureRoutes": $officerSealExposureRoutes,
    "hasAuthorityFeedingExposedGuard": invoke($officerSealExposureRoutes, "includes", <dynamic>[
      "shown-seal-hidden-hurt-authority",
    ]),
    "killerSealPressure": $killerSealPressure,
    "hasKillerSealPressure": relation(get($killerSealPressure, "length"), ">", 0),
    "killerSealSupport": $killerSealSupport,
    "killerSealSupportPaths": $killerSealSupportPaths,
    "wealthWithArrivingKiller": $wealthWithArrivingKiller,
    "hasHiddenFoodWealthKillerPath": both(
      ($outputsExposed == false),
      () => invoke($wealthWithArrivingKiller, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $path = arg(argv, 0);
          return relation(get(get($path, "hiddenFoodFeedingWealth"), "length"), ">", 0);
        },
      ]),
    ),
    "remedyMovingContacts": $remedyMovingContacts,
    "remedyNatalContacts": $remedyNatalContacts,
    "movingFivePairs": get($stemOrder, "movingFivePairs"),
    "liGuiCombinesExposedFood": both(
      (get($luck, "stem") == "癸"),
      () => invoke(get($stemOrder, "movingFivePairs"), "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $p = arg(argv, 0);
          return both(
            both((!truth(get($p, "targetIsDayMaster"))), () => (get(get($p, "target"), "stem") == "戊")),
            () => (get(get($p, "target"), "tenGod") == "食神"),
          );
        },
      ]),
    ),
    "shenZiChen": $shenZiChen,
    "groupComplete": $groupComplete,
    "nativeGroupComplete": $nativeGroupComplete,
    "groupCompletedByLuck": ((truth(($groupComplete == false)) || truth(($nativeGroupComplete == true)))
        ? false
        : ((truth(($groupComplete == true)) && truth(($nativeGroupComplete == false))) ? true : absent)),
    "printedCases": $printedCases,
    "luckPillar": $luckPillar,
    "luckStem": get($luck, "stem"),
    "luckBranch": get($luck, "branch"),
    "luckTenGod": get($luck, "tenGod"),
    "luckBranchMainQiGod": maybeGet(get(get($luck, "hiddenStems"), keyOf(0)), "tenGod"),
    "protectionVerified": false,
    "strengthVerified": false,
    "visibilityInterpretationVerified": false,
    "transformationVerified": false,
  };
  return absent;
}
