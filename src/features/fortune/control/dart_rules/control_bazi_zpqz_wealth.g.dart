// GENERATED from src/features/fortune/control/bazi-zpqz-wealth.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v109_bazi_zpqz_wealth_layers = <dynamic>["year", "month", "day", "hour"];
dynamic v109_bazi_zpqz_wealth_elements = "木火土金水";
dynamic v109_bazi_zpqz_wealth_zpqzWealthPolicy = <String, dynamic>{
  "profile": "zpqz-wealth-visible-food-seal-and-killer-targets-v1",
  "scope": "one-natal-candidate-and-uniquely-verified-whole-luck-stage",
  "visibility": "food-and-seal-both-exposed-not-merely-hidden; killer-and-seal-both-exposed",
  "effects": "named-generation-control-and-five-pairs-not-successful-rescue-or-transformation",
  "variants": "Pingjiang-prose-RenShen-vs-diagram-RenChen; Zhao-earlier-three-pillars-not-repaired",
};
dynamic v109_bazi_zpqz_wealth_zpqzWealthCases = <dynamic>[
  <String, dynamic>{
    "id": "ge",
    "name": "葛参政",
    "pillars": <dynamic>["壬申", "壬子", "戊午", "乙卯"],
  },
  <String, dynamic>{
    "id": "yang",
    "name": "杨侍郎",
    "pillars": <dynamic>["壬寅", "壬寅", "庚辰", "辛巳"],
  },
  <String, dynamic>{
    "id": "wu",
    "name": "吴榜眼",
    "pillars": <dynamic>["庚戌", "戊子", "戊子", "丙辰"],
  },
  <String, dynamic>{
    "id": "pingjiang",
    "name": "平江伯取运图",
    "pillars": <dynamic>["壬辰", "乙巳", "癸巳", "辛酉"],
  },
  <String, dynamic>{
    "id": "wang",
    "name": "汪学士",
    "pillars": <dynamic>["甲子", "辛未", "辛酉", "壬辰"],
  },
  <String, dynamic>{
    "id": "mao",
    "name": "毛状元财杀例",
    "pillars": <dynamic>["乙酉", "庚辰", "甲午", "戊辰"],
  },
  <String, dynamic>{
    "id": "li",
    "name": "李御史",
    "pillars": <dynamic>["庚辰", "戊子", "戊寅", "甲寅"],
  },
  <String, dynamic>{
    "id": "zhao",
    "name": "赵侍郎取运图",
    "pillars": <dynamic>["乙丑", "丁亥", "己亥", "乙亥"],
  },
];
dynamic v109_bazi_zpqz_wealth_zpqzWealthVariants = <dynamic>[
  <String, dynamic>{
    "id": "pingjiang-prose",
    "pillars": <dynamic>["壬申", "乙巳", "癸巳", "辛酉"],
    "validPillars": true,
    "issue": "平江伯两处图均录壬辰，前章评注另说年有壬申；分别留存，不把申辰互换为同一已核原图",
  },
  <String, dynamic>{
    "id": "zhao-earlier-prose",
    "pillars": <dynamic>["乙丑", "丁亥", "乙亥"],
    "validPillars": false,
    "issue": "前章赵例仅录三柱，取运图另列乙丑丁亥己亥乙亥；不向三柱录文静默补己亥为已核四柱",
  },
];
dynamic v109_bazi_zpqz_wealth_baziZpqzWealth(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $timeKnown = arg(argv, 1);
  dynamic $luckPillar = arg(argv, 2);
  dynamic $base = callFn(v101_bazi_zpqz_seal_food_baziZpqzSealFood, <dynamic>[$natal, $timeKnown, $luckPillar]);
  dynamic $order = callFn(v100_bazi_zpqz_stems_baziZpqzStemOrder, <dynamic>[$natal, $timeKnown, $luckPillar]);
  dynamic $all = invoke(get($base, "gods"), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return <dynamic>[...valuesOf(get($row, "exposedRows")), ...valuesOf(get($row, "hiddenRows"))];
    },
  ]);
  dynamic $by = (dynamic self, List argv) {
    dynamic $names = arg(argv, 0);
    return invoke($all, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return invoke($names, "includes", <dynamic>[get($row, "god")]);
      },
    ]);
  };
  dynamic $seen = (dynamic self, List argv) {
    dynamic $yes = arg(argv, 0);
    return (truth($yes) ? true : (truth($timeKnown) ? false : absent));
  };
  dynamic $present = (dynamic self, List argv) {
    dynamic $names = arg(argv, 0);
    return callFn($seen, <dynamic>[
      relation(get(callFn($by, <dynamic>[$names]), "length"), ">", 0),
    ]);
  };
  dynamic $exposed = (dynamic self, List argv) {
    dynamic $names = arg(argv, 0);
    return callFn($seen, <dynamic>[
      invoke(callFn($by, <dynamic>[$names]), "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "kind") == "透干");
        },
      ]),
    ]);
  };
  dynamic $contact = (dynamic self, List argv) {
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
                  dynamic $row = arg(argv, 0);
                  return both(
                    relation(
                      invoke(mathClass, "min", <dynamic>[get($a, "index"), get($b, "index")]),
                      "<",
                      invoke(v109_bazi_zpqz_wealth_layers, "indexOf", <dynamic>[get($row, "position")]),
                    ),
                    () => relation(
                      invoke(v109_bazi_zpqz_wealth_layers, "indexOf", <dynamic>[get($row, "position")]),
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
  dynamic $food = callFn($by, <dynamic>[
    <dynamic>["食神"],
  ]);
  dynamic $hurt = callFn($by, <dynamic>[
    <dynamic>["伤官"],
  ]);
  dynamic $output = <dynamic>[...valuesOf($food), ...valuesOf($hurt)];
  dynamic $wealth = callFn($by, <dynamic>[
    <dynamic>["正财", "偏财"],
  ]);
  dynamic $seals = callFn($by, <dynamic>[
    <dynamic>["正印", "偏印"],
  ]);
  dynamic $officers = callFn($by, <dynamic>[
    <dynamic>["正官"],
  ]);
  dynamic $killers = callFn($by, <dynamic>[
    <dynamic>["七杀"],
  ]);
  dynamic $day = callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
    get($natal, "day"),
    get($base, "dayMaster"),
  ]);
  dynamic $dayRow = <String, dynamic>{
    "position": "day",
    "index": 2,
    "pillar": get($natal, "day"),
    "branch": get($day, "branch"),
    "stem": get($day, "stem"),
    "god": "日元",
    "element": get($day, "stemElement"),
    "kind": "日干",
  };
  dynamic $luck = callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$luckPillar, get($base, "dayMaster")]);
  dynamic $movingRows = <dynamic>[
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
  dynamic $movingContacts = invoke($movingRows, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $from = arg(argv, 0);
      return invoke(
        <dynamic>[...valuesOf($all), $dayRow],
        "flatMap",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $to = arg(argv, 0);
            dynamic $step = remainder(
              plus(
                (invoke(v109_bazi_zpqz_wealth_elements, "indexOf", <dynamic>[get($to, "element")]) -
                    invoke(v109_bazi_zpqz_wealth_elements, "indexOf", <dynamic>[get($from, "element")])),
                5,
              ),
              5,
            );
            return ((truth(($step == 1)) || truth(($step == 2)))
                ? <dynamic>[
                    <String, dynamic>{"from": $from, "to": $to, "relation": (truth(($step == 1)) ? "生" : "克")},
                  ]
                : <dynamic>[]);
            return absent;
          },
        ],
      );
    },
  ]);
  dynamic $natalMovingContacts = invoke($all, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $from = arg(argv, 0);
      return invoke($movingRows, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $to = arg(argv, 0);
          dynamic $step = remainder(
            plus(
              (invoke(v109_bazi_zpqz_wealth_elements, "indexOf", <dynamic>[get($to, "element")]) -
                  invoke(v109_bazi_zpqz_wealth_elements, "indexOf", <dynamic>[get($from, "element")])),
              5,
            ),
            5,
          );
          return ((truth(($step == 1)) || truth(($step == 2)))
              ? <dynamic>[
                  <String, dynamic>{"from": $from, "to": $to, "relation": (truth(($step == 1)) ? "生" : "克")},
                ]
              : <dynamic>[]);
          return absent;
        },
      ]);
    },
  ]);
  dynamic $killPairs = invoke(get($order, "natalFivePairs"), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      dynamic $target = invoke(
        <dynamic>[get($pair, "first"), get($pair, "second")],
        "find",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "tenGod") == "七杀");
          },
        ],
      );
      return ((truth($target) && !truth(get($pair, "involvesDayMaster")))
          ? <dynamic>[
              <String, dynamic>{
                ...fields($pair),
                "target": $target,
                "helper": (truth(($target == get($pair, "first"))) ? get($pair, "second") : get($pair, "first")),
              },
            ]
          : <dynamic>[]);
      return absent;
    },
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
  dynamic $branchGroups = invoke(
    <dynamic>["寅午戌", "巳酉丑", "申子辰"],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $values = arg(argv, 0);
        dynamic $members = invoke(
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
                "luckPresent": (get($luck, "branch") == $branch),
              };
            },
          ],
        );
        dynamic $complete = invoke($members, "every", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return either(get(get($row, "natalPositions"), "length"), () => get($row, "luckPresent"));
          },
        ]);
        return <String, dynamic>{
          "values": $values,
          "members": $members,
          "complete": callFn($seen, <dynamic>[$complete]),
          "nativeComplete": callFn($seen, <dynamic>[
            invoke($members, "every", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get(get($row, "natalPositions"), "length");
              },
            ]),
          ]),
          "missingKnownBranches": invoke(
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
          ),
        };
        return absent;
      },
    ],
  );
  dynamic $printedCases = invoke(v109_bazi_zpqz_wealth_zpqzWealthCases, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $c = arg(argv, 0);
      return <String, dynamic>{
        ...fields($c),
        "stemCheck": callFn(v101_bazi_zpqz_seal_food_zpqzColumnStemCheck, <dynamic>[get($c, "pillars")]),
        "matches":
            (truth(
              invoke(v109_bazi_zpqz_wealth_layers, "every", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $key = arg(argv, 0);
                  dynamic $i = arg(argv, 1);
                  return either(
                    both(($key == "hour"), () => (!truth($timeKnown))),
                    () => (get($natal, keyOf($key)) == get(get($c, "pillars"), keyOf($i))),
                  );
                },
              ]),
            )
            ? (truth($timeKnown) ? true : absent)
            : false),
      };
    },
  ]);
  dynamic $monthWealth = invoke($wealth, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "position") == "month"), () => (get($row, "kind") == "支藏"));
    },
  ]);
  dynamic $monthOfficerLinks = callFn($contact, <dynamic>[$monthWealth, $officers]);
  dynamic $monthFoodLinks = callFn($contact, <dynamic>[$food, $monthWealth]);
  dynamic $monthHurtLinks = callFn($contact, <dynamic>[$hurt, $monthWealth]);
  dynamic $leadingLuck = (truth(get($monthWealth, "length"))
      ? invoke($movingRows, "slice", <dynamic>[0, 2])
      : <dynamic>[]);
  dynamic $movingWealth = invoke($leadingLuck, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(<dynamic>["正财", "偏财"], "includes", <dynamic>[get($row, "god")]);
    },
  ]);
  dynamic $movingOfficer = invoke($leadingLuck, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "god") == "正官");
    },
  ]);
  dynamic $movingFood = invoke($leadingLuck, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "god") == "食神");
    },
  ]);
  dynamic $supportDay = (dynamic self, List argv) {
    dynamic $moving = arg(argv, 0);
    if (truth((get($moving, "element") == get($dayRow, "element")))) {
      return <dynamic>[
        <String, dynamic>{"moving": $moving, "day": $dayRow, "relation": "同五行"},
      ];
    }
    return (truth(
          invoke($movingContacts, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return both(
                both((get($link, "from") == $moving), () => (get($link, "to") == $dayRow)),
                () => (get($link, "relation") == "生"),
              );
            },
          ]),
        )
        ? <dynamic>[
            <String, dynamic>{"moving": $moving, "day": $dayRow, "relation": "生"},
          ]
        : <dynamic>[]);
    return absent;
  };
  dynamic $supportsDay = invoke($leadingLuck, "flatMap", <dynamic>[$supportDay]);
  dynamic $wealthFeedsOfficer = (truth(get($monthOfficerLinks, "length"))
      ? invoke($movingContacts, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return both(
              both(
                invoke($movingWealth, "includes", <dynamic>[get($link, "from")]),
                () => invoke($officers, "includes", <dynamic>[get($link, "to")]),
              ),
              () => (get($link, "relation") == "生"),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $monthWealthFeedsOfficerLuck = (truth(get($monthOfficerLinks, "length"))
      ? invoke($natalMovingContacts, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return both(
              both(
                invoke($monthWealth, "includes", <dynamic>[get($link, "from")]),
                () => invoke($movingOfficer, "includes", <dynamic>[get($link, "to")]),
              ),
              () => (get($link, "relation") == "生"),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $sealProtectsOfficer = (truth(get($monthOfficerLinks, "length"))
      ? invoke(
          invoke($leadingLuck, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return invoke(<dynamic>["食神", "伤官"], "includes", <dynamic>[get($row, "god")]);
            },
          ]),
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $output = arg(argv, 0);
              dynamic $wealthOfficerLinks = invoke($monthOfficerLinks, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $link = arg(argv, 0);
                  return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                    get($output, "stem"),
                    get(get($link, "to"), "stem"),
                  ]);
                },
              ]);
              dynamic $protectors = invoke(
                invoke($natalMovingContacts, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $link = arg(argv, 0);
                    return both(
                      both(
                        both((get($link, "to") == $output), () => (get($link, "relation") == "克")),
                        () => (get(get($link, "from"), "kind") == "透干"),
                      ),
                      () => invoke($seals, "includes", <dynamic>[get($link, "from")]),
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
              );
              return ((truth(get($wealthOfficerLinks, "length")) && truth(get($protectors, "length")))
                  ? <dynamic>[
                      <String, dynamic>{
                        "output": $output,
                        "targets": <dynamic>[
                          ...valuesOf(
                            construct(setFn, <dynamic>[
                              invoke($wealthOfficerLinks, "map", <dynamic>[
                                (dynamic self, List argv) {
                                  dynamic $link = arg(argv, 0);
                                  return get($link, "to");
                                },
                              ]),
                            ]),
                          ),
                        ],
                        "protectors": $protectors,
                        "wealthOfficerLinks": $wealthOfficerLinks,
                      },
                    ]
                  : <dynamic>[]);
              return absent;
            },
          ],
        )
      : <dynamic>[]);
  dynamic $natalOutputOfficerPaths = (truth(get($monthOfficerLinks, "length"))
      ? invoke($output, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $natalOutput = arg(argv, 0);
            dynamic $officersAtRisk = invoke($monthOfficerLinks, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $link = arg(argv, 0);
                return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                  get($natalOutput, "stem"),
                  get(get($link, "to"), "stem"),
                ]);
              },
            ]);
            if (!truth(get($officersAtRisk, "length"))) {
              return <dynamic>[];
            }
            dynamic $movingSeals = invoke(
              invoke($movingContacts, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $link = arg(argv, 0);
                  return both(
                    both(
                      both(
                        invoke($leadingLuck, "includes", <dynamic>[get($link, "from")]),
                        () => invoke(<dynamic>["正印", "偏印"], "includes", <dynamic>[get(get($link, "from"), "god")]),
                      ),
                      () => (get($link, "to") == $natalOutput),
                    ),
                    () => (get($link, "relation") == "克"),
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
            );
            dynamic $controlledKillers = invoke(
              invoke($natalMovingContacts, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $link = arg(argv, 0);
                  return both(
                    both(
                      both(
                        (get($link, "from") == $natalOutput),
                        () => invoke($leadingLuck, "includes", <dynamic>[get($link, "to")]),
                      ),
                      () => (get(get($link, "to"), "god") == "七杀"),
                    ),
                    () => (get($link, "relation") == "克"),
                  );
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $link = arg(argv, 0);
                  return get($link, "to");
                },
              ],
            );
            return <dynamic>[
              <String, dynamic>{
                "output": $natalOutput,
                "officersAtRisk": $officersAtRisk,
                "movingSeals": $movingSeals,
                "controlledKillers": $controlledKillers,
              },
            ];
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $foodLuckFeedsMonthWealth = (truth(get($monthFoodLinks, "length"))
      ? invoke($movingContacts, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return both(
              both(
                invoke($movingFood, "includes", <dynamic>[get($link, "from")]),
                () => invoke($monthWealth, "includes", <dynamic>[get($link, "to")]),
              ),
              () => (get($link, "relation") == "生"),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $foodFeedsWealthLuck = (truth(get($monthFoodLinks, "length"))
      ? invoke($natalMovingContacts, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return both(
              both(
                invoke($food, "includes", <dynamic>[get($link, "from")]),
                () => invoke($movingWealth, "includes", <dynamic>[get($link, "to")]),
              ),
              () => (get($link, "relation") == "生"),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $hurtLuckFeedsMonthFoodWealth = (truth(get($monthFoodLinks, "length"))
      ? invoke($movingContacts, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return both(
              both(
                both(
                  invoke($leadingLuck, "includes", <dynamic>[get($link, "from")]),
                  () => (get(get($link, "from"), "god") == "伤官"),
                ),
                () => invoke($monthFoodLinks, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $path = arg(argv, 0);
                    return (get($path, "to") == get($link, "to"));
                  },
                ]),
              ),
              () => (get($link, "relation") == "生"),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $foodWealthControlsKiller = (truth(get($monthFoodLinks, "length"))
      ? invoke($natalMovingContacts, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return both(
              both(
                both(
                  invoke($output, "includes", <dynamic>[get($link, "from")]),
                  () => invoke($leadingLuck, "includes", <dynamic>[get($link, "to")]),
                ),
                () => (get(get($link, "to"), "god") == "七杀"),
              ),
              () => (get($link, "relation") == "克"),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $foodWealthInterference = invoke(
    invoke($monthFoodLinks, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return <String, dynamic>{
          ...fields($path),
          "movingOfficerCombinations": invoke(get($base, "movingFivePairs"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return both(
                both(
                  both(
                    (get(get($movingRows, keyOf(0)), "god") == "正官"),
                    () => (get(get($path, "from"), "kind") == "透干"),
                  ),
                  () => (get(get($pair, "target"), "position") == get(get($path, "from"), "position")),
                ),
                () => (get(get($pair, "target"), "stem") == get(get($path, "from"), "stem")),
              );
            },
          ]),
          "movingSeals": invoke(
            invoke($movingContacts, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $link = arg(argv, 0);
                return both(
                  both(
                    both(
                      invoke($leadingLuck, "includes", <dynamic>[get($link, "from")]),
                      () => invoke(<dynamic>["正印", "偏印"], "includes", <dynamic>[get(get($link, "from"), "god")]),
                    ),
                    () => (get($link, "to") == get($path, "from")),
                  ),
                  () => (get($link, "relation") == "克"),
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
    ]),
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return either(
          get(get($path, "movingOfficerCombinations"), "length"),
          () => get(get($path, "movingSeals"), "length"),
        );
      },
    ],
  );
  dynamic $matches = (dynamic self, List argv) {
    dynamic $id = arg(argv, 0);
    return invoke($printedCases, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both((get($row, "id") == $id), () => (get($row, "matches") == true));
      },
    ]);
  };
  dynamic $ge = callFn($matches, <dynamic>["ge"]);
  dynamic $geSourceOfficer = (truth($ge)
      ? invoke($monthOfficerLinks, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                both((get(get($path, "from"), "stem") == "癸"), () => (get(get($path, "to"), "position") == "hour")),
                () => (get(get($path, "to"), "kind") == "透干"),
              ),
              () => (get(get($path, "to"), "stem") == "乙"),
            );
          },
        ])
      : absent);
  dynamic $geDaySeal = (truth($geSourceOfficer)
      ? invoke($seals, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $seal = arg(argv, 0);
            return both(
              both(
                both((get($seal, "position") == "day"), () => (get($seal, "kind") == "支藏")),
                () => (get($seal, "stem") == "丁"),
              ),
              () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($seal, "stem"), get($dayRow, "stem")]),
            );
          },
        ])
      : absent);
  dynamic $geStrongBodyWealth = ((truth($geSourceOfficer) && truth($geDaySeal))
      ? <String, dynamic>{
          "wealth": get($geSourceOfficer, "from"),
          "officer": get($geSourceOfficer, "to"),
          "seal": $geDaySeal,
          "day": $dayRow,
        }
      : absent);
  dynamic $convertedWealthOfficer = (truth((get($base, "convertedWealthPrintedExample") == true))
      ? invoke($monthOfficerLinks, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                both(
                  both(
                    both(
                      (get(get($path, "from"), "stem") == "壬"),
                      () => (get(get($path, "from"), "stem") == get(get($natal, "month"), keyOf(0))),
                    ),
                    () => (get(get($path, "to"), "position") == "year"),
                  ),
                  () => (get(get($path, "to"), "kind") == "透干"),
                ),
                () => (get(get($path, "to"), "stem") == "甲"),
              ),
              () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                get(get($path, "from"), "stem"),
                get(get($path, "to"), "stem"),
              ]),
            );
          },
        ])
      : absent);
  dynamic $convertedWealthSeal = (truth($convertedWealthOfficer)
      ? invoke($supportsDay, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                (get($path, "moving") == get($movingRows, keyOf(1))),
                () => invoke(<dynamic>["正印", "偏印"], "includes", <dynamic>[get(get($path, "moving"), "god")]),
              ),
              () => (get($path, "relation") == "生"),
            );
          },
        ])
      : absent);
  dynamic $convertedWealthBranchSeal = ((truth($convertedWealthOfficer) && truth($convertedWealthSeal))
      ? <String, dynamic>{
          "wealth": get($convertedWealthOfficer, "from"),
          "officer": get($convertedWealthOfficer, "to"),
          "seal": get($convertedWealthSeal, "moving"),
          "day": get($convertedWealthSeal, "day"),
          "officerPressure": maybeGet(
            invoke($movingContacts, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $link = arg(argv, 0);
                return both(
                  both(
                    both(
                      (get($link, "from") == get($movingRows, keyOf(0))),
                      () => invoke(<dynamic>["食神", "伤官"], "includes", <dynamic>[get(get($link, "from"), "god")]),
                    ),
                    () => (get($link, "to") == get($convertedWealthOfficer, "to")),
                  ),
                  () => (get($link, "relation") == "克"),
                );
              },
            ]),
            "from",
          ),
        }
      : absent);
  dynamic $wuChaoshu = both(
    both(
      both(both($timeKnown, () => (get($natal, "year") == "丁亥")), () => (get($natal, "month") == "丙午")),
      () => (get($natal, "day") == "壬寅"),
    ),
    () => (get($natal, "hour") == "己酉"),
  );
  dynamic $wuChaoshuOfficer = (truth($wuChaoshu)
      ? invoke($monthOfficerLinks, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                both(
                  both((get(get($path, "from"), "stem") == "丁"), () => (get(get($path, "to"), "position") == "hour")),
                  () => (get(get($path, "to"), "kind") == "透干"),
                ),
                () => (get(get($path, "to"), "stem") == "己"),
              ),
              () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                get(get($path, "from"), "stem"),
                get(get($path, "to"), "stem"),
              ]),
            );
          },
        ])
      : absent);
  dynamic $wuChaoshuRoot = (truth($wuChaoshuOfficer)
      ? invoke($all, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both(
                both((get($row, "position") == "year"), () => (get($row, "kind") == "支藏")),
                () => (get($row, "branch") == "亥"),
              ),
              () => (get($row, "stem") == get($dayRow, "stem")),
            );
          },
        ])
      : absent);
  dynamic $wuChaoshuNatalSeal = (truth($wuChaoshuOfficer)
      ? invoke($seals, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both((get($row, "position") == "hour"), () => (get($row, "kind") == "支藏")),
              () => (get($row, "stem") == "辛"),
            );
          },
        ])
      : absent);
  dynamic $wuChaoshuNatalSupport = (((truth($wuChaoshuOfficer) && truth($wuChaoshuRoot)) && truth($wuChaoshuNatalSeal))
      ? <String, dynamic>{
          "wealth": get($wuChaoshuOfficer, "from"),
          "officer": get($wuChaoshuOfficer, "to"),
          "root": $wuChaoshuRoot,
          "natalSeal": $wuChaoshuNatalSeal,
          "day": $dayRow,
        }
      : absent);
  dynamic $wuChaoshuMovingSeal = (truth($wuChaoshuNatalSeal)
      ? invoke($supportsDay, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                (get($path, "moving") == get($movingRows, keyOf(0))),
                () => (get(get($path, "moving"), "stem") == get($wuChaoshuNatalSeal, "stem")),
              ),
              () => (get($path, "relation") == "生"),
            );
          },
        ])
      : absent);
  dynamic $wuChaoshuSealLuck = ((truth($wuChaoshuNatalSupport) && truth($wuChaoshuMovingSeal))
      ? <String, dynamic>{...fields($wuChaoshuNatalSupport), "movingSeal": get($wuChaoshuMovingSeal, "moving")}
      : absent);
  dynamic $wuChaoshuLuLuck =
      ((((truth($wuChaoshuNatalSupport) && truth(($luckPillar == "己亥"))) &&
              truth((get(get($wuChaoshuNatalSupport, "root"), "branch") == get($luck, "branch")))) &&
          truth((get(get($wuChaoshuNatalSupport, "root"), "stem") == get(get($movingRows, keyOf(1)), "stem"))))
      ? <String, dynamic>{
          ...fields($wuChaoshuNatalSupport),
          "movingLu": get($movingRows, keyOf(1)),
          "movingOfficer": get($movingRows, keyOf(0)),
        }
      : absent);
  dynamic $geOfficerComparison =
      ((truth($ge) && truth(invoke(<dynamic>["甲寅", "乙卯"], "includes", <dynamic>[$luckPillar])))
      ? invoke($monthOfficerLinks, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            if (truth((get(get($path, "to"), "kind") != "透干"))) {
              return <dynamic>[];
            }
            return invoke(
              invoke($natalMovingContacts, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $link = arg(argv, 0);
                  return both(
                    both(
                      (get($link, "from") == get($path, "from")),
                      () => (get($link, "to") == get($movingRows, keyOf(0))),
                    ),
                    () => (get($link, "relation") == "生"),
                  );
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $link = arg(argv, 0);
                  return <String, dynamic>{
                    "monthWealth": get($path, "from"),
                    "originalOfficer": get($path, "to"),
                    "movingAuthority": get($link, "to"),
                    "movingBranchAuthority": invoke(invoke($movingRows, "slice", <dynamic>[1]), "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return invoke(<dynamic>["正官", "七杀"], "includes", <dynamic>[get($row, "god")]);
                      },
                    ]),
                  };
                },
              ],
            );
            return absent;
          },
        ])
      : absent);
  dynamic $fire = invoke($branchGroups, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $group = arg(argv, 0);
      return (get($group, "values") == "寅午戌");
    },
  ]);
  dynamic $zhaoPrefect = (get($base, "zhaoSourceMonthSealNotTaken") == true);
  dynamic $zhaoPrefectWealth = (truth($zhaoPrefect)
      ? invoke($wealth, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both((get($row, "position") == "month"), () => (get($row, "kind") == "透干")),
              () => (get($row, "stem") == "庚"),
            );
          },
        ])
      : absent);
  dynamic $zhaoPrefectOfficer = (truth($zhaoPrefectWealth)
      ? invoke($officers, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both(
                both((get($row, "position") == "hour"), () => (get($row, "kind") == "透干")),
                () => (get($row, "stem") == "癸"),
              ),
              () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                get($zhaoPrefectWealth, "stem"),
                get($row, "stem"),
              ]),
            );
          },
        ])
      : absent);
  dynamic $zhaoPrefectLuck = ((truth($zhaoPrefectWealth) && truth($zhaoPrefectOfficer))
      ? <String, dynamic>{
          "wealth": $zhaoPrefectWealth,
          "officer": $zhaoPrefectOfficer,
          "day": $dayRow,
          "fire": $fire,
          "matchingOfficer":
              (((truth(($luckPillar == "癸巳")) &&
                      truth((get(get($movingRows, keyOf(0)), "stem") == get($zhaoPrefectOfficer, "stem")))) &&
                  truth(
                    invoke($natalMovingContacts, "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $link = arg(argv, 0);
                        return both(
                          both(
                            (get($link, "from") == $zhaoPrefectWealth),
                            () => (get($link, "to") == get($movingRows, keyOf(0))),
                          ),
                          () => (get($link, "relation") == "生"),
                        );
                      },
                    ]),
                  ))
              ? get($movingRows, keyOf(0))
              : absent),
          "killerAtBlade":
              (((truth(($luckPillar == "壬辰")) && truth((get(get($movingRows, keyOf(0)), "god") == "七杀"))) &&
                  truth(
                    callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                      get(get($movingRows, keyOf(0)), "stem"),
                      get($dayRow, "stem"),
                    ]),
                  ))
              ? get($movingRows, keyOf(0))
              : absent),
        }
      : absent);
  dynamic $geClash =
      (((truth($ge) && truth(($luckPillar == "甲寅"))) &&
          truth(
            invoke(get($fire, "members"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  (get($row, "branch") == "午"),
                  () => invoke(get($row, "natalPositions"), "includes", <dynamic>["day"]),
                );
              },
            ]),
          ))
      ? invoke(get($relations, "pairs"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return both(
              both((get($pair, "kind") == "六冲"), () => invoke(get($pair, "members"), "includes", <dynamic>["month"])),
              () => invoke(get($pair, "members"), "includes", <dynamic>["day"]),
            );
          },
        ])
      : absent);
  dynamic $geYinWu = both(
    $geClash,
    () => <String, dynamic>{
      "fire": $fire,
      "clash": $geClash,
      "killer": get($movingRows, keyOf(0)),
      "branchSupport": invoke(invoke($movingRows, "slice", <dynamic>[1]), "flatMap", <dynamic>[$supportDay]),
    },
  );
  dynamic $concurrentWealthOfficer = invoke($monthOfficerLinks, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $path = arg(argv, 0);
      return both(
        both(
          (get(get($path, "to"), "kind") == "透干"),
          () => invoke($wealthFeedsOfficer, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return (get($link, "to") == get($path, "to"));
            },
          ]),
        ),
        () => invoke($monthWealthFeedsOfficerLuck, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return both(
              (get($link, "from") == get($path, "from")),
              () => (get(get($link, "to"), "stem") == get(get($path, "to"), "stem")),
            );
          },
        ]),
      );
    },
  ]);
  dynamic $foodWealthNamedBalanced = callFn($matches, <dynamic>["yang"]);
  dynamic $exposedMonthFood = invoke($monthFoodLinks, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $path = arg(argv, 0);
      return (get(get($path, "from"), "kind") == "透干");
    },
  ]);
  dynamic $exposedFoodFeedsMovingWealth = invoke($foodFeedsWealthLuck, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $link = arg(argv, 0);
      return invoke($exposedMonthFood, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $path = arg(argv, 0);
          return (get($path, "from") == get($link, "from"));
        },
      ]);
    },
  ]);
  dynamic $foodSealSupportsDay = both(
    both((!truth($foodWealthNamedBalanced)), () => relation(get($exposedMonthFood, "length"), ">", 0)),
    () => invoke($supportsDay, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return both(
          (get($path, "relation") == "生"),
          () => invoke(<dynamic>["正印", "偏印"], "includes", <dynamic>[get(get($path, "moving"), "god")]),
        );
      },
    ]),
  );
  dynamic $foodFeedsMonthAndMovingWealth = both(
    (!truth($foodWealthNamedBalanced)),
    () => invoke($exposedFoodFeedsMovingWealth, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $link = arg(argv, 0);
        return (!truth(
          invoke($foodWealthInterference, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $path = arg(argv, 0);
              return (get($path, "from") == get($link, "from"));
            },
          ]),
        ));
      },
    ]),
  );
  dynamic $foodLuckFeedsSameMonthWealth = both(
    both($timeKnown, () => (!truth($foodWealthNamedBalanced))),
    () => invoke($foodLuckFeedsMonthWealth, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $link = arg(argv, 0);
        return both(
          both(
            both(
              invoke($exposedMonthFood, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $path = arg(argv, 0);
                  return both(
                    (get($path, "to") == get($link, "to")),
                    () => (!truth(
                      invoke($foodWealthInterference, "some", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $other = arg(argv, 0);
                          return (get($other, "from") == get($path, "from"));
                        },
                      ]),
                    )),
                  );
                },
              ]),
              () => (!truth(
                invoke($seals, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $seal = arg(argv, 0);
                    return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                      get($seal, "stem"),
                      get(get($link, "from"), "stem"),
                    ]);
                  },
                ]),
              )),
            ),
            () => (!truth(
              invoke($movingRows, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $seal = arg(argv, 0);
                  return both(
                    invoke(<dynamic>["正印", "偏印"], "includes", <dynamic>[get($seal, "god")]),
                    () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                      get($seal, "stem"),
                      get(get($link, "from"), "stem"),
                    ]),
                  );
                },
              ]),
            )),
          ),
          () => either(
            (get(get($link, "from"), "kind") != "运干"),
            () => (!truth(get(get($base, "movingFivePairs"), "length"))),
          ),
        );
      },
    ]),
  );
  dynamic $yangReviewedFoodWealth = both(
    both($foodWealthNamedBalanced, () => invoke(<dynamic>["癸卯", "甲辰", "乙巳"], "includes", <dynamic>[$luckPillar])),
    () => invoke(
      <dynamic>["year", "month"],
      "every",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $position = arg(argv, 0);
          return invoke($exposedFoodFeedsMovingWealth, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return both(
                (get(get($link, "from"), "position") == $position),
                () => (get(get($link, "from"), "stem") == "壬"),
              );
            },
          ]);
        },
      ],
    ),
  );
  dynamic $yangCounter = ((truth($foodWealthNamedBalanced) && truth(($luckPillar == "丙午")))
      ? invoke($foodWealthControlsKiller, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return (get($link, "to") == get($movingRows, keyOf(0)));
          },
        ])
      : <dynamic>[]);
  dynamic $yangInterferenceMode = ((truth($foodWealthNamedBalanced) && truth(($luckPillar == "丁未")))
      ? "officer-joins-food"
      : ((truth($foodWealthNamedBalanced) && truth(($luckPillar == "戊申"))) ? "seal-controls-food" : absent));
  dynamic $yangInterferencePaths = (!truth($yangInterferenceMode)
      ? <dynamic>[]
      : invoke($foodWealthInterference, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                both(
                  both(
                    both((get(get($path, "from"), "kind") == "透干"), () => (get(get($path, "from"), "stem") == "壬")),
                    () =>
                        invoke(<dynamic>["year", "month"], "includes", <dynamic>[get(get($path, "from"), "position")]),
                  ),
                  () => (get(get($path, "to"), "position") == "month"),
                ),
                () => (get(get($path, "to"), "stem") == "甲"),
              ),
              () => (truth(($yangInterferenceMode == "officer-joins-food"))
                  ? invoke(get($path, "movingOfficerCombinations"), "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $pair = arg(argv, 0);
                        return (get(get($pair, "moving"), "stem") == "丁");
                      },
                    ])
                  : invoke(get($path, "movingSeals"), "includes", <dynamic>[get($movingRows, keyOf(0))])),
            );
          },
        ]));
  dynamic $yangFoodSourceInterference =
      ((truth($yangInterferenceMode) &&
          truth(
            (get(
                  construct(setFn, <dynamic>[
                    invoke($yangInterferencePaths, "map", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $path = arg(argv, 0);
                        return get(get($path, "from"), "position");
                      },
                    ]),
                  ]),
                  "size",
                ) ==
                2),
          ))
      ? <String, dynamic>{"mode": $yangInterferenceMode, "paths": $yangInterferencePaths}
      : absent);
  dynamic $foodSealPairs = callFn($contact, <dynamic>[
    invoke($food, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "kind") == "透干");
      },
    ]),
    invoke($seals, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "kind") == "透干");
      },
    ]),
  ]);
  dynamic $monthFoodSealPaths = invoke($foodSealPairs, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      dynamic $monthWealth = invoke(
        invoke($monthFoodLinks, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return (get($link, "from") == get($pair, "from"));
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return get($link, "to");
          },
        ],
      );
      if (!truth(get($monthWealth, "length"))) {
        return <dynamic>[];
      }
      return <dynamic>[
        <String, dynamic>{
          "food": get($pair, "from"),
          "seal": get($pair, "to"),
          "monthWealth": $monthWealth,
          "columnDistance": get($pair, "columnDistance"),
          "incomingFood": invoke($foodLuckFeedsMonthWealth, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return invoke($monthWealth, "includes", <dynamic>[get($link, "to")]);
            },
          ]),
          "incomingWealthFedByFood": invoke($foodFeedsWealthLuck, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return (get($link, "from") == get($pair, "from"));
            },
          ]),
          "officerCombinations": invoke(get($base, "movingFivePairs"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return both(
                both(
                  (get(get($movingRows, keyOf(0)), "god") == "正官"),
                  () => (get(get($link, "target"), "position") == get(get($pair, "from"), "position")),
                ),
                () => (get(get($link, "target"), "stem") == get(get($pair, "from"), "stem")),
              );
            },
          ]),
          "killerFeedsSeal": invoke($movingContacts, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return both(
                both(
                  both(
                    invoke($leadingLuck, "includes", <dynamic>[get($link, "from")]),
                    () => (get(get($link, "from"), "god") == "七杀"),
                  ),
                  () => (get($link, "to") == get($pair, "to")),
                ),
                () => (get($link, "relation") == "生"),
              );
            },
          ]),
          "incomingWealthControlsSeal": invoke($movingContacts, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return both(
                both(
                  invoke($movingWealth, "includes", <dynamic>[get($link, "from")]),
                  () => (get($link, "to") == get($pair, "to")),
                ),
                () => (get($link, "relation") == "克"),
              );
            },
          ]),
        },
      ];
      return absent;
    },
  ]);
  dynamic $wuFoodSeal = callFn($matches, <dynamic>["wu"]);
  dynamic $pingjiangFoodSeal = callFn($matches, <dynamic>["pingjiang"]);
  dynamic $wuFoodSealSource = (truth($wuFoodSeal)
      ? invoke($monthFoodSealPaths, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                both((get(get($path, "food"), "position") == "year"), () => (get(get($path, "food"), "stem") == "庚")),
                () => (get(get($path, "seal"), "position") == "hour"),
              ),
              () => (get(get($path, "seal"), "stem") == "丙"),
            );
          },
        ])
      : absent);
  dynamic $wuFoodSealSourceContrast = (truth($wuFoodSealSource)
      ? <String, dynamic>{
          "monthFood": get($wuFoodSealSource, "food"),
          "monthWealth": get($wuFoodSealSource, "monthWealth"),
          "seal": get($wuFoodSealSource, "seal"),
          "day": $dayRow,
        }
      : absent);
  dynamic $wuWoodFeedsSeal =
      (((truth($wuFoodSeal) && truth(invoke(<dynamic>["庚寅", "辛卯"], "includes", <dynamic>[$luckPillar]))) &&
          !truth(
            invoke(get($luck, "hiddenStems"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "element") == get($luck, "stemElement"));
              },
            ]),
          ))
      ? invoke($movingContacts, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return both(
              both(
                both(
                  both((get($link, "from") == get($movingRows, keyOf(1))), () => (get($link, "relation") == "生")),
                  () => (get(get($link, "to"), "position") == "hour"),
                ),
                () => (get(get($link, "to"), "stem") == "丙"),
              ),
              () => invoke($monthFoodSealPaths, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $path = arg(argv, 0);
                  return (get($path, "seal") == get($link, "to"));
                },
              ]),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $wuKillerFeedsSeal = ((truth($wuFoodSeal) && truth(($luckPillar == "甲午")))
      ? invoke($monthFoodSealPaths, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return invoke(get($path, "killerFeedsSeal"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $link = arg(argv, 0);
                return both(
                  both(
                    (get($link, "from") == get($movingRows, keyOf(0))),
                    () => (get(get($link, "to"), "position") == "hour"),
                  ),
                  () => (get(get($link, "to"), "stem") == "丙"),
                );
              },
            ]);
          },
        ])
      : <dynamic>[]);
  dynamic $pingjiangFoodSealComparison = ((truth($pingjiangFoodSeal) && truth(get($monthFoodSealPaths, "length")))
      ? <String, dynamic>{
          "natalMonthWealthFeedsAuthority": invoke($monthOfficerLinks, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return both(
                (get(get($link, "to"), "kind") == "支藏"),
                () => invoke(<dynamic>["month", "day"], "includes", <dynamic>[get(get($link, "to"), "position")]),
              );
            },
          ]),
          "monthWealthFeedsMovingAuthority": invoke($natalMovingContacts, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return both(
                both(
                  both(
                    invoke($monthWealth, "includes", <dynamic>[get($link, "from")]),
                    () => invoke($leadingLuck, "includes", <dynamic>[get($link, "to")]),
                  ),
                  () => invoke(<dynamic>["正官", "七杀"], "includes", <dynamic>[get(get($link, "to"), "god")]),
                ),
                () => (get($link, "relation") == "生"),
              );
            },
          ]),
          "movingSealsSupportingDay": invoke($supportsDay, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return (get($link, "relation") == "生");
            },
          ]),
          "chenYou": invoke(get($relations, "pairs"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return both(
                both(
                  both(
                    (get($pair, "kind") == "六合"),
                    () => invoke(get($pair, "members"), "includes", <dynamic>["year"]),
                  ),
                  () => invoke(get($pair, "members"), "includes", <dynamic>["hour"]),
                ),
                () => (get($pair, "values") == "辰酉"),
              );
            },
          ]),
          "siYou": invoke(
            invoke($native, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get(get($row, "pillar"), keyOf(1)) == "巳");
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
        }
      : absent);
  dynamic $pingjiangSourceWealth =
      ((truth($pingjiangFoodSealComparison) && truth(invoke(<dynamic>["丙午", "丁未"], "includes", <dynamic>[$luckPillar])))
      ? invoke($monthFoodSealPaths, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            dynamic $originalWealth = invoke(get($path, "monthWealth"), "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "stem") == "丙");
              },
            ]);
            dynamic $wealthLink = invoke(get($path, "incomingWealthFedByFood"), "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $link = arg(argv, 0);
                return both(
                  (get($link, "to") == get($movingRows, keyOf(0))),
                  () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                    get(get($path, "food"), "stem"),
                    get(get($link, "to"), "stem"),
                  ]),
                );
              },
            ]);
            dynamic $originalOfficer = both(
              $wealthLink,
              () => invoke($officers, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both(
                    both(
                      both((get($row, "position") == "month"), () => (get($row, "kind") == "支藏")),
                      () => (get($row, "stem") == "戊"),
                    ),
                    () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                      get(get($wealthLink, "to"), "stem"),
                      get($row, "stem"),
                    ]),
                  );
                },
              ]),
            );
            return (((truth($originalWealth) && truth($wealthLink)) && truth($originalOfficer))
                ? <dynamic>[
                    <String, dynamic>{
                      "food": get($path, "food"),
                      "seal": get($path, "seal"),
                      "originalWealth": $originalWealth,
                      "movingWealth": get($wealthLink, "to"),
                      "originalOfficer": $originalOfficer,
                    },
                  ]
                : <dynamic>[]);
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $hurtingFeedsWealth = (truth(get($monthHurtLinks, "length"))
      ? <dynamic>[
          ...valuesOf(
            invoke($movingContacts, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $link = arg(argv, 0);
                return both(
                  both(
                    both(
                      invoke($leadingLuck, "includes", <dynamic>[get($link, "from")]),
                      () => invoke(<dynamic>["食神", "伤官"], "includes", <dynamic>[get(get($link, "from"), "god")]),
                    ),
                    () => invoke($monthWealth, "includes", <dynamic>[get($link, "to")]),
                  ),
                  () => (get($link, "relation") == "生"),
                );
              },
            ]),
          ),
          ...valuesOf(
            invoke($natalMovingContacts, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $link = arg(argv, 0);
                return both(
                  both(
                    invoke($hurt, "includes", <dynamic>[get($link, "from")]),
                    () => invoke($movingWealth, "includes", <dynamic>[get($link, "to")]),
                  ),
                  () => (get($link, "relation") == "生"),
                );
              },
            ]),
          ),
        ]
      : <dynamic>[]);
  dynamic $companionOutputContacts = callFn($contact, <dynamic>[
    callFn($by, <dynamic>[
      <dynamic>["比肩", "劫财"],
    ]),
    $output,
  ]);
  dynamic $companionFeedsHurt = invoke($companionOutputContacts, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $link = arg(argv, 0);
      return invoke($monthHurtLinks, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $path = arg(argv, 0);
          return (get($path, "from") == get($link, "to"));
        },
      ]);
    },
  ]);
  dynamic $sealControlsHurt = invoke(get($base, "sealOutputContacts"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $link = arg(argv, 0);
      return invoke($monthHurtLinks, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $path = arg(argv, 0);
          return (get($path, "from") == get($link, "to"));
        },
      ]);
    },
  ]);
  dynamic $hurtInterference = invoke(
    invoke($monthHurtLinks, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return <String, dynamic>{
          ...fields($path),
          "movingKillerCombinations": invoke(get($base, "movingFivePairs"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return both(
                both(
                  both(
                    (get(get($movingRows, keyOf(0)), "god") == "七杀"),
                    () => (get(get($path, "from"), "kind") == "透干"),
                  ),
                  () => (get(get($pair, "target"), "position") == get(get($path, "from"), "position")),
                ),
                () => (get(get($pair, "target"), "stem") == get(get($path, "from"), "stem")),
              );
            },
          ]),
          "movingOfficerCombinations": invoke(get($base, "movingFivePairs"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return both(
                (get(get($movingRows, keyOf(0)), "god") == "正官"),
                () => invoke($companionFeedsHurt, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $link = arg(argv, 0);
                    return both(
                      both(
                        both((get($link, "to") == get($path, "from")), () => (get(get($link, "from"), "kind") == "透干")),
                        () => (get(get($pair, "target"), "position") == get(get($link, "from"), "position")),
                      ),
                      () => (get(get($pair, "target"), "stem") == get(get($link, "from"), "stem")),
                    );
                  },
                ]),
              );
            },
          ]),
          "movingSeals": invoke(
            invoke($movingContacts, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $link = arg(argv, 0);
                return both(
                  both(
                    both(
                      invoke($leadingLuck, "includes", <dynamic>[get($link, "from")]),
                      () => invoke(<dynamic>["正印", "偏印"], "includes", <dynamic>[get(get($link, "from"), "god")]),
                    ),
                    () => (get($link, "relation") == "克"),
                  ),
                  () => (get($link, "to") == get($path, "from")),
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
    ]),
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return either(
          either(
            get(get($path, "movingKillerCombinations"), "length"),
            () => get(get($path, "movingOfficerCombinations"), "length"),
          ),
          () => get(get($path, "movingSeals"), "length"),
        );
      },
    ],
  );
  dynamic $wangInterference = (truth(callFn($matches, <dynamic>["wang"]))
      ? invoke(get($base, "movingFivePairs"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return either(
              both(($luckPillar == "丙子"), () => (get(get($pair, "target"), "stem") == "辛")),
              () => both(($luckPillar == "丁丑"), () => (get(get($pair, "target"), "tenGod") == "伤官")),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $wangBranchRelations = (truth(callFn($matches, <dynamic>["wang"]))
      ? invoke(get($relations, "pairs"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return either(
              both(
                both((get($pair, "kind") == "六害"), () => invoke(get($pair, "members"), "includes", <dynamic>["year"])),
                () => invoke(get($pair, "members"), "includes", <dynamic>["month"]),
              ),
              () => both(
                both((get($pair, "kind") == "六合"), () => invoke(get($pair, "members"), "includes", <dynamic>["day"])),
                () => invoke(get($pair, "members"), "includes", <dynamic>["hour"]),
              ),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $wangReviewedHurt =
      ((truth(
            invoke($wangBranchRelations, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pair = arg(argv, 0);
                return both((get($pair, "kind") == "六合"), () => (get($pair, "values") == "酉辰"));
              },
            ]),
          ) &&
          truth(
            invoke($wangBranchRelations, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pair = arg(argv, 0);
                return both((get($pair, "kind") == "六害"), () => (get($pair, "values") == "子未"));
              },
            ]),
          ))
      ? invoke($monthHurtLinks, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            if ((((truth((get(get($path, "from"), "position") != "hour")) ||
                        truth((get(get($path, "from"), "kind") != "透干"))) ||
                    truth((get(get($path, "from"), "stem") != "壬"))) ||
                truth((get(get($path, "to"), "stem") != "乙")))) {
              return <dynamic>[];
            }
            dynamic $companion = invoke($companionFeedsHurt, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $link = arg(argv, 0);
                return both(
                  both(
                    both(
                      (get($link, "to") == get($path, "from")),
                      () => (get(get($link, "from"), "position") == "month"),
                    ),
                    () => (get(get($link, "from"), "kind") == "透干"),
                  ),
                  () => (get(get($link, "from"), "stem") == "辛"),
                );
              },
            ]);
            dynamic $natalWealth = invoke($wealth, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  both((get($row, "position") == "year"), () => (get($row, "kind") == "透干")),
                  () => (get($row, "stem") == "甲"),
                );
              },
            ]);
            return ((truth($companion) && truth($natalWealth))
                ? <dynamic>[
                    <String, dynamic>{
                      "companion": get($companion, "from"),
                      "hurt": get($path, "from"),
                      "monthWealth": get($path, "to"),
                      "natalWealth": $natalWealth,
                    },
                  ]
                : <dynamic>[]);
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $wangReviewedWealth = (truth(invoke(<dynamic>["甲戌", "乙亥"], "includes", <dynamic>[$luckPillar]))
      ? invoke($wangReviewedHurt, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            dynamic $link = invoke($hurtingFeedsWealth, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $link = arg(argv, 0);
                return both(
                  (get($link, "from") == get($path, "hurt")),
                  () => (get($link, "to") == get($movingRows, keyOf(0))),
                );
              },
            ]);
            return (truth($link)
                ? <dynamic>[
                    <String, dynamic>{...fields($path), "movingWealth": get($link, "to")},
                  ]
                : <dynamic>[]);
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $wangReviewedOutput = (truth(invoke(<dynamic>["壬申", "癸酉"], "includes", <dynamic>[$luckPillar]))
      ? invoke($wangReviewedHurt, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            dynamic $link = invoke($hurtingFeedsWealth, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $link = arg(argv, 0);
                return both(
                  (get($link, "from") == get($movingRows, keyOf(0))),
                  () => (get($link, "to") == get($path, "monthWealth")),
                );
              },
            ]);
            return (truth($link)
                ? <dynamic>[
                    <String, dynamic>{...fields($path), "movingOutput": get($link, "from")},
                  ]
                : <dynamic>[]);
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $roadDirectorSourceChart = both(
    $timeKnown,
    () =>
        (invoke(
          invoke($native, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "pillar");
            },
          ]),
          "join",
          <dynamic>[""],
        ) ==
        "癸巳壬戌乙巳戊寅"),
  );
  dynamic $roadDirectorSeal = ((truth($roadDirectorSourceChart) && truth(($luckPillar == "甲子")))
      ? invoke($supportsDay, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                (get($path, "moving") == get($movingRows, keyOf(1))),
                () => (get(get($path, "moving"), "stem") == "癸"),
              ),
              () => (get($path, "relation") == "生"),
            );
          },
        ])
      : absent);
  dynamic $roadDirectorHurtSources = (truth($roadDirectorSeal)
      ? invoke($monthHurtLinks, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                both(
                  both(
                    (get(get($path, "from"), "kind") == "支藏"),
                    () => invoke(<dynamic>["year", "day"], "includes", <dynamic>[get(get($path, "from"), "position")]),
                  ),
                  () => (get(get($path, "from"), "stem") == "丙"),
                ),
                () => (get(get($path, "to"), "stem") == "戊"),
              ),
              () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                get(get($path, "from"), "stem"),
                get(get($path, "to"), "stem"),
              ]),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $roadDirectorNatalSeals = (truth($roadDirectorSeal)
      ? invoke($seals, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both(
                (get($row, "kind") == "透干"),
                () => invoke(<dynamic>["year", "month"], "includes", <dynamic>[get($row, "position")]),
              ),
              () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($row, "stem"), get($dayRow, "stem")]),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $roadDirectorReviewedSealSupport =
      (((truth($roadDirectorSeal) && truth((get($roadDirectorHurtSources, "length") == 2))) &&
          truth((get($roadDirectorNatalSeals, "length") == 2)))
      ? <String, dynamic>{
          "hurtSources": $roadDirectorHurtSources,
          "natalSeals": $roadDirectorNatalSeals,
          "movingSeal": $roadDirectorSeal,
        }
      : absent);
  dynamic $treatedKillers = (truth(get($monthWealth, "length"))
      ? invoke($killers, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $killer = arg(argv, 0);
            dynamic $combinations = invoke($killPairs, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pair = arg(argv, 0);
                return both(
                  both(
                    (get($killer, "kind") == "透干"),
                    () => (get(get($pair, "target"), "position") == get($killer, "position")),
                  ),
                  () => (get(get($pair, "target"), "stem") == get($killer, "stem")),
                );
              },
            ]);
            dynamic $controllers = invoke($output, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                  get($row, "stem"),
                  get($killer, "stem"),
                ]);
              },
            ]);
            return ((truth(get($combinations, "length")) || truth(get($controllers, "length")))
                ? <dynamic>[
                    <String, dynamic>{
                      "killer": $killer,
                      "combinations": $combinations,
                      "controllers": $controllers,
                      "wealth": $monthWealth,
                    },
                  ]
                : <dynamic>[]);
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $outputControlsTreatedKiller = invoke($movingContacts, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $link = arg(argv, 0);
      return both(
        both(
          both(
            invoke($leadingLuck, "includes", <dynamic>[get($link, "from")]),
            () => invoke(<dynamic>["食神", "伤官"], "includes", <dynamic>[get(get($link, "from"), "god")]),
          ),
          () => (get($link, "relation") == "克"),
        ),
        () => invoke($treatedKillers, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "killer") == get($link, "to"));
          },
        ]),
      );
    },
  ]);
  dynamic $killerControlPressure = invoke($treatedKillers, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $path = arg(argv, 0);
      return invoke(get($path, "controllers"), "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $controller = arg(argv, 0);
          dynamic $attacks = invoke(
            invoke($movingContacts, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $link = arg(argv, 0);
                return both(
                  both(
                    both(
                      invoke($leadingLuck, "includes", <dynamic>[get($link, "from")]),
                      () => invoke(<dynamic>["正印", "偏印"], "includes", <dynamic>[get(get($link, "from"), "god")]),
                    ),
                    () => (get($link, "relation") == "克"),
                  ),
                  () => (get($link, "to") == $controller),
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
          );
          dynamic $branchClashes = (truth((get($controller, "kind") == "支藏"))
              ? invoke(get($relations, "pairs"), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $pair = arg(argv, 0);
                    return both(
                      both(
                        (get($pair, "kind") == "六冲"),
                        () => invoke(get($pair, "members"), "includes", <dynamic>["decadal"]),
                      ),
                      () => invoke(get($pair, "members"), "includes", <dynamic>[get($controller, "position")]),
                    );
                  },
                ])
              : <dynamic>[]);
          return ((truth(get($attacks, "length")) || truth(get($branchClashes, "length")))
              ? <dynamic>[
                  <String, dynamic>{
                    "killer": get($path, "killer"),
                    "controller": $controller,
                    "attacks": $attacks,
                    "branchClashes": $branchClashes,
                  },
                ]
              : <dynamic>[]);
          return absent;
        },
      ]);
    },
  ]);
  dynamic $liBranchSeal = ((truth(callFn($matches, <dynamic>["li"])) && truth(($luckPillar == "甲午")))
      ? invoke($movingContacts, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return both(
              both(
                both((get($link, "from") == get($movingRows, keyOf(1))), () => (get($link, "relation") == "克")),
                () => (get(get($link, "to"), "god") == "食神"),
              ),
              () => invoke($treatedKillers, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return invoke(get($row, "controllers"), "includes", <dynamic>[get($link, "to")]);
                },
              ]),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $killerSealPairs = (truth(get($monthWealth, "length"))
      ? callFn($contact, <dynamic>[
          invoke($killers, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "kind") == "透干");
            },
          ]),
          invoke($seals, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "kind") == "透干");
            },
          ]),
        ])
      : <dynamic>[]);
  dynamic $movingOutputWealthKillerSeal = invoke($killerSealPairs, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      return invoke(
        invoke($movingContacts, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return both(
              both(
                both(
                  both(
                    both(
                      invoke($leadingLuck, "includes", <dynamic>[get($link, "from")]),
                      () => invoke(<dynamic>["食神", "伤官"], "includes", <dynamic>[get(get($link, "from"), "god")]),
                    ),
                    () => invoke($monthWealth, "includes", <dynamic>[get($link, "to")]),
                  ),
                  () => (get($link, "relation") == "生"),
                ),
                () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                  get(get($link, "to"), "stem"),
                  get(get($pair, "from"), "stem"),
                ]),
              ),
              () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                get(get($pair, "to"), "stem"),
                get($dayRow, "stem"),
              ]),
            );
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return <String, dynamic>{
              "output": get($link, "from"),
              "monthWealth": get($link, "to"),
              "killer": get($pair, "from"),
              "seal": get($pair, "to"),
              "day": $dayRow,
            };
          },
        ],
      );
    },
  ]);
  dynamic $killerFeedsSealLuck = (truth(get($killerSealPairs, "length"))
      ? invoke($natalMovingContacts, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return both(
              both(
                invoke($killerSealPairs, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $pair = arg(argv, 0);
                    return (get($pair, "from") == get($link, "from"));
                  },
                ]),
                () => (get($link, "relation") == "生"),
              ),
              () => invoke($supportsDay, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both((get($row, "moving") == get($link, "to")), () => (get($row, "relation") == "生"));
                },
              ]),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $wealthControlsKillerSeal = (truth(get($killerSealPairs, "length"))
      ? invoke(
          invoke($movingContacts, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return both(
                both(
                  invoke($movingWealth, "includes", <dynamic>[get($link, "from")]),
                  () => invoke($killerSealPairs, "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $pair = arg(argv, 0);
                      return (get($pair, "to") == get($link, "to"));
                    },
                  ]),
                ),
                () => (get($link, "relation") == "克"),
              );
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return <String, dynamic>{
                ...fields($link),
                "alsoCombines": both(
                  (get($link, "from") == get($movingRows, keyOf(0))),
                  () => invoke(get($base, "movingFivePairs"), "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $pair = arg(argv, 0);
                      return both(
                        both(
                          (!truth(get($pair, "targetIsDayMaster"))),
                          () => (get(get($pair, "target"), "position") == get(get($link, "to"), "position")),
                        ),
                        () => (get(get($pair, "target"), "stem") == get(get($link, "to"), "stem")),
                      );
                    },
                  ]),
                ),
              };
            },
          ],
        )
      : <dynamic>[]);
  dynamic $zhaoOfficerFeedsSeal =
      ((truth(callFn($matches, <dynamic>["zhao"])) &&
          truth(invoke(<dynamic>["甲申", "乙酉"], "includes", <dynamic>[$luckPillar])))
      ? invoke($movingContacts, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return both(
              both(
                both(
                  (get($link, "from") == get($movingRows, keyOf(0))),
                  () => invoke(<dynamic>["正官", "七杀"], "includes", <dynamic>[get(get($link, "from"), "god")]),
                ),
                () => invoke($killerSealPairs, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $pair = arg(argv, 0);
                    return (get($pair, "to") == get($link, "to"));
                  },
                ]),
              ),
              () => (get($link, "relation") == "生"),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $zhaoSealPairs = (truth(callFn($matches, <dynamic>["zhao"]))
      ? invoke($killerSealPairs, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return both(
              both(
                both(
                  both((get(get($pair, "from"), "stem") == "乙"), () => (get(get($pair, "to"), "position") == "month")),
                  () => (get(get($pair, "to"), "stem") == "丁"),
                ),
                () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                  get(get($pair, "from"), "stem"),
                  get(get($pair, "to"), "stem"),
                ]),
              ),
              () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                get(get($pair, "to"), "stem"),
                get($dayRow, "stem"),
              ]),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $zhaoGuiWeiSeal = ((truth(($luckPillar == "癸未")) && truth(get($zhaoSealPairs, "length")))
      ? invoke(invoke($movingRows, "slice", <dynamic>[2]), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both((get($row, "stem") == "丁"), () => (get($row, "god") == "偏印")),
              () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($row, "stem"), get($dayRow, "stem")]),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $zhaoRenWuCombinesSeal = ((truth(($luckPillar == "壬午")) && truth(get($zhaoSealPairs, "length")))
      ? invoke($wealthControlsKillerSeal, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return both(
              both((get($link, "from") == get($movingRows, keyOf(0))), () => get($link, "alsoCombines")),
              () => invoke($zhaoSealPairs, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $pair = arg(argv, 0);
                  return (get($pair, "to") == get($link, "to"));
                },
              ]),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $wealthLuckRoutes = invoke(
    <dynamic>[
      both(
        both(relation(get($monthOfficerLinks, "length"), ">", 0), () => relation(get($supportsDay, "length"), ">", 0)),
        () => "officer-support",
      ),
      both(
        both($convertedWealthBranchSeal, () => (!truth(get($convertedWealthBranchSeal, "officerPressure")))),
        () => "converted-wealth-branch-seal",
      ),
      both($wuChaoshuSealLuck, () => "wu-chaoshu-source-seal"),
      both($wuChaoshuLuLuck, () => "wu-chaoshu-source-lu"),
      both(
        either(
          relation(get($wealthFeedsOfficer, "length"), ">", 0),
          () => relation(get($monthWealthFeedsOfficerLuck, "length"), ">", 0),
        ),
        () => "officer-luck",
      ),
      both($concurrentWealthOfficer, () => "concurrent-wealth-officer"),
      both(maybeGet($zhaoPrefectLuck, "matchingOfficer"), () => "zhao-weak-wealth-officer-luck"),
      both(relation(get($sealProtectsOfficer, "length"), ">", 0), () => "seal-protects-officer"),
      both(
        invoke($natalOutputOfficerPaths, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return relation(get(get($path, "movingSeals"), "length"), ">", 0);
          },
        ]),
        () => "moving-seal-controls-natal-output",
      ),
      both(
        invoke($natalOutputOfficerPaths, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return relation(get(get($path, "controlledKillers"), "length"), ">", 0);
          },
        ]),
        () => "officer-output-controls-moving-killer",
      ),
      both(
        both(relation(get($monthFoodLinks, "length"), ">", 0), () => relation(get($supportsDay, "length"), ">", 0)),
        () => "food-support",
      ),
      both($foodSealSupportsDay, () => "food-seal-supports-day"),
      both(
        either(
          relation(get($foodLuckFeedsMonthWealth, "length"), ">", 0),
          () => relation(get($foodFeedsWealthLuck, "length"), ">", 0),
        ),
        () => "food-feeds-wealth",
      ),
      both($foodFeedsMonthAndMovingWealth, () => "food-feeds-month-and-moving-wealth"),
      both($foodLuckFeedsSameMonthWealth, () => "moving-food-feeds-same-month-wealth"),
      both($yangReviewedFoodWealth, () => "yang-reviewed-food-wealth"),
      both(relation(get($hurtLuckFeedsMonthFoodWealth, "length"), ">", 0), () => "hurt-feeds-food-wealth"),
      both(relation(get($foodWealthControlsKiller, "length"), ">", 0), () => "food-wealth-controls-killer"),
      both(relation(get($foodWealthInterference, "length"), ">", 0), () => "food-wealth-interference"),
      both(
        both(
          (!truth($wuFoodSeal)),
          () => invoke($monthFoodSealPaths, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $path = arg(argv, 0);
              return either(
                get(get($path, "incomingFood"), "length"),
                () => get(get($path, "incomingWealthFedByFood"), "length"),
              );
            },
          ]),
        ),
        () => "food-seal-wealth",
      ),
      both(
        both(
          both((!truth($pingjiangFoodSeal)), () => relation(get($monthFoodSealPaths, "length"), ">", 0)),
          () => relation(get($supportsDay, "length"), ">", 0),
        ),
        () => "food-seal-support",
      ),
      both(
        both(
          (!truth($pingjiangFoodSeal)),
          () => invoke($monthFoodSealPaths, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $path = arg(argv, 0);
              return either(
                get(get($path, "officerCombinations"), "length"),
                () => get(get($path, "killerFeedsSeal"), "length"),
              );
            },
          ]),
        ),
        () => "food-seal-authority",
      ),
      both(relation(get($wuWoodFeedsSeal, "length"), ">", 0), () => "wu-wood-feeds-seal"),
      both(relation(get($wuKillerFeedsSeal, "length"), ">", 0), () => "wu-killer-feeds-seal"),
      both(relation(get($pingjiangSourceWealth, "length"), ">", 0), () => "pingjiang-source-wealth"),
      both(
        both(
          both(
            $pingjiangFoodSealComparison,
            () => invoke(<dynamic>["戊申", "己酉", "庚戌", "辛亥"], "includes", <dynamic>[$luckPillar]),
          ),
          () => either(
            get(get($pingjiangFoodSealComparison, "monthWealthFeedsMovingAuthority"), "length"),
            () => get(get($pingjiangFoodSealComparison, "movingSealsSupportingDay"), "length"),
          ),
        ),
        () => "pingjiang-food-seal-comparison",
      ),
      both(
        either(
          relation(get($hurtingFeedsWealth, "length"), ">", 0),
          () => both(
            relation(get($monthHurtLinks, "length"), ">", 0),
            () => relation(get($supportsDay, "length"), ">", 0),
          ),
        ),
        () => "hurt-wealth-or-support",
      ),
      both(relation(get($hurtInterference, "length"), ">", 0), () => "hurt-wealth-interference"),
      both(relation(get($wangInterference, "length"), ">", 0), () => "wang-hurt-interference"),
      both(relation(get($wangReviewedWealth, "length"), ">", 0), () => "wang-reviewed-wealth"),
      both(relation(get($wangReviewedOutput, "length"), ">", 0), () => "wang-reviewed-output"),
      both($roadDirectorReviewedSealSupport, () => "road-director-reviewed-seal-support"),
      both(
        either(
          relation(get($outputControlsTreatedKiller, "length"), ">", 0),
          () => both(
            relation(get($treatedKillers, "length"), ">", 0),
            () => invoke($supportsDay, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "relation") == "同五行");
              },
            ]),
          ),
        ),
        () => "treated-killer-luck",
      ),
      both(
        invoke($killerControlPressure, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return either(
              invoke(get($path, "attacks"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "kind") == "运干");
                },
              ]),
              () => relation(get(get($path, "branchClashes"), "length"), ">", 0),
            );
          },
        ]),
        () => "treated-killer-counterpressure",
      ),
      both(relation(get($liBranchSeal, "length"), ">", 0), () => "li-branch-seal"),
      both(relation(get($killerFeedsSealLuck, "length"), ">", 0), () => "killer-feeds-seal-luck"),
      both(relation(get($wealthControlsKillerSeal, "length"), ">", 0), () => "wealth-controls-killer-seal"),
      both(
        relation(get($movingOutputWealthKillerSeal, "length"), ">", 0),
        () => "output-feeds-wealth-under-killer-seal",
      ),
      both(relation(get($zhaoOfficerFeedsSeal, "length"), ">", 0), () => "zhao-officer-feeds-seal"),
      both(relation(get($zhaoGuiWeiSeal, "length"), ">", 0), () => "zhao-gui-wei-seal"),
      both(relation(get($zhaoRenWuCombinesSeal, "length"), ">", 0), () => "zhao-ren-wu-combines-seal"),
    ],
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $route = arg(argv, 0);
        return (kindOf($route) == "string");
      },
    ],
  );
  dynamic $monthWealthLuck = ((truth(get($monthWealth, "length")) || truth($zhaoPrefectLuck))
      ? <String, dynamic>{
          "monthOfficerLinks": $monthOfficerLinks,
          "monthFoodLinks": $monthFoodLinks,
          "supportsDay": $supportsDay,
          "wealthFeedsOfficer": $wealthFeedsOfficer,
          "monthWealthFeedsOfficerLuck": $monthWealthFeedsOfficerLuck,
          "sealProtectsOfficer": $sealProtectsOfficer,
          "natalOutputOfficerPaths": $natalOutputOfficerPaths,
          "foodLuckFeedsMonthWealth": $foodLuckFeedsMonthWealth,
          "foodFeedsWealthLuck": $foodFeedsWealthLuck,
          "hurtLuckFeedsMonthFoodWealth": $hurtLuckFeedsMonthFoodWealth,
          "foodWealthControlsKiller": $foodWealthControlsKiller,
          "foodWealthInterference": $foodWealthInterference,
          "foodWealthNamedBalanced": $foodWealthNamedBalanced,
          "wuFoodSealSourceContrast": $wuFoodSealSourceContrast,
          "geOfficerComparison": $geOfficerComparison,
          "geYinWu": $geYinWu,
          "geStrongBodyWealth": $geStrongBodyWealth,
          "convertedWealthOfficer": $convertedWealthOfficer,
          "convertedWealthBranchSeal": $convertedWealthBranchSeal,
          "wuChaoshuNatalSupport": $wuChaoshuNatalSupport,
          "wuChaoshuSealLuck": $wuChaoshuSealLuck,
          "wuChaoshuLuLuck": $wuChaoshuLuLuck,
          "zhaoPrefectLuck": $zhaoPrefectLuck,
          "yangCounter": $yangCounter,
          "yangFoodSourceInterference": $yangFoodSourceInterference,
        }
      : absent);
  dynamic $wealthRemedyLuck = (truth(get($monthWealth, "length"))
      ? <String, dynamic>{
          "monthWealth": $monthWealth,
          "monthFoodSealPaths": $monthFoodSealPaths,
          "wuWoodFeedsSeal": $wuWoodFeedsSeal,
          "wuKillerFeedsSeal": $wuKillerFeedsSeal,
          "pingjiangFoodSealComparison": $pingjiangFoodSealComparison,
          "pingjiangSourceWealth": $pingjiangSourceWealth,
          "monthHurtLinks": $monthHurtLinks,
          "hurtingFeedsWealth": $hurtingFeedsWealth,
          "companionFeedsHurt": $companionFeedsHurt,
          "sealControlsHurt": $sealControlsHurt,
          "hurtInterference": $hurtInterference,
          "wangInterference": $wangInterference,
          "wangBranchRelations": $wangBranchRelations,
          "wangReviewedWealth": $wangReviewedWealth,
          "wangReviewedOutput": $wangReviewedOutput,
          "roadDirectorReviewedSealSupport": $roadDirectorReviewedSealSupport,
          "treatedKillers": $treatedKillers,
          "outputControlsTreatedKiller": $outputControlsTreatedKiller,
          "killerControlPressure": $killerControlPressure,
          "liBranchSeal": $liBranchSeal,
          "killerSealPairs": $killerSealPairs,
          "killerFeedsSealLuck": $killerFeedsSealLuck,
          "wealthControlsKillerSeal": $wealthControlsKillerSeal,
          "movingOutputWealthKillerSeal": $movingOutputWealthKillerSeal,
          "zhaoOfficerFeedsSeal": $zhaoOfficerFeedsSeal,
          "zhaoGuiWeiSeal": $zhaoGuiWeiSeal,
          "zhaoRenWuCombinesSeal": $zhaoRenWuCombinesSeal,
        }
      : absent);
  return <String, dynamic>{
    "profile": get(v109_bazi_zpqz_wealth_zpqzWealthPolicy, "profile"),
    "timeKnown": $timeKnown,
    "dayMaster": get($base, "dayMaster"),
    "natalPillars": get($base, "natalPillars"),
    "monthHiddenGods": get($base, "monthHiddenGods"),
    "monthWealthCandidate": get($base, "monthWealthCandidate"),
    "gods": get($base, "gods"),
    "foodPresent": callFn($present, <dynamic>[
      <dynamic>["食神"],
    ]),
    "foodExposed": callFn($exposed, <dynamic>[
      <dynamic>["食神"],
    ]),
    "hurtPresent": callFn($present, <dynamic>[
      <dynamic>["伤官"],
    ]),
    "sealsPresent": get($base, "sealsPresent"),
    "sealsExposed": get($base, "sealsExposed"),
    "officerPresent": callFn($present, <dynamic>[
      <dynamic>["正官"],
    ]),
    "killerPresent": callFn($present, <dynamic>[
      <dynamic>["七杀"],
    ]),
    "killerExposed": callFn($exposed, <dynamic>[
      <dynamic>["七杀"],
    ]),
    "wealthExposed": get($base, "wealthExposed"),
    "wealthOfficerContacts": callFn($contact, <dynamic>[$wealth, $officers]),
    "foodWealthContacts": callFn($contact, <dynamic>[$food, $wealth]),
    "hurtWealthContacts": callFn($contact, <dynamic>[$hurt, $wealth]),
    "companionOutputContacts": $companionOutputContacts,
    "outputKillerContacts": callFn($contact, <dynamic>[$output, $killers]),
    "sealOutputContacts": get($base, "sealOutputContacts"),
    "wealthSealContacts": get($base, "wealthSealContacts"),
    "killerSealContacts": callFn($contact, <dynamic>[$killers, $seals]),
    "foodSealPairs": $foodSealPairs,
    "sealDayMasterContacts": callFn($contact, <dynamic>[
      $seals,
      <dynamic>[$dayRow],
    ]),
    "roots": get($base, "roots"),
    "natalFivePairs": get($order, "natalFivePairs"),
    "killPairs": $killPairs,
    "killerTreatmentCandidate": callFn($seen, <dynamic>[
      either(
        relation(get($killPairs, "length"), ">", 0),
        () => both(relation(get($output, "length"), ">", 0), () => relation(get($killers, "length"), ">", 0)),
      ),
    ]),
    "movingRows": $movingRows,
    "movingContacts": $movingContacts,
    "natalMovingContacts": $natalMovingContacts,
    "movingFivePairs": get($base, "movingFivePairs"),
    "branchGroups": $branchGroups,
    "wealthLuckRoutes": $wealthLuckRoutes,
    "monthWealthLuck": $monthWealthLuck,
    "foodWealthNamedBalanced": $foodWealthNamedBalanced,
    "wuFoodSealSourceExcludesFoodRule": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[$wuFoodSealSourceContrast]),
    ]),
    "geSourceStrongBodyWealth": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[$geStrongBodyWealth]),
    ]),
    "sourceWealthTooStrongForLightRoute": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[
        either(either($geStrongBodyWealth, () => $convertedWealthOfficer), () => $wuChaoshuNatalSupport),
      ]),
    ]),
    "yangFoodSourceExcludesBenefit": (truth($timeKnown)
        ? callFn(booleanFn, <dynamic>[$yangFoodSourceInterference])
        : absent),
    "wealthRemedyLuck": $wealthRemedyLuck,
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
    "printedCases": $printedCases,
    "natalPillarSequence": (truth($timeKnown)
        ? invoke(
            invoke($native, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "pillar");
              },
            ]),
            "join",
            <dynamic>[""],
          )
        : absent),
    "sourceVariants": v109_bazi_zpqz_wealth_zpqzWealthVariants,
    "luckPillar": $luckPillar,
    "luckTenGod": get($base, "luckTenGod"),
    "luckBranchMainQiGod": get($base, "luckBranchMainQiGod"),
    "strengthVerified": false,
    "transformationVerified": false,
    "protectionVerified": false,
    "climateVerified": false,
  };
  return absent;
}
