// GENERATED from src/features/synastry/control/bazi-enrichment.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v127_bazi_enrichment_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v127_bazi_enrichment_elements = <dynamic>["木", "火", "土", "金", "水"];
dynamic v127_bazi_enrichment_yearAnimals = <dynamic>[...valuesOf("鼠牛虎兔龙蛇马羊猴鸡狗猪")];
dynamic v127_bazi_enrichment_natal(dynamic self, List argv) {
  dynamic $chart = arg(argv, 0);
  dynamic $person = arg(argv, 1);
  dynamic $evidence = <dynamic>[];
  dynamic $direction = (truth(($person == "A")) ? "self_a" : "self_b");
  dynamic $context = callFn(v122_bazi_facts_strengthContext, <dynamic>[$chart]);
  dynamic $confirmedHidden = invoke(get($chart, "pillars"), "flatMap", <dynamic>[v122_bazi_facts_knownHiddenStems]);
  dynamic $dayStem = maybeGet(
    invoke(get($chart, "pillars"), "find", <dynamic>[
      (dynamic self, List argv) {
        final temp1 = arg(argv, 0);
        dynamic $position = get(temp1, "position");
        return ($position == "day");
      },
    ]),
    "stem",
  );
  dynamic $year = invoke(get($chart, "pillars"), "find", <dynamic>[
    (dynamic self, List argv) {
      final temp2 = arg(argv, 0);
      dynamic $position = get(temp2, "position");
      return ($position == "year");
    },
  ]);
  dynamic $nayin = ((truth(maybeGet($year, "stem")) && truth(get($year, "branch")))
      ? get(get(lunarUtil, "NAYIN"), keyOf(plus(get($year, "stem"), get($year, "branch"))))
      : absent);
  if (((truth(maybeGet($year, "stem")) && truth(get($year, "branch"))) && truth($nayin))) {
    dynamic $branchIndex = invoke("子丑寅卯辰巳午未申酉戌亥", "indexOf", <dynamic>[get($year, "branch")]);
    if ((truth((get(get($year, "branch"), "length") == 1)) && truth(relation($branchIndex, ">=", 0)))) {
      invoke($evidence, "push", <dynamic>[
        <String, dynamic>{
          "rule": "bazi-year-symbols",
          "direction": $direction,
          "sources": <dynamic>[
            ["", textOf($person), " 年柱 ", textOf(get($year, "stem")), "", textOf(get($year, "branch")), ""].join(),
            ["", textOf($person), " 年柱查表"].join(),
          ],
          "observation": "年支生肖与年柱纳音分别查表，只作为年柱信息",
          "facts": <String, dynamic>{
            "person": $person,
            "yearStem": get($year, "stem"),
            "yearBranch": get($year, "branch"),
            "animal": get(v127_bazi_enrichment_yearAnimals, keyOf($branchIndex)),
            "nayin": $nayin,
            "nayinElement": invoke($nayin, "slice", <dynamic>[(-1)]),
            "tableVersion": "lunar-javascript-1.7.8-nayin",
          },
        },
      ]);
    }
  }
  for (final loop3 in valuesOf(get($chart, "pillars"))) {
    dynamic $pillar = loop3;
    {
      if ((!truth(get($pillar, "stem")) || !truth(get($pillar, "branch")))) {
        continue;
      }
      dynamic $sources = <dynamic>[
        [
          "",
          textOf($person),
          " ",
          textOf(get(v122_bazi_facts_pillarLabels, keyOf(get($pillar, "position")))),
          " ",
          textOf(get($pillar, "stem")),
          "",
          textOf(get($pillar, "branch")),
          "",
        ].join(),
        ["", textOf($person), " 本命"].join(),
      ];
      dynamic $hidden = callFn(v122_bazi_facts_knownHiddenStems, <dynamic>[$pillar]);
      invoke($evidence, "push", <dynamic>[
        <String, dynamic>{
          "rule": "bazi-natal-pillar",
          "direction": $direction,
          "sources": $sources,
          "observation": "本人四柱与藏干",
          "facts": <String, dynamic>{
            "person": $person,
            "position": get($pillar, "position"),
            "stem": get($pillar, "stem"),
            "branch": get($pillar, "branch"),
            "hiddenStems": invoke(
              invoke($hidden, "map", <dynamic>[
                (dynamic self, List argv) {
                  final temp4 = arg(argv, 0);
                  dynamic $stem = get(temp4, "stem");
                  return $stem;
                },
              ]),
              "join",
              <dynamic>[""],
            ),
            ...fields((truth($dayStem) ? <String, dynamic>{"dayStem": $dayStem} : <String, dynamic>{})),
          },
        },
      ]);
      if (!truth($dayStem)) {
        continue;
      }
      dynamic $symbols = <dynamic>[
        <String, dynamic>{"observed": get($pillar, "stem"), "layer": "visible", "rank": 0},
        ...valuesOf(
          invoke($hidden, "map", <dynamic>[
            (dynamic self, List argv) {
              final temp5 = arg(argv, 0);
              dynamic $observed = get(temp5, "stem");
              dynamic $rank = get(temp5, "rank");
              return <String, dynamic>{"observed": $observed, "layer": "hidden", "rank": $rank};
            },
          ]),
        ),
      ];
      for (final loop6 in valuesOf($symbols)) {
        final temp7 = loop6;
        dynamic $observed = get(temp7, "observed");
        dynamic $layer = get(temp7, "layer");
        dynamic $rank = get(temp7, "rank");
        {
          dynamic $label = get(get(lunarUtil, "SHI_SHEN"), keyOf(plus($dayStem, $observed)));
          if (truth($label)) {
            invoke($evidence, "push", <dynamic>[
              <String, dynamic>{
                "rule": "bazi-natal-ten-god",
                "direction": $direction,
                "sources": $sources,
                "observation": "本人日干参照十神",
                "facts": <String, dynamic>{
                  "person": $person,
                  "position": get($pillar, "position"),
                  "observed": $observed,
                  "reference": $dayStem,
                  "label": $label,
                  "layer": $layer,
                  "rank": $rank,
                },
              },
            ]);
          }
        }
      }
    }
  }
  for (final loop8 in valuesOf(invoke(v127_bazi_enrichment_elements, "entries", <dynamic>[]))) {
    final temp9 = valuesOf(loop8).toList();
    dynamic $index = arg(temp9, 0);
    dynamic $element = arg(temp9, 1);
    {
      dynamic $sameElement = (dynamic self, List argv) {
        dynamic $stem = arg(argv, 0);
        return both(
          both(
            (kindOf($stem) == "string"),
            () => relation(invoke(v127_bazi_enrichment_stems, "indexOf", <dynamic>[$stem]), ">=", 0),
          ),
          () =>
              (invoke(mathClass, "floor", <dynamic>[
                (invoke(v127_bazi_enrichment_stems, "indexOf", <dynamic>[$stem]) / 2),
              ]) ==
              $index),
        );
      };
      invoke($evidence, "push", <dynamic>[
        <String, dynamic>{
          "rule": "bazi-natal-element-count",
          "direction": $direction,
          "sources": <dynamic>[
            ["", textOf($person), " 透干"].join(),
            ["", textOf($person), " 藏干"].join(),
          ],
          "observation": ["", textOf($element), "的透干与藏干分开计数"].join(),
          "facts": <String, dynamic>{
            "person": $person,
            "element": $element,
            "visibleCount": get(
              invoke(get($chart, "pillars"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  final temp10 = arg(argv, 0);
                  dynamic $stem = get(temp10, "stem");
                  return callFn($sameElement, <dynamic>[$stem]);
                },
              ]),
              "length",
            ),
            "hiddenCount": get(
              invoke($confirmedHidden, "filter", <dynamic>[
                (dynamic self, List argv) {
                  final temp11 = arg(argv, 0);
                  dynamic $stem = get(temp11, "stem");
                  return callFn($sameElement, <dynamic>[$stem]);
                },
              ]),
              "length",
            ),
            "hiddenComplete": callFn(numberFn, <dynamic>[($context != null)]),
          },
        },
      ]);
    }
  }
  dynamic $pillars = get($chart, "pillars");
  {
    dynamic $left = 0;
    for (; truth(relation($left, "<", get($pillars, "length"))); ($left++)) {
      {
        dynamic $right = plus($left, 1);
        for (; truth(relation($right, "<", get($pillars, "length"))); ($right++)) {
          dynamic $contacts = get(
            callFn(v122_bazi_facts_compareBaZiDetails, <dynamic>[
              <String, dynamic>{
                ...fields($chart),
                "pillars": <dynamic>[get($pillars, keyOf($left))],
              },
              <String, dynamic>{
                ...fields($chart),
                "pillars": <dynamic>[get($pillars, keyOf($right))],
              },
            ]),
            "evidence",
          );
          dynamic $aBranch = get(get($pillars, keyOf($left)), "branch");
          dynamic $bBranch = get(get($pillars, keyOf($right)), "branch");
          if (((truth($aBranch) && truth($bBranch)) && truth(($aBranch != $bBranch)))) {
            for (final loop12 in valuesOf(<dynamic>[
              <dynamic>["branch-union", v122_bazi_facts_branchUnions, "本人地支六合"],
              <dynamic>["branch-opposition", v122_bazi_facts_branchOppositions, "本人地支六冲"],
            ])) {
              final temp13 = valuesOf(loop12).toList();
              dynamic $rule = arg(temp13, 0);
              dynamic $pairs = arg(temp13, 1);
              dynamic $observation = arg(temp13, 2);
              {
                if (truth(
                  invoke($pairs, "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $pair = arg(argv, 0);
                      return both(
                        invoke($pair, "includes", <dynamic>[$aBranch]),
                        () => invoke($pair, "includes", <dynamic>[$bBranch]),
                      );
                    },
                  ]),
                )) {
                  invoke($contacts, "push", <dynamic>[
                    <String, dynamic>{
                      "rule": $rule,
                      "direction": "mutual",
                      "sources": <dynamic>["", ""],
                      "observation": $observation,
                      "facts": <String, dynamic>{
                        "aPosition": get(get($pillars, keyOf($left)), "position"),
                        "bPosition": get(get($pillars, keyOf($right)), "position"),
                        "aBranch": $aBranch,
                        "bBranch": $bBranch,
                      },
                    },
                  ]);
                }
              }
            }
          }
          for (final loop14 in valuesOf(
            invoke($contacts, "filter", <dynamic>[
              (dynamic self, List argv) {
                final temp15 = arg(argv, 0);
                dynamic $rule = get(temp15, "rule");
                return either(
                  invoke($rule, "startsWith", <dynamic>["stem-"]),
                  () => invoke($rule, "startsWith", <dynamic>["branch-"]),
                );
              },
            ]),
          )) {
            dynamic $item = loop14;
            {
              invoke($evidence, "push", <dynamic>[
                <String, dynamic>{
                  "rule": "bazi-natal-contact",
                  "direction": $direction,
                  "sources": <dynamic>[
                    [
                      "",
                      textOf($person),
                      " ",
                      textOf(get(v122_bazi_facts_pillarLabels, keyOf(get(get($pillars, keyOf($left)), "position")))),
                      "",
                    ].join(),
                    [
                      "",
                      textOf($person),
                      " ",
                      textOf(get(v122_bazi_facts_pillarLabels, keyOf(get(get($pillars, keyOf($right)), "position")))),
                      "",
                    ].join(),
                  ],
                  "observation": get($item, "observation"),
                  "facts": <String, dynamic>{
                    "person": $person,
                    "contactRule": get($item, "rule"),
                    "contactDirection": get($item, "direction"),
                    "detail": invoke(jsonClass, "stringify", <dynamic>[get($item, "facts")]),
                  },
                },
              ]);
            }
          }
        }
      }
    }
  }
  for (final loop16 in valuesOf(v122_bazi_facts_groups)) {
    final temp17 = loop16;
    dynamic $kind = get(temp17, "kind");
    dynamic $branches = get(temp17, "branches");
    {
      if (!truth(
        invoke(
          <dynamic>[...valuesOf($branches)],
          "every",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $branch = arg(argv, 0);
              return invoke($pillars, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $pillar = arg(argv, 0);
                  return (get($pillar, "branch") == $branch);
                },
              ]);
            },
          ],
        ),
      )) {
        continue;
      }
      dynamic $members = invoke($pillars, "filter", <dynamic>[
        (dynamic self, List argv) {
          final temp18 = arg(argv, 0);
          dynamic $branch = get(temp18, "branch");
          return both($branch, () => invoke($branches, "includes", <dynamic>[$branch]));
        },
      ]);
      invoke($evidence, "push", <dynamic>[
        <String, dynamic>{
          "rule": "bazi-natal-contact",
          "direction": $direction,
          "sources": <dynamic>[
            [
              "",
              textOf($person),
              " ",
              textOf(
                invoke(
                  invoke($members, "map", <dynamic>[
                    (dynamic self, List argv) {
                      final temp19 = arg(argv, 0);
                      dynamic $position = get(temp19, "position");
                      dynamic $branch = get(temp19, "branch");
                      return plus(get(v122_bazi_facts_pillarLabels, keyOf($position)), $branch);
                    },
                  ]),
                  "join",
                  <dynamic>["、"],
                ),
              ),
              "",
            ].join(),
            ["", textOf($person), " 原局"].join(),
          ],
          "observation": ["本人原局", textOf($kind), "成员齐全"].join(),
          "facts": <String, dynamic>{
            "person": $person,
            "contactRule": "branch-group",
            "contactDirection": "mutual",
            "detail": invoke(jsonClass, "stringify", <dynamic>[
              <String, dynamic>{
                "kind": $kind,
                "combination": $branches,
                "members": invoke($members, "map", <dynamic>[
                  (dynamic self, List argv) {
                    final temp20 = arg(argv, 0);
                    dynamic $position = get(temp20, "position");
                    dynamic $branch = get(temp20, "branch");
                    return <String, dynamic>{"position": $position, "branch": $branch};
                  },
                ]),
              },
            ]),
          },
        },
      ]);
    }
  }
  if (truth($context)) {
    invoke($evidence, "push", <dynamic>[
      <String, dynamic>{
        "rule": "bazi-natal-strength-context",
        "direction": $direction,
        "sources": <dynamic>[
          ["", textOf($person), " 月令"].join(),
          ["", textOf($person), " 根气与透干"].join(),
        ],
        "observation": "本人日主强弱观察条件",
        "facts": <String, dynamic>{"person": $person, ...fields($context)},
      },
    ]);
  }
  return $evidence;
  return absent;
}

dynamic v127_bazi_enrichment_enrichBaZi(dynamic self, List argv) {
  dynamic $a = arg(argv, 0);
  dynamic $b = arg(argv, 1);
  dynamic $evidence = <dynamic>[
    ...valuesOf(
      (truth((get($a, "status") != "unavailable"))
          ? callFn(v127_bazi_enrichment_natal, <dynamic>[$a, "A"])
          : <dynamic>[]),
    ),
    ...valuesOf(
      (truth((get($b, "status") != "unavailable"))
          ? callFn(v127_bazi_enrichment_natal, <dynamic>[$b, "B"])
          : <dynamic>[]),
    ),
  ];
  if (((truth((get($a, "status") == "unavailable")) || truth((get($b, "status") == "unavailable"))) ||
      truth((get($a, "rulesetVersion") != get($b, "rulesetVersion"))))) {
    return $evidence;
  }
  for (final loop21 in valuesOf(<dynamic>[
    <dynamic>[$a, $b, "A"],
    <dynamic>[$b, $a, "B"],
  ])) {
    final temp22 = valuesOf(loop21).toList();
    dynamic $source = arg(temp22, 0);
    dynamic $target = arg(temp22, 1);
    dynamic $person = arg(temp22, 2);
    {
      dynamic $day = invoke(get($source, "pillars"), "find", <dynamic>[
        (dynamic self, List argv) {
          final temp23 = arg(argv, 0);
          dynamic $position = get(temp23, "position");
          return ($position == "day");
        },
      ]);
      dynamic $year = invoke(get($target, "pillars"), "find", <dynamic>[
        (dynamic self, List argv) {
          final temp24 = arg(argv, 0);
          dynamic $position = get(temp24, "position");
          return ($position == "year");
        },
      ]);
      if ((((!truth(maybeGet($day, "stem")) || !truth(get($day, "branch"))) || !truth(maybeGet($year, "stem"))) ||
          !truth(get($year, "branch")))) {
        continue;
      }
      dynamic $label = get(get(lunarUtil, "SHI_SHEN"), keyOf(plus(get($year, "stem"), get($day, "stem"))));
      if (!truth($label)) {
        continue;
      }
      invoke($evidence, "push", <dynamic>[
        <String, dynamic>{
          "rule": "bazi-day-to-year",
          "direction": (truth(($person == "A")) ? "a_to_b" : "b_to_a"),
          "sources": <dynamic>[
            ["", textOf($person), " 日柱 ", textOf(get($day, "stem")), "", textOf(get($day, "branch")), ""].join(),
            [
              "",
              textOf((truth(($person == "A")) ? "B" : "A")),
              " 年柱 ",
              textOf(get($year, "stem")),
              "",
              textOf(get($year, "branch")),
              "",
            ].join(),
          ],
          "observation": "一方日柱对另一方年柱，明干十神以接收方年干为参照",
          "facts": <String, dynamic>{
            "observed": get($day, "stem"),
            "reference": get($year, "stem"),
            "sourceBranch": get($day, "branch"),
            "targetBranch": get($year, "branch"),
            "sourcePosition": "day",
            "targetPosition": "year",
            "label": $label,
            "sourceHiddenStems": invoke(
              invoke(callFn(v122_bazi_facts_knownHiddenStems, <dynamic>[$day]), "map", <dynamic>[
                (dynamic self, List argv) {
                  final temp25 = arg(argv, 0);
                  dynamic $stem = get(temp25, "stem");
                  return $stem;
                },
              ]),
              "join",
              <dynamic>[""],
            ),
            "targetHiddenStems": invoke(
              invoke(callFn(v122_bazi_facts_knownHiddenStems, <dynamic>[$year]), "map", <dynamic>[
                (dynamic self, List argv) {
                  final temp26 = arg(argv, 0);
                  dynamic $stem = get(temp26, "stem");
                  return $stem;
                },
              ]),
              "join",
              <dynamic>[""],
            ),
          },
        },
      ]);
    }
  }
  dynamic $nodes = invoke(
    <dynamic>[
      <dynamic>["A", $a],
      <dynamic>["B", $b],
    ],
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        final temp27 = valuesOf(arg(argv, 0)).toList();
        dynamic $person = arg(temp27, 0);
        dynamic $chart = arg(temp27, 1);
        return invoke(get($chart, "pillars"), "map", <dynamic>[
          (dynamic self, List argv) {
            final temp28 = arg(argv, 0);
            dynamic $position = get(temp28, "position");
            dynamic $stem = get(temp28, "stem");
            dynamic $branch = get(temp28, "branch");
            return <String, dynamic>{"person": $person, "position": $position, "stem": $stem, "branch": $branch};
          },
        ]);
      },
    ],
  );
  dynamic $completeBranches = invoke(
    <dynamic>[$a, $b],
    "every",
    <dynamic>[
      (dynamic self, List argv) {
        final temp29 = arg(argv, 0);
        dynamic $pillars = get(temp29, "pillars");
        return both(
          (get($pillars, "length") == 4),
          () => invoke($pillars, "every", <dynamic>[
            (dynamic self, List argv) {
              final temp30 = arg(argv, 0);
              dynamic $branch = get(temp30, "branch");
              return $branch;
            },
          ]),
        );
      },
    ],
  );
  for (final loop31 in valuesOf(
    invoke(v122_bazi_facts_groups, "filter", <dynamic>[
      (dynamic self, List argv) {
        final temp32 = arg(argv, 0);
        dynamic $kind = get(temp32, "kind");
        return ($kind == "三合");
      },
    ]),
  )) {
    final temp33 = loop31;
    dynamic $group = get(temp33, "branches");
    dynamic $element = get(temp33, "element");
    {
      if (!truth($completeBranches)) {
        continue;
      }
      dynamic $missingBranch = get($group, keyOf(1));
      if (truth(
        invoke($nodes, "some", <dynamic>[
          (dynamic self, List argv) {
            final temp34 = arg(argv, 0);
            dynamic $branch = get(temp34, "branch");
            return ($branch == $missingBranch);
          },
        ]),
      )) {
        continue;
      }
      dynamic $members = invoke($nodes, "filter", <dynamic>[
        (dynamic self, List argv) {
          final temp35 = arg(argv, 0);
          dynamic $branch = get(temp35, "branch");
          return both(
            $branch,
            () => invoke(<dynamic>[get($group, keyOf(0)), get($group, keyOf(2))], "includes", <dynamic>[$branch]),
          );
        },
      ]);
      if ((!truth(
            invoke(
              <dynamic>[get($group, keyOf(0)), get($group, keyOf(2))],
              "every",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $branch = arg(argv, 0);
                  return invoke($members, "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $node = arg(argv, 0);
                      return (get($node, "branch") == $branch);
                    },
                  ]);
                },
              ],
            ),
          ) ||
          !truth(
            invoke(
              <dynamic>["A", "B"],
              "every",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $person = arg(argv, 0);
                  return invoke($members, "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $node = arg(argv, 0);
                      return (get($node, "person") == $person);
                    },
                  ]);
                },
              ],
            ),
          ))) {
        continue;
      }
      dynamic $alsoNatal = invoke(
        <dynamic>["A", "B"],
        "some",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $person = arg(argv, 0);
            return invoke(
              <dynamic>[get($group, keyOf(0)), get($group, keyOf(2))],
              "every",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $branch = arg(argv, 0);
                  return invoke($members, "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $node = arg(argv, 0);
                      return both((get($node, "person") == $person), () => (get($node, "branch") == $branch));
                    },
                  ]);
                },
              ],
            );
          },
        ],
      );
      invoke($evidence, "push", <dynamic>[
        <String, dynamic>{
          "rule": "bazi-branch-arch",
          "direction": "mutual",
          "sources": <dynamic>[
            plus(
              "A ",
              invoke(
                invoke(
                  invoke($members, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      final temp37 = arg(argv, 0);
                      dynamic $person = get(temp37, "person");
                      return ($person == "A");
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      final temp36 = arg(argv, 0);
                      dynamic $position = get(temp36, "position");
                      dynamic $branch = get(temp36, "branch");
                      return plus(get(v122_bazi_facts_pillarLabels, keyOf($position)), $branch);
                    },
                  ],
                ),
                "join",
                <dynamic>["、"],
              ),
            ),
            plus(
              "B ",
              invoke(
                invoke(
                  invoke($members, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      final temp39 = arg(argv, 0);
                      dynamic $person = get(temp39, "person");
                      return ($person == "B");
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      final temp38 = arg(argv, 0);
                      dynamic $position = get(temp38, "position");
                      dynamic $branch = get(temp38, "branch");
                      return plus(get(v122_bazi_facts_pillarLabels, keyOf($position)), $branch);
                    },
                  ],
                ),
                "join",
                <dynamic>["、"],
              ),
            ),
          ],
          "observation": ["缺", textOf($missingBranch), "的拱合候选"].join(),
          "facts": <String, dynamic>{
            "combination": plus(get($group, keyOf(0)), get($group, keyOf(2))),
            "missingBranch": $missingBranch,
            "element": $element,
            "aBranches": invoke(
              invoke(
                invoke($members, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    final temp41 = arg(argv, 0);
                    dynamic $person = get(temp41, "person");
                    return ($person == "A");
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    final temp40 = arg(argv, 0);
                    dynamic $branch = get(temp40, "branch");
                    return $branch;
                  },
                ],
              ),
              "join",
              <dynamic>[""],
            ),
            "bBranches": invoke(
              invoke(
                invoke($members, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    final temp43 = arg(argv, 0);
                    dynamic $person = get(temp43, "person");
                    return ($person == "B");
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    final temp42 = arg(argv, 0);
                    dynamic $branch = get(temp42, "branch");
                    return $branch;
                  },
                ],
              ),
              "join",
              <dynamic>[""],
            ),
            "formation": (truth($alsoNatal) ? "also_natal" : "cross_only"),
          },
        },
      ]);
    }
  }
  for (final loop44 in valuesOf(v122_bazi_facts_stemPairs)) {
    dynamic $pair = loop44;
    {
      for (final loop45 in valuesOf($pair)) {
        dynamic $stem = loop45;
        {
          dynamic $partner = (truth((get($pair, keyOf(0)) == $stem)) ? get($pair, keyOf(1)) : get($pair, keyOf(0)));
          dynamic $targets = invoke($nodes, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $node = arg(argv, 0);
              return (get($node, "stem") == $stem);
            },
          ]);
          dynamic $candidates = invoke($nodes, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $node = arg(argv, 0);
              return (get($node, "stem") == $partner);
            },
          ]);
          if (((!truth(get($targets, "length")) || truth(relation(get($candidates, "length"), "<", 2))) ||
              !truth(
                invoke(
                  <dynamic>["A", "B"],
                  "every",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $person = arg(argv, 0);
                      return invoke(
                        <dynamic>[...valuesOf($targets), ...valuesOf($candidates)],
                        "some",
                        <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $node = arg(argv, 0);
                            return (get($node, "person") == $person);
                          },
                        ],
                      );
                    },
                  ],
                ),
              ))) {
            continue;
          }
          invoke($evidence, "push", <dynamic>[
            <String, dynamic>{
              "rule": "bazi-stem-competition",
              "direction": "mutual",
              "sources": <dynamic>[
                ["五合对象 ", textOf($stem), ""].join(),
                ["多个候选 ", textOf($partner), ""].join(),
              ],
              "observation": "天干五合多个候选接触",
              "facts": <String, dynamic>{
                "stem": $stem,
                "partner": $partner,
                "candidateCount": get($candidates, "length"),
                "members": invoke(
                  invoke(
                    <dynamic>[...valuesOf($targets), ...valuesOf($candidates)],
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $node = arg(argv, 0);
                        return [
                          "",
                          textOf(get($node, "person")),
                          ":",
                          textOf(get($node, "position")),
                          ":",
                          textOf(get($node, "stem")),
                          "",
                        ].join();
                      },
                    ],
                  ),
                  "join",
                  <dynamic>["|"],
                ),
              },
            },
          ]);
        }
      }
    }
  }
  return $evidence;
  return absent;
}
