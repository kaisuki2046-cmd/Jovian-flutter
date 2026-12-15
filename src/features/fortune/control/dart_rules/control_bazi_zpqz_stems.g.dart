// GENERATED from src/features/fortune/control/bazi-zpqz-stems.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v100_bazi_zpqz_stems_layers = <dynamic>["year", "month", "day", "hour"];
dynamic v100_bazi_zpqz_stems_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v100_bazi_zpqz_stems_fivePairs = <dynamic>["甲己", "乙庚", "丙辛", "丁壬", "戊癸"];
dynamic v100_bazi_zpqz_stems_elements = <dynamic>["木", "火", "土", "金", "水"];
dynamic v100_bazi_zpqz_stems_wealth = <dynamic>["正财", "偏财"];
dynamic v100_bazi_zpqz_stems_seals = <dynamic>["正印", "偏印"];
dynamic v100_bazi_zpqz_stems_unique = (dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  return <dynamic>[
    ...valuesOf(construct(setFn, <dynamic>[$values])),
  ];
};
dynamic v100_bazi_zpqz_stems_combines = (dynamic self, List argv) {
  dynamic $a = arg(argv, 0);
  dynamic $b = arg(argv, 1);
  return invoke(v100_bazi_zpqz_stems_fivePairs, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      return either(($pair == plus($a, $b)), () => ($pair == plus($b, $a)));
    },
  ]);
};
dynamic v100_bazi_zpqz_stems_controls = (dynamic self, List argv) {
  dynamic $a = arg(argv, 0);
  dynamic $b = arg(argv, 1);
  return both(
    relation(invoke(v100_bazi_zpqz_stems_elements, "indexOf", <dynamic>[$a]), ">=", 0),
    () =>
        (remainder(plus(invoke(v100_bazi_zpqz_stems_elements, "indexOf", <dynamic>[$a]), 2), 5) ==
        invoke(v100_bazi_zpqz_stems_elements, "indexOf", <dynamic>[$b])),
  );
};
dynamic v100_bazi_zpqz_stems_zpqzStemPolicy = <String, dynamic>{
  "profile": "zpqz-stem-order-targets-atomic-v1",
  "scope": "same-natal-candidate-and-verified-luck-stage",
  "order": "natal-year-month-day-hour; moving-stem-has-no-invented-fifth-column",
  "targets": "explicit-exposed-stem-and-its-ten-god; day-master-contact-separate",
  "pairing": "five-combination-geometry-not-successful-removal-or-transformation",
  "roots": "same-element-hidden-qi-not-effective-strength",
};
dynamic v100_bazi_zpqz_stems_zpqzPrintedStemCases = <dynamic>[
  <String, dynamic>{
    "id": "zeng-wealth-seal",
    "pillars": <dynamic>["乙未", "甲申", "丙申", "庚寅"],
  },
  <String, dynamic>{
    "id": "yi-ji-adjacent",
    "pillars": <dynamic>["乙未", "己卯", "庚寅", "辛巳"],
  },
  <String, dynamic>{
    "id": "li-robbery-kill",
    "pillars": <dynamic>["庚寅", "乙酉", "甲子", "戊辰"],
  },
  <String, dynamic>{
    "id": "jia-ji-ding-between",
    "pillars": <dynamic>["甲子", "丁卯", "己亥", "戊辰"],
  },
  <String, dynamic>{
    "id": "wu-gui-yi-between",
    "pillars": <dynamic>["癸巳", "壬戌", "乙巳", "戊寅"],
  },
];
dynamic v100_bazi_zpqz_stems_baziZpqzStemOrder(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $timeKnown = arg(argv, 1);
  dynamic $luckPillar = arg(argv, 2);
  dynamic $annualPillar = arg(argv, 3);
  dynamic $native = invoke(v100_bazi_zpqz_stems_layers, "flatMap", <dynamic>[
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
  dynamic $luck = <String, dynamic>{
    "position": "decadal",
    ...fields(
      callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$luckPillar, get(get($natal, "day"), keyOf(0))]),
    ),
  };
  dynamic $dayYang =
      (remainder(invoke(v100_bazi_zpqz_stems_stems, "indexOf", <dynamic>[get(get($natal, "day"), keyOf(0))]), 2) == 0);
  dynamic $month = invoke($native, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "position") == "month");
    },
  ]);
  dynamic $exposed = invoke($native, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "position") != "day");
    },
  ]);
  dynamic $witness = (dynamic self, List argv) {
    dynamic $row = arg(argv, 0);
    return <String, dynamic>{
      "position": get($row, "position"),
      "pillar": get($row, "pillar"),
      "stem": get($row, "stem"),
      "branch": get($row, "branch"),
      "tenGod": get($row, "tenGod"),
      "element": get($row, "stemElement"),
    };
  };
  dynamic $pairGeometry = (dynamic self, List argv) {
    dynamic $first = arg(argv, 0);
    dynamic $second = arg(argv, 1);
    dynamic $left = invoke(mathClass, "min", <dynamic>[get($first, "index"), get($second, "index")]);
    dynamic $right = invoke(mathClass, "max", <dynamic>[get($first, "index"), get($second, "index")]);
    dynamic $between = invoke(
      invoke($native, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both(relation($left, "<", get($row, "index")), () => relation(get($row, "index"), "<", $right));
        },
      ]),
      "map",
      <dynamic>[$witness],
    );
    return <String, dynamic>{
      "first": callFn($witness, <dynamic>[$first]),
      "second": callFn($witness, <dynamic>[$second]),
      "distance": ($right - $left),
      "adjacent": (($right - $left) == 1),
      "between": $between,
      "involvesDayMaster": either((get($first, "position") == "day"), () => (get($second, "position") == "day")),
    };
    return absent;
  };
  dynamic $natalFivePairs = invoke($native, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $first = arg(argv, 0);
      dynamic $i = arg(argv, 1);
      return invoke(
        invoke(invoke($native, "slice", <dynamic>[plus($i, 1)]), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $second = arg(argv, 0);
            return callFn(v100_bazi_zpqz_stems_combines, <dynamic>[get($first, "stem"), get($second, "stem")]);
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $second = arg(argv, 0);
            return callFn($pairGeometry, <dynamic>[$first, $second]);
          },
        ],
      );
    },
  ]);
  dynamic $wealthSealPairs = invoke($exposed, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $first = arg(argv, 0);
      dynamic $i = arg(argv, 1);
      return invoke(
        invoke(invoke($exposed, "slice", <dynamic>[plus($i, 1)]), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $second = arg(argv, 0);
            return either(
              both(
                invoke(v100_bazi_zpqz_stems_wealth, "includes", <dynamic>[get($first, "tenGod")]),
                () => invoke(v100_bazi_zpqz_stems_seals, "includes", <dynamic>[get($second, "tenGod")]),
              ),
              () => both(
                invoke(v100_bazi_zpqz_stems_seals, "includes", <dynamic>[get($first, "tenGod")]),
                () => invoke(v100_bazi_zpqz_stems_wealth, "includes", <dynamic>[get($second, "tenGod")]),
              ),
            );
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $second = arg(argv, 0);
            return <String, dynamic>{
              ...fields(callFn($pairGeometry, <dynamic>[$first, $second])),
              "wealth": callFn($witness, <dynamic>[
                (truth(invoke(v100_bazi_zpqz_stems_wealth, "includes", <dynamic>[get($first, "tenGod")]))
                    ? $first
                    : $second),
              ]),
              "seal": callFn($witness, <dynamic>[
                (truth(invoke(v100_bazi_zpqz_stems_seals, "includes", <dynamic>[get($first, "tenGod")]))
                    ? $first
                    : $second),
              ]),
            };
          },
        ],
      );
    },
  ]);
  dynamic $movingFivePairs = invoke(
    invoke($native, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $target = arg(argv, 0);
        return callFn(v100_bazi_zpqz_stems_combines, <dynamic>[get($luck, "stem"), get($target, "stem")]);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $target = arg(argv, 0);
        return <String, dynamic>{
          "moving": callFn($witness, <dynamic>[$luck]),
          "target": callFn($witness, <dynamic>[$target]),
          "targetIsDayMaster": (get($target, "position") == "day"),
          "natalOrderKnownOnly": true,
          "nativeSameAsMoving": invoke(
            invoke($native, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "stem") == get($luck, "stem"));
              },
            ]),
            "map",
            <dynamic>[$witness],
          ),
          "nativeSameAsTarget": invoke(
            invoke($native, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  (get($row, "position") != get($target, "position")),
                  () => (get($row, "stem") == get($target, "stem")),
                );
              },
            ]),
            "map",
            <dynamic>[$witness],
          ),
          "natalOtherFiveContacts": invoke(
            invoke($native, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  (get($row, "position") != get($target, "position")),
                  () => callFn(v100_bazi_zpqz_stems_combines, <dynamic>[get($row, "stem"), get($target, "stem")]),
                );
              },
            ]),
            "map",
            <dynamic>[$witness],
          ),
        };
      },
    ],
  );
  dynamic $soleMovingPair =
      ((truth((get($movingFivePairs, "length") == 1)) &&
          !truth(get(get(get($movingFivePairs, keyOf(0)), "natalOtherFiveContacts"), "length")))
      ? get($movingFivePairs, keyOf(0))
      : absent);
  dynamic $haiRen =
      (((truth($timeKnown) && truth((get($month, "branch") == "亥"))) &&
          truth(invoke(<dynamic>["丙", "丁"], "includes", <dynamic>[get(get($natal, "day"), keyOf(0))])))
      ? invoke(get($month, "hiddenStems"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "stem") == "壬");
          },
        ])
      : absent);
  dynamic $exposedRen = (truth($haiRen)
      ? invoke(
          invoke($exposed, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "stem") == get($haiRen, "stem"));
            },
          ]),
          "map",
          <dynamic>[$witness],
        )
      : <dynamic>[]);
  dynamic $renCombinations = invoke($movingFivePairs, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke($exposedRen, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $ren = arg(argv, 0);
          return (get($ren, "position") == get(get($row, "target"), "position"));
        },
      ]);
    },
  ]);
  dynamic $hurtOfficerLinks = (truth((maybeGet($haiRen, "tenGod") == "正官"))
      ? invoke($exposed, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $hurt = arg(argv, 0);
            if ((truth((get($hurt, "stem") != "戊")) || truth((get($hurt, "tenGod") != "伤官")))) {
              return <dynamic>[];
            }
            dynamic $movingJoin = invoke($movingFivePairs, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pair = arg(argv, 0);
                return (get(get($pair, "target"), "position") == get($hurt, "position"));
              },
            ]);
            return invoke(
              invoke($exposedRen, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $ren = arg(argv, 0);
                  return callFn(v100_bazi_zpqz_stems_controls, <dynamic>[
                    get($hurt, "stemElement"),
                    get($ren, "element"),
                  ]);
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $officer = arg(argv, 0);
                  return <String, dynamic>{
                    "hurt": callFn($witness, <dynamic>[$hurt]),
                    "officer": $officer,
                    "movingCombinesHurt": callFn(booleanFn, <dynamic>[$movingJoin]),
                    "natalHurtPartners": maybeGet($movingJoin, "natalOtherFiveContacts"),
                  };
                },
              ],
            );
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $haiStemRoute = "none";
  if ((truth(get($exposedRen, "length")) && truth($haiRen))) {
    if (truth((get($luck, "stem") == "丙"))) {
      ($haiStemRoute = (truth((get($haiRen, "tenGod") == "七杀")) ? "bing-companion" : "ding-robbery"));
    } else {
      if ((truth((get($luck, "stem") == "丁")) && truth(get($renCombinations, "length")))) {
        ($haiStemRoute = (truth((get($haiRen, "tenGod") == "七杀")) ? "bing-joins-killer" : "ding-joins-officer"));
      } else {
        if ((truth((get($luck, "stem") == "壬")) && truth(get($hurtOfficerLinks, "length")))) {
          ($haiStemRoute = "ren-repeats-officer-under-hurt");
        } else {
          if ((truth((get($luck, "stem") == "癸")) &&
              truth(
                invoke($hurtOfficerLinks, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return get($row, "movingCombinesHurt");
                  },
                ]),
              ))) {
            ($haiStemRoute = "gui-joins-hurting");
          }
        }
      }
    }
  }
  dynamic $haiStemComparison = ((truth(($haiStemRoute != "none")) && truth($haiRen))
      ? <String, dynamic>{
          "route": $haiStemRoute,
          "monthRen": <String, dynamic>{
            "pillar": get($month, "pillar"),
            "stem": get($haiRen, "stem"),
            "tenGod": get($haiRen, "tenGod"),
          },
          "exposedRen": $exposedRen,
          "moving": callFn($witness, <dynamic>[$luck]),
          "renCombinations": invoke($renCombinations, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return <String, dynamic>{
                "target": get($row, "target"),
                "natalCombinations": invoke($natalFivePairs, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $pair = arg(argv, 0);
                    return invoke(
                      <dynamic>[get(get($pair, "first"), "position"), get(get($pair, "second"), "position")],
                      "includes",
                      <dynamic>[get(get($row, "target"), "position")],
                    );
                  },
                ]),
              };
            },
          ]),
          "hurtOfficerLinks": $hurtOfficerLinks,
        }
      : absent);
  dynamic $monthSeals = invoke(get($month, "hiddenStems"), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      dynamic $index = arg(argv, 1);
      return (truth(invoke(v100_bazi_zpqz_stems_seals, "includes", <dynamic>[get($row, "tenGod")]))
          ? <dynamic>[
              <String, dynamic>{
                ...fields(callFn($witness, <dynamic>[$month])),
                "stem": get($row, "stem"),
                "tenGod": get($row, "tenGod"),
                "element": get($row, "element"),
                "hiddenOrder": plus($index, 1),
                "mainQi": ($index == 0),
                "exposedSeats": invoke(
                  invoke($exposed, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $stem = arg(argv, 0);
                      return (get($stem, "stem") == get($row, "stem"));
                    },
                  ]),
                  "map",
                  <dynamic>[$witness],
                ),
              },
            ]
          : <dynamic>[]);
    },
  ]);
  dynamic $primaryMonthStem = get(get($month, "hiddenStems"), keyOf(0));
  dynamic $monthPrimary = <String, dynamic>{
    "stem": get($primaryMonthStem, "stem"),
    "tenGod": get($primaryMonthStem, "tenGod"),
    "exposedSeats": invoke(
      invoke($exposed, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "stem") == get($primaryMonthStem, "stem"));
        },
      ]),
      "map",
      <dynamic>[$witness],
    ),
  };
  dynamic $woodMeeting =
      ((((truth($timeKnown) && truth((get(get($natal, "day"), keyOf(0)) == "丁"))) &&
              truth((get($month, "branch") == "亥"))) &&
          truth(relation(get($monthSeals, "length"), ">", 0)))
      ? invoke(
          <dynamic>[...valuesOf("亥卯未")],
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
                      return (get($row, "branch") == $branch);
                    },
                  ]),
                  "map",
                  <dynamic>[$witness],
                ),
              };
            },
          ],
        )
      : absent);
  dynamic $sealOfficerJoins = (truth($timeKnown)
      ? invoke($movingFivePairs, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            if ((truth(get($pair, "targetIsDayMaster")) || truth((get(get($pair, "target"), "tenGod") != "正官")))) {
              return <dynamic>[];
            }
            dynamic $seals = invoke(
              invoke($monthSeals, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $seal = arg(argv, 0);
                  return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                    get(get($pair, "target"), "stem"),
                    get($seal, "stem"),
                  ]);
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $seal = arg(argv, 0);
                  return <String, dynamic>{
                    ...fields($seal),
                    "supportLevel": (truth(get($seal, "mainQi"))
                        ? "primary-seal"
                        : (truth(get(get($seal, "exposedSeats"), "length"))
                              ? "residual-seal-exposed"
                              : "residual-seal-only")),
                  };
                },
              ],
            );
            if (!truth(get($seals, "length"))) {
              return <dynamic>[];
            }
            dynamic $example =
                ((((truth((get(get($natal, "day"), keyOf(0)) == "甲")) && truth((get($month, "branch") == "子"))) &&
                        truth((get(get($pair, "target"), "stem") == "辛"))) &&
                    truth((get($luck, "stem") == "丙")))
                ? "jia-zi-bing"
                : ((((truth((get(get($natal, "day"), keyOf(0)) == "丙")) && truth((get($month, "branch") == "卯"))) &&
                              truth((get(get($pair, "target"), "stem") == "癸"))) &&
                          truth((get($luck, "stem") == "戊")))
                      ? "bing-mao-wu"
                      : absent));
            dynamic $officerRoots = invoke(
              <dynamic>[...valuesOf($native), $luck],
              "flatMap",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return invoke(get($row, "hiddenStems"), "flatMap", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $hidden = arg(argv, 0);
                      dynamic $index = arg(argv, 1);
                      return (truth((get($hidden, "element") == get(get($pair, "target"), "element")))
                          ? <dynamic>[
                              <String, dynamic>{
                                ...fields(callFn($witness, <dynamic>[$row])),
                                "stem": get($hidden, "stem"),
                                "tenGod": get($hidden, "tenGod"),
                                "element": get($hidden, "element"),
                                "exactStem": (get($hidden, "stem") == get(get($pair, "target"), "stem")),
                                "hiddenOrder": plus($index, 1),
                              },
                            ]
                          : <dynamic>[]);
                    },
                  ]);
                },
              ],
            );
            dynamic $otherExposedAuthorities = invoke(
              invoke($exposed, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both(
                    (get($row, "position") != get(get($pair, "target"), "position")),
                    () => either((get($row, "tenGod") == "正官"), () => (get($row, "tenGod") == "七杀")),
                  );
                },
              ]),
              "map",
              <dynamic>[$witness],
            );
            return <dynamic>[
              <String, dynamic>{
                "moving": get($pair, "moving"),
                "officer": get($pair, "target"),
                "monthSeals": $seals,
                "monthPrimary": $monthPrimary,
                "woodMeeting": $woodMeeting,
                "example": $example,
                "officerRoots": $officerRoots,
                "otherExposedAuthorities": $otherExposedAuthorities,
              },
            ];
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $sealOfficerJoinMonthRoutes = (truth($timeKnown)
      ? <dynamic>[
          ...valuesOf(
            construct(setFn, <dynamic>[
              invoke($sealOfficerJoins, "flatMap", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $join = arg(argv, 0);
                  return invoke(get($join, "monthSeals"), "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $seal = arg(argv, 0);
                      return get($seal, "supportLevel");
                    },
                  ]);
                },
              ]),
            ]),
          ),
        ]
      : absent);
  dynamic $sealOfficerSourceRetained = (truth($timeKnown)
      ? both(
          both(
            both((get(get($natal, "day"), keyOf(0)) == "乙"), () => (get($month, "stem") == "乙")),
            () => (get($luck, "stem") == "乙"),
          ),
          () => invoke($sealOfficerJoins, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $join = arg(argv, 0);
              return both(
                (get(get($join, "officer"), "stem") == "庚"),
                () => invoke(get($join, "monthSeals"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $seal = arg(argv, 0);
                    return get($seal, "mainQi");
                  },
                ]),
              );
            },
          ]),
        )
      : absent);
  dynamic $sealOfficerPrimaryJoin = (truth($soleMovingPair)
      ? invoke($sealOfficerJoins, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $join = arg(argv, 0);
            return invoke(get($join, "monthSeals"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $seal = arg(argv, 0);
                return get($seal, "mainQi");
              },
            ]);
          },
        ])
      : absent);
  dynamic $sealOfficerPrimaryExample = maybeGet($sealOfficerPrimaryJoin, "example");
  dynamic $unrootedOfficerJoin = both(
    both($sealOfficerPrimaryJoin, () => (!truth(get(get($sealOfficerPrimaryJoin, "officerRoots"), "length")))),
    () => (!truth(get(get($sealOfficerPrimaryJoin, "otherExposedAuthorities"), "length"))),
  );
  dynamic $sealOfficerNoRootExample = (truth($unrootedOfficerJoin) ? $sealOfficerPrimaryExample : absent);
  dynamic $sealOfficerSourceUnrootedJoin = (truth($timeKnown)
      ? callFn(booleanFn, <dynamic>[both($unrootedOfficerJoin, () => (!truth($sealOfficerPrimaryExample)))])
      : absent);
  dynamic $exposedMonthQi = invoke(get($month, "hiddenStems"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke($exposed, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $seat = arg(argv, 0);
          return (get($seat, "stem") == get($row, "stem"));
        },
      ]);
    },
  ]);
  dynamic $soleOfficerJoin = (truth($soleMovingPair) ? get($sealOfficerJoins, keyOf(0)) : absent);
  dynamic $singleResidualSeal =
      (((((truth($soleOfficerJoin) && !truth(get(get($soleOfficerJoin, "officerRoots"), "length"))) &&
                  !truth(get(get($soleOfficerJoin, "otherExposedAuthorities"), "length"))) &&
              truth(invoke("辰戌丑未", "includes", <dynamic>[get($month, "branch")]))) &&
          truth((get($exposedMonthQi, "length") == 1)))
      ? invoke(get($soleOfficerJoin, "monthSeals"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $seal = arg(argv, 0);
            return both(
              (get($seal, "supportLevel") == "residual-seal-exposed"),
              () => (get($seal, "stem") == get(get($exposedMonthQi, keyOf(0)), "stem")),
            );
          },
        ])
      : absent);
  dynamic $residualMonthInteractions = ((truth($singleResidualSeal) && truth($annualPillar))
      ? callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
          <dynamic>[
            ...valuesOf(
              invoke($native, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return <String, dynamic>{"id": get($row, "position"), "pillar": get($row, "pillar")};
                },
              ]),
            ),
            <String, dynamic>{"id": "decadal", "pillar": get($luck, "pillar")},
            <String, dynamic>{"id": "annual", "pillar": $annualPillar},
          ],
        ])
      : absent);
  dynamic $sealOfficerSingleResidual =
      (((truth($soleOfficerJoin) && truth($singleResidualSeal)) && truth($residualMonthInteractions))
      ? <String, dynamic>{
          "seal": $singleResidualSeal,
          "officer": get($soleOfficerJoin, "officer"),
          "moving": get($soleOfficerJoin, "moving"),
          "monthPairs": invoke(get($residualMonthInteractions, "pairs"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return both(
                invoke(get($pair, "members"), "includes", <dynamic>["month"]),
                () => either((get($pair, "kind") == "六冲"), () => (get($pair, "kind") == "六合")),
              );
            },
          ]),
          "monthGroups": invoke(get($residualMonthInteractions, "groups"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $group = arg(argv, 0);
              return both(
                (get($group, "kind") != "三刑"),
                () => invoke(get($group, "byBranch"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $positions = arg(argv, 0);
                    return invoke($positions, "includes", <dynamic>["month"]);
                  },
                ]),
              );
            },
          ]),
        }
      : absent);
  dynamic $sealOfficerSingleResidualJoin = ((truth($timeKnown) && truth($annualPillar))
      ? callFn(booleanFn, <dynamic>[
          both(
            both(
              $sealOfficerSingleResidual,
              () => (!truth(get(get($sealOfficerSingleResidual, "monthPairs"), "length"))),
            ),
            () => (!truth(get(get($sealOfficerSingleResidual, "monthGroups"), "length"))),
          ),
        ])
      : absent);
  dynamic $yearWuJoin =
      (((((truth($timeKnown) && truth((get(get($natal, "day"), keyOf(0)) == "甲"))) &&
                  truth((get($natal, "year") == "戊辰"))) &&
              truth((get($month, "pillar") == "辛酉"))) &&
          truth((get($luck, "stem") == "癸")))
      ? invoke($movingFivePairs, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return both(
              (get(get($pair, "target"), "position") == "year"),
              () => (get(get($pair, "target"), "tenGod") == "偏财"),
            );
          },
        ])
      : absent);
  dynamic $guiWithYearWu =
      (((truth($yearWuJoin) &&
              truth(
                callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                  get(get($yearWuJoin, "target"), "stem"),
                  get($month, "stem"),
                ]),
              )) &&
          truth(callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($month, "stem"), get($luck, "stem")])))
      ? <String, dynamic>{
          "wealth": get($yearWuJoin, "target"),
          "officer": callFn($witness, <dynamic>[$month]),
          "seal": get($yearWuJoin, "moving"),
          "nativeExposedGui": invoke(
            invoke($exposed, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "stem") == "癸");
              },
            ]),
            "map",
            <dynamic>[$witness],
          ),
          "waterRoots": invoke(
            <dynamic>[...valuesOf($native), $luck],
            "flatMap",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return invoke(get($row, "hiddenStems"), "flatMap", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $hidden = arg(argv, 0);
                    dynamic $index = arg(argv, 1);
                    return (truth((get($hidden, "element") == "水"))
                        ? <dynamic>[
                            <String, dynamic>{
                              ...fields(callFn($witness, <dynamic>[$row])),
                              "stem": get($hidden, "stem"),
                              "tenGod": get($hidden, "tenGod"),
                              "element": get($hidden, "element"),
                              "exactStem": (get($hidden, "stem") == "癸"),
                              "role": (truth((get($row, "branch") == "辰"))
                                  ? "水库"
                                  : (truth((get($row, "branch") == "丑"))
                                        ? "水余气"
                                        : (truth(($index == 0)) ? "本气" : "其他藏气"))),
                            },
                          ]
                        : <dynamic>[]);
                  },
                ]);
              },
            ],
          ),
        }
      : absent);
  dynamic $guiOwnLuckWaterRoots = maybeInvoke(maybeGet($guiWithYearWu, "waterRoots"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $root = arg(argv, 0);
      return (get($root, "position") == "decadal");
    },
  ]);
  dynamic $guiOwnLuckWaterRoot = (truth(($guiOwnLuckWaterRoots == absent))
      ? absent
      : (truth(
              invoke($guiOwnLuckWaterRoots, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $root = arg(argv, 0);
                  return get($root, "exactStem");
                },
              ]),
            )
            ? "exact-stem"
            : (truth(get($guiOwnLuckWaterRoots, "length")) ? "same-element" : "absent")));
  dynamic $guiJoinsHurt = ($haiStemRoute == "gui-joins-hurting");
  dynamic $guiRootRelations = ((truth($guiWithYearWu) || truth($guiJoinsHurt))
      ? callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
          invoke(
            <dynamic>[...valuesOf($native), $luck],
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return <String, dynamic>{"id": get($row, "position"), "pillar": get($row, "pillar")};
              },
            ],
          ),
        ])
      : absent);
  dynamic $guiWaterRootClashes = ((truth($guiRootRelations) && truth($guiWithYearWu))
      ? invoke(
          invoke(get($guiRootRelations, "pairs"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return both(
                (get($pair, "kind") == "六冲"),
                () => invoke(get($pair, "members"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $position = arg(argv, 0);
                    return invoke(get($guiWithYearWu, "waterRoots"), "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $root = arg(argv, 0);
                        return (get($root, "position") == $position);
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
              dynamic $pair = arg(argv, 0);
              return invoke(get($pair, "members"), "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $position = arg(argv, 0);
                  return callFn($witness, <dynamic>[
                    (truth(($position == "decadal"))
                        ? $luck
                        : invoke($native, "find", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $row = arg(argv, 0);
                              return (get($row, "position") == $position);
                            },
                          ])),
                  ]);
                },
              ]);
            },
          ],
        )
      : <dynamic>[]);
  dynamic $guiOnlySourceLightRoots = (truth($guiWithYearWu)
      ? both(
          both(
            both((get($luck, "pillar") == "癸丑"), () => ($soleMovingPair == $yearWuJoin)),
            () => (get(get($guiWithYearWu, "waterRoots"), "length") == 2),
          ),
          () => invoke(get($guiWithYearWu, "waterRoots"), "every", <dynamic>[
            (dynamic self, List argv) {
              dynamic $root = arg(argv, 0);
              return both(
                get($root, "exactStem"),
                () => either(
                  both((get($root, "position") == "year"), () => (get($root, "role") == "水库")),
                  () => both((get($root, "position") == "decadal"), () => (get($root, "role") == "水余气")),
                ),
              );
            },
          ]),
        )
      : absent);
  dynamic $guiUnopposedLightRoots = (truth($guiWithYearWu)
      ? both(($guiOnlySourceLightRoots == true), () => (!truth(get($guiWaterRootClashes, "length"))))
      : absent);
  dynamic $guiAllLightRootsClashed = (truth($guiWithYearWu)
      ? both(
          ($guiOnlySourceLightRoots == true),
          () => invoke(
            <dynamic>[
              <dynamic>["year", "day"],
              <dynamic>["decadal", "hour"],
            ],
            "every",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $positions = arg(argv, 0);
                return invoke($guiWaterRootClashes, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $pair = arg(argv, 0);
                    return invoke($positions, "every", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $position = arg(argv, 0);
                        return invoke($pair, "some", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $column = arg(argv, 0);
                            return (get($column, "position") == $position);
                          },
                        ]);
                      },
                    ]);
                  },
                ]);
              },
            ],
          ),
        )
      : absent);
  dynamic $guiZiLuRoots = ((truth($guiRootRelations) && truth($guiWithYearWu))
      ? invoke(
          invoke(get($guiWithYearWu, "waterRoots"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $root = arg(argv, 0);
              return both(
                both((get($root, "branch") == "子"), () => get($root, "exactStem")),
                () => (get($root, "role") == "本气"),
              );
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $root = arg(argv, 0);
              return <String, dynamic>{
                "root": $root,
                "relations": invoke(get($guiRootRelations, "pairs"), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $pair = arg(argv, 0);
                    return both(
                      invoke(<dynamic>["六合", "六冲", "六害", "六破", "相刑"], "includes", <dynamic>[get($pair, "kind")]),
                      () => invoke(get($pair, "members"), "includes", <dynamic>[get($root, "position")]),
                    );
                  },
                ]),
              };
            },
          ],
        )
      : <dynamic>[]);
  dynamic $guiNorthGroup = maybeInvoke(maybeGet($guiRootRelations, "groups"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $group = arg(argv, 0);
      return both((get($group, "kind") == "三会"), () => (get($group, "values") == "亥子丑"));
    },
  ]);
  dynamic $guiNorthernWaterAssembly = ((truth($guiNorthGroup) && truth($guiWithYearWu))
      ? invoke(invoke(get($guiNorthGroup, "byBranch"), "flat", <dynamic>[]), "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $position = arg(argv, 0);
            return invoke(get($guiWithYearWu, "waterRoots"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $root = arg(argv, 0);
                return (get($root, "position") == $position);
              },
            ]);
          },
        ])
      : absent);
  dynamic $guiTrine = maybeInvoke(maybeGet($guiRootRelations, "groups"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $group = arg(argv, 0);
      return both((get($group, "kind") == "三合"), () => (get($group, "values") == "申子辰"));
    },
  ]);
  dynamic $guiShenZiChenAssembly = ((truth($guiTrine) && truth($guiWithYearWu))
      ? invoke(invoke(get($guiTrine, "byBranch"), "flat", <dynamic>[]), "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $position = arg(argv, 0);
            return invoke(get($guiWithYearWu, "waterRoots"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $root = arg(argv, 0);
                return (get($root, "position") == $position);
              },
            ]);
          },
        ])
      : absent);
  dynamic $haiGuiMetalSources = (truth($guiJoinsHurt)
      ? invoke(
          invoke($native, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return either(
                (get($row, "stemElement") == "金"),
                () => (maybeGet(get(get($row, "hiddenStems"), keyOf(0)), "element") == "金"),
              );
            },
          ]),
          "map",
          <dynamic>[$witness],
        )
      : <dynamic>[]);
  dynamic $haiGuiColdWaterOpposition =
      (((((truth($guiJoinsHurt) && truth($guiNorthGroup)) && truth(get($haiGuiMetalSources, "length"))) &&
              !truth(
                invoke($exposed, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "stemElement") == "火");
                  },
                ]),
              )) &&
          !truth(
            invoke(
              <dynamic>[...valuesOf($native), $luck],
              "some",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return invoke(get($row, "hiddenStems"), "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $hidden = arg(argv, 0);
                      return (get($hidden, "element") == "火");
                    },
                  ]);
                },
              ],
            ),
          ))
      ? <String, dynamic>{
          "waterPositions": invoke(invoke(get($guiNorthGroup, "byBranch"), "flat", <dynamic>[]), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $position = arg(argv, 0);
              return callFn($witness, <dynamic>[
                (truth(($position == "decadal"))
                    ? $luck
                    : invoke($native, "find", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return (get($row, "position") == $position);
                        },
                      ])),
              ]);
            },
          ]),
          "natalMetalSources": $haiGuiMetalSources,
        }
      : absent);
  dynamic $haiGuiFireRoots = (truth($guiJoinsHurt)
      ? invoke(
          <dynamic>[...valuesOf($native), $luck],
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return invoke(
                invoke(get($row, "hiddenStems"), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $stem = arg(argv, 0);
                    return (get($stem, "element") == "火");
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $stem = arg(argv, 0);
                    return <String, dynamic>{
                      ...fields(callFn($witness, <dynamic>[$row])),
                      "stem": get($stem, "stem"),
                      "element": get($stem, "element"),
                      "tenGod": get($stem, "tenGod"),
                    };
                  },
                ],
              );
            },
          ],
        )
      : <dynamic>[]);
  dynamic $haiGuiAnnual = ((truth(get($haiGuiFireRoots, "length")) && truth($annualPillar))
      ? <String, dynamic>{
          "position": "annual",
          ...fields(
            callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
              $annualPillar,
              get(get($natal, "day"), keyOf(0)),
            ]),
          ),
        }
      : absent);
  dynamic $haiGuiRootColumns = (truth(get($haiGuiFireRoots, "length"))
      ? <dynamic>[
          ...valuesOf($native),
          $luck,
          ...valuesOf((truth($haiGuiAnnual) ? <dynamic>[$haiGuiAnnual] : <dynamic>[])),
        ]
      : <dynamic>[]);
  dynamic $haiGuiRootPairs = (truth($haiGuiAnnual)
      ? get(
          callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
            invoke($haiGuiRootColumns, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return <String, dynamic>{"id": get($row, "position"), "pillar": get($row, "pillar")};
              },
            ]),
          ]),
          "pairs",
        )
      : fallback(maybeGet($guiRootRelations, "pairs"), () => <dynamic>[]));
  dynamic $haiGuiFireRootClashes = invoke($haiGuiFireRoots, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $root = arg(argv, 0);
      return invoke($haiGuiRootPairs, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $pair = arg(argv, 0);
          if (((truth((get($pair, "kind") != "六冲")) ||
                  !truth(invoke(<dynamic>["寅申", "申寅", "巳亥", "亥巳"], "includes", <dynamic>[get($pair, "values")]))) ||
              !truth(invoke(get($pair, "members"), "includes", <dynamic>[get($root, "position")])))) {
            return <dynamic>[];
          }
          dynamic $opponent = invoke($haiGuiRootColumns, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                (get($row, "position") != get($root, "position")),
                () => invoke(get($pair, "members"), "includes", <dynamic>[get($row, "position")]),
              );
            },
          ]);
          return (truth($opponent)
              ? <dynamic>[
                  <String, dynamic>{
                    "root": $root,
                    "opposing": callFn($witness, <dynamic>[$opponent]),
                  },
                ]
              : <dynamic>[]);
          return absent;
        },
      ]);
    },
  ]);
  dynamic $haiGuiYearHourLink = (truth($guiJoinsHurt)
      ? invoke($hurtOfficerLinks, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both(
                get($row, "movingCombinesHurt"),
                () => invoke(
                  <dynamic>[get(get($row, "hurt"), "position"), get(get($row, "officer"), "position")],
                  "includes",
                  <dynamic>["year"],
                ),
              ),
              () => invoke(
                <dynamic>[get(get($row, "hurt"), "position"), get(get($row, "officer"), "position")],
                "includes",
                <dynamic>["hour"],
              ),
            );
          },
        ])
      : absent);
  dynamic $haiGuiRootedLink = ((truth($haiGuiYearHourLink) && truth(get($haiGuiFireRoots, "length")))
      ? <String, dynamic>{
          ...fields($haiGuiYearHourLink),
          "fireRoots": $haiGuiFireRoots,
          "fireRootClashes": $haiGuiFireRootClashes,
        }
      : absent);
  dynamic $natalKillPairs = invoke($natalFivePairs, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      dynamic $rows = <dynamic>[get($pair, "first"), get($pair, "second")];
      dynamic $kill = invoke($rows, "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "tenGod") == "七杀");
        },
      ]);
      dynamic $combiner = invoke($rows, "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return invoke(<dynamic>["劫财", "伤官"], "includes", <dynamic>[get($row, "tenGod")]);
        },
      ]);
      return (((truth($kill) && truth($combiner)) && !truth(get($pair, "involvesDayMaster")))
          ? <dynamic>[
              <String, dynamic>{...fields($pair), "kill": $kill, "combiner": $combiner},
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  dynamic $movingAttacksKillCombiners = invoke(
    invoke($natalKillPairs, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return callFn(v100_bazi_zpqz_stems_controls, <dynamic>[
          get($luck, "stemElement"),
          get(get($pair, "combiner"), "element"),
        ]);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return <String, dynamic>{
          "moving": callFn($witness, <dynamic>[$luck]),
          "combiner": get($pair, "combiner"),
          "kill": get($pair, "kill"),
        };
      },
    ],
  );
  dynamic $monthOfficerStem = invoke(get($month, "hiddenStems"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "tenGod") == "正官");
    },
  ]);
  dynamic $monthOfficer = both(
    $monthOfficerStem,
    () => <String, dynamic>{
      "position": "month",
      "pillar": get($month, "pillar"),
      "stem": get($monthOfficerStem, "stem"),
      "exposedSeats": invoke(
        invoke($exposed, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "stem") == get($monthOfficerStem, "stem"));
          },
        ]),
        "map",
        <dynamic>[$witness],
      ),
    },
  );
  dynamic $officerKillPairs = (truth($monthOfficer)
      ? invoke($natalKillPairs, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return (get(get($pair, "combiner"), "tenGod") == (truth($dayYang) ? "劫财" : "伤官"));
          },
        ])
      : <dynamic>[]);
  dynamic $sameKillerInLuck = invoke(
    invoke($officerKillPairs, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return <String, dynamic>{
          "pair": $pair,
          "exposed":
              ((truth((get($luck, "stem") == get(get($pair, "kill"), "stem"))) && truth((get($luck, "tenGod") == "七杀")))
              ? callFn($witness, <dynamic>[$luck])
              : absent),
          "hidden": invoke(get($luck, "hiddenStems"), "flatMap", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              dynamic $index = arg(argv, 1);
              return ((truth((get($row, "stem") == get(get($pair, "kill"), "stem"))) &&
                      truth((get($row, "tenGod") == "七杀")))
                  ? <dynamic>[
                      <String, dynamic>{"stem": get($row, "stem"), "mainQi": ($index == 0)},
                    ]
                  : <dynamic>[]);
            },
          ]),
          "movingCombinations": invoke($movingFivePairs, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              return both(
                (get(get($contact, "target"), "position") == get(get($pair, "combiner"), "position")),
                () => (get(get($contact, "moving"), "stem") == get(get($pair, "kill"), "stem")),
              );
            },
          ]),
        };
      },
    ]),
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return either(get($row, "exposed"), () => get(get($row, "hidden"), "length"));
      },
    ],
  );
  dynamic $luckComponents = <dynamic>[
    <String, dynamic>{
      ...fields(callFn($witness, <dynamic>[$luck])),
      "placement": "运干",
    },
    ...valuesOf(
      invoke(get($luck, "hiddenStems"), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          dynamic $index = arg(argv, 1);
          return <String, dynamic>{
            "position": get($luck, "position"),
            "pillar": get($luck, "pillar"),
            "stem": get($row, "stem"),
            "tenGod": get($row, "tenGod"),
            "element": get($row, "element"),
            "placement": (truth(($index == 0)) ? "运支本气" : "运支其他藏干"),
          };
        },
      ]),
    ),
  ];
  dynamic $luckSealAgainstCombiner = invoke((truth($dayYang) ? <dynamic>[] : $officerKillPairs), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      return invoke(
        invoke($luckComponents, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              invoke(v100_bazi_zpqz_stems_seals, "includes", <dynamic>[get($row, "tenGod")]),
              () => callFn(v100_bazi_zpqz_stems_controls, <dynamic>[
                get($row, "element"),
                get(get($pair, "combiner"), "element"),
              ]),
            );
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $seal = arg(argv, 0);
            return <String, dynamic>{
              "seal": $seal,
              "pair": $pair,
              "nativeWealth": invoke(
                invoke($exposed, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return both(
                      invoke(v100_bazi_zpqz_stems_wealth, "includes", <dynamic>[get($row, "tenGod")]),
                      () => callFn(v100_bazi_zpqz_stems_controls, <dynamic>[
                        get($row, "stemElement"),
                        get($seal, "element"),
                      ]),
                    );
                  },
                ]),
                "map",
                <dynamic>[$witness],
              ),
            };
          },
        ],
      );
    },
  ]);
  dynamic $leadingSealsAgainstCombiner = invoke($luckSealAgainstCombiner, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get(get($row, "seal"), "placement") != "运支其他藏干");
    },
  ]);
  dynamic $supportedSecondaryOwls = invoke($luckSealAgainstCombiner, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        both((get(get($row, "seal"), "placement") == "运支其他藏干"), () => (get(get($row, "seal"), "tenGod") == "偏印")),
        () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($luck, "stem"), get(get($row, "seal"), "stem")]),
      );
    },
  ]);
  dynamic $unopposedOwls =
      ((truth((get($officerKillPairs, "length") == 1)) &&
          truth((maybeGet($monthOfficer, "stem") == get($primaryMonthStem, "stem"))))
      ? invoke($leadingSealsAgainstCombiner, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both(get(get($row, "pair"), "adjacent"), () => (get(get($row, "seal"), "tenGod") == "偏印")),
              () => (get(get($row, "nativeWealth"), "length") == 0),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $directOwlAgainstHurt = (truth($timeKnown)
      ? invoke($unopposedOwls, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get(get($row, "seal"), "placement") == "运干");
          },
        ])
      : absent);
  dynamic $branchOwl = invoke($unopposedOwls, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get(get($row, "seal"), "placement") == "运支本气");
    },
  ]);
  dynamic $meetingBranches = both(
    $branchOwl,
    () => get(<String, dynamic>{
      "水": "申子辰",
      "木": "亥卯未",
      "火": "寅午戌",
      "金": "巳酉丑",
    }, keyOf(get(get($branchOwl, "seal"), "element"))),
  );
  dynamic $branchOwlMeeting =
      (((((truth($branchOwl) && truth(maybeInvoke($meetingBranches, "includes", <dynamic>[get($luck, "branch")]))) &&
                  truth($timeKnown)) &&
              truth($annualPillar)) &&
          !truth(
            invoke($native, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "branch") == get($luck, "branch"));
              },
            ]),
          ))
      ? callFn((dynamic self, List argv) {
          dynamic $center = get($meetingBranches, keyOf(1));
          dynamic $natalMembers = invoke($native, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return invoke($meetingBranches, "includes", <dynamic>[get($row, "branch")]);
            },
          ]);
          if ((!truth(get($natalMembers, "length")) ||
              (truth((get($luck, "branch") != $center)) &&
                  !truth(
                    invoke($natalMembers, "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return (get($row, "branch") == $center);
                      },
                    ]),
                  )))) {
            return absent;
          }
          dynamic $annual = <String, dynamic>{
            "position": "annual",
            ...fields(
              callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
                $annualPillar,
                get(get($natal, "day"), keyOf(0)),
              ]),
            ),
          };
          dynamic $active = <dynamic>[...valuesOf($native), $luck, $annual];
          dynamic $selected = construct(setFn, <dynamic>[
            <dynamic>[
              get($luck, "position"),
              "month",
              get(get(get($branchOwl, "pair"), "combiner"), "position"),
              get(get(get($branchOwl, "pair"), "kill"), "position"),
              ...valuesOf(
                invoke($natalMembers, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return get($row, "position");
                  },
                ]),
              ),
            ],
          ]);
          dynamic $clashes = invoke(
            invoke(
              get(
                callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
                  invoke($active, "map", <dynamic>[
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
                  return both(
                    (get($pair, "kind") == "六冲"),
                    () => invoke(get($pair, "members"), "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $position = arg(argv, 0);
                        return invoke($selected, "has", <dynamic>[$position]);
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
                return <String, dynamic>{
                  ...fields($pair),
                  "members": invoke(get($pair, "members"), "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $position = arg(argv, 0);
                      return callFn($witness, <dynamic>[
                        invoke($active, "find", <dynamic>[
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
          return <String, dynamic>{
            ...fields($branchOwl),
            "meeting": <String, dynamic>{
              "branches": $meetingBranches,
              "center": $center,
              "natalMembers": invoke($natalMembers, "map", <dynamic>[$witness]),
              "moving": callFn($witness, <dynamic>[$luck]),
              "clashes": $clashes,
            },
          };
          return absent;
        }, <dynamic>[])
      : absent);
  dynamic $branchOwlMeetingAgainstHurt = ((truth($timeKnown) && truth($annualPillar))
      ? callFn(booleanFn, <dynamic>[
          both($branchOwlMeeting, () => (!truth(get(get(get($branchOwlMeeting, "meeting"), "clashes"), "length")))),
        ])
      : absent);
  dynamic $killerReexposed = invoke($sameKillerInLuck, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return get($row, "exposed");
    },
  ]);
  dynamic $killCombinationRoutes = invoke(
    <dynamic>[
      both(both($dayYang, () => $killerReexposed), () => "robbery-killer-reexposed"),
      both(both((!truth($dayYang)), () => $killerReexposed), () => "hurt-killer-reexposed"),
      both(relation(get($leadingSealsAgainstCombiner, "length"), ">", 0), () => "seal-controls-hurting-combiner"),
      both(
        invoke($leadingSealsAgainstCombiner, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get(get($row, "seal"), "tenGod") == "偏印");
          },
        ]),
        () => "owl-controls-hurting-combiner",
      ),
      both(
        relation(get($supportedSecondaryOwls, "length"), ">", 0),
        () => "supported-secondary-owl-controls-hurting-combiner",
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
  dynamic $officerKillLuck = ((truth($monthOfficer) && truth(get($officerKillPairs, "length")))
      ? <String, dynamic>{
          "monthOfficer": $monthOfficer,
          "sameKillerInLuck": $sameKillerInLuck,
          "luckSealAgainstCombiner": $luckSealAgainstCombiner,
          "supportedSecondaryOwls": $supportedSecondaryOwls,
          "branchOwlMeeting": $branchOwlMeeting,
        }
      : absent);
  dynamic $stemLayout = callFn(v90_bazi_zpqz_baziZpqzLuckContext, <dynamic>[$natal, $timeKnown, $luckPillar]);
  dynamic $wuOfficer =
      (((truth((get(get($natal, "day"), keyOf(0)) == "壬")) && truth((get(get($natal, "month"), keyOf(1)) == "午"))) &&
          truth((get($luck, "stem") == "己")))
      ? invoke(get($stemLayout, "hiddenActivations"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both((get($row, "position") == "month"), () => (get($row, "stem") == "己")),
              () => (get($row, "tenGod") == "正官"),
            );
          },
        ])
      : absent);
  dynamic $foodTargets = (truth($wuOfficer)
      ? invoke($movingFivePairs, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return both(
              both(
                both((get(get($pair, "target"), "stem") == "甲"), () => (get(get($pair, "target"), "tenGod") == "食神")),
                () => (!truth(get($pair, "targetIsDayMaster"))),
              ),
              () => callFn(v100_bazi_zpqz_stems_controls, <dynamic>[
                get(get($pair, "target"), "element"),
                get(get($pair, "moving"), "element"),
              ]),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $dingWealth = (truth(get($foodTargets, "length"))
      ? invoke($exposed, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "stem") == "丁"), () => (get($row, "tenGod") == "正财"));
          },
        ])
      : <dynamic>[]);
  dynamic $foodWealthLinks = invoke($foodTargets, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      return invoke(
        invoke($dingWealth, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $wealth = arg(argv, 0);
            return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
              get(get($pair, "target"), "stem"),
              get($wealth, "stem"),
            ]);
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $wealth = arg(argv, 0);
            return <String, dynamic>{
              "food": get($pair, "target"),
              "wealth": callFn($witness, <dynamic>[$wealth]),
              "wealthDayCombinations": invoke($natalFivePairs, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $contact = arg(argv, 0);
                  return both(
                    get($contact, "involvesDayMaster"),
                    () => either(
                      (get(get($contact, "first"), "position") == get($wealth, "position")),
                      () => (get(get($contact, "second"), "position") == get($wealth, "position")),
                    ),
                  );
                },
              ]),
            };
          },
        ],
      );
    },
  ]);
  dynamic $wuOfficerFoodWealth = both(
    $wuOfficer,
    () => <String, dynamic>{
      "officer": $wuOfficer,
      "moving": callFn($witness, <dynamic>[$luck]),
      "foodCheckingOfficer": invoke($foodTargets, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $pair = arg(argv, 0);
          return get($pair, "target");
        },
      ]),
      "foodWealthLinks": $foodWealthLinks,
    },
  );
  dynamic $combiningNatalTenGods = callFn(v100_bazi_zpqz_stems_unique, <dynamic>[
    invoke(
      invoke($movingFivePairs, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $pair = arg(argv, 0);
          return (!truth(get($pair, "targetIsDayMaster")));
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $pair = arg(argv, 0);
          return get(get($pair, "target"), "tenGod");
        },
      ],
    ),
  ]);
  dynamic $allGods = callFn(v100_bazi_zpqz_stems_unique, <dynamic>[
    <dynamic>[
      ...valuesOf(
        invoke($exposed, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get($row, "tenGod");
          },
        ]),
      ),
      ...valuesOf(
        invoke($native, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return invoke(get($row, "hiddenStems"), "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $hidden = arg(argv, 0);
                return get($hidden, "tenGod");
              },
            ]);
          },
        ]),
      ),
    ],
  ]);
  dynamic $yiJiPairs = invoke($exposed, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $first = arg(argv, 0);
      dynamic $i = arg(argv, 1);
      return invoke(
        invoke(invoke($exposed, "slice", <dynamic>[plus($i, 1)]), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $second = arg(argv, 0);
            return (invoke(
                  invoke(<dynamic>[get($first, "stem"), get($second, "stem")], "sort", <dynamic>[]),
                  "join",
                  <dynamic>[""],
                ) ==
                invoke(invoke(<dynamic>["乙", "己"], "sort", <dynamic>[]), "join", <dynamic>[""]));
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $second = arg(argv, 0);
            return callFn($pairGeometry, <dynamic>[$first, $second]);
          },
        ],
      );
    },
  ]);
  dynamic $jiaGengBingBridges = invoke($wealthSealPairs, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      return both(
        both(
          invoke(
            <dynamic>[get(get($pair, "first"), "stem"), get(get($pair, "second"), "stem")],
            "includes",
            <dynamic>["甲"],
          ),
          () => invoke(
            <dynamic>[get(get($pair, "first"), "stem"), get(get($pair, "second"), "stem")],
            "includes",
            <dynamic>["庚"],
          ),
        ),
        () => invoke(get($pair, "between"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "stem") == "丙");
          },
        ]),
      );
    },
  ]);
  dynamic $printedCases = invoke(v100_bazi_zpqz_stems_zpqzPrintedStemCases, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $example = arg(argv, 0);
      return <String, dynamic>{
        "id": get($example, "id"),
        "matches":
            (truth(
              invoke(v100_bazi_zpqz_stems_layers, "every", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $position = arg(argv, 0);
                  dynamic $i = arg(argv, 1);
                  return either(
                    both(($position == "hour"), () => (!truth($timeKnown))),
                    () => (get($natal, keyOf($position)) == get(get($example, "pillars"), keyOf($i))),
                  );
                },
              ]),
            )
            ? (truth($timeKnown) ? true : absent)
            : false),
      };
    },
  ]);
  dynamic $primaryLuck = invoke($luckComponents, "slice", <dynamic>[0, 2]);
  dynamic $incomingOutputs = invoke($primaryLuck, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(<dynamic>["食神", "伤官"], "includes", <dynamic>[get($row, "tenGod")]);
    },
  ]);
  dynamic $monthlyWealthPairs = (truth($timeKnown)
      ? invoke($wealthSealPairs, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            dynamic $monthRoot = invoke(get($month, "hiddenStems"), "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  (get($row, "stem") == get(get($pair, "wealth"), "stem")),
                  () => invoke(v100_bazi_zpqz_stems_wealth, "includes", <dynamic>[get($row, "tenGod")]),
                );
              },
            ]);
            if (!truth($monthRoot)) {
              return <dynamic>[];
            }
            dynamic $monthWealth = <String, dynamic>{
              ...fields(callFn($witness, <dynamic>[$month])),
              "stem": get($monthRoot, "stem"),
              "tenGod": get($monthRoot, "tenGod"),
              "element": get($monthRoot, "element"),
              "placement": (truth(($monthRoot == get(get($month, "hiddenStems"), keyOf(0)))) ? "月支本气" : "月支其他藏干"),
            };
            dynamic $authorityBridges = invoke(
              invoke($primaryLuck, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both(
                    both(
                      invoke(<dynamic>["正官", "七杀"], "includes", <dynamic>[get($row, "tenGod")]),
                      () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                        get(get($pair, "wealth"), "stem"),
                        get($row, "stem"),
                      ]),
                    ),
                    () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                      get($row, "stem"),
                      get(get($pair, "seal"), "stem"),
                    ]),
                  );
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $authority = arg(argv, 0);
                  return <String, dynamic>{
                    "authority": $authority,
                    "checkedBy": invoke($incomingOutputs, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $output = arg(argv, 0);
                        return callFn(v100_bazi_zpqz_stems_controls, <dynamic>[
                          get($output, "element"),
                          get($authority, "element"),
                        ]);
                      },
                    ]),
                  };
                },
              ],
            );
            dynamic $supportingSeals = invoke(
              invoke($primaryLuck, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both(
                    invoke(v100_bazi_zpqz_stems_seals, "includes", <dynamic>[get($row, "tenGod")]),
                    () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                      get($row, "stem"),
                      get(get($natal, "day"), keyOf(0)),
                    ]),
                  );
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $seal = arg(argv, 0);
                  return <String, dynamic>{
                    "seal": $seal,
                    "controlledByWealth": callFn(v100_bazi_zpqz_stems_controls, <dynamic>[
                      get(get($pair, "wealth"), "element"),
                      get($seal, "element"),
                    ]),
                  };
                },
              ],
            );
            return <dynamic>[
              <String, dynamic>{
                "wealth": get($pair, "wealth"),
                "seal": get($pair, "seal"),
                "monthWealth": $monthWealth,
                "adjacent": get($pair, "adjacent"),
                "between": get($pair, "between"),
                "authorityBridges": $authorityBridges,
                "supportingSeals": $supportingSeals,
              },
            ];
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $adjacentWealthSealPairs = invoke($monthlyWealthPairs, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      return get($pair, "adjacent");
    },
  ]);
  dynamic $separatedWealthSealPaths = invoke(
    invoke($monthlyWealthPairs, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return invoke(get($pair, "between"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "position") == "day");
          },
        ]);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return <String, dynamic>{
          ...fields($pair),
          "competingAdjacentPairs": invoke($adjacentWealthSealPairs, "map", <dynamic>[
            (dynamic self, List argv) {
              final temp1 = arg(argv, 0);
              dynamic $wealth = get(temp1, "wealth");
              dynamic $seal = get(temp1, "seal");
              return <String, dynamic>{"wealth": $wealth, "seal": $seal};
            },
          ]),
        };
      },
    ],
  );
  dynamic $yiJiWealthSealPaths = (truth((get(get($natal, "day"), keyOf(0)) == "庚"))
      ? invoke(
          invoke($adjacentWealthSealPairs, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return both((get(get($pair, "wealth"), "stem") == "乙"), () => (get(get($pair, "seal"), "stem") == "己"));
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return <String, dynamic>{
                ...fields($pair),
                "supportiveRobbery": invoke($primaryLuck, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return both(
                      (get($row, "tenGod") == "劫财"),
                      () => callFn(v100_bazi_zpqz_stems_controls, <dynamic>[
                        get($row, "element"),
                        get(get($pair, "wealth"), "element"),
                      ]),
                    );
                  },
                ]),
                "outputFeedsWealth": invoke($incomingOutputs, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                      get($row, "stem"),
                      get(get($pair, "wealth"), "stem"),
                    ]);
                  },
                ]),
                "wealthControlsSeal": invoke($primaryLuck, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return both(
                      invoke(v100_bazi_zpqz_stems_wealth, "includes", <dynamic>[get($row, "tenGod")]),
                      () => callFn(v100_bazi_zpqz_stems_controls, <dynamic>[
                        get($row, "element"),
                        get(get($pair, "seal"), "element"),
                      ]),
                    );
                  },
                ]),
              };
            },
          ],
        )
      : <dynamic>[]);
  dynamic $zengMatches = invoke($printedCases, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "id") == "zeng-wealth-seal"), () => (get($row, "matches") == true));
    },
  ]);
  dynamic $zengSiSupport = ((truth($zengMatches) && truth(($luckPillar == "辛巳")))
      ? invoke($primaryLuck, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both((get($row, "placement") == "运支本气"), () => (get($row, "stem") == get(get($natal, "day"), keyOf(0)))),
              () => (get($row, "tenGod") == "比肩"),
            );
          },
        ])
      : absent);
  dynamic $zengGengChen = ((truth($zengMatches) && truth(($luckPillar == "庚辰"))) ? $luckComponents : absent);
  dynamic $zengWealthSealRoots = (truth($zengMatches)
      ? <dynamic>[
          <String, dynamic>{
            "role": "丙长生",
            "stem": "丙",
            "positions": invoke(
              invoke($native, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both(
                    (get($row, "branch") == "寅"),
                    () => invoke(get($row, "hiddenStems"), "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $hidden = arg(argv, 0);
                        return (get($hidden, "stem") == "丙");
                      },
                    ]),
                  );
                },
              ]),
              "map",
              <dynamic>[$witness],
            ),
          },
          <String, dynamic>{
            "role": "甲禄",
            "stem": "甲",
            "positions": invoke(
              invoke($native, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both(
                    (get($row, "branch") == "寅"),
                    () => invoke(get($row, "hiddenStems"), "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $hidden = arg(argv, 0);
                        return (get($hidden, "stem") == "甲");
                      },
                    ]),
                  );
                },
              ]),
              "map",
              <dynamic>[$witness],
            ),
          },
          <String, dynamic>{
            "role": "庚禄",
            "stem": "庚",
            "positions": invoke(
              invoke($native, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both(
                    (get($row, "branch") == "申"),
                    () => invoke(get($row, "hiddenStems"), "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $hidden = arg(argv, 0);
                        return (get($hidden, "stem") == "庚");
                      },
                    ]),
                  );
                },
              ]),
              "map",
              <dynamic>[$witness],
            ),
          },
        ]
      : <dynamic>[]);
  dynamic $wealthSealLuck = <String, dynamic>{
    "separatedWealthSealPaths": $separatedWealthSealPaths,
    "yiJiWealthSealPaths": $yiJiWealthSealPaths,
    "zengSiSupport": $zengSiSupport,
    "zengGengChen": $zengGengChen,
    "zengWealthSealRoots": $zengWealthSealRoots,
  };
  return <String, dynamic>{
    "profile": get(v100_bazi_zpqz_stems_zpqzStemPolicy, "profile"),
    "timeKnown": $timeKnown,
    "dayMaster": get(get($natal, "day"), keyOf(0)),
    "dayYang": $dayYang,
    "natalYearPillar": get($natal, "year"),
    "natalMonthPillar": get($natal, "month"),
    "natalMonthBranch": get(get($natal, "month"), keyOf(1)),
    "natalBranches": invoke($native, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "branch");
      },
    ]),
    "natalPillars": invoke($native, "map", <dynamic>[$witness]),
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
    "natalExposedStems": callFn(v100_bazi_zpqz_stems_unique, <dynamic>[
      invoke($exposed, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "stem");
        },
      ]),
    ]),
    "natalExposedTenGods": callFn(v100_bazi_zpqz_stems_unique, <dynamic>[
      invoke($exposed, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "tenGod");
        },
      ]),
    ]),
    "natalPresentTenGods": $allGods,
    "natalMonthHiddenTenGods": invoke(get($month, "hiddenStems"), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $hidden = arg(argv, 0);
        return get($hidden, "tenGod");
      },
    ]),
    "luckPillar": $luckPillar,
    "luckStem": get($luck, "stem"),
    "luckTenGod": get($luck, "tenGod"),
    "luckBranchMainQiGod": maybeGet(get(get($luck, "hiddenStems"), keyOf(0)), "tenGod"),
    "natalFivePairs": $natalFivePairs,
    "movingFivePairs": $movingFivePairs,
    "combiningNatalTenGods": $combiningNatalTenGods,
    "haiStemRoute": $haiStemRoute,
    "haiStemComparison": $haiStemComparison,
    "wuOfficerFoodWealth": $wuOfficerFoodWealth,
    "sealOfficerJoins": $sealOfficerJoins,
    "hasSealOfficerJoin": relation(get($sealOfficerJoins, "length"), ">", 0),
    "sealOfficerJoinMonthRoutes": $sealOfficerJoinMonthRoutes,
    "sealOfficerPrimaryExample": $sealOfficerPrimaryExample,
    "sealOfficerNoRootExample": $sealOfficerNoRootExample,
    "sealOfficerSourceUnrootedJoin": $sealOfficerSourceUnrootedJoin,
    "sealOfficerSingleResidual": $sealOfficerSingleResidual,
    "sealOfficerSingleResidualJoin": $sealOfficerSingleResidualJoin,
    "sealOfficerSourceRetained": $sealOfficerSourceRetained,
    "guiWithYearWu": $guiWithYearWu,
    "guiWaterRootClashes": $guiWaterRootClashes,
    "guiOwnLuckWaterRoot": $guiOwnLuckWaterRoot,
    "guiUnopposedLightRoots": $guiUnopposedLightRoots,
    "guiAllLightRootsClashed": $guiAllLightRootsClashed,
    "hasGuiWithYearWu": callFn(booleanFn, <dynamic>[$guiWithYearWu]),
    "guiZiLuRoots": $guiZiLuRoots,
    "guiNorthernWaterAssembly": $guiNorthernWaterAssembly,
    "hasGuiNorthernWaterAssembly": (truth($guiWithYearWu)
        ? callFn(booleanFn, <dynamic>[$guiNorthernWaterAssembly])
        : absent),
    "guiShenZiChenAssembly": $guiShenZiChenAssembly,
    "hasGuiShenZiChenAssembly": (truth($guiWithYearWu) ? callFn(booleanFn, <dynamic>[$guiShenZiChenAssembly]) : absent),
    "haiGuiColdWaterOpposition": $haiGuiColdWaterOpposition,
    "hasHaiGuiColdWaterOpposition": (truth($guiJoinsHurt)
        ? callFn(booleanFn, <dynamic>[$haiGuiColdWaterOpposition])
        : absent),
    "haiGuiRootedLink": $haiGuiRootedLink,
    "hasHaiGuiRootedLink": (truth($guiJoinsHurt)
        ? callFn(booleanFn, <dynamic>[
            both(
              both(
                $haiGuiRootedLink,
                () =>
                    (maybeGet(maybeGet($soleMovingPair, "target"), "position") ==
                    get(get($haiGuiRootedLink, "hurt"), "position")),
              ),
              () => invoke($haiGuiFireRoots, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $root = arg(argv, 0);
                  return (!truth(
                    invoke($haiGuiFireRootClashes, "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $proof = arg(argv, 0);
                        return (get(get($proof, "root"), "position") == get($root, "position"));
                      },
                    ]),
                  ));
                },
              ]),
            ),
          ])
        : absent),
    "guiRootsOnlyStorageOrResidual": maybeInvoke(maybeGet($guiWithYearWu, "waterRoots"), "every", <dynamic>[
      (dynamic self, List argv) {
        dynamic $root = arg(argv, 0);
        return invoke(<dynamic>["水库", "水余气"], "includes", <dynamic>[get($root, "role")]);
      },
    ]),
    "hasNewWuOfficerFoodWealth": (truth($timeKnown)
        ? callFn(booleanFn, <dynamic>[
            both(maybeGet($wuOfficer, "newlyExposedByLuck"), () => get($foodWealthLinks, "length")),
          ])
        : absent),
    "movingFiveTargets": invoke(
      invoke($movingFivePairs, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $pair = arg(argv, 0);
          return (!truth(get($pair, "targetIsDayMaster")));
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $pair = arg(argv, 0);
          return invoke(
            <dynamic>[
              get(get($pair, "target"), "position"),
              get(get($pair, "target"), "stem"),
              get(get($pair, "target"), "tenGod"),
            ],
            "join",
            <dynamic>[":"],
          );
        },
      ],
    ),
    "wealthSealPairs": $wealthSealPairs,
    "yiJiPairs": $yiJiPairs,
    "jiaGengBingBridges": $jiaGengBingBridges,
    "natalKillPairs": $natalKillPairs,
    "movingAttacksKillCombiners": $movingAttacksKillCombiners,
    "officerKillLuck": $officerKillLuck,
    "killCombinationRoutes": $killCombinationRoutes,
    "directOwlAgainstHurt": $directOwlAgainstHurt,
    "branchOwlMeetingAgainstHurt": $branchOwlMeetingAgainstHurt,
    "wealthSealLuck": $wealthSealLuck,
    "hasSeparatedWealthSealLuck": either(
      callFn(booleanFn, <dynamic>[$zengSiSupport]),
      () => invoke($separatedWealthSealPaths, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $path = arg(argv, 0);
          return both(
            (!truth(get(get($path, "competingAdjacentPairs"), "length"))),
            () => either(
              get(get($path, "authorityBridges"), "length"),
              () => get(get($path, "supportingSeals"), "length"),
            ),
          );
        },
      ]),
    ),
    "hasYiJiWealthSealLuck": invoke($yiJiWealthSealPaths, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return either(
          either(
            either(
              either(
                get(get($path, "supportiveRobbery"), "length"),
                () => get(get($path, "supportingSeals"), "length"),
              ),
              () => get(get($path, "authorityBridges"), "length"),
            ),
            () => get(get($path, "outputFeedsWealth"), "length"),
          ),
          () => get(get($path, "wealthControlsSeal"), "length"),
        );
      },
    ]),
    "hasJiaGengBingBridge": (truth(get($jiaGengBingBridges, "length")) ? true : (truth($timeKnown) ? false : absent)),
    "hasYiJiAdjacency":
        (truth(
          invoke($yiJiPairs, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return get($pair, "adjacent");
            },
          ]),
        )
        ? true
        : (truth($timeKnown) ? false : absent)),
    "natalKillCombinerTenGods": callFn(v100_bazi_zpqz_stems_unique, <dynamic>[
      invoke($natalKillPairs, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $pair = arg(argv, 0);
          return get(get($pair, "combiner"), "tenGod");
        },
      ]),
    ]),
    "hasMovingAttackOnKillCombiner": (truth(get($movingAttacksKillCombiners, "length"))
        ? true
        : (truth($timeKnown) ? false : absent)),
    "roots": get($stemLayout, "rootWitnesses"),
    "printedCases": $printedCases,
  };
  return absent;
}
