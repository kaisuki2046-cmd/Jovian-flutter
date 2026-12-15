// GENERATED from src/features/synastry/control/bazi-facts.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v122_bazi_facts_pillarLabels = <String, dynamic>{"year": "年柱", "month": "月柱", "day": "日柱", "hour": "时柱"};
dynamic v122_bazi_facts_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v122_bazi_facts_elements = <dynamic>["木", "火", "土", "金", "水"];
dynamic v122_bazi_facts_stemElement = (dynamic self, List argv) {
  dynamic $stem = arg(argv, 0);
  return ((truth((kindOf($stem) == "string")) && truth((get($stem, "length") == 1)))
      ? invoke(mathClass, "floor", <dynamic>[
          (invoke(v122_bazi_facts_stems, "indexOf", <dynamic>[$stem]) / 2),
        ])
      : (-1));
};
dynamic v122_bazi_facts_knownHiddenStems(dynamic self, List argv) {
  final temp1 = arg(argv, 0);
  dynamic $branch = get(temp1, "branch");
  dynamic $hiddenStems = get(temp1, "hiddenStems");
  dynamic $ordered = (truth((maybeGet($branch, "length") == 1))
      ? get(get(lunarUtil, "ZHI_HIDE_GAN"), keyOf($branch))
      : absent);
  return ((truth($ordered) && truth(invoke(arrayFn, "isArray", <dynamic>[$hiddenStems])))
      ? invoke($ordered, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $stem = arg(argv, 0);
            dynamic $index = arg(argv, 1);
            return (truth(invoke($hiddenStems, "includes", <dynamic>[$stem]))
                ? <dynamic>[
                    <String, dynamic>{"stem": $stem, "rank": plus($index, 1)},
                  ]
                : <dynamic>[]);
          },
        ])
      : <dynamic>[]);
  return absent;
}

dynamic v122_bazi_facts_fullPillar(dynamic self, List argv) {
  dynamic $pillar = arg(argv, 0);
  final temp2 = $pillar;
  dynamic $position = get(temp2, "position");
  dynamic $stem = get(temp2, "stem");
  dynamic $branch = get(temp2, "branch");
  if ((((!truth($stem) || truth(relation(callFn(v122_bazi_facts_stemElement, <dynamic>[$stem]), "<", 0))) ||
          !truth($branch)) ||
      truth((get($branch, "length") != 1)))) {
    return null;
  }
  dynamic $expected = get(get(lunarUtil, "ZHI_HIDE_GAN"), keyOf($branch));
  dynamic $hidden = invoke(callFn(v122_bazi_facts_knownHiddenStems, <dynamic>[$pillar]), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $item = arg(argv, 0);
      return get($item, "stem");
    },
  ]);
  return (((truth(maybeGet($expected, "length")) &&
              truth((maybeGet(get($pillar, "hiddenStems"), "length") == get($expected, "length")))) &&
          truth((get($hidden, "length") == get($expected, "length"))))
      ? <String, dynamic>{"position": $position, "stem": $stem, "branch": $branch, "hidden": $hidden}
      : null);
  return absent;
}

dynamic v122_bazi_facts_stemPairs = <dynamic>["甲己", "乙庚", "丙辛", "丁壬", "戊癸"];
dynamic v122_bazi_facts_branchUnions = <dynamic>["子丑", "寅亥", "卯戌", "辰酉", "巳申", "午未"];
dynamic v122_bazi_facts_branchOppositions = <dynamic>["子午", "丑未", "寅申", "卯酉", "辰戌", "巳亥"];
dynamic v122_bazi_facts_stemPairElements = <dynamic>["土", "金", "水", "木", "火"];
dynamic v122_bazi_facts_stemClashes = <dynamic>["甲庚", "乙辛", "丙壬", "丁癸"];
dynamic v122_bazi_facts_harms = <dynamic>["子未", "丑午", "寅巳", "卯辰", "申亥", "酉戌"];
dynamic v122_bazi_facts_hasBranchHarm = (dynamic self, List argv) {
  dynamic $a = arg(argv, 0);
  dynamic $b = arg(argv, 1);
  return either(
    invoke(v122_bazi_facts_harms, "includes", <dynamic>[plus($a, $b)]),
    () => invoke(v122_bazi_facts_harms, "includes", <dynamic>[plus($b, $a)]),
  );
};
dynamic v122_bazi_facts_branchBreaks = <dynamic>["子酉", "丑辰", "寅亥", "卯午", "巳申", "未戌"];
dynamic v122_bazi_facts_branchPunishments = <dynamic>[
  "寅巳",
  "巳申",
  "申寅",
  "丑戌",
  "戌未",
  "未丑",
  "子卯",
  "卯子",
  "辰辰",
  "午午",
  "酉酉",
  "亥亥",
];
dynamic v122_bazi_facts_groups = <dynamic>[
  <String, dynamic>{"kind": "三合", "branches": "申子辰", "element": "水"},
  <String, dynamic>{"kind": "三合", "branches": "亥卯未", "element": "木"},
  <String, dynamic>{"kind": "三合", "branches": "寅午戌", "element": "火"},
  <String, dynamic>{"kind": "三合", "branches": "巳酉丑", "element": "金"},
  <String, dynamic>{"kind": "三会", "branches": "寅卯辰", "element": "木"},
  <String, dynamic>{"kind": "三会", "branches": "巳午未", "element": "火"},
  <String, dynamic>{"kind": "三会", "branches": "申酉戌", "element": "金"},
  <String, dynamic>{"kind": "三会", "branches": "亥子丑", "element": "水"},
  <String, dynamic>{"kind": "三刑", "branches": "寅巳申", "element": ""},
  <String, dynamic>{"kind": "三刑", "branches": "丑戌未", "element": ""},
];
dynamic v122_bazi_facts_pairIndex(dynamic self, List argv) {
  dynamic $pairs = arg(argv, 0);
  dynamic $a = arg(argv, 1);
  dynamic $b = arg(argv, 2);
  return invoke($pairs, "findIndex", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      return either(($pair == plus($a, $b)), () => ($pair == plus($b, $a)));
    },
  ]);
  return absent;
}

dynamic v122_bazi_facts_crossPillars(dynamic self, List argv) {
  dynamic $a = arg(argv, 0);
  dynamic $b = arg(argv, 1);
  dynamic $evidence = <dynamic>[];
  dynamic $fullBranches = invoke(
    <dynamic>[$a, $b],
    "every",
    <dynamic>[
      (dynamic self, List argv) {
        final temp3 = arg(argv, 0);
        dynamic $pillars = get(temp3, "pillars");
        return both(
          (get($pillars, "length") == 4),
          () => invoke($pillars, "every", <dynamic>[
            (dynamic self, List argv) {
              final temp4 = arg(argv, 0);
              dynamic $branch = get(temp4, "branch");
              return $branch;
            },
          ]),
        );
      },
    ],
  );
  for (final loop5 in valuesOf(get($a, "pillars"))) {
    dynamic $left = loop5;
    {
      for (final loop6 in valuesOf(get($b, "pillars"))) {
        dynamic $right = loop6;
        {
          dynamic $positions = <String, dynamic>{
            "aPosition": get($left, "position"),
            "bPosition": get($right, "position"),
          };
          if ((truth(get($left, "stem")) && truth(get($right, "stem")))) {
            dynamic $sources = <dynamic>[
              [
                "A ",
                textOf(get(v122_bazi_facts_pillarLabels, keyOf(get($left, "position")))),
                " ",
                textOf(get($left, "stem")),
                "",
              ].join(),
              [
                "B ",
                textOf(get(v122_bazi_facts_pillarLabels, keyOf(get($right, "position")))),
                " ",
                textOf(get($right, "stem")),
                "",
              ].join(),
            ];
            dynamic $combine = callFn(v122_bazi_facts_pairIndex, <dynamic>[
              v122_bazi_facts_stemPairs,
              get($left, "stem"),
              get($right, "stem"),
            ]);
            dynamic $facts = <String, dynamic>{
              ...fields($positions),
              "aStem": get($left, "stem"),
              "bStem": get($right, "stem"),
            };
            if (truth(relation($combine, ">=", 0))) {
              invoke($evidence, "push", <dynamic>[
                <String, dynamic>{
                  "rule": "stem-combination",
                  "direction": "mutual",
                  "sources": $sources,
                  "observation": [
                    "天干五合（",
                    textOf(get(v122_bazi_facts_stemPairElements, keyOf($combine))),
                    "为配对五行）",
                  ].join(),
                  "facts": <String, dynamic>{
                    ...fields($facts),
                    "pair": get(v122_bazi_facts_stemPairs, keyOf($combine)),
                    "combinationElement": get(v122_bazi_facts_stemPairElements, keyOf($combine)),
                  },
                },
              ]);
            }
            if (truth(
              relation(
                callFn(v122_bazi_facts_pairIndex, <dynamic>[
                  v122_bazi_facts_stemClashes,
                  get($left, "stem"),
                  get($right, "stem"),
                ]),
                ">=",
                0,
              ),
            )) {
              invoke($evidence, "push", <dynamic>[
                <String, dynamic>{
                  "rule": "stem-clash",
                  "direction": "mutual",
                  "sources": $sources,
                  "observation": "天干相冲",
                  "facts": $facts,
                },
              ]);
            }
          }
          if ((!truth(get($left, "branch")) || !truth(get($right, "branch")))) {
            continue;
          }
          final temp7 = valuesOf(<dynamic>[get($left, "branch"), get($right, "branch")]).toList();
          dynamic $aBranch = arg(temp7, 0);
          dynamic $bBranch = arg(temp7, 1);
          dynamic $sources = <dynamic>[
            [
              "A ",
              textOf(get(v122_bazi_facts_pillarLabels, keyOf(get($left, "position")))),
              " ",
              textOf($aBranch),
              "",
            ].join(),
            [
              "B ",
              textOf(get(v122_bazi_facts_pillarLabels, keyOf(get($right, "position")))),
              " ",
              textOf($bBranch),
              "",
            ].join(),
          ];
          dynamic $facts = <String, dynamic>{...fields($positions), "aBranch": $aBranch, "bBranch": $bBranch};
          for (final loop8 in valuesOf(<dynamic>[
            <dynamic>["branch-harm", "地支六害", v122_bazi_facts_harms],
            <dynamic>["branch-break", "地支六破", v122_bazi_facts_branchBreaks],
          ])) {
            final temp9 = valuesOf(loop8).toList();
            dynamic $rule = arg(temp9, 0);
            dynamic $label = arg(temp9, 1);
            dynamic $pairs = arg(temp9, 2);
            {
              if (truth(relation(callFn(v122_bazi_facts_pairIndex, <dynamic>[$pairs, $aBranch, $bBranch]), ">=", 0))) {
                invoke($evidence, "push", <dynamic>[
                  <String, dynamic>{
                    "rule": $rule,
                    "direction": "mutual",
                    "sources": $sources,
                    "observation": $label,
                    "facts": $facts,
                  },
                ]);
              }
            }
          }
          dynamic $forward = invoke(v122_bazi_facts_branchPunishments, "includes", <dynamic>[plus($aBranch, $bBranch)]);
          dynamic $reverse = invoke(v122_bazi_facts_branchPunishments, "includes", <dynamic>[plus($bBranch, $aBranch)]);
          if ((truth($forward) || truth($reverse))) {
            invoke($evidence, "push", <dynamic>[
              <String, dynamic>{
                "rule": "branch-punishment",
                "direction": ((truth($forward) && truth($reverse))
                    ? "mutual"
                    : (truth($forward) ? "a_to_b" : "b_to_a")),
                "sources": $sources,
                "observation": (truth(($aBranch == $bBranch)) ? "同支自刑对应" : "地支相刑"),
                "facts": <String, dynamic>{
                  ...fields($facts),
                  "kind": (truth(($aBranch == $bBranch))
                      ? "self"
                      : ((truth((plus($aBranch, $bBranch) == "子卯")) || truth((plus($aBranch, $bBranch) == "卯子")))
                            ? "mutual"
                            : "directed")),
                },
              },
            ]);
          }
        }
      }
    }
  }
  for (final loop10 in valuesOf(v122_bazi_facts_groups)) {
    final temp11 = loop10;
    dynamic $kind = get(temp11, "kind");
    dynamic $branches = get(temp11, "branches");
    dynamic $element = get(temp11, "element");
    {
      dynamic $candidates = (truth(($kind == "三合"))
          ? <dynamic>[
              $branches,
              plus(get($branches, keyOf(0)), get($branches, keyOf(1))),
              plus(get($branches, keyOf(1)), get($branches, keyOf(2))),
            ]
          : <dynamic>[$branches]);
      for (final loop12 in valuesOf($candidates)) {
        dynamic $combination = loop12;
        {
          dynamic $involved = (dynamic self, List argv) {
            dynamic $chart = arg(argv, 0);
            return invoke(get($chart, "pillars"), "filter", <dynamic>[
              (dynamic self, List argv) {
                final temp13 = arg(argv, 0);
                dynamic $branch = get(temp13, "branch");
                return both($branch, () => invoke($combination, "includes", <dynamic>[$branch]));
              },
            ]);
          };
          dynamic $left = callFn($involved, <dynamic>[$a]);
          dynamic $right = callFn($involved, <dynamic>[$b]);
          if (((!truth(get($left, "length")) || !truth(get($right, "length"))) ||
              !truth(
                invoke(
                  <dynamic>[...valuesOf($combination)],
                  "every",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $branch = arg(argv, 0);
                      return invoke(
                        <dynamic>[...valuesOf($left), ...valuesOf($right)],
                        "some",
                        <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $pillar = arg(argv, 0);
                            return (get($pillar, "branch") == $branch);
                          },
                        ],
                      );
                    },
                  ],
                ),
              ))) {
            continue;
          }
          dynamic $format = (dynamic self, List argv) {
            dynamic $items = arg(argv, 0);
            return invoke(
              invoke($items, "map", <dynamic>[
                (dynamic self, List argv) {
                  final temp14 = arg(argv, 0);
                  dynamic $position = get(temp14, "position");
                  dynamic $branch = get(temp14, "branch");
                  return [
                    "",
                    textOf(get(v122_bazi_facts_pillarLabels, keyOf($position))),
                    " ",
                    textOf($branch),
                    "",
                  ].join();
                },
              ]),
              "join",
              <dynamic>["、"],
            );
          };
          dynamic $complete = ($combination == $branches);
          dynamic $label = (truth($complete) ? $kind : "半合");
          dynamic $alsoNatal = invoke(
            <dynamic>[$left, $right],
            "some",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $items = arg(argv, 0);
                return invoke(
                  <dynamic>[...valuesOf($combination)],
                  "every",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $branch = arg(argv, 0);
                      return invoke($items, "some", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $pillar = arg(argv, 0);
                          return (get($pillar, "branch") == $branch);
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
              "rule": "branch-group",
              "direction": "mutual",
              "sources": <dynamic>[
                [
                  "A ",
                  textOf(callFn($format, <dynamic>[$left])),
                  "",
                ].join(),
                [
                  "B ",
                  textOf(callFn($format, <dynamic>[$right])),
                  "",
                ].join(),
              ],
              "observation": ["地支", textOf($label), "组合 · ", textOf($combination), ""].join(),
              "facts": <String, dynamic>{
                "kind": $label,
                "combination": $combination,
                "element": $element,
                "formation": (truth($alsoNatal) ? "also_natal" : (truth($fullBranches) ? "cross_only" : "unknown")),
                "aBranches": invoke(
                  invoke($left, "map", <dynamic>[
                    (dynamic self, List argv) {
                      final temp15 = arg(argv, 0);
                      dynamic $branch = get(temp15, "branch");
                      return $branch;
                    },
                  ]),
                  "join",
                  <dynamic>[""],
                ),
                "bBranches": invoke(
                  invoke($right, "map", <dynamic>[
                    (dynamic self, List argv) {
                      final temp16 = arg(argv, 0);
                      dynamic $branch = get(temp16, "branch");
                      return $branch;
                    },
                  ]),
                  "join",
                  <dynamic>[""],
                ),
                "aPositions": invoke(
                  invoke($left, "map", <dynamic>[
                    (dynamic self, List argv) {
                      final temp17 = arg(argv, 0);
                      dynamic $position = get(temp17, "position");
                      return $position;
                    },
                  ]),
                  "join",
                  <dynamic>[","],
                ),
                "bPositions": invoke(
                  invoke($right, "map", <dynamic>[
                    (dynamic self, List argv) {
                      final temp18 = arg(argv, 0);
                      dynamic $position = get(temp18, "position");
                      return $position;
                    },
                  ]),
                  "join",
                  <dynamic>[","],
                ),
              },
            },
          ]);
          if (truth($complete)) {
            break;
          }
        }
      }
    }
  }
  return $evidence;
  return absent;
}

dynamic v122_bazi_facts_natalMarkerOverlays(dynamic self, List argv) {
  dynamic $source = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  dynamic $from = arg(argv, 2);
  dynamic $to = (truth(($from == "A")) ? "B" : "A");
  dynamic $direction = (truth(($from == "A")) ? "a_to_b" : "b_to_a");
  return invoke(get($source, "pillars"), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp19 = arg(argv, 0);
      dynamic $position = get(temp19, "position");
      dynamic $branch = get(temp19, "branch");
      dynamic $shenSha = get(temp19, "shenSha");
      if ((!truth($branch) || !truth(get($shenSha, "length")))) {
        return <dynamic>[];
      }
      return invoke(
        invoke(get($target, "pillars"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $item = arg(argv, 0);
            return (get($item, "branch") == $branch);
          },
        ]),
        "flatMap",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $item = arg(argv, 0);
            return invoke($shenSha, "map", <dynamic>[
              (dynamic self, List argv) {
                final temp20 = arg(argv, 0);
                dynamic $name = get(temp20, "name");
                dynamic $sourcePillars = get(temp20, "sourcePillars");
                return <String, dynamic>{
                  "rule": "cross-branch-natal-marker",
                  "direction": $direction,
                  "sources": <dynamic>[
                    [
                      "",
                      textOf($from),
                      " ",
                      textOf(get(v122_bazi_facts_pillarLabels, keyOf($position))),
                      " ",
                      textOf($branch),
                      " · ",
                      textOf($name),
                      "",
                    ].join(),
                    [
                      "",
                      textOf($to),
                      " ",
                      textOf(get(v122_bazi_facts_pillarLabels, keyOf(get($item, "position")))),
                      " ",
                      textOf($branch),
                      "",
                    ].join(),
                  ],
                  "observation": "本命神煞同支对照",
                  "facts": <String, dynamic>{
                    "name": $name,
                    "branch": $branch,
                    "sourcePosition": $position,
                    "targetPosition": get($item, "position"),
                    "sourcePillars": invoke($sourcePillars, "join", <dynamic>[","]),
                  },
                };
              },
            ]);
          },
        ],
      );
      return absent;
    },
  ]);
  return absent;
}

dynamic v122_bazi_facts_tenGods(dynamic self, List argv) {
  dynamic $source = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  dynamic $from = arg(argv, 2);
  dynamic $reference = maybeGet(
    invoke(get($target, "pillars"), "find", <dynamic>[
      (dynamic self, List argv) {
        final temp21 = arg(argv, 0);
        dynamic $position = get(temp21, "position");
        return ($position == "day");
      },
    ]),
    "stem",
  );
  if (!truth($reference)) {
    return <dynamic>[];
  }
  dynamic $to = (truth(($from == "A")) ? "B" : "A");
  dynamic $direction = (truth(($from == "A")) ? "a_to_b" : "b_to_a");
  return invoke(get($source, "pillars"), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pillar = arg(argv, 0);
      final temp22 = $pillar;
      dynamic $position = get(temp22, "position");
      dynamic $stem = get(temp22, "stem");
      dynamic $branch = get(temp22, "branch");
      dynamic $candidates = <dynamic>[
        ...valuesOf(
          (truth($stem)
              ? <dynamic>[
                  <String, dynamic>{"observed": $stem, "layer": "visible", "rank": 0},
                ]
              : <dynamic>[]),
        ),
        ...valuesOf(
          invoke(callFn(v122_bazi_facts_knownHiddenStems, <dynamic>[$pillar]), "map", <dynamic>[
            (dynamic self, List argv) {
              final temp23 = arg(argv, 0);
              dynamic $observed = get(temp23, "stem");
              dynamic $rank = get(temp23, "rank");
              return <String, dynamic>{"observed": $observed, "layer": "hidden", "rank": $rank};
            },
          ]),
        ),
      ];
      return invoke($candidates, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          final temp24 = arg(argv, 0);
          dynamic $observed = get(temp24, "observed");
          dynamic $layer = get(temp24, "layer");
          dynamic $rank = get(temp24, "rank");
          dynamic $label = get(get(lunarUtil, "SHI_SHEN"), keyOf(plus($reference, $observed)));
          dynamic $location = (truth(($layer == "hidden"))
              ? ["", textOf(fallback($branch, () => "")), "藏", textOf($observed), ""].join()
              : $observed);
          return (truth($label)
              ? <dynamic>[
                  <String, dynamic>{
                    "rule": "cross-pillar-ten-god",
                    "direction": $direction,
                    "observation": ["跨盘柱位十神 · ", textOf($label), ""].join(),
                    "sources": <dynamic>[
                      [
                        "",
                        textOf($from),
                        " ",
                        textOf(get(v122_bazi_facts_pillarLabels, keyOf($position))),
                        " ",
                        textOf($location),
                        "",
                      ].join(),
                      ["", textOf($to), " 日干 ", textOf($reference), ""].join(),
                    ],
                    "facts": <String, dynamic>{
                      "position": $position,
                      "observed": $observed,
                      "reference": $reference,
                      "label": $label,
                      "layer": $layer,
                      "rank": $rank,
                    },
                  },
                ]
              : <dynamic>[]);
          return absent;
        },
      ]);
      return absent;
    },
  ]);
  return absent;
}

dynamic v122_bazi_facts_strengthContext(dynamic self, List argv) {
  dynamic $chart = arg(argv, 0);
  if ((truth((get($chart, "status") != "complete")) || truth((get(get($chart, "pillars"), "length") != 4)))) {
    return null;
  }
  dynamic $pillars = invoke(get($chart, "pillars"), "map", <dynamic>[v122_bazi_facts_fullPillar]);
  if (!truth(
    invoke($pillars, "every", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pillar = arg(argv, 0);
        return ($pillar != null);
      },
    ]),
  )) {
    return null;
  }
  dynamic $positions = construct(setFn, <dynamic>[
    invoke($pillars, "map", <dynamic>[
      (dynamic self, List argv) {
        final temp25 = arg(argv, 0);
        dynamic $position = get(temp25, "position");
        return $position;
      },
    ]),
  ]);
  if (!truth(
    invoke(invoke(objectClass, "keys", <dynamic>[v122_bazi_facts_pillarLabels]), "every", <dynamic>[
      (dynamic self, List argv) {
        dynamic $position = arg(argv, 0);
        return invoke($positions, "has", <dynamic>[$position]);
      },
    ]),
  )) {
    return null;
  }
  dynamic $dayStem = get(
    invoke($pillars, "find", <dynamic>[
      (dynamic self, List argv) {
        final temp26 = arg(argv, 0);
        dynamic $position = get(temp26, "position");
        return ($position == "day");
      },
    ]),
    "stem",
  );
  dynamic $month = invoke($pillars, "find", <dynamic>[
    (dynamic self, List argv) {
      final temp27 = arg(argv, 0);
      dynamic $position = get(temp27, "position");
      return ($position == "month");
    },
  ]);
  dynamic $dayElement = callFn(v122_bazi_facts_stemElement, <dynamic>[$dayStem]);
  dynamic $monthMainStem = get(get($month, "hidden"), keyOf(0));
  dynamic $elementRelation = (dynamic self, List argv) {
    dynamic $stem = arg(argv, 0);
    return remainder(plus((callFn(v122_bazi_facts_stemElement, <dynamic>[$stem]) - $dayElement), 5), 5);
  };
  dynamic $monthRelation = get(<dynamic>[
    "peer",
    "output",
    "wealth",
    "officer",
    "resource",
  ], keyOf(callFn($elementRelation, <dynamic>[$monthMainStem])));
  dynamic $roots = invoke($pillars, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp28 = arg(argv, 0);
      dynamic $position = get(temp28, "position");
      dynamic $hidden = get(temp28, "hidden");
      dynamic $rank = invoke($hidden, "findIndex", <dynamic>[
        (dynamic self, List argv) {
          dynamic $stem = arg(argv, 0);
          return (callFn(v122_bazi_facts_stemElement, <dynamic>[$stem]) == $dayElement);
        },
      ]);
      return (truth(relation($rank, ">=", 0))
          ? <dynamic>[
              <String, dynamic>{"position": $position, "rank": plus($rank, 1)},
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  dynamic $visible = invoke($pillars, "filter", <dynamic>[
    (dynamic self, List argv) {
      final temp29 = arg(argv, 0);
      dynamic $position = get(temp29, "position");
      dynamic $stem = get(temp29, "stem");
      return both(
        ($position != "day"),
        () => invoke(
          <dynamic>[0, 4],
          "includes",
          <dynamic>[
            callFn($elementRelation, <dynamic>[$stem]),
          ],
        ),
      );
    },
  ]);
  return <String, dynamic>{
    "dayStem": $dayStem,
    "dayElement": get(v122_bazi_facts_elements, keyOf($dayElement)),
    "monthBranch": get($month, "branch"),
    "monthMainStem": $monthMainStem,
    "monthRelation": $monthRelation,
    "rootCount": get($roots, "length"),
    "mainQiRoots": get(
      invoke($roots, "filter", <dynamic>[
        (dynamic self, List argv) {
          final temp30 = arg(argv, 0);
          dynamic $rank = get(temp30, "rank");
          return ($rank == 1);
        },
      ]),
      "length",
    ),
    "rootPositions": invoke(
      invoke($roots, "map", <dynamic>[
        (dynamic self, List argv) {
          final temp31 = arg(argv, 0);
          dynamic $position = get(temp31, "position");
          dynamic $rank = get(temp31, "rank");
          return ["", textOf($position), ":", textOf($rank), ""].join();
        },
      ]),
      "join",
      <dynamic>[","],
    ),
    "visibleSupportCount": get($visible, "length"),
    "visibleSupportPositions": invoke(
      invoke($visible, "map", <dynamic>[
        (dynamic self, List argv) {
          final temp32 = arg(argv, 0);
          dynamic $position = get(temp32, "position");
          return $position;
        },
      ]),
      "join",
      <dynamic>[","],
    ),
  };
  return absent;
}

dynamic v122_bazi_facts_compareBaZiDetails(dynamic self, List argv) {
  dynamic $a = arg(argv, 0);
  dynamic $b = arg(argv, 1);
  dynamic $evidence = <dynamic>[
    ...valuesOf(callFn(v122_bazi_facts_crossPillars, <dynamic>[$a, $b])),
    ...valuesOf(callFn(v122_bazi_facts_tenGods, <dynamic>[$a, $b, "A"])),
    ...valuesOf(callFn(v122_bazi_facts_tenGods, <dynamic>[$b, $a, "B"])),
    ...valuesOf(callFn(v122_bazi_facts_natalMarkerOverlays, <dynamic>[$a, $b, "A"])),
    ...valuesOf(callFn(v122_bazi_facts_natalMarkerOverlays, <dynamic>[$b, $a, "B"])),
  ];
  dynamic $left = callFn(v122_bazi_facts_strengthContext, <dynamic>[$a]);
  dynamic $right = callFn(v122_bazi_facts_strengthContext, <dynamic>[$b]);
  if ((truth($left) && truth($right))) {
    dynamic $describe = (dynamic self, List argv) {
      dynamic $facts = arg(argv, 0);
      return [
        "日主 ",
        textOf(get($facts, "dayStem")),
        " · 月支 ",
        textOf(get($facts, "monthBranch")),
        " · 通根 ",
        textOf(get($facts, "rootCount")),
        " 柱 · 透出比印 ",
        textOf(get($facts, "visibleSupportCount")),
        " 柱",
      ].join();
    };
    invoke($evidence, "push", <dynamic>[
      <String, dynamic>{
        "rule": "day-master-strength-context",
        "direction": "mutual",
        "sources": <dynamic>[
          [
            "A ",
            textOf(callFn($describe, <dynamic>[$left])),
            "",
          ].join(),
          [
            "B ",
            textOf(callFn($describe, <dynamic>[$right])),
            "",
          ].join(),
        ],
        "observation": "日主强弱观察条件",
        "facts": <String, dynamic>{
          "aDayStem": get($left, "dayStem"),
          "bDayStem": get($right, "dayStem"),
          "aDayElement": get($left, "dayElement"),
          "bDayElement": get($right, "dayElement"),
          "aMonthBranch": get($left, "monthBranch"),
          "bMonthBranch": get($right, "monthBranch"),
          "aMonthMainStem": get($left, "monthMainStem"),
          "bMonthMainStem": get($right, "monthMainStem"),
          "aMonthRelation": get($left, "monthRelation"),
          "bMonthRelation": get($right, "monthRelation"),
          "aRootCount": get($left, "rootCount"),
          "bRootCount": get($right, "rootCount"),
          "aMainQiRoots": get($left, "mainQiRoots"),
          "bMainQiRoots": get($right, "mainQiRoots"),
          "aRootPositions": get($left, "rootPositions"),
          "bRootPositions": get($right, "rootPositions"),
          "aVisibleSupportCount": get($left, "visibleSupportCount"),
          "bVisibleSupportCount": get($right, "visibleSupportCount"),
          "aVisibleSupportPositions": get($left, "visibleSupportPositions"),
          "bVisibleSupportPositions": get($right, "visibleSupportPositions"),
        },
      },
    ]);
    for (final loop33 in valuesOf($evidence)) {
      dynamic $item = loop33;
      {
        if (!truth(
          invoke(
            <dynamic>["stem-combination", "stem-clash", "branch-group"],
            "includes",
            <dynamic>[get($item, "rule")],
          ),
        )) {
          continue;
        }
        put($item, "facts", <String, dynamic>{
          ...fields(get($item, "facts")),
          "aMonthRelation": get($left, "monthRelation"),
          "bMonthRelation": get($right, "monthRelation"),
          "aRootCount": get($left, "rootCount"),
          "bRootCount": get($right, "rootCount"),
          "aMainQiRoots": get($left, "mainQiRoots"),
          "bMainQiRoots": get($right, "mainQiRoots"),
          "aVisibleSupportCount": get($left, "visibleSupportCount"),
          "bVisibleSupportCount": get($right, "visibleSupportCount"),
        });
      }
    }
  }
  return <String, dynamic>{
    "evidence": $evidence,
    "strengthAvailable": callFn(booleanFn, <dynamic>[both($left, () => $right)]),
  };
  return absent;
}
