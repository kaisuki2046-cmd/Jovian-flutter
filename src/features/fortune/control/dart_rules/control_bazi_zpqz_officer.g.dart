// GENERATED from src/features/fortune/control/bazi-zpqz-officer.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v110_bazi_zpqz_officer_layers = <dynamic>["year", "month", "day", "hour"];
dynamic v110_bazi_zpqz_officer_zpqzOfficerPolicy = <String, dynamic>{
  "profile": "zpqz-officer-wealth-seal-output-targets-v1",
  "sharedGeometry": "reuse-wealth-composition-coordinates-not-its-pattern-or-source-appraisals",
  "exposure": "wealth-and-seal-both-exposed-does-not-require-officer-exposed; Xue-officer-hidden",
  "hiddenCombinations": "actual-two-hidden-stems-not-a-branch-six-combination-or-effective-transformation",
  "source": "Xue-two-Xu-comments-and-Zaqi-WuJia-variant-not-repaired",
  "printedLuck": "chapter-32-exact-four-columns-and-verified-pillar-with-prose-and-table-variants",
};
dynamic v110_bazi_zpqz_officer_zpqzOfficerCases = <dynamic>[
  <String, dynamic>{
    "id": "xue",
    "name": "薛相公",
    "pillars": <dynamic>["甲申", "壬申", "乙巳", "戊寅"],
  },
  <String, dynamic>{
    "id": "zaqi",
    "name": "杂气正官取运图",
    "pillars": <dynamic>["壬戌", "丁未", "戊申", "乙卯"],
  },
  <String, dynamic>{
    "id": "jin",
    "name": "金状元",
    "pillars": <dynamic>["乙卯", "丁亥", "丁未", "庚戌"],
  },
  <String, dynamic>{
    "id": "xuan",
    "name": "宣参国",
    "pillars": <dynamic>["己卯", "辛未", "壬寅", "辛亥"],
  },
  <String, dynamic>{"id": "fan", "name": "范太傅", "pillars": v101_bazi_zpqz_seal_food_zpqzFanSealPillars},
];
dynamic v110_bazi_zpqz_officer_printedLuckReadings = <String, dynamic>{
  "xue": <String, dynamic>{
    "premise": "以身稍轻、财印隔位论",
    "periods": <dynamic>[
      <String, dynamic>{
        "pillars": <dynamic>["癸酉"],
        "assessment": "依酉支七杀记为泄财生印的对照",
      },
      <String, dynamic>{
        "pillars": <dynamic>["甲戌"],
        "assessment": "同时留存戌运财旺而印未损、戌运财星破印两处判语",
      },
      <String, dynamic>{
        "pillars": <dynamic>["乙亥"],
        "assessment": "并列印地方向与亥支冲动的提醒",
      },
      <String, dynamic>{
        "pillars": <dynamic>["戊寅"],
        "assessment": "作为原局与运支的两寅冲官对照",
      },
    ],
  },
  "zaqi": <String, dynamic>{
    "premise": "以日元旺而官稍轻论",
    "periods": <dynamic>[
      <String, dynamic>{
        "pillars": <dynamic>["辛亥", "壬子"],
        "assessment": "按运表整柱核位，对照正文亥子财地的助官判语",
      },
    ],
  },
  "jin": <String, dynamic>{
    "premise": "按身旺印重、取财损印论",
    "periods": <dynamic>[
      <String, dynamic>{
        "pillars": <dynamic>["乙酉", "甲申"],
        "assessment": "列入先行的申酉财地",
      },
      <String, dynamic>{
        "pillars": <dynamic>["癸未"],
        "assessment": "对照癸未以后转南方的原文，运干癸杀与未支藏气分别留位",
      },
      <String, dynamic>{
        "pillars": <dynamic>["壬午"],
        "assessment": "列作南方运见壬官而泄财生印的对照",
      },
    ],
  },
  "xuan": <String, dynamic>{
    "premise": "以辛印制伤并助身论",
    "periods": <dynamic>[
      <String, dynamic>{
        "pillars": <dynamic>["己巳", "戊辰"],
        "assessment": "列作官杀生辛印的运步",
      },
      <String, dynamic>{
        "pillars": <dynamic>["丁卯"],
        "assessment": "留存评注对运干丁财损辛印的提醒，原文的干支分管时点仍待核",
      },
    ],
  },
};
dynamic v110_bazi_zpqz_officer_zpqzOfficerVariants = <dynamic>[
  <String, dynamic>{
    "id": "zaqi-earlier-prose",
    "pillars": <dynamic>["壬戌", "丁未", "戊甲", "乙卯"],
    "validPillars": false,
    "issue": "论正官散文日柱录戊甲，取运图另录戊申；戊甲不是有效干支，不将两处默改为同一已核生日。前章评注另称巳申一合，而取运图无巳，不向图中补巳",
  },
];
dynamic v110_bazi_zpqz_officer_zpqzOfficerCounterfactual = <String, dynamic>{
  "id": "xue-ji-you-year",
  "name": "薛例反设己酉年",
  "pillars": <dynamic>["己酉", "壬申", "乙巳", "戊寅"],
  "historicalNatal": false,
};
dynamic v110_bazi_zpqz_officer_baziZpqzOfficer(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $timeKnown = arg(argv, 1);
  dynamic $luckPillar = arg(argv, 2);
  dynamic $shared = callFn(v109_bazi_zpqz_wealth_baziZpqzWealth, <dynamic>[$natal, $timeKnown, $luckPillar]);
  dynamic $all = invoke(get($shared, "gods"), "flatMap", <dynamic>[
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
  dynamic $officers = callFn($by, <dynamic>[
    <dynamic>["正官"],
  ]);
  dynamic $outputs = callFn($by, <dynamic>[
    <dynamic>["食神", "伤官"],
  ]);
  dynamic $seals = callFn($by, <dynamic>[
    <dynamic>["正印", "偏印"],
  ]);
  dynamic $wealth = callFn($by, <dynamic>[
    <dynamic>["正财", "偏财"],
  ]);
  dynamic $monthOfficerCandidate = invoke(get($shared, "monthHiddenGods"), "includes", <dynamic>["正官"]);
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
              "between": invoke(get($shared, "natalPillars"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both(
                    relation(
                      invoke(mathClass, "min", <dynamic>[get($a, "index"), get($b, "index")]),
                      "<",
                      invoke(v110_bazi_zpqz_officer_layers, "indexOf", <dynamic>[get($row, "position")]),
                    ),
                    () => relation(
                      invoke(v110_bazi_zpqz_officer_layers, "indexOf", <dynamic>[get($row, "position")]),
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
  dynamic $hidden = invoke($all, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "kind") == "支藏");
    },
  ]);
  dynamic $fivePairs = <dynamic>["甲己", "乙庚", "丙辛", "丁壬", "戊癸"];
  dynamic $hiddenFivePairs = invoke($hidden, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $first = arg(argv, 0);
      dynamic $i = arg(argv, 1);
      return invoke(
        invoke(invoke($hidden, "slice", <dynamic>[plus($i, 1)]), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $second = arg(argv, 0);
            return both(
              (get($first, "position") != get($second, "position")),
              () => invoke($fivePairs, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $pair = arg(argv, 0);
                  return either(
                    ($pair == plus(get($first, "stem"), get($second, "stem"))),
                    () => ($pair == plus(get($second, "stem"), get($first, "stem"))),
                  );
                },
              ]),
            );
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $second = arg(argv, 0);
            return <String, dynamic>{
              "first": $first,
              "second": $second,
              "columnDistance": invoke(mathClass, "abs", <dynamic>[(get($first, "index") - get($second, "index"))]),
            };
          },
        ],
      );
    },
  ]);
  dynamic $officerPositions = construct(setFn, <dynamic>[
    invoke($officers, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "position");
      },
    ]),
  ]);
  dynamic $officerBranchRelations = invoke(
    <dynamic>[...valuesOf(get($shared, "natalRelationPairs")), ...valuesOf(get($shared, "movingRelationPairs"))],
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return invoke(get($pair, "members"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $position = arg(argv, 0);
            return invoke($officerPositions, "has", <dynamic>[$position]);
          },
        ]);
      },
    ],
  );
  dynamic $luBranch = get(
    callFn(v99_bazi_zpqz_month_zpqzMonthPositions, <dynamic>[
      get($shared, "dayMaster"),
      get(get($natal, "month"), keyOf(1)),
    ]),
    "luBranch",
  );
  dynamic $threeCombinationGroups = invoke(
    <dynamic>["亥卯未", "寅午戌", "巳酉丑", "申子辰"],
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
                  invoke(get($shared, "natalPillars"), "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get(get($row, "pillar"), keyOf(1)) == $branch);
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
                "luckPresent": (get($luckPillar, keyOf(1)) == $branch),
              };
            },
          ],
        );
        return <String, dynamic>{
          "values": $values,
          "members": $members,
          "nativeComplete": callFn($seen, <dynamic>[
            invoke($members, "every", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get(get($row, "natalPositions"), "length");
              },
            ]),
          ]),
          "complete": callFn($seen, <dynamic>[
            invoke($members, "every", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return either(get(get($row, "natalPositions"), "length"), () => get($row, "luckPresent"));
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
  dynamic $day = <String, dynamic>{
    "position": "day",
    "pillar": get($natal, "day"),
    "stem": get(get($natal, "day"), keyOf(0)),
    "god": "日元",
    "kind": "日干",
  };
  dynamic $dayStemElement = get(
    callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($natal, "day")]),
    "stemElement",
  );
  dynamic $dayOutputContacts = invoke($outputs, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $to = arg(argv, 0);
      return <String, dynamic>{"from": $day, "to": $to};
    },
  ]);
  dynamic $mainLuck = invoke(get($shared, "movingRows"), "slice", <dynamic>[0, 2]);
  dynamic $movingSeals = invoke($mainLuck, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(<dynamic>["正印", "偏印"], "includes", <dynamic>[get($row, "god")]);
    },
  ]);
  dynamic $wealthOfficerSealPaths = ((truth($timeKnown) && truth(get($movingSeals, "length")))
      ? invoke(get($shared, "wealthOfficerContacts"), "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            if (!truth(
              callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                get(get($pair, "from"), "stem"),
                get(get($pair, "to"), "stem"),
              ]),
            )) {
              return <dynamic>[];
            }
            return invoke(
              invoke($movingSeals, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $seal = arg(argv, 0);
                  return both(
                    invoke(get($shared, "natalMovingContacts"), "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $link = arg(argv, 0);
                        return both(
                          both((get($link, "from") == get($pair, "to")), () => (get($link, "to") == $seal)),
                          () => (get($link, "relation") == "生"),
                        );
                      },
                    ]),
                    () => invoke(get($shared, "natalMovingContacts"), "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $link = arg(argv, 0);
                        return both(
                          both((get($link, "from") == get($pair, "from")), () => (get($link, "to") == $seal)),
                          () => (get($link, "relation") == "克"),
                        );
                      },
                    ]),
                  );
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $seal = arg(argv, 0);
                  return <String, dynamic>{
                    "wealth": get($pair, "from"),
                    "officer": get($pair, "to"),
                    "seal": $seal,
                    "combines": both(
                      both((get($seal, "kind") == "运干"), () => (get(get($pair, "from"), "kind") == "透干")),
                      () => invoke(get($shared, "movingFivePairs"), "some", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $contact = arg(argv, 0);
                          return both(
                            (get(get($contact, "target"), "position") == get(get($pair, "from"), "position")),
                            () => (get(get($contact, "target"), "stem") == get(get($pair, "from"), "stem")),
                          );
                        },
                      ]),
                    ),
                  };
                },
              ],
            );
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $wealthFedOfficerUnderOutput = (truth($timeKnown)
      ? invoke(get($shared, "movingContacts"), "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            if ((((!truth(invoke($mainLuck, "includes", <dynamic>[get($link, "from")])) ||
                        !truth(invoke(<dynamic>["食神", "伤官"], "includes", <dynamic>[get(get($link, "from"), "god")]))) ||
                    truth((get($link, "relation") != "克"))) ||
                !truth(invoke($officers, "includes", <dynamic>[get($link, "to")])))) {
              return <dynamic>[];
            }
            dynamic $wealthSources = invoke(
              invoke(get($shared, "wealthOfficerContacts"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $pair = arg(argv, 0);
                  return both(
                    (get($pair, "to") == get($link, "to")),
                    () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                      get(get($pair, "from"), "stem"),
                      get(get($link, "to"), "stem"),
                    ]),
                  );
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $pair = arg(argv, 0);
                  return <String, dynamic>{
                    "wealth": get($pair, "from"),
                    "fedByOutput": callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                      get(get($link, "from"), "stem"),
                      get(get($pair, "from"), "stem"),
                    ]),
                  };
                },
              ],
            );
            if (!truth(get($wealthSources, "length"))) {
              return <dynamic>[];
            }
            dynamic $sealsFacingOutput = invoke(
              invoke(get($shared, "natalMovingContacts"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $pair = arg(argv, 0);
                  return both(
                    both(
                      (get($pair, "to") == get($link, "from")),
                      () => invoke($seals, "includes", <dynamic>[get($pair, "from")]),
                    ),
                    () => (get($pair, "relation") == "克"),
                  );
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $pair = arg(argv, 0);
                  return get($pair, "from");
                },
              ],
            );
            return <dynamic>[
              <String, dynamic>{
                "moving": get($link, "from"),
                "officer": get($link, "to"),
                "wealthSources": $wealthSources,
                "sealsFacingOutput": $sealsFacingOutput,
              },
            ];
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $leadingLuck = (truth($monthOfficerCandidate) ? $mainLuck : <dynamic>[]);
  dynamic $officerLuck = invoke($leadingLuck, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(<dynamic>["正官", "七杀"], "includes", <dynamic>[get($row, "god")]);
    },
  ]);
  dynamic $monthOfficerWealthPaths = (truth($timeKnown)
      ? invoke(
          invoke($officers, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both((get($row, "position") == "month"), () => (get($row, "kind") == "支藏"));
            },
          ]),
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $officer = arg(argv, 0);
              dynamic $nativeWealth = invoke(
                invoke(get($shared, "wealthOfficerContacts"), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $link = arg(argv, 0);
                    return both(
                      (get($link, "to") == $officer),
                      () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                        get(get($link, "from"), "stem"),
                        get($officer, "stem"),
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
              );
              if (!truth(get($nativeWealth, "length"))) {
                return <dynamic>[];
              }
              return <dynamic>[
                <String, dynamic>{
                  "officer": $officer,
                  "nativeWealth": $nativeWealth,
                  "movingWealth": invoke(
                    invoke(get($shared, "movingContacts"), "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $link = arg(argv, 0);
                        return both(
                          both(
                            both(
                              invoke($leadingLuck, "includes", <dynamic>[get($link, "from")]),
                              () =>
                                  invoke(<dynamic>["正财", "偏财"], "includes", <dynamic>[get(get($link, "from"), "god")]),
                            ),
                            () => (get($link, "to") == $officer),
                          ),
                          () => (get($link, "relation") == "生"),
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
                  "movingOfficer": invoke($officerLuck, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return both((get($row, "god") == "正官"), () => (get($row, "stem") == get($officer, "stem")));
                    },
                  ]),
                  "movingOutput": invoke(
                    invoke(get($shared, "movingContacts"), "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $link = arg(argv, 0);
                        return both(
                          both(
                            both(
                              invoke($leadingLuck, "includes", <dynamic>[get($link, "from")]),
                              () =>
                                  invoke(<dynamic>["食神", "伤官"], "includes", <dynamic>[get(get($link, "from"), "god")]),
                            ),
                            () => (get($link, "to") == $officer),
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
                },
              ];
              return absent;
            },
          ],
        )
      : <dynamic>[]);
  dynamic $dayFortuneSupport = <String, dynamic>{
    "day": $day,
    "peers": invoke($leadingLuck, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          invoke(<dynamic>["比肩", "劫财"], "includes", <dynamic>[get($row, "god")]),
          () => (get($row, "element") == $dayStemElement),
        );
      },
    ]),
    "seals": invoke($movingSeals, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($row, "stem"), get($day, "stem")]);
      },
    ]),
    "luSeat": (truth((get($luckPillar, keyOf(1)) == $luBranch))
        ? invoke(get($shared, "movingRows"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both((get($row, "kind") == "运支藏干"), () => (get($row, "stem") == get($day, "stem")));
            },
          ])
        : absent),
  };
  dynamic $hasDayFortuneSupport = callFn(booleanFn, <dynamic>[
    either(
      either(get($dayFortuneSupport, "luSeat"), () => get(get($dayFortuneSupport, "peers"), "length")),
      () => get(get($dayFortuneSupport, "seals"), "length"),
    ),
  ]);
  dynamic $officerWealthBodySupport = (truth(get($monthOfficerWealthPaths, "length")) ? $dayFortuneSupport : absent);
  dynamic $wealthSupportingOfficerSeal = invoke(
    invoke(get($shared, "wealthSealContacts"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return get($pair, "bothExposed");
      },
    ]),
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return invoke(
          invoke($officerLuck, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $moving = arg(argv, 0);
              return both(
                invoke(get($shared, "natalMovingContacts"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $link = arg(argv, 0);
                    return both(
                      both((get($link, "from") == get($pair, "from")), () => (get($link, "to") == $moving)),
                      () => (get($link, "relation") == "生"),
                    );
                  },
                ]),
                () => invoke(get($shared, "movingContacts"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $link = arg(argv, 0);
                    return both(
                      both((get($link, "from") == $moving), () => (get($link, "to") == get($pair, "to"))),
                      () => (get($link, "relation") == "生"),
                    );
                  },
                ]),
              );
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $moving = arg(argv, 0);
              return <String, dynamic>{
                "wealth": get($pair, "from"),
                "through": $moving,
                "seal": get($pair, "to"),
                "between": get($pair, "between"),
                "wealthControlsSeal": callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                  get(get($pair, "from"), "stem"),
                  get(get($pair, "to"), "stem"),
                ]),
                "sealFeedsDay": callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                  get(get($pair, "to"), "stem"),
                  get($day, "stem"),
                ]),
                "movingControlsDay": invoke(get($shared, "movingContacts"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $link = arg(argv, 0);
                    return both(
                      both((get($link, "from") == $moving), () => (get(get($link, "to"), "kind") == "日干")),
                      () => (get($link, "relation") == "克"),
                    );
                  },
                ]),
                "combines": invoke(get($shared, "natalRelationPairs"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $relation = arg(argv, 0);
                    return both(
                      both(
                        (get($relation, "kind") == "天干五合"),
                        () => invoke(get($relation, "members"), "includes", <dynamic>[
                          get(get($pair, "from"), "position"),
                        ]),
                      ),
                      () => invoke(get($relation, "members"), "includes", <dynamic>[get(get($pair, "to"), "position")]),
                    );
                  },
                ]),
              };
            },
          ],
        );
      },
    ],
  );
  dynamic $exposedOfficers = invoke($officers, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "kind") == "透干");
    },
  ]);
  dynamic $movingAuthorityStem = invoke($officerLuck, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "kind") == "运干");
    },
  ]);
  dynamic $officerExposureChecks = ((truth($monthOfficerCandidate) && truth($timeKnown))
      ? <String, dynamic>{
          "combines": invoke(get($shared, "movingFivePairs"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return invoke($exposedOfficers, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both(
                    (get($row, "position") == get(get($pair, "target"), "position")),
                    () => (get($row, "stem") == get(get($pair, "target"), "stem")),
                  );
                },
              ]);
            },
          ]),
          "authority": (truth($movingAuthorityStem)
              ? invoke($exposedOfficers, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $officer = arg(argv, 0);
                    return <String, dynamic>{
                      "officer": $officer,
                      "moving": $movingAuthorityStem,
                      "route": (truth((get($movingAuthorityStem, "god") == "七杀")) ? "七杀同透" : "正官同干重见"),
                    };
                  },
                ])
              : <dynamic>[]),
        }
      : absent);
  final temp1 = valuesOf((truth((get($exposedOfficers, "length") == 1)) ? $exposedOfficers : <dynamic>[])).toList();
  dynamic $singleExposedOfficer = arg(temp1, 0);
  dynamic $monthVisibleOfficer = both(
    $singleExposedOfficer,
    () => invoke($officers, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          both((get($row, "position") == "month"), () => (get($row, "kind") == "支藏")),
          () => (get($row, "stem") == get($singleExposedOfficer, "stem")),
        );
      },
    ]),
  );
  dynamic $monthOfficerExposureConflicts =
      (((truth($singleExposedOfficer) && truth($monthVisibleOfficer)) && truth($officerExposureChecks))
      ? <String, dynamic>{
          "monthOfficer": $monthVisibleOfficer,
          "exposedOfficer": $singleExposedOfficer,
          "authority": invoke(get($officerExposureChecks, "authority"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "officer") == $singleExposedOfficer);
            },
          ]),
          "combinations": invoke(get($officerExposureChecks, "combines"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                both(
                  (get(get($row, "target"), "position") == get($singleExposedOfficer, "position")),
                  () => (get(get($row, "target"), "stem") == get($singleExposedOfficer, "stem")),
                ),
                () => (get(get($row, "moving"), "stem") != get($day, "stem")),
              );
            },
          ]),
        }
      : absent);
  dynamic $monthBranch = get(get($natal, "month"), keyOf(1));
  dynamic $luckBranch = get($luckPillar, keyOf(1));
  dynamic $onlyHiddenMonthOfficer =
      (((((truth($timeKnown) && truth((get($officers, "length") == 1))) &&
                  truth((get(get($officers, keyOf(0)), "position") == "month"))) &&
              truth((get(get($officers, keyOf(0)), "kind") == "支藏"))) &&
          truth(
            (maybeGet(
                  get(
                    get(
                      callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($natal, "month")]),
                      "hiddenStems",
                    ),
                    keyOf(0),
                  ),
                  "stem",
                ) ==
                get(get($officers, keyOf(0)), "stem")),
          ))
      ? get($officers, keyOf(0))
      : absent);
  dynamic $directLuckMonthClash =
      ((truth($onlyHiddenMonthOfficer) &&
          truth((maybeGet($movingAuthorityStem, "stem") == get($onlyHiddenMonthOfficer, "stem"))))
      ? invoke(get($shared, "movingRelationPairs"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return both(
              (get($pair, "kind") == "六冲"),
              () => invoke(get($pair, "members"), "includes", <dynamic>["month"]),
            );
          },
        ])
      : absent);
  dynamic $competingBranchContact = both(
    $directLuckMonthClash,
    () => either(
      either(
        invoke(get($shared, "natalRelationPairs"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return both(
              invoke(get($pair, "members"), "includes", <dynamic>["month"]),
              () => invoke(<dynamic>["六合", "六冲"], "includes", <dynamic>[get($pair, "kind")]),
            );
          },
        ]),
        () => invoke(get($shared, "movingRelationPairs"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return both(
              (!truth(invoke(get($pair, "members"), "includes", <dynamic>["month"]))),
              () => invoke(<dynamic>["六合", "六冲", "相刑"], "includes", <dynamic>[get($pair, "kind")]),
            );
          },
        ]),
      ),
      () => invoke($threeCombinationGroups, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $group = arg(argv, 0);
          return both(
            either(
              invoke(get($group, "values"), "includes", <dynamic>[$monthBranch]),
              () => invoke(get($group, "values"), "includes", <dynamic>[$luckBranch]),
            ),
            () => invoke(get($group, "members"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $member = arg(argv, 0);
                return both(
                  (!truth(invoke(<dynamic>[$monthBranch, $luckBranch], "includes", <dynamic>[get($member, "branch")]))),
                  () => get(get($member, "natalPositions"), "length"),
                );
              },
            ]),
          );
        },
      ]),
    ),
  );
  dynamic $onlyHiddenMonthOfficerDirectLuckClash =
      ((((truth($onlyHiddenMonthOfficer) && truth($movingAuthorityStem)) && truth($directLuckMonthClash)) &&
          !truth($competingBranchContact))
      ? <String, dynamic>{
          "officer": $onlyHiddenMonthOfficer,
          "movingOfficer": $movingAuthorityStem,
          "clash": $directLuckMonthClash,
        }
      : absent);
  dynamic $luckWealthControlsSeal = invoke(get($shared, "movingContacts"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $link = arg(argv, 0);
      return both(
        both(
          both(
            invoke($leadingLuck, "includes", <dynamic>[get($link, "from")]),
            () => invoke(<dynamic>["正财", "偏财"], "includes", <dynamic>[get(get($link, "from"), "god")]),
          ),
          () => invoke(<dynamic>["正印", "偏印"], "includes", <dynamic>[get(get($link, "to"), "god")]),
        ),
        () => (get($link, "relation") == "克"),
      );
    },
  ]);
  dynamic $luckOutputFeedsWealth = invoke(
    invoke($leadingLuck, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return invoke(<dynamic>["食神", "伤官"], "includes", <dynamic>[get($row, "god")]);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $output = arg(argv, 0);
        return <String, dynamic>{
          "day": $day,
          "output": $output,
          "wealth": <dynamic>[
            ...valuesOf(
              invoke(
                invoke(get($shared, "movingContacts"), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $link = arg(argv, 0);
                    return both(
                      both((get($link, "from") == $output), () => (get($link, "relation") == "生")),
                      () => invoke($wealth, "includes", <dynamic>[get($link, "to")]),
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
              ),
            ),
            ...valuesOf(
              invoke(get($shared, "movingRows"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both(
                    invoke(<dynamic>["正财", "偏财"], "includes", <dynamic>[get($row, "god")]),
                    () =>
                        callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($output, "stem"), get($row, "stem")]),
                  );
                },
              ]),
            ),
          ],
        };
      },
    ],
  );
  dynamic $monthOfficerSealPaths = (truth($timeKnown)
      ? invoke(
          invoke($officers, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both((get($row, "position") == "month"), () => (get($row, "kind") == "支藏"));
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
                    return both(
                      callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($officer, "stem"), get($seal, "stem")]),
                      () =>
                          callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($seal, "stem"), get($day, "stem")]),
                    );
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $seal = arg(argv, 0);
                    return <String, dynamic>{
                      "officer": $officer,
                      "seal": $seal,
                      "day": $day,
                      "movingWealth": invoke(
                        invoke($luckWealthControlsSeal, "filter", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $link = arg(argv, 0);
                            return (get($link, "to") == $seal);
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
                ],
              );
            },
          ],
        )
      : <dynamic>[]);
  dynamic $liSourceShape = both(
    both(
      both(both($timeKnown, () => (get($natal, "year") == "庚寅")), () => (get($natal, "month") == "乙酉")),
      () => (get($natal, "day") == "甲子"),
    ),
    () => (get($natal, "hour") == "戊辰"),
  );
  dynamic $liNatalKiller = (truth($liSourceShape)
      ? invoke($all, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both(
                both((get($row, "position") == "year"), () => (get($row, "kind") == "透干")),
                () => (get($row, "stem") == "庚"),
              ),
              () => (get($row, "god") == "七杀"),
            );
          },
        ])
      : absent);
  dynamic $liPeer = both(
    $liNatalKiller,
    () => invoke($all, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          both((get($row, "position") == "month"), () => (get($row, "kind") == "透干")),
          () => (get($row, "stem") == "乙"),
        );
      },
    ]),
  );
  dynamic $liNatalCombination = both(
    $liPeer,
    () => invoke(get($shared, "natalRelationPairs"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return both(
          both((get($pair, "kind") == "天干五合"), () => invoke(get($pair, "members"), "includes", <dynamic>["year"])),
          () => invoke(get($pair, "members"), "includes", <dynamic>["month"]),
        );
      },
    ]),
  );
  dynamic $liNativeWaterGroup = both(
    $liNatalCombination,
    () => invoke($threeCombinationGroups, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $group = arg(argv, 0);
        return both(
          both(
            (get($group, "values") == "申子辰"),
            () => invoke(get($group, "members"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $member = arg(argv, 0);
                return both(
                  (get($member, "branch") == "子"),
                  () => invoke(get($member, "natalPositions"), "includes", <dynamic>["day"]),
                );
              },
            ]),
          ),
          () => invoke(get($group, "members"), "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $member = arg(argv, 0);
              return both(
                (get($member, "branch") == "辰"),
                () => invoke(get($member, "natalPositions"), "includes", <dynamic>["hour"]),
              );
            },
          ]),
        );
      },
    ]),
  );
  dynamic $liSealPath = both(
    $liNativeWaterGroup,
    () => invoke($monthOfficerSealPaths, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return both(
          both(
            both((get(get($path, "officer"), "stem") == "辛"), () => (get(get($path, "seal"), "position") == "day")),
            () => (get(get($path, "seal"), "kind") == "支藏"),
          ),
          () => (get(get($path, "seal"), "stem") == "癸"),
        );
      },
    ]),
  );
  dynamic $liRepeatedKillerCombination =
      ((((((truth($liSealPath) && truth($liNatalKiller)) && truth($liPeer)) && truth(($luckPillar == "庚寅"))) &&
              truth((maybeGet($movingAuthorityStem, "god") == "七杀"))) &&
          truth((get($movingAuthorityStem, "stem") == get($liNatalKiller, "stem"))))
      ? invoke(get($shared, "movingFivePairs"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return both(
              both(
                (get(get($pair, "target"), "position") == get($liPeer, "position")),
                () => (get(get($pair, "target"), "stem") == get($liPeer, "stem")),
              ),
              () => (get(get($pair, "moving"), "stem") == get($movingAuthorityStem, "stem")),
            );
          },
        ])
      : absent);
  dynamic $liIncomingSeal =
      ((truth($liSealPath) && truth(invoke(<dynamic>["丁亥", "戊子", "己丑"], "includes", <dynamic>[$luckPillar])))
      ? invoke(get($shared, "movingRows"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both(
                (get($row, "kind") == "运支藏干"),
                () => (get($row, "stem") == (truth(($luckPillar == "丁亥")) ? "壬" : "癸")),
              ),
              () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($row, "stem"), get($day, "stem")]),
            );
          },
        ])
      : absent);
  dynamic $liSourceOfficerSealReview =
      (((((truth($liNatalKiller) && truth($liPeer)) && truth($liNatalCombination)) && truth($liNativeWaterGroup)) &&
          truth($liSealPath))
      ? <String, dynamic>{
          "natalKiller": $liNatalKiller,
          "peer": $liPeer,
          "natalCombination": $liNatalCombination,
          "officer": get($liSealPath, "officer"),
          "seal": get($liSealPath, "seal"),
          "nativeWaterGroup": $liNativeWaterGroup,
          "repeatedKillerCombination": $liRepeatedKillerCombination,
          "incomingSeal": $liIncomingSeal,
        }
      : absent);
  dynamic $officerSealBodySupport = (truth(get($monthOfficerSealPaths, "length")) ? $dayFortuneSupport : absent);
  dynamic $hasWuSourceOfficerSealSupport = both(
    both(
      both($timeKnown, () => $hasDayFortuneSupport),
      () => invoke(v110_bazi_zpqz_officer_layers, "every", <dynamic>[
        (dynamic self, List argv) {
          dynamic $position = arg(argv, 0);
          dynamic $index = arg(argv, 1);
          return (get($natal, keyOf($position)) == get(v101_bazi_zpqz_seal_food_zpqzWuSealPillars, keyOf($index)));
        },
      ]),
    ),
    () => invoke($monthOfficerSealPaths, "some", <dynamic>[
      (dynamic self, List argv) {
        final temp2 = arg(argv, 0);
        dynamic $officer = get(temp2, "officer");
        dynamic $seal = get(temp2, "seal");
        return both(
          both(
            both((get($officer, "stem") == "己"), () => (get($seal, "position") == "hour")),
            () => (get($seal, "kind") == "支藏"),
          ),
          () => (get($seal, "stem") == "辛"),
        );
      },
    ]),
  );
  dynamic $luckSealControlsOutput = invoke(
    invoke($leadingLuck, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return invoke(<dynamic>["正印", "偏印"], "includes", <dynamic>[get($row, "god")]);
      },
    ]),
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $seal = arg(argv, 0);
        dynamic $dayLink = invoke(get($shared, "movingContacts"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return both(
              both((get($link, "from") == $seal), () => (get(get($link, "to"), "kind") == "日干")),
              () => (get($link, "relation") == "生"),
            );
          },
        ]);
        return (truth($dayLink)
            ? invoke(
                invoke(get($shared, "movingContacts"), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $link = arg(argv, 0);
                    return both(
                      both((get($link, "from") == $seal), () => (get($link, "relation") == "克")),
                      () => invoke($outputs, "includes", <dynamic>[get($link, "to")]),
                    );
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $link = arg(argv, 0);
                    return <String, dynamic>{"seal": $seal, "output": get($link, "to"), "day": get($dayLink, "to")};
                  },
                ],
              )
            : <dynamic>[]);
        return absent;
      },
    ],
  );
  dynamic $luckOfficerFeedsSeal = invoke(
    invoke(get($shared, "movingContacts"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $link = arg(argv, 0);
        return both(
          both(invoke($officerLuck, "includes", <dynamic>[get($link, "from")]), () => (get($link, "relation") == "生")),
          () => invoke($seals, "includes", <dynamic>[get($link, "to")]),
        );
      },
    ]),
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $link = arg(argv, 0);
        return invoke(
          invoke(get($shared, "sealOutputContacts"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $control = arg(argv, 0);
              return (get($control, "from") == get($link, "to"));
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $control = arg(argv, 0);
              return <String, dynamic>{
                "officer": get($link, "from"),
                "seal": get($link, "to"),
                "output": get($control, "to"),
              };
            },
          ],
        );
      },
    ],
  );
  dynamic $officerSealProtectionPaths = invoke($monthOfficerSealPaths, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $path = arg(argv, 0);
      return invoke(
        invoke(get($shared, "sealOutputContacts"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return both(
              (get($link, "from") == get($path, "seal")),
              () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                get(get($link, "to"), "stem"),
                get(get($path, "officer"), "stem"),
              ]),
            );
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return <String, dynamic>{
              ...fields($path),
              "output": get($link, "to"),
              "movingSeals": invoke(
                invoke($luckSealControlsOutput, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "output") == get($link, "to"));
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return get($row, "seal");
                  },
                ],
              ),
              "movingAuthority": invoke(
                invoke($luckOfficerFeedsSeal, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return both(
                      (get($row, "seal") == get($path, "seal")),
                      () => (get($row, "output") == get($link, "to")),
                    );
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return get($row, "officer");
                  },
                ],
              ),
            };
          },
        ],
      );
    },
  ]);
  dynamic $overlappingSeals =
      ((truth($monthOfficerCandidate) &&
          truth(
            relation(
              get(
                construct(setFn, <dynamic>[
                  invoke($seals, "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return get($row, "position");
                    },
                  ]),
                ]),
                "size",
              ),
              ">=",
              2,
            ),
          ))
      ? $seals
      : <dynamic>[]);
  dynamic $sealOverlapWealthPaths = (truth(get($overlappingSeals, "length"))
      ? invoke($leadingLuck, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $moving = arg(argv, 0);
            dynamic $affectedSeals = invoke(
              invoke($luckWealthControlsSeal, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $link = arg(argv, 0);
                  return both(
                    (get($link, "from") == $moving),
                    () => invoke($overlappingSeals, "includes", <dynamic>[get($link, "to")]),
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
            if (!truth(get($affectedSeals, "length"))) {
              return <dynamic>[];
            }
            return <dynamic>[
              <String, dynamic>{
                "moving": $moving,
                "affectedSeals": $affectedSeals,
                "fedByOutput": invoke($outputs, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $output = arg(argv, 0);
                    return both(
                      callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($day, "stem"), get($output, "stem")]),
                      () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                        get($output, "stem"),
                        get($moving, "stem"),
                      ]),
                    );
                  },
                ]),
                "stillFedByMovingAuthority": invoke(
                  invoke(get($shared, "movingContacts"), "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $link = arg(argv, 0);
                      return both(
                        both(
                          invoke($affectedSeals, "includes", <dynamic>[get($link, "to")]),
                          () => invoke($officerLuck, "includes", <dynamic>[get($link, "from")]),
                        ),
                        () => (get($link, "relation") == "生"),
                      );
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $link = arg(argv, 0);
                      return <String, dynamic>{"authority": get($link, "from"), "seal": get($link, "to")};
                    },
                  ],
                ),
              },
            ];
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $officerLuckRoutes = invoke(
    <dynamic>[
      both(relation(get($wealthSupportingOfficerSeal, "length"), ">", 0), () => "wealth-officer-seal"),
      both(relation(get($luckWealthControlsSeal, "length"), ">", 0), () => "wealth-controls-seal"),
      both(
        invoke($luckOutputFeedsWealth, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return relation(get(get($link, "wealth"), "length"), ">", 0);
          },
        ]),
        () => "output-feeds-wealth",
      ),
      both(relation(get($luckSealControlsOutput, "length"), ">", 0), () => "seal-controls-output"),
      both(relation(get($luckOfficerFeedsSeal, "length"), ">", 0), () => "officer-feeds-seal"),
    ],
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $route = arg(argv, 0);
        return (kindOf($route) == "string");
      },
    ],
  );
  dynamic $printedCases = invoke(v110_bazi_zpqz_officer_zpqzOfficerCases, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $c = arg(argv, 0);
      return <String, dynamic>{
        ...fields($c),
        "stemCheck": callFn(v101_bazi_zpqz_seal_food_zpqzColumnStemCheck, <dynamic>[get($c, "pillars")]),
        "matches":
            (truth(
              invoke(v110_bazi_zpqz_officer_layers, "every", <dynamic>[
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
  dynamic $counterfactual = <String, dynamic>{
    ...fields(v110_bazi_zpqz_officer_zpqzOfficerCounterfactual),
    "stemCheck": callFn(v101_bazi_zpqz_seal_food_zpqzColumnStemCheck, <dynamic>[
      get(v110_bazi_zpqz_officer_zpqzOfficerCounterfactual, "pillars"),
    ]),
    "matches":
        (truth(
          invoke(v110_bazi_zpqz_officer_layers, "every", <dynamic>[
            (dynamic self, List argv) {
              dynamic $key = arg(argv, 0);
              dynamic $i = arg(argv, 1);
              return either(
                both(($key == "hour"), () => (!truth($timeKnown))),
                () =>
                    (get($natal, keyOf($key)) ==
                    get(get(v110_bazi_zpqz_officer_zpqzOfficerCounterfactual, "pillars"), keyOf($i))),
              );
            },
          ]),
        )
        ? (truth($timeKnown) ? true : absent)
        : false),
  };
  dynamic $counterfactualWealthSeal =
      ((truth((get($counterfactual, "matches") == true)) &&
          truth((get(get(get($shared, "movingRows"), keyOf(0)), "stem") == "甲")))
      ? invoke(
          invoke(get($shared, "movingFivePairs"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return both(
                (get(get($pair, "target"), "position") == "year"),
                () => (get(get($pair, "target"), "stem") == "己"),
              );
            },
          ]),
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return invoke(
                invoke(get($shared, "wealthSealContacts"), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $contact = arg(argv, 0);
                    return both(
                      both(
                        both(
                          both(
                            get($contact, "bothExposed"),
                            () => (get(get($contact, "from"), "position") == get(get($pair, "target"), "position")),
                          ),
                          () => (get(get($contact, "from"), "stem") == get(get($pair, "target"), "stem")),
                        ),
                        () => (get(get($contact, "to"), "position") == "month"),
                      ),
                      () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                        get(get($contact, "from"), "stem"),
                        get(get($contact, "to"), "stem"),
                      ]),
                    );
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $contact = arg(argv, 0);
                    return <String, dynamic>{
                      "moving": get($pair, "moving"),
                      "wealth": get($contact, "from"),
                      "seal": get($contact, "to"),
                    };
                  },
                ],
              );
            },
          ],
        )
      : <dynamic>[]);
  dynamic $officerWealthNamedWeak = maybeGet(
    invoke($printedCases, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "id") == "xue");
      },
    ]),
    "matches",
  );
  dynamic $isXue = ($officerWealthNamedWeak == true);
  dynamic $officerWealthNamedStrong = invoke($printedCases, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "id") == "zaqi"), () => (get($row, "matches") == true));
    },
  ]);
  dynamic $zaqiCombinedBridges = (truth($officerWealthNamedStrong)
      ? invoke($wealthSupportingOfficerSeal, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                both(
                  both(get($path, "combines"), () => (get(get($path, "wealth"), "position") == "year")),
                  () => (get(get($path, "wealth"), "stem") == "壬"),
                ),
                () => (get(get($path, "seal"), "position") == "month"),
              ),
              () => (get(get($path, "seal"), "stem") == "丁"),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $zaqiInactiveWealthSeal =
      ((truth(get($zaqiCombinedBridges, "length")) &&
          truth((get($zaqiCombinedBridges, "length") == get($wealthSupportingOfficerSeal, "length"))))
      ? <String, dynamic>{
          "wealth": get(get($zaqiCombinedBridges, keyOf(0)), "wealth"),
          "seal": get(get($zaqiCombinedBridges, keyOf(0)), "seal"),
          "authorities": invoke($zaqiCombinedBridges, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $path = arg(argv, 0);
              return get($path, "through");
            },
          ]),
        }
      : absent);
  dynamic $fanWealthConversion =
      (truth(
        invoke($printedCases, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "id") == "fan"), () => (get($row, "matches") == true));
          },
        ]),
      )
      ? callFn((dynamic self, List argv) {
          dynamic $wealthStem = invoke($wealth, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                both((get($row, "position") == "month"), () => (get($row, "kind") == "透干")),
                () => (get($row, "stem") == "壬"),
              );
            },
          ]);
          dynamic $joinedSeal = invoke($seals, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                both((get($row, "position") == "year"), () => (get($row, "kind") == "透干")),
                () => (get($row, "stem") == "丁"),
              );
            },
          ]);
          dynamic $separateSeal = invoke($seals, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                both((get($row, "position") == "hour"), () => (get($row, "kind") == "透干")),
                () => (get($row, "stem") == "丙"),
              );
            },
          ]);
          dynamic $officer = invoke($officers, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                both((get($row, "position") == "month"), () => (get($row, "kind") == "支藏")),
                () => (get($row, "stem") == "甲"),
              );
            },
          ]);
          dynamic $join = invoke(get($shared, "natalRelationPairs"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return both(
                both(
                  (get($pair, "kind") == "天干五合"),
                  () => invoke(get($pair, "members"), "includes", <dynamic>["year"]),
                ),
                () => invoke(get($pair, "members"), "includes", <dynamic>["month"]),
              );
            },
          ]);
          if (((((truth($wealthStem) && truth($joinedSeal)) && truth($separateSeal)) && truth($officer)) &&
              truth($join))) {
            return <String, dynamic>{
              "wealth": $wealthStem,
              "joinedSeal": $joinedSeal,
              "separateSeal": $separateSeal,
              "officer": $officer,
              "join": $join,
              "bridges": invoke($wealthSupportingOfficerSeal, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $path = arg(argv, 0);
                  return (get($path, "wealth") == $wealthStem);
                },
              ]),
            };
          }
          return absent;
        }, <dynamic>[])
      : absent);
  dynamic $fanOfficerSealPath = both(
    $fanWealthConversion,
    () => invoke($monthOfficerSealPaths, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return both(
          (get($path, "officer") == get($fanWealthConversion, "officer")),
          () => (get($path, "seal") == get($fanWealthConversion, "separateSeal")),
        );
      },
    ]),
  );
  dynamic $fanMovingOutput =
      (((truth($fanOfficerSealPath) && truth(invoke(<dynamic>["辛丑", "庚子"], "includes", <dynamic>[$luckPillar]))) &&
          truth(invoke(<dynamic>["食神", "伤官"], "includes", <dynamic>[get(get($mainLuck, keyOf(0)), "god")])))
      ? get($mainLuck, keyOf(0))
      : absent);
  dynamic $fanOriginalOutput = (truth($fanMovingOutput)
      ? invoke($hidden, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "stem") == get($fanMovingOutput, "stem"));
          },
        ])
      : <dynamic>[]);
  dynamic $fanSourceSealChecksOutput =
      (((((truth($fanOfficerSealPath) && truth($fanMovingOutput)) && truth(get($fanOriginalOutput, "length"))) &&
              truth(
                invoke(get($shared, "movingContacts"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $link = arg(argv, 0);
                    return both(
                      both(
                        (get($link, "from") == $fanMovingOutput),
                        () => (get($link, "to") == get($fanOfficerSealPath, "officer")),
                      ),
                      () => (get($link, "relation") == "克"),
                    );
                  },
                ]),
              )) &&
          truth(
            invoke(get($shared, "natalMovingContacts"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $link = arg(argv, 0);
                return both(
                  both(
                    (get($link, "from") == get($fanOfficerSealPath, "seal")),
                    () => (get($link, "to") == $fanMovingOutput),
                  ),
                  () => (get($link, "relation") == "克"),
                );
              },
            ]),
          ))
      ? <String, dynamic>{
          "officer": get($fanOfficerSealPath, "officer"),
          "seal": get($fanOfficerSealPath, "seal"),
          "output": $fanMovingOutput,
          "originalOutput": $fanOriginalOutput,
        }
      : absent);
  dynamic $fanBranchWealth =
      ((((truth($fanOfficerSealPath) && truth(invoke(<dynamic>["庚子", "己亥"], "includes", <dynamic>[$luckPillar]))) &&
              truth(
                invoke(get($fanOfficerSealPath, "movingWealth"), "includes", <dynamic>[get($mainLuck, keyOf(1))]),
              )) &&
          truth(
            invoke($monthOfficerWealthPaths, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $path = arg(argv, 0);
                return both(
                  (get($path, "officer") == get($fanOfficerSealPath, "officer")),
                  () => invoke(get($path, "movingWealth"), "includes", <dynamic>[get($mainLuck, keyOf(1))]),
                );
              },
            ]),
          ))
      ? <String, dynamic>{
          "wealth": get($mainLuck, keyOf(1)),
          "officer": get($fanOfficerSealPath, "officer"),
          "seal": get($fanOfficerSealPath, "seal"),
        }
      : absent);
  dynamic $fanBranchWealthSupportsOfficer = callFn($seen, <dynamic>[
    callFn(booleanFn, <dynamic>[$fanBranchWealth]),
  ]);
  dynamic $fanMovingPeer = both(
    both($fanOfficerSealPath, () => invoke(<dynamic>["己亥", "戊戌"], "includes", <dynamic>[$luckPillar])),
    () => invoke(get($dayFortuneSupport, "peers"), "includes", <dynamic>[get($mainLuck, keyOf(0))]),
  );
  dynamic $fanMovingSeal = both(
    both($fanOfficerSealPath, () => invoke(<dynamic>["丁酉", "丙申"], "includes", <dynamic>[$luckPillar])),
    () => invoke(get($dayFortuneSupport, "seals"), "includes", <dynamic>[get($mainLuck, keyOf(0))]),
  );
  dynamic $fanOutputGroup = ((truth($fanMovingSeal) && truth(($luckPillar == "丁酉")))
      ? invoke($threeCombinationGroups, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $group = arg(argv, 0);
            return both(
              both((get($group, "values") == "巳酉丑"), () => (get($group, "complete") == true)),
              () => (get($group, "nativeComplete") == false),
            );
          },
        ])
      : absent);
  dynamic $fanSourceYouOutputChallengesOfficer =
      ((((truth($fanOfficerSealPath) && truth($fanOutputGroup)) &&
              truth((get(get($mainLuck, keyOf(1)), "stem") == "辛"))) &&
          truth(
            invoke(get($shared, "movingContacts"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $link = arg(argv, 0);
                return both(
                  both(
                    (get($link, "from") == get($mainLuck, keyOf(1))),
                    () => (get($link, "to") == get($fanOfficerSealPath, "officer")),
                  ),
                  () => (get($link, "relation") == "克"),
                );
              },
            ]),
          ))
      ? <String, dynamic>{
          "officer": get($fanOfficerSealPath, "officer"),
          "movingOutput": get($mainLuck, keyOf(1)),
          "outputGroup": $fanOutputGroup,
        }
      : absent);
  dynamic $fanSourceOfficerSealSupportRoute = (truth($fanMovingPeer)
      ? "peer"
      : (truth($fanOutputGroup)
            ? "ding-seal-with-output-group"
            : ((truth($fanMovingSeal) && truth(($luckPillar == "丙申"))) ? "bing-seal" : absent)));
  dynamic $fanSourceOfficerSealSupport = ((truth($fanOfficerSealPath) && truth($fanSourceOfficerSealSupportRoute))
      ? <String, dynamic>{
          "officer": get($fanOfficerSealPath, "officer"),
          "seal": get($fanOfficerSealPath, "seal"),
          "day": $day,
          "moving": get($mainLuck, keyOf(0)),
          "outputGroup": $fanOutputGroup,
        }
      : absent);
  dynamic $officerSealNamedStrong = invoke($printedCases, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "id") == "jin"), () => (get($row, "matches") == true));
    },
  ]);
  dynamic $officerSealOutputNamedForRestraint = invoke($printedCases, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "id") == "xuan"), () => (get($row, "matches") == true));
    },
  ]);
  dynamic $xueSourceNatalOfficerWealthRoots = (truth($isXue)
      ? callFn((dynamic self, List argv) {
          dynamic $path = invoke($monthOfficerWealthPaths, "find", <dynamic>[
            (dynamic self, List argv) {
              final temp3 = arg(argv, 0);
              dynamic $officer = get(temp3, "officer");
              return both((get($officer, "stem") == "庚"), () => (get($officer, "pillar") == "壬申"));
            },
          ]);
          dynamic $nativeWealth = maybeInvoke(maybeGet($path, "nativeWealth"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                both((get($row, "position") == "hour"), () => (get($row, "stem") == "戊")),
                () => (get($row, "kind") == "透干"),
              );
            },
          ]);
          if ((!truth($path) || !truth($nativeWealth))) {
            return absent;
          }
          dynamic $rootsFor = (dynamic self, List argv) {
            dynamic $stem = arg(argv, 0);
            return invoke(
              invoke(
                invoke($hidden, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "stem") == $stem);
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return <String, dynamic>{
                      ...fields($row),
                      "phase": get(
                        callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($row, "pillar"), $stem]),
                        "phase",
                      ),
                    };
                  },
                ],
              ),
              "filter",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return either((get($row, "phase") == "长生"), () => (get($row, "phase") == "临官"));
                },
              ],
            );
          };
          dynamic $officerRoots = callFn($rootsFor, <dynamic>[get(get($path, "officer"), "stem")]);
          dynamic $wealthRoots = callFn($rootsFor, <dynamic>[get($nativeWealth, "stem")]);
          dynamic $hasBirthAndLu = (dynamic self, List argv) {
            dynamic $roots = arg(argv, 0);
            return both(
              invoke($roots, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "phase") == "长生");
                },
              ]),
              () => invoke($roots, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "phase") == "临官");
                },
              ]),
            );
          };
          if ((truth(callFn($hasBirthAndLu, <dynamic>[$officerRoots])) &&
              truth(callFn($hasBirthAndLu, <dynamic>[$wealthRoots])))) {
            return <String, dynamic>{
              "officer": get($path, "officer"),
              "wealth": $nativeWealth,
              "officerRoots": $officerRoots,
              "wealthRoots": $wealthRoots,
            };
          }
          return absent;
        }, <dynamic>[])
      : absent);
  dynamic $xueSourceWealthOfficerSeal = ((truth($xueSourceNatalOfficerWealthRoots) && truth(($luckPillar == "癸酉")))
      ? invoke($wealthSupportingOfficerSeal, "find", <dynamic>[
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
                            (get(get($path, "wealth"), "position") == "hour"),
                            () => (get(get($path, "wealth"), "stem") == "戊"),
                          ),
                          () => (get(get($path, "through"), "kind") == "运支藏干"),
                        ),
                        () => (get(get($path, "through"), "stem") == "辛"),
                      ),
                      () => (get(get($path, "through"), "god") == "七杀"),
                    ),
                    () => (get(get($path, "seal"), "position") == "month"),
                  ),
                  () => (get(get($path, "seal"), "stem") == "壬"),
                ),
                () => get($path, "sealFeedsDay"),
              ),
              () => invoke(get($path, "between"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both((get($row, "position") == "day"), () => (get($row, "pillar") == "乙巳"));
                },
              ]),
            );
          },
        ])
      : absent);
  dynamic $xueOfficerSealPath = both(
    $xueSourceNatalOfficerWealthRoots,
    () => invoke($monthOfficerSealPaths, "find", <dynamic>[
      (dynamic self, List argv) {
        final temp4 = arg(argv, 0);
        dynamic $officer = get(temp4, "officer");
        dynamic $seal = get(temp4, "seal");
        return both(
          both(
            both(
              ($officer == get($xueSourceNatalOfficerWealthRoots, "officer")),
              () => (get($seal, "position") == "month"),
            ),
            () => (get($seal, "kind") == "透干"),
          ),
          () => (get($seal, "stem") == "壬"),
        );
      },
    ]),
  );
  dynamic $xueMovingSeal = both(
    both($xueSourceWealthOfficerSeal, () => $xueOfficerSealPath),
    () => maybeInvoke(maybeGet($officerSealBodySupport, "seals"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both((get($row, "kind") == "运干"), () => (get($row, "stem") == "癸"));
      },
    ]),
  );
  dynamic $xueSourceOfficerSealSupport = ((truth($xueOfficerSealPath) && truth($xueMovingSeal))
      ? <String, dynamic>{...fields($xueOfficerSealPath), "movingSeal": $xueMovingSeal}
      : absent);
  dynamic $xueSourceBodySupport = (truth($xueSourceNatalOfficerWealthRoots)
      ? (truth(($luckPillar == "甲戌"))
            ? maybeInvoke(maybeGet($officerWealthBodySupport, "peers"), "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both((get($row, "kind") == "运干"), () => (get($row, "stem") == "甲"));
                },
              ])
            : (truth(($luckPillar == "乙亥"))
                  ? maybeInvoke(maybeGet($officerWealthBodySupport, "seals"), "find", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return both((get($row, "kind") == "运支藏干"), () => (get($row, "stem") == "壬"));
                      },
                    ])
                  : absent))
      : absent);
  dynamic $xueZiSeal = ((truth($xueSourceNatalOfficerWealthRoots) && truth(($luckPillar == "丙子")))
      ? maybeInvoke(maybeGet($officerWealthBodySupport, "seals"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "kind") == "运支藏干"), () => (get($row, "stem") == "癸"));
          },
        ])
      : absent);
  dynamic $xueSourceNorthernSealOutput = (truth($xueZiSeal)
      ? get(
          invoke($monthOfficerWealthPaths, "flatMap", <dynamic>[
            (dynamic self, List argv) {
              final temp5 = arg(argv, 0);
              dynamic $officer = get(temp5, "officer");
              dynamic $movingOutput = get(temp5, "movingOutput");
              return (truth((get($officer, "stem") == "庚"))
                  ? invoke(
                      invoke($movingOutput, "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $output = arg(argv, 0);
                          return both(
                            both((get($output, "kind") == "运干"), () => (get($output, "stem") == "丙")),
                            () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                              get($xueZiSeal, "stem"),
                              get($output, "stem"),
                            ]),
                          );
                        },
                      ]),
                      "map",
                      <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $output = arg(argv, 0);
                          return <String, dynamic>{
                            "seal": $xueZiSeal,
                            "day": $day,
                            "officer": $officer,
                            "output": $output,
                          };
                        },
                      ],
                    )
                  : <dynamic>[]);
            },
          ]),
          keyOf(0),
        )
      : absent);
  dynamic $xueSourceChouNorthernSeal = ((truth($xueSourceNatalOfficerWealthRoots) && truth(($luckPillar == "丁丑")))
      ? callFn((dynamic self, List argv) {
          final temp6 = valuesOf(get($shared, "movingRows")).toList();
          dynamic $output = arg(temp6, 0);
          dynamic $mainQi = arg(temp6, 1);
          dynamic $otherHidden = temp6.skip(2).toList();
          dynamic $seal = invoke($otherHidden, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both((get($row, "stem") == "癸"), () => (get($row, "god") == "偏印"));
            },
          ]);
          if ((((truth($seal) && truth((get($output, "god") == "食神"))) && truth((get($mainQi, "stem") == "己"))) &&
              truth(callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($seal, "stem"), get($day, "stem")])))) {
            return <String, dynamic>{
              "seal": $seal,
              "day": $day,
              "output": $output,
              "mainQi": $mainQi,
              "officer": get($xueSourceNatalOfficerWealthRoots, "officer"),
            };
          }
          return absent;
        }, <dynamic>[])
      : absent);
  dynamic $xueHaiClashes = ((truth($isXue) && truth(($luckPillar == "乙亥")))
      ? invoke(get($shared, "movingRelationPairs"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return invoke(<dynamic>["六冲", "六害"], "includes", <dynamic>[get($pair, "kind")]);
          },
        ])
      : <dynamic>[]);
  dynamic $xueHaiPeer = ((truth(($luckPillar == "乙亥")) && truth($xueSourceBodySupport))
      ? maybeInvoke(maybeGet($officerSealBodySupport, "peers"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "kind") == "运干"), () => (get($row, "stem") == "乙"));
          },
        ])
      : absent);
  dynamic $xueHaiSealPeer =
      ((((truth($xueSourceBodySupport) && truth($xueHaiPeer)) &&
              truth(
                invoke($xueHaiClashes, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $pair = arg(argv, 0);
                    return both(
                      (get($pair, "kind") == "六冲"),
                      () => invoke(get($pair, "members"), "includes", <dynamic>["day"]),
                    );
                  },
                ]),
              )) &&
          truth(
            invoke(
              <dynamic>["year", "month"],
              "every",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $position = arg(argv, 0);
                  return invoke($xueHaiClashes, "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $pair = arg(argv, 0);
                      return both(
                        (get($pair, "kind") == "六害"),
                        () => invoke(get($pair, "members"), "includes", <dynamic>[$position]),
                      );
                    },
                  ]);
                },
              ],
            ),
          ))
      ? <String, dynamic>{
          "route": "yi-hai-seal-peer",
          "moving": $xueSourceBodySupport,
          "peer": $xueHaiPeer,
          "clashes": $xueHaiClashes,
        }
      : absent);
  dynamic $xueFurtherSupport = fallback(
    $xueHaiSealPeer,
    () => ((truth(($luckPillar == "甲戌")) && truth($xueSourceBodySupport))
        ? <String, dynamic>{"route": "jia-xu-peer", "moving": $xueSourceBodySupport}
        : (truth($xueSourceNorthernSealOutput)
              ? <String, dynamic>{"route": "bing-zi-seal", "moving": get($xueSourceNorthernSealOutput, "seal")}
              : (truth($xueSourceChouNorthernSeal)
                    ? <String, dynamic>{
                        "route": "ding-chou-hidden-seal",
                        "moving": get($xueSourceChouNorthernSeal, "seal"),
                      }
                    : absent))),
  );
  dynamic $xueSourceOfficerSealFurtherSupport = ((truth($xueOfficerSealPath) && truth($xueFurtherSupport))
      ? <String, dynamic>{...fields($xueOfficerSealPath), ...fields($xueFurtherSupport)}
      : absent);
  dynamic $zaqiSourceOfficerAid =
      (((truth($officerWealthNamedStrong) &&
              truth(invoke(<dynamic>["辛亥", "壬子"], "includes", <dynamic>[$luckPillar]))) &&
          truth(
            invoke($officers, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  both((get($row, "position") == "hour"), () => (get($row, "kind") == "透干")),
                  () => (get($row, "stem") == "乙"),
                );
              },
            ]),
          ))
      ? invoke($monthOfficerWealthPaths, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both((get(get($path, "officer"), "pillar") == "丁未"), () => (get(get($path, "officer"), "stem") == "乙")),
              () => invoke(get($path, "movingWealth"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both(
                    (get($row, "kind") == "运支藏干"),
                    () => (get($row, "stem") == (truth(($luckPillar == "辛亥")) ? "壬" : "癸")),
                  );
                },
              ]),
            );
          },
        ])
      : absent);
  dynamic $xuanSealComparison =
      ((truth($officerSealOutputNamedForRestraint) &&
          truth(invoke(<dynamic>["己巳", "戊辰", "丁卯"], "includes", <dynamic>[$luckPillar])))
      ? <String, dynamic>{
          "woodGroup": invoke($threeCombinationGroups, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "values") == "亥卯未");
            },
          ]),
          "yinHai": invoke(get($shared, "natalRelationPairs"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return both(
                (get($pair, "kind") == "六合"),
                () => invoke(<dynamic>["寅亥", "亥寅"], "includes", <dynamic>[get($pair, "values")]),
              );
            },
          ]),
          "xinSeals": invoke($overlappingSeals, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both((get($row, "kind") == "透干"), () => (get($row, "stem") == "辛"));
            },
          ]),
        }
      : absent);
  dynamic $xuanSourceShape =
      (((truth(maybeGet(maybeGet($xuanSealComparison, "woodGroup"), "nativeComplete")) &&
              truth(get($xuanSealComparison, "yinHai"))) &&
          truth((get(get($xuanSealComparison, "xinSeals"), "length") == 2)))
      ? $xuanSealComparison
      : absent);
  dynamic $hasXuanSourceSealAid = callFn($seen, <dynamic>[
    callFn(booleanFn, <dynamic>[
      both(
        both($xuanSourceShape, () => invoke(<dynamic>["己巳", "戊辰"], "includes", <dynamic>[$luckPillar])),
        () => invoke(get($xuanSourceShape, "xinSeals"), "every", <dynamic>[
          (dynamic self, List argv) {
            dynamic $seal = arg(argv, 0);
            return invoke($officerSealProtectionPaths, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $path = arg(argv, 0);
                return both(
                  (get($path, "seal") == $seal),
                  () => invoke(get($path, "movingAuthority"), "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $authority = arg(argv, 0);
                      return both(
                        (get($authority, "kind") == "运干"),
                        () => (get($authority, "stem") == get($luckPillar, keyOf(0))),
                      );
                    },
                  ]),
                );
              },
            ]);
          },
        ]),
      ),
    ]),
  ]);
  dynamic $hasXuanSourceWealthBreaksSeal = callFn($seen, <dynamic>[
    callFn(booleanFn, <dynamic>[
      both(
        both($xuanSourceShape, () => ($luckPillar == "丁卯")),
        () => invoke(get($xuanSourceShape, "xinSeals"), "every", <dynamic>[
          (dynamic self, List argv) {
            dynamic $seal = arg(argv, 0);
            return invoke($officerSealProtectionPaths, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $path = arg(argv, 0);
                return both(
                  (get($path, "seal") == $seal),
                  () => invoke(get($path, "movingWealth"), "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $wealth = arg(argv, 0);
                      return both((get($wealth, "kind") == "运干"), () => (get($wealth, "stem") == "丁"));
                    },
                  ]),
                );
              },
            ]);
          },
        ]),
      ),
    ]),
  ]);
  dynamic $jinWealth = (truth($officerSealNamedStrong)
      ? invoke($wealth, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both((get($row, "position") == "hour"), () => (get($row, "stem") == "庚")),
              () => (get($row, "kind") == "透干"),
            );
          },
        ])
      : absent);
  dynamic $jinSealComparison =
      ((truth($jinWealth) && truth(invoke(<dynamic>["乙酉", "甲申", "癸未", "壬午"], "includes", <dynamic>[$luckPillar])))
      ? <String, dynamic>{
          "wealth": $jinWealth,
          "woodGroup": invoke($threeCombinationGroups, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "values") == "亥卯未");
            },
          ]),
          "natalMetalRoots": invoke($hidden, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "element") == "金");
            },
          ]),
          "movingMetalRoots": invoke(get($shared, "movingRows"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both((get($row, "kind") == "运支藏干"), () => (get($row, "element") == "金"));
            },
          ]),
          "jiaHiddenRoots": invoke($hidden, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "stem") == "甲");
            },
          ]),
          "southernBridges": (truth(invoke(<dynamic>["癸未", "壬午"], "includes", <dynamic>[$luckPillar]))
              ? invoke($wealthSupportingOfficerSeal, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "wealth") == $jinWealth);
                  },
                ])
              : <dynamic>[]),
        }
      : absent);
  dynamic $jinSourceWealthTrimsSeal =
      ((truth(maybeGet(maybeGet($jinSealComparison, "woodGroup"), "nativeComplete")) &&
          truth(invoke(<dynamic>["乙酉", "甲申"], "includes", <dynamic>[$luckPillar])))
      ? invoke(get($jinSealComparison, "movingMetalRoots"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $wealth = arg(argv, 0);
            return both(
              invoke($luckWealthControlsSeal, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $link = arg(argv, 0);
                  return both(
                    both(
                      both((get($link, "from") == $wealth), () => (get(get($link, "to"), "position") == "year")),
                      () => (get(get($link, "to"), "stem") == "乙"),
                    ),
                    () => (get(get($link, "to"), "kind") == "透干"),
                  );
                },
              ]),
              () => invoke($luckWealthControlsSeal, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $link = arg(argv, 0);
                  return both(
                    both(
                      both((get($link, "from") == $wealth), () => (get(get($link, "to"), "position") == "month")),
                      () => (get(get($link, "to"), "stem") == "甲"),
                    ),
                    () => (get(get($link, "to"), "kind") == "支藏"),
                  );
                },
              ]),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $jinSourceOutputThroughWealth = invoke($sealOverlapWealthPaths, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $path = arg(argv, 0);
      return both(
        invoke($jinSourceWealthTrimsSeal, "includes", <dynamic>[get($path, "moving")]),
        () => invoke(get($path, "fedByOutput"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $output = arg(argv, 0);
            return both(
              (get($output, "kind") == "支藏"),
              () => either(
                both((get($output, "position") == "day"), () => (get($output, "stem") == "己")),
                () => both((get($output, "position") == "hour"), () => (get($output, "stem") == "戊")),
              ),
            );
          },
        ]),
      );
    },
  ]);
  dynamic $hasJinSourceSealReinforcement = callFn($seen, <dynamic>[
    callFn(booleanFn, <dynamic>[
      both(
        maybeGet(maybeGet($jinSealComparison, "woodGroup"), "nativeComplete"),
        () => invoke(get($jinSealComparison, "southernBridges"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                both(
                  both(
                    (get(get($path, "through"), "kind") == "运干"),
                    () => (get(get($path, "through"), "stem") == get($luckPillar, keyOf(0))),
                  ),
                  () => (get(get($path, "seal"), "position") == "year"),
                ),
                () => (get(get($path, "seal"), "stem") == "乙"),
              ),
              () => (get(get($path, "seal"), "kind") == "透干"),
            );
          },
        ]),
      ),
    ]),
  ]);
  dynamic $xueXuWealth = ((truth($isXue) && truth(($luckPillar == "甲戌")))
      ? invoke(
          invoke(get($shared, "movingContacts"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return both(
                both(
                  both(
                    both(
                      both((get(get($link, "from"), "kind") == "运支藏干"), () => (get(get($link, "from"), "stem") == "戊")),
                      () => (get(get($link, "to"), "position") == "month"),
                    ),
                    () => (get(get($link, "to"), "stem") == "壬"),
                  ),
                  () => (get(get($link, "to"), "kind") == "透干"),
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
                "companionControlsWealth": callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                  get(get(get($shared, "movingRows"), keyOf(0)), "stem"),
                  get(get($link, "from"), "stem"),
                ]),
              };
            },
          ],
        )
      : <dynamic>[]);
  dynamic $xueYinShenClashes = ((truth($isXue) && truth(($luckPillar == "戊寅")))
      ? invoke(
          <dynamic>[...valuesOf(get($shared, "natalRelationPairs")), ...valuesOf(get($shared, "movingRelationPairs"))],
          "filter",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return both(
                (get($pair, "kind") == "六冲"),
                () => invoke(<dynamic>["寅申", "申寅"], "includes", <dynamic>[get($pair, "values")]),
              );
            },
          ],
        )
      : <dynamic>[]);
  return <String, dynamic>{
    "profile": get(v110_bazi_zpqz_officer_zpqzOfficerPolicy, "profile"),
    "timeKnown": $timeKnown,
    "dayMaster": get($shared, "dayMaster"),
    "natalPillars": get($shared, "natalPillars"),
    "monthHiddenGods": get($shared, "monthHiddenGods"),
    "monthOfficerCandidate": $monthOfficerCandidate,
    "gods": get($shared, "gods"),
    "officerPresent": get($shared, "officerPresent"),
    "officerExposed": callFn($seen, <dynamic>[
      invoke($officers, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "kind") == "透干");
        },
      ]),
    ]),
    "wealthPresent": callFn($seen, <dynamic>[relation(get($wealth, "length"), ">", 0)]),
    "wealthExposed": get($shared, "wealthExposed"),
    "sealsPresent": get($shared, "sealsPresent"),
    "sealsExposed": get($shared, "sealsExposed"),
    "sealsAbsent": (truth((get($shared, "sealsPresent") == absent)) ? absent : (!truth(get($shared, "sealsPresent")))),
    "outputPresent": callFn($seen, <dynamic>[relation(get($outputs, "length"), ">", 0)]),
    "wealthOfficerContacts": get($shared, "wealthOfficerContacts"),
    "officerSealContacts": callFn($contacts, <dynamic>[$officers, $seals]),
    "wealthOfficerSealPaths": $wealthOfficerSealPaths,
    "hasWealthOfficerSealPath": relation(get($wealthOfficerSealPaths, "length"), ">", 0),
    "wealthFedOfficerUnderOutput": $wealthFedOfficerUnderOutput,
    "hasWealthFedOfficerUnderOutput": relation(get($wealthFedOfficerUnderOutput, "length"), ">", 0),
    "outputOfficerContacts": callFn($contacts, <dynamic>[$outputs, $officers]),
    "dayOutputContacts": $dayOutputContacts,
    "sealOutputContacts": get($shared, "sealOutputContacts"),
    "wealthSealContacts": get($shared, "wealthSealContacts"),
    "sealDayMasterContacts": get($shared, "sealDayMasterContacts"),
    "roots": get($shared, "roots"),
    "movingRows": get($shared, "movingRows"),
    "movingContacts": get($shared, "movingContacts"),
    "natalMovingContacts": get($shared, "natalMovingContacts"),
    "officerLuckRoutes": $officerLuckRoutes,
    "wealthSupportingOfficerSeal": $wealthSupportingOfficerSeal,
    "officerExposureChecks": $officerExposureChecks,
    "monthOfficerExposureConflicts": $monthOfficerExposureConflicts,
    "hasMonthOfficerVisibleLuckConflict": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[
        both(
          $monthOfficerExposureConflicts,
          () => either(
            get(get($monthOfficerExposureConflicts, "authority"), "length"),
            () => get(get($monthOfficerExposureConflicts, "combinations"), "length"),
          ),
        ),
      ]),
    ]),
    "onlyHiddenMonthOfficerDirectLuckClash": $onlyHiddenMonthOfficerDirectLuckClash,
    "hasOnlyHiddenMonthOfficerDirectLuckClash": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[$onlyHiddenMonthOfficerDirectLuckClash]),
    ]),
    "xueSourceNatalOfficerWealthRoots": $xueSourceNatalOfficerWealthRoots,
    "xueSourceWealthOfficerSeal": $xueSourceWealthOfficerSeal,
    "hasXueSourceWealthOfficerSeal": callFn(booleanFn, <dynamic>[$xueSourceWealthOfficerSeal]),
    "xueSourceOfficerSealSupport": $xueSourceOfficerSealSupport,
    "hasXueSourceOfficerSealSupport": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[$xueSourceOfficerSealSupport]),
    ]),
    "xueSourceOfficerSealFurtherSupport": $xueSourceOfficerSealFurtherSupport,
    "xueSourceOfficerSealFurtherRoute": maybeGet($xueSourceOfficerSealFurtherSupport, "route"),
    "xueSourceBodySupport": $xueSourceBodySupport,
    "hasXueSourceBodySupport": callFn(booleanFn, <dynamic>[$xueSourceBodySupport]),
    "xueSourceNorthernSealOutput": $xueSourceNorthernSealOutput,
    "hasXueSourceNorthernSealOutput": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[$xueSourceNorthernSealOutput]),
    ]),
    "xueSourceChouNorthernSeal": $xueSourceChouNorthernSeal,
    "hasXueSourceChouNorthernSeal": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[$xueSourceChouNorthernSeal]),
    ]),
    "zaqiSourceOfficerAid": $zaqiSourceOfficerAid,
    "hasZaqiSourceOfficerAid": callFn(booleanFn, <dynamic>[$zaqiSourceOfficerAid]),
    "zaqiInactiveWealthSeal": $zaqiInactiveWealthSeal,
    "zaqiWealthSealSourceExcludesBridge": (truth($timeKnown)
        ? callFn(booleanFn, <dynamic>[$zaqiInactiveWealthSeal])
        : absent),
    "fanWealthConversion": $fanWealthConversion,
    "fanWealthConvertedToOfficer": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[$fanWealthConversion]),
    ]),
    "fanBranchWealth": $fanBranchWealth,
    "fanBranchWealthSupportsOfficer": $fanBranchWealthSupportsOfficer,
    "fanSourceOfficerSealSupport": $fanSourceOfficerSealSupport,
    "fanSourceOfficerSealSupportRoute": $fanSourceOfficerSealSupportRoute,
    "fanSourceSealChecksOutput": $fanSourceSealChecksOutput,
    "hasFanSourceSealChecksOutput": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[$fanSourceSealChecksOutput]),
    ]),
    "fanSourceYouOutputChallengesOfficer": $fanSourceYouOutputChallengesOfficer,
    "hasFanSourceYouOutputChallengesOfficer": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[$fanSourceYouOutputChallengesOfficer]),
    ]),
    "jinSourceWealthTrimsSeal": $jinSourceWealthTrimsSeal,
    "hasJinSourceWealthTrimsSeal": relation(get($jinSourceWealthTrimsSeal, "length"), ">", 0),
    "jinSourceOutputThroughWealth": $jinSourceOutputThroughWealth,
    "hasJinSourceOutputThroughWealth": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[$jinSourceOutputThroughWealth]),
    ]),
    "hasJinSourceSealReinforcement": $hasJinSourceSealReinforcement,
    "monthOfficerWealthPaths": $monthOfficerWealthPaths,
    "officerWealthBodySupport": $officerWealthBodySupport,
    "officerWealthNamedStrong": $officerWealthNamedStrong,
    "officerWealthNamedWeak": $officerWealthNamedWeak,
    "hasOfficerWealthBodySupport": callFn(booleanFn, <dynamic>[
      both($officerWealthBodySupport, () => $hasDayFortuneSupport),
    ]),
    "hasOfficerWealthAid": invoke($monthOfficerWealthPaths, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return either(get(get($path, "movingOfficer"), "length"), () => get(get($path, "movingWealth"), "length"));
      },
    ]),
    "monthOfficerSealPaths": $monthOfficerSealPaths,
    "officerSealBodySupport": $officerSealBodySupport,
    "officerSealNamedStrong": $officerSealNamedStrong,
    "jinSealComparison": $jinSealComparison,
    "liSourceOfficerSealReview": $liSourceOfficerSealReview,
    "hasLiSourceRepeatedKiller": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[$liRepeatedKillerCombination]),
    ]),
    "hasLiSourceOfficerSealSupport": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[$liIncomingSeal]),
    ]),
    "hasOfficerSealBodySupport": callFn(booleanFn, <dynamic>[
      both($officerSealBodySupport, () => $hasDayFortuneSupport),
    ]),
    "hasWuSourceOfficerSealSupport": $hasWuSourceOfficerSealSupport,
    "hasOfficerSealWealthOutput": both(
      relation(get($monthOfficerSealPaths, "length"), ">", 0),
      () => either(
        invoke($monthOfficerSealPaths, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return get(get($path, "movingWealth"), "length");
          },
        ]),
        () => invoke($luckOutputFeedsWealth, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return get(get($path, "wealth"), "length");
          },
        ]),
      ),
    ),
    "luckWealthControlsSeal": $luckWealthControlsSeal,
    "luckOutputFeedsWealth": $luckOutputFeedsWealth,
    "luckSealControlsOutput": $luckSealControlsOutput,
    "luckOfficerFeedsSeal": $luckOfficerFeedsSeal,
    "officerSealProtectionPaths": $officerSealProtectionPaths,
    "sealOverlapWealthPaths": $sealOverlapWealthPaths,
    "officerSealOutputNamedForRestraint": $officerSealOutputNamedForRestraint,
    "xuanSealComparison": $xuanSealComparison,
    "hasXuanSourceSealAid": $hasXuanSourceSealAid,
    "hasXuanSourceWealthBreaksSeal": $hasXuanSourceWealthBreaksSeal,
    "hasOfficerSealProtection": invoke($officerSealProtectionPaths, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return either(get(get($path, "movingSeals"), "length"), () => get(get($path, "movingAuthority"), "length"));
      },
    ]),
    "hasSealOverlapWealth": relation(get($sealOverlapWealthPaths, "length"), ">", 0),
    "overlappingSeals": $overlappingSeals,
    "sealsOverlapAcrossColumns": callFn($seen, <dynamic>[relation(get($overlappingSeals, "length"), ">", 0)]),
    "natalFivePairs": get($shared, "natalFivePairs"),
    "movingFivePairs": get($shared, "movingFivePairs"),
    "hiddenFivePairs": $hiddenFivePairs,
    "officerBranchRelations": $officerBranchRelations,
    "nativeRelations": get($shared, "natalRelationPairs"),
    "movingRelations": get($shared, "movingRelationPairs"),
    "threeCombinationGroups": $threeCombinationGroups,
    "luBranch": $luBranch,
    "natalLuPositions": invoke(get($shared, "natalPillars"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get(get($row, "pillar"), keyOf(1)) == $luBranch);
      },
    ]),
    "luckAtLu": (get($luckPillar, keyOf(1)) == $luBranch),
    "printedCases": $printedCases,
    ...fields(
      callFn(v107_bazi_zpqz_printed_luck_matchZpqzPrintedLuck, <dynamic>[
        $printedCases,
        v110_bazi_zpqz_officer_printedLuckReadings,
        $luckPillar,
      ]),
    ),
    "sourceVariants": v110_bazi_zpqz_officer_zpqzOfficerVariants,
    "counterfactual": $counterfactual,
    "counterfactualWealthSeal": $counterfactualWealthSeal,
    "hasCounterfactualWealthSeal": relation(get($counterfactualWealthSeal, "length"), ">", 0),
    "xueXuWealth": $xueXuWealth,
    "xueHaiClashes": $xueHaiClashes,
    "xueYinShenClashes": $xueYinShenClashes,
    "luckPillar": $luckPillar,
    "luckTenGod": get(
      callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$luckPillar, get($shared, "dayMaster")]),
      "tenGod",
    ),
    "luckBranchMainQiGod": get($shared, "luckBranchMainQiGod"),
    "strengthVerified": false,
    "protectionVerified": false,
    "transformationVerified": false,
    "effectTimingVerified": false,
  };
  return absent;
}
