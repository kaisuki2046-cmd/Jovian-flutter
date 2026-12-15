// GENERATED from src/features/destiny/control/bazi-analysis.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v13_bazi_analysis_positions = <dynamic>["year", "month", "day", "hour"];
dynamic v13_bazi_analysis_elements = <dynamic>["木", "火", "土", "金", "水"];
dynamic v13_bazi_analysis_earth = "子丑寅卯辰巳午未申酉戌亥";
dynamic v13_bazi_analysis_heaven = "甲乙丙丁戊己庚辛壬癸";
dynamic v13_bazi_analysis_tenGodNames = <dynamic>["比肩", "劫财", "食神", "伤官", "偏财", "正财", "七杀", "正官", "偏印", "正印"];
dynamic v13_bazi_analysis_stemIds = <dynamic>["jia", "yi", "bing", "ding", "wu", "ji", "geng", "xin", "ren", "gui"];
dynamic v13_bazi_analysis_branchIds = <dynamic>[
  "zi",
  "chou",
  "yin",
  "mao",
  "chen",
  "si",
  "wu",
  "wei",
  "shen",
  "you",
  "xu",
  "hai",
];
dynamic v13_bazi_analysis_branchElements = <dynamic>["水", "土", "木", "木", "土", "火", "火", "土", "金", "金", "土", "水"];
dynamic v13_bazi_analysis_evaluated = "evaluated";
dynamic v13_bazi_analysis_baziAnalysisVersion = "natal-l1-l2-v2";
dynamic v13_bazi_analysis_properties(dynamic self, List argv) {
  dynamic $name = arg(argv, 0);
  dynamic $kind = arg(argv, 1);
  dynamic $idx = invoke(
    (truth(($kind == "stem")) ? v13_bazi_analysis_heaven : v13_bazi_analysis_earth),
    "indexOf",
    <dynamic>[$name],
  );
  return <String, dynamic>{
    "id": plus(
      plus($kind, ":"),
      (truth(($kind == "stem"))
          ? get(v13_bazi_analysis_stemIds, keyOf($idx))
          : get(v13_bazi_analysis_branchIds, keyOf($idx))),
    ),
    "name": $name,
    "element": (truth(($kind == "stem"))
        ? get(v13_bazi_analysis_elements, keyOf(invoke(mathClass, "floor", <dynamic>[($idx / 2)])))
        : get(v13_bazi_analysis_branchElements, keyOf($idx))),
    "polarity": (truth((remainder($idx, 2) == 0)) ? "阳" : "阴"),
  };
  return absent;
}

dynamic v13_bazi_analysis_elementRelation(dynamic self, List argv) {
  dynamic $from = arg(argv, 0);
  dynamic $to = arg(argv, 1);
  dynamic $distance = remainder(
    plus(
      (invoke(v13_bazi_analysis_elements, "indexOf", <dynamic>[$to]) -
          invoke(v13_bazi_analysis_elements, "indexOf", <dynamic>[$from])),
      get(v13_bazi_analysis_elements, "length"),
    ),
    get(v13_bazi_analysis_elements, "length"),
  );
  return get(<dynamic>["同类", "生", "克", "被克", "被生"], keyOf($distance));
  return absent;
}

dynamic v13_bazi_analysis_countElements(dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  dynamic $counts = <String, dynamic>{"木": 0, "火": 0, "土": 0, "金": 0, "水": 0};
  for (final loop1 in valuesOf($values)) {
    dynamic $value = loop1;
    {
      put($counts, keyOf($value), plus(get($counts, keyOf($value)), 1));
    }
  }
  return $counts;
  return absent;
}

dynamic v13_bazi_analysis_pillarFacts(dynamic self, List argv) {
  dynamic $chart = arg(argv, 0);
  dynamic $position = arg(argv, 1);
  dynamic $ganZhi = get($chart, keyOf($position));
  dynamic $stem = callFn(v13_bazi_analysis_properties, <dynamic>[get($ganZhi, keyOf(0)), "stem"]);
  dynamic $branch = callFn(v13_bazi_analysis_properties, <dynamic>[get($ganZhi, keyOf(1)), "branch"]);
  dynamic $legacyHiddenStems = get(get(get($chart, "tenGods"), keyOf($position)), "hiddenStems");
  dynamic $hiddenStems = (truth((get($branch, "name") == "巳"))
      ? invoke(
          <dynamic>[...valuesOf($legacyHiddenStems)],
          "sort",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $a = arg(argv, 0);
              dynamic $b = arg(argv, 1);
              return (invoke("丙戊庚", "indexOf", <dynamic>[get($a, "stem")]) -
                  invoke("丙戊庚", "indexOf", <dynamic>[get($b, "stem")]));
            },
          ],
        )
      : $legacyHiddenStems);
  return <String, dynamic>{
    "position": $position,
    "ganZhi": $ganZhi,
    "stem": $stem,
    "branch": $branch,
    "tenGod": get(get(get($chart, "tenGods"), keyOf($position)), "heavenlyStem"),
    "hiddenStems": invoke($hiddenStems, "map", <dynamic>[
      (dynamic self, List argv) {
        final temp2 = arg(argv, 0);
        dynamic $stem = get(temp2, "stem");
        dynamic $tenGod = get(temp2, "tenGod");
        dynamic $index = arg(argv, 1);
        return <String, dynamic>{
          ...fields(callFn(v13_bazi_analysis_properties, <dynamic>[$stem, "stem"])),
          "position": $position,
          "branch": get($branch, "name"),
          "tenGod": $tenGod,
          "order": plus($index, 1),
          "role": get(<dynamic>["本气", "中气", "余气"], keyOf($index)),
        };
      },
    ]),
    "shenSha": get(get($chart, "shenSha"), keyOf($position)),
  };
  return absent;
}

dynamic v13_bazi_analysis_tenGodIndex(dynamic self, List argv) {
  dynamic $pillars = arg(argv, 0);
  return invoke(v13_bazi_analysis_tenGodNames, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $name = arg(argv, 0);
      dynamic $exposed = invoke(
        invoke($pillars, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $p = arg(argv, 0);
            return (get($p, "tenGod") == $name);
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $p = arg(argv, 0);
            return <String, dynamic>{
              "position": get($p, "position"),
              "ganZhi": get($p, "ganZhi"),
              "stem": get(get($p, "stem"), "name"),
              "element": get(get($p, "stem"), "element"),
            };
          },
        ],
      );
      dynamic $hidden = invoke($pillars, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $p = arg(argv, 0);
          return invoke(
            invoke(get($p, "hiddenStems"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $s = arg(argv, 0);
                return (get($s, "tenGod") == $name);
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $s = arg(argv, 0);
                return <String, dynamic>{
                  "position": get($p, "position"),
                  "ganZhi": get($p, "ganZhi"),
                  "stem": get($s, "name"),
                  "element": get($s, "element"),
                  "branch": get($s, "branch"),
                  "role": get($s, "role"),
                };
              },
            ],
          );
        },
      ]);
      return <String, dynamic>{
        "name": $name,
        "count": plus(get($exposed, "length"), get($hidden, "length")),
        "exposed": $exposed,
        "hidden": $hidden,
      };
      return absent;
    },
  ]);
  return absent;
}

dynamic v13_bazi_analysis_buildL1(dynamic self, List argv) {
  dynamic $chart = arg(argv, 0);
  dynamic $pillars = invoke(v13_bazi_analysis_positions, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $position = arg(argv, 0);
      return callFn(v13_bazi_analysis_pillarFacts, <dynamic>[$chart, $position]);
    },
  ]);
  final temp3 = valuesOf($pillars).toList();
  dynamic $month = arg(temp3, 1);
  dynamic $day = arg(temp3, 2);
  dynamic $branchIndex = invoke(v13_bazi_analysis_earth, "indexOf", <dynamic>[get(get($month, "branch"), "name")]);
  return <String, dynamic>{
    "status": v13_bazi_analysis_evaluated,
    "pillars": $pillars,
    "dayMaster": <String, dynamic>{
      "position": get($day, "position"),
      "stem": get($day, "stem"),
      "seat": get($day, "branch"),
    },
    "tenGodIndex": callFn(v13_bazi_analysis_tenGodIndex, <dynamic>[$pillars]),
    "elements": <String, dynamic>{
      "stems": callFn(v13_bazi_analysis_countElements, <dynamic>[
        invoke($pillars, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $p = arg(argv, 0);
            return get(get($p, "stem"), "element");
          },
        ]),
      ]),
      "branches": callFn(v13_bazi_analysis_countElements, <dynamic>[
        invoke($pillars, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $p = arg(argv, 0);
            return get(get($p, "branch"), "element");
          },
        ]),
      ]),
      "hiddenStems": callFn(v13_bazi_analysis_countElements, <dynamic>[
        invoke($pillars, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $p = arg(argv, 0);
            return invoke(get($p, "hiddenStems"), "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $s = arg(argv, 0);
                return get($s, "element");
              },
            ]);
          },
        ]),
      ]),
      "byPillar": invoke($pillars, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $p = arg(argv, 0);
          return <String, dynamic>{
            "position": get($p, "position"),
            "stem": get(get($p, "stem"), "element"),
            "branch": get(get($p, "branch"), "element"),
            "hiddenStems": callFn(v13_bazi_analysis_countElements, <dynamic>[
              invoke(get($p, "hiddenStems"), "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $s = arg(argv, 0);
                  return get($s, "element");
                },
              ]),
            ]),
          };
        },
      ]),
      "present": invoke(v13_bazi_analysis_elements, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $element = arg(argv, 0);
          return invoke($pillars, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $p = arg(argv, 0);
              return either(
                either(
                  (get(get($p, "stem"), "element") == $element),
                  () => (get(get($p, "branch"), "element") == $element),
                ),
                () => invoke(get($p, "hiddenStems"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $s = arg(argv, 0);
                    return (get($s, "element") == $element);
                  },
                ]),
              );
            },
          ]);
        },
      ]),
    },
    "monthCommand": <String, dynamic>{
      "position": get($month, "position"),
      "branch": get($month, "branch"),
      "hiddenStems": get($month, "hiddenStems"),
      "season": get(<dynamic>[
        "春",
        "夏",
        "秋",
        "冬",
      ], keyOf(invoke(mathClass, "floor", <dynamic>[(remainder(plus($branchIndex, 10), 12) / 3)]))),
      "elementRelations": invoke(v13_bazi_analysis_elements, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $element = arg(argv, 0);
          return <String, dynamic>{
            "element": $element,
            "relation": callFn(v13_bazi_analysis_elementRelation, <dynamic>[
              get(get($month, "branch"), "element"),
              $element,
            ]),
          };
        },
      ]),
    },
  };
  return absent;
}

dynamic v13_bazi_analysis_stemCombinations = construct(mapFn, <dynamic>[
  <dynamic>[
    <dynamic>["甲己", "土"],
    <dynamic>["乙庚", "金"],
    <dynamic>["丙辛", "水"],
    <dynamic>["丁壬", "木"],
    <dynamic>["戊癸", "火"],
  ],
]);
dynamic v13_bazi_analysis_branchPairs = <dynamic>[
  <dynamic>[
    "六合",
    <dynamic>["子丑", "寅亥", "卯戌", "辰酉", "巳申", "午未"],
  ],
  <dynamic>[
    "六冲",
    <dynamic>["子午", "丑未", "寅申", "卯酉", "辰戌", "巳亥"],
  ],
  <dynamic>[
    "六害",
    <dynamic>["子未", "丑午", "寅巳", "卯辰", "申亥", "酉戌"],
  ],
  <dynamic>[
    "相破",
    <dynamic>["子酉", "丑辰", "寅亥", "卯午", "巳申", "未戌"],
  ],
  <dynamic>[
    "相刑",
    <dynamic>["子卯"],
  ],
];
dynamic v13_bazi_analysis_branchGroups = <dynamic>[
  <dynamic>[
    "三合",
    <dynamic>["申子辰", "亥卯未", "寅午戌", "巳酉丑"],
  ],
  <dynamic>[
    "三会",
    <dynamic>["寅卯辰", "巳午未", "申酉戌", "亥子丑"],
  ],
  <dynamic>[
    "三刑",
    <dynamic>["寅巳申", "丑戌未"],
  ],
];
dynamic v13_bazi_analysis_stemBranchRelations(dynamic self, List argv) {
  dynamic $pillars = arg(argv, 0);
  dynamic $stems = <dynamic>[];
  dynamic $branches = <dynamic>[];
  for (final loop4 in valuesOf(invoke($pillars, "entries", <dynamic>[]))) {
    final temp5 = valuesOf(loop4).toList();
    dynamic $index = arg(temp5, 0);
    dynamic $first = arg(temp5, 1);
    {
      for (final loop6 in valuesOf(invoke($pillars, "slice", <dynamic>[plus($index, 1)]))) {
        dynamic $second = loop6;
        {
          dynamic $a = get(get($first, "stem"), "name");
          dynamic $b = get(get($second, "stem"), "name");
          dynamic $combinationElement = fallback(
            invoke(v13_bazi_analysis_stemCombinations, "get", <dynamic>[plus($a, $b)]),
            () => invoke(v13_bazi_analysis_stemCombinations, "get", <dynamic>[plus($b, $a)]),
          );
          invoke($stems, "push", <dynamic>[
            <String, dynamic>{
              "positions": <dynamic>[get($first, "position"), get($second, "position")],
              "stems": <dynamic>[$a, $b],
              "relation": callFn(v13_bazi_analysis_elementRelation, <dynamic>[
                get(get($first, "stem"), "element"),
                get(get($second, "stem"), "element"),
              ]),
              ...fields(
                both(
                  $combinationElement,
                  () => <String, dynamic>{"combination": "五合", "traditionalElement": $combinationElement},
                ),
              ),
            },
          ]);
          dynamic $c = get(get($first, "branch"), "name");
          dynamic $d = get(get($second, "branch"), "name");
          dynamic $pair = <dynamic>[get($first, "position"), get($second, "position")];
          for (final loop7 in valuesOf(v13_bazi_analysis_branchPairs)) {
            final temp8 = valuesOf(loop7).toList();
            dynamic $type = arg(temp8, 0);
            dynamic $patterns = arg(temp8, 1);
            {
              dynamic $pattern = invoke($patterns, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $p = arg(argv, 0);
                  return either(($p == plus($c, $d)), () => ($p == plus($d, $c)));
                },
              ]);
              if (truth($pattern)) {
                invoke($branches, "push", <dynamic>[
                  <String, dynamic>{
                    "type": $type,
                    "pattern": $pattern,
                    "state": "complete",
                    "positions": $pair,
                    "missing": <dynamic>[],
                  },
                ]);
              }
            }
          }
          if ((truth(($c == $d)) && truth(invoke("辰午酉亥", "includes", <dynamic>[$c])))) {
            invoke($branches, "push", <dynamic>[
              <String, dynamic>{
                "type": "自刑",
                "pattern": plus($c, $d),
                "state": "complete",
                "positions": $pair,
                "missing": <dynamic>[],
              },
            ]);
          }
        }
      }
    }
  }
  for (final loop9 in valuesOf(v13_bazi_analysis_branchGroups)) {
    final temp10 = valuesOf(loop9).toList();
    dynamic $type = arg(temp10, 0);
    dynamic $patterns = arg(temp10, 1);
    {
      for (final loop11 in valuesOf($patterns)) {
        dynamic $pattern = loop11;
        {
          dynamic $matching = invoke($pillars, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $p = arg(argv, 0);
              return invoke($pattern, "includes", <dynamic>[get(get($p, "branch"), "name")]);
            },
          ]);
          dynamic $names = construct(setFn, <dynamic>[
            invoke($matching, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $p = arg(argv, 0);
                return get(get($p, "branch"), "name");
              },
            ]),
          ]);
          if (truth(relation(get($names, "size"), "<", 2))) {
            continue;
          }
          dynamic $missing = invoke(
            <dynamic>[...valuesOf($pattern)],
            "filter",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $branch = arg(argv, 0);
                return (!truth(invoke($names, "has", <dynamic>[$branch])));
              },
            ],
          );
          invoke($branches, "push", <dynamic>[
            <String, dynamic>{
              "type": $type,
              "pattern": $pattern,
              "state": (truth(get($missing, "length")) ? "partial" : "complete"),
              "positions": invoke($matching, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $p = arg(argv, 0);
                  return get($p, "position");
                },
              ]),
              "missing": $missing,
            },
          ]);
        }
      }
    }
  }
  dynamic $tensions = invoke($branches, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $first = arg(argv, 0);
      dynamic $index = arg(argv, 1);
      if ((truth((get($first, "state") != "complete")) ||
          !truth(invoke(<dynamic>["六合", "三合", "三会"], "includes", <dynamic>[get($first, "type")])))) {
        return <dynamic>[];
      }
      return invoke($branches, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $second = arg(argv, 0);
          dynamic $otherIndex = arg(argv, 1);
          if ((truth((get($second, "state") != "complete")) ||
              !truth(
                invoke(<dynamic>["六冲", "六害", "相破", "相刑", "自刑", "三刑"], "includes", <dynamic>[get($second, "type")]),
              ))) {
            return <dynamic>[];
          }
          dynamic $sharedPositions = invoke(get($first, "positions"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $p = arg(argv, 0);
              return invoke(get($second, "positions"), "includes", <dynamic>[$p]);
            },
          ]);
          return (truth(get($sharedPositions, "length"))
              ? <dynamic>[
                  <String, dynamic>{
                    "relations": <dynamic>[$index, $otherIndex],
                    "sharedPositions": $sharedPositions,
                    "resolution": <String, dynamic>{
                      "status": v13_bazi_analysis_evaluated,
                      "method": "shared-pillar-v1",
                      "result": (truth((get($second, "type") == "六冲")) ? "合局见冲" : "关系并见"),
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
  dynamic $stemDetails = invoke($stems, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      if (!truth(get($pair, "traditionalElement"))) {
        return $pair;
      }
      final temp12 = valuesOf(get($pair, "positions")).toList();
      dynamic $first = arg(temp12, 0);
      dynamic $second = arg(temp12, 1);
      dynamic $target = get($pair, "traditionalElement");
      dynamic $evidence = <String, dynamic>{
        "adjacent":
            ((invoke(v13_bazi_analysis_positions, "indexOf", <dynamic>[$second]) -
                invoke(v13_bazi_analysis_positions, "indexOf", <dynamic>[$first])) ==
            1),
        "monthSupports":
            (callFn(v13_bazi_analysis_elementRelation, <dynamic>[
              get(get(get($pillars, keyOf(1)), "branch"), "element"),
              $target,
            ]) ==
            "同类"),
        "roots": invoke(
          invoke($pillars, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $p = arg(argv, 0);
              return invoke(get($p, "hiddenStems"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $s = arg(argv, 0);
                  return (get($s, "element") == $target);
                },
              ]);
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
        "competingPairs": invoke(
          invoke($stems, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $other = arg(argv, 0);
              return both(
                both(($other != $pair), () => get($other, "combination")),
                () => invoke(get($other, "positions"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $p = arg(argv, 0);
                    return invoke(get($pair, "positions"), "includes", <dynamic>[$p]);
                  },
                ]),
              );
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $other = arg(argv, 0);
              return get($other, "positions");
            },
          ],
        ),
        "clashes": invoke($branches, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $b = arg(argv, 0);
            return both(
              (get($b, "type") == "六冲"),
              () => invoke(get($b, "positions"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $p = arg(argv, 0);
                  return either(($p == "month"), () => invoke(get($pair, "positions"), "includes", <dynamic>[$p]));
                },
              ]),
            );
          },
        ]),
      };
      dynamic $supported = both(
        both(
          both(
            both(get($evidence, "adjacent"), () => get($evidence, "monthSupports")),
            () => relation(get(get($evidence, "roots"), "length"), ">", 0),
          ),
          () => (!truth(get(get($evidence, "competingPairs"), "length"))),
        ),
        () => (!truth(get(get($evidence, "clashes"), "length"))),
      );
      return <String, dynamic>{
        ...fields($pair),
        "transformation": <String, dynamic>{
          "status": v13_bazi_analysis_evaluated,
          "method": "adjacent-month-root-v1",
          "result": (truth($supported) ? "支持合化候选" : "有合而化气条件不足"),
          "supported": $supported,
          "evidence": $evidence,
        },
      };
      return absent;
    },
  ]);
  return <String, dynamic>{
    "status": v13_bazi_analysis_evaluated,
    "stems": $stemDetails,
    "branches": $branches,
    "tensions": $tensions,
  };
  return absent;
}

dynamic v13_bazi_analysis_strengthAssessments(dynamic self, List argv) {
  dynamic $l1 = arg(argv, 0);
  dynamic $month = get(get(get($l1, "monthCommand"), "branch"), "element");
  dynamic $day = get(get(get($l1, "dayMaster"), "stem"), "element");
  dynamic $seasonal = <String, dynamic>{"同类": 5, "生": 4, "被生": 3, "被克": 2, "克": 1};
  dynamic $contributions = invoke(
    invoke(get($l1, "pillars"), "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $p = arg(argv, 0);
        return <dynamic>[
          ...valuesOf(
            (truth((get($p, "position") == "day"))
                ? <dynamic>[]
                : <dynamic>[
                    <String, dynamic>{
                      "position": get($p, "position"),
                      "stem": get(get($p, "stem"), "name"),
                      "element": get(get($p, "stem"), "element"),
                      "tenGod": get($p, "tenGod"),
                      "origin": "stem",
                      "weight": 4,
                    },
                  ]),
          ),
          ...valuesOf(
            invoke(get($p, "hiddenStems"), "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $s = arg(argv, 0);
                return <String, dynamic>{
                  "position": get($p, "position"),
                  "stem": get($s, "name"),
                  "element": get($s, "element"),
                  "tenGod": get($s, "tenGod"),
                  "origin": get($s, "role"),
                  "weight": ((4 - get($s, "order")) * (truth((get($p, "position") == "month")) ? 2 : 1)),
                };
              },
            ]),
          ),
        ];
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $entry = arg(argv, 0);
        return <String, dynamic>{
          ...fields($entry),
          "points":
              (get($entry, "weight") *
              get(
                $seasonal,
                keyOf(callFn(v13_bazi_analysis_elementRelation, <dynamic>[$month, get($entry, "element")])),
              )),
        };
      },
    ],
  );
  dynamic $score = (dynamic self, List argv) {
    dynamic $key = arg(argv, 0);
    dynamic $value = arg(argv, 1);
    return invoke(
      invoke($contributions, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $entry = arg(argv, 0);
          return (get($entry, keyOf($key)) == $value);
        },
      ]),
      "reduce",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $total = arg(argv, 0);
          dynamic $entry = arg(argv, 1);
          return plus($total, get($entry, "points"));
        },
        0,
      ],
    );
  };
  dynamic $points = invoke(v13_bazi_analysis_elements, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $element = arg(argv, 0);
      return <String, dynamic>{
        "element": $element,
        "score": callFn($score, <dynamic>["element", $element]),
        "season": get(<dynamic>[
          "旺",
          "相",
          "休",
          "囚",
          "死",
        ], keyOf((5 - get($seasonal, keyOf(callFn(v13_bazi_analysis_elementRelation, <dynamic>[$month, $element])))))),
      };
    },
  ]);
  dynamic $total = invoke($points, "reduce", <dynamic>[
    (dynamic self, List argv) {
      dynamic $sum = arg(argv, 0);
      dynamic $el = arg(argv, 1);
      return plus($sum, get($el, "score"));
    },
    0,
  ]);
  dynamic $dominant = invoke(mathClass, "max", <dynamic>[
    ...valuesOf(
      invoke($points, "map", <dynamic>[
        (dynamic self, List argv) {
          final temp13 = arg(argv, 0);
          dynamic $score = get(temp13, "score");
          return $score;
        },
      ]),
    ),
  ]);
  dynamic $uniqueDominant =
      (get(
        invoke($points, "filter", <dynamic>[
          (dynamic self, List argv) {
            final temp14 = arg(argv, 0);
            dynamic $score = get(temp14, "score");
            return ($score == $dominant);
          },
        ]),
        "length",
      ) ==
      1);
  dynamic $temperamentIndicators = invoke($points, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp15 = arg(argv, 0);
      dynamic $element = get(temp15, "element");
      dynamic $score = get(temp15, "score");
      dynamic $season = get(temp15, "season");
      if (truth(relation(($score * 2), ">", $total))) {
        return <dynamic>[
          <String, dynamic>{"element": $element, "classification": "太过"},
        ];
      }
      if (((truth($uniqueDominant) && truth(($score == $dominant))) &&
          (truth(($season == "旺")) || truth(($season == "相"))))) {
        return <dynamic>[
          <String, dynamic>{"element": $element, "classification": "旺相"},
        ];
      }
      if ((((truth(($element != $day)) || truth(relation(($score * 5), ">=", $total))) || truth(($season == "旺"))) ||
          truth(($season == "相")))) {
        return <dynamic>[];
      }
      return <dynamic>[
        <String, dynamic>{"element": $element, "classification": "不及"},
        ...valuesOf(
          ((truth(($season == "休")) || truth(($season == "囚")))
              ? <dynamic>[
                  <String, dynamic>{"element": $element, "classification": "休囚"},
                ]
              : <dynamic>[]),
        ),
      ];
      return absent;
    },
  ]);
  dynamic $supportive = invoke($points, "filter", <dynamic>[
    (dynamic self, List argv) {
      final temp16 = arg(argv, 0);
      dynamic $element = get(temp16, "element");
      return invoke(
        <dynamic>["同类", "被生"],
        "includes",
        <dynamic>[
          callFn(v13_bazi_analysis_elementRelation, <dynamic>[$day, $element]),
        ],
      );
    },
  ]);
  dynamic $supportScore = invoke($supportive, "reduce", <dynamic>[
    (dynamic self, List argv) {
      dynamic $sum = arg(argv, 0);
      dynamic $el = arg(argv, 1);
      return plus($sum, get($el, "score"));
    },
    0,
  ]);
  dynamic $share = (($supportScore * 100) / $total);
  dynamic $method = "monthly-weighted-strength-v1";
  return <String, dynamic>{
    "dayMasterStrength": <String, dynamic>{
      "status": v13_bazi_analysis_evaluated,
      "method": $method,
      "result": (truth(relation($share, ">=", 55)) ? "偏强" : (truth(relation($share, "<=", 45)) ? "偏弱" : "相对均衡")),
      "dayElement": $day,
      "monthElement": $month,
      "monthRelation": callFn(v13_bazi_analysis_elementRelation, <dynamic>[$day, $month]),
      "supportScore": $supportScore,
      "total": $total,
      "supportPercent": (invoke(mathClass, "round", <dynamic>[($share * 100)]) / 100),
      "supportElements": invoke($supportive, "map", <dynamic>[
        (dynamic self, List argv) {
          final temp17 = arg(argv, 0);
          dynamic $element = get(temp17, "element");
          return $element;
        },
      ]),
    },
    "fiveElementStrength": <String, dynamic>{
      "status": v13_bazi_analysis_evaluated,
      "method": $method,
      "elements": $points,
      "contributions": $contributions,
      "temperament": <String, dynamic>{
        "method": "element-weighted-temperament-v1",
        "indicators": $temperamentIndicators,
      },
    },
    "tenGodStrength": <String, dynamic>{
      "status": v13_bazi_analysis_evaluated,
      "method": $method,
      "scores": invoke(v13_bazi_analysis_tenGodNames, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $name = arg(argv, 0);
          return <String, dynamic>{
            "name": $name,
            "score": callFn($score, <dynamic>["tenGod", $name]),
          };
        },
      ]),
    },
  };
  return absent;
}

dynamic v13_bazi_analysis_monthPatterns = <String, dynamic>{
  "比肩": "月令比肩",
  "劫财": "月劫",
  "食神": "食神格",
  "伤官": "伤官格",
  "偏财": "偏财格",
  "正财": "正财格",
  "七杀": "七杀格",
  "正官": "正官格",
  "偏印": "偏印格",
  "正印": "正印格",
};
dynamic v13_bazi_analysis_assessChart(dynamic self, List argv) {
  dynamic $l1 = arg(argv, 0);
  dynamic $relations = arg(argv, 1);
  dynamic $structures = arg(argv, 2);
  dynamic $strength = callFn(v13_bazi_analysis_strengthAssessments, <dynamic>[$l1]);
  dynamic $day = get(get(get($l1, "dayMaster"), "stem"), "element");
  final temp18 = get($l1, "monthCommand");
  dynamic $branch = get(temp18, "branch");
  dynamic $hiddenStems = get(temp18, "hiddenStems");
  dynamic $season = get(temp18, "season");
  dynamic $visible = invoke(
    invoke(get($l1, "pillars"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $p = arg(argv, 0);
        return (get($p, "position") != "day");
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $p = arg(argv, 0);
        return get(get($p, "stem"), "name");
      },
    ],
  );
  dynamic $primary = either(
    both(
      invoke("辰戌丑未", "includes", <dynamic>[get($branch, "name")]),
      () => invoke($hiddenStems, "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $h = arg(argv, 0);
          return invoke($visible, "includes", <dynamic>[get($h, "name")]);
        },
      ]),
    ),
    () => get($hiddenStems, keyOf(0)),
  );
  dynamic $supported = (dynamic self, List argv) {
    dynamic $id = arg(argv, 0);
    return invoke($structures, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $s = arg(argv, 0);
        return both((get($s, "id") == $id), () => get(get($s, "formation"), "supported"));
      },
    ]);
  };
  dynamic $fit = <String, dynamic>{
    "食神": "output-generates-wealth",
    "伤官": "hurting-officer-generates-wealth",
    "偏财": "wealth-generates-officer",
    "正财": "wealth-generates-officer",
    "七杀": "killing-generates-seal",
    "正官": "officer-generates-seal",
    "偏印": "seal-supports-day-master",
    "正印": "seal-supports-day-master",
  };
  dynamic $helper = get($fit, keyOf(get($primary, "tenGod")));
  dynamic $helpers = (truth($helper) ? <dynamic>[$helper] : <dynamic>[]);
  if (truth((get($primary, "tenGod") == "七杀"))) {
    invoke($helpers, "push", <dynamic>["food-controls-killing"]);
  }
  dynamic $breakers = (truth((get($primary, "tenGod") == "正官"))
      ? <dynamic>["hurting-officer-controls-officer", "officer-and-killing"]
      : (truth(invoke(<dynamic>["偏印", "正印"], "includes", <dynamic>[get($primary, "tenGod")]))
            ? <dynamic>["wealth-controls-seal"]
            : <dynamic>[]));
  dynamic $assistance = invoke($helpers, "filter", <dynamic>[$supported]);
  dynamic $interference = invoke($breakers, "filter", <dynamic>[$supported]);
  dynamic $patterns = <String, dynamic>{
    "status": v13_bazi_analysis_evaluated,
    "method": "month-command-pattern-screen-v1",
    "candidate":
        ((truth((get($primary, "tenGod") == "比肩")) &&
            truth(
              invoke(get(get(get($l1, "pillars"), keyOf(1)), "shenSha"), "some", <dynamic>[
                (dynamic self, List argv) {
                  final temp19 = arg(argv, 0);
                  dynamic $name = get(temp19, "name");
                  return ($name == "禄神");
                },
              ]),
            ))
        ? "建禄"
        : get(v13_bazi_analysis_monthPatterns, keyOf(get($primary, "tenGod")))),
    "result": (truth(get($interference, "length")) ? "见干扰" : (truth(get($assistance, "length")) ? "见配合" : "待配合")),
    "evidence": <String, dynamic>{
      "monthBranch": get($branch, "name"),
      "selected": $primary,
      "exposed": invoke($visible, "includes", <dynamic>[get($primary, "name")]),
      "assistance": $assistance,
      "interference": $interference,
    },
    "specialCandidates": <String, dynamic>{
      "专旺": both(
        relation(get(get($strength, "dayMasterStrength"), "supportPercent"), ">=", 80),
        () => relation(
          get(
            invoke(get($l1, "pillars"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $p = arg(argv, 0);
                return (get(get(get($p, "hiddenStems"), keyOf(0)), "element") == $day);
              },
            ]),
            "length",
          ),
          ">=",
          3,
        ),
      ),
      "从势": both(
        relation(get(get($strength, "dayMasterStrength"), "supportPercent"), "<=", 15),
        () => (!truth(
          invoke(get($l1, "pillars"), "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $p = arg(argv, 0);
              return invoke(get($p, "hiddenStems"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $s = arg(argv, 0);
                  return (get($s, "element") == $day);
                },
              ]);
            },
          ]),
        )),
      ),
      "化气": invoke(get($relations, "stems"), "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $pair = arg(argv, 0);
          return both(
            both(hasKey($pair, "transformation"), () => maybeGet(get($pair, "transformation"), "supported")),
            () => invoke(get($pair, "positions"), "includes", <dynamic>["day"]),
          );
        },
      ]),
    },
  };
  final temp20 = get($strength, "fiveElementStrength");
  dynamic $rankedElements = get(temp20, "elements");
  dynamic $sorted = invoke(
    <dynamic>[...valuesOf($rankedElements)],
    "sort",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $a = arg(argv, 0);
        dynamic $b = arg(argv, 1);
        return (get($b, "score") - get($a, "score"));
      },
    ],
  );
  dynamic $total = get(get($strength, "dayMasterStrength"), "total");
  dynamic $fire = get(
    invoke($sorted, "find", <dynamic>[
      (dynamic self, List argv) {
        final temp21 = arg(argv, 0);
        dynamic $element = get(temp21, "element");
        return ($element == "火");
      },
    ]),
    "score",
  );
  dynamic $water = get(
    invoke($sorted, "find", <dynamic>[
      (dynamic self, List argv) {
        final temp22 = arg(argv, 0);
        dynamic $element = get(temp22, "element");
        return ($element == "水");
      },
    ]),
    "score",
  );
  dynamic $temperature = ((truth(($season == "冬")) && truth(relation($water, ">", $fire)))
      ? "偏寒"
      : ((truth(($season == "夏")) && truth(relation($fire, ">", $water))) ? "偏热" : "冷热未触发"));
  dynamic $moisture =
      ((truth(invoke("未戌", "includes", <dynamic>[get($branch, "name")])) && truth(relation($fire, ">", $water)))
      ? "偏燥"
      : ((truth(invoke("辰丑", "includes", <dynamic>[get($branch, "name")])) && truth(relation($water, ">", $fire)))
            ? "偏湿"
            : "燥湿未触发"));
  dynamic $climate = <String, dynamic>{
    "status": v13_bazi_analysis_evaluated,
    "method": "season-fire-water-v1",
    "temperature": $temperature,
    "moisture": $moisture,
    "evidence": <String, dynamic>{
      "season": $season,
      "monthBranch": get($branch, "name"),
      "fire": $fire,
      "water": $water,
    },
  };
  dynamic $balancing = (truth((get(get($strength, "dayMasterStrength"), "result") == "偏弱"))
      ? invoke(v13_bazi_analysis_elements, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $e = arg(argv, 0);
            return invoke(
              <dynamic>["被生", "同类"],
              "includes",
              <dynamic>[
                callFn(v13_bazi_analysis_elementRelation, <dynamic>[$day, $e]),
              ],
            );
          },
        ])
      : (truth((get(get($strength, "dayMasterStrength"), "result") == "偏强"))
            ? invoke(v13_bazi_analysis_elements, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $e = arg(argv, 0);
                  return invoke(
                    <dynamic>["生", "克", "被克"],
                    "includes",
                    <dynamic>[
                      callFn(v13_bazi_analysis_elementRelation, <dynamic>[$day, $e]),
                    ],
                  );
                },
              ])
            : <dynamic>[]));
  dynamic $mediation = <String, dynamic>{
    "status": v13_bazi_analysis_evaluated,
    "method": "prominent-control-bridge-v1",
    "pairs": invoke(
      invoke($sorted, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $a = arg(argv, 0);
          return relation((get($a, "score") * 5), ">=", $total);
        },
      ]),
      "flatMap",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $from = arg(argv, 0);
          return invoke(
            invoke($sorted, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $to = arg(argv, 0);
                return both(
                  relation((get($to, "score") * 5), ">=", $total),
                  () =>
                      (callFn(v13_bazi_analysis_elementRelation, <dynamic>[
                        get($from, "element"),
                        get($to, "element"),
                      ]) ==
                      "克"),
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
                  "bridge": invoke(v13_bazi_analysis_elements, "find", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $e = arg(argv, 0);
                      return both(
                        (callFn(v13_bazi_analysis_elementRelation, <dynamic>[get($from, "element"), $e]) == "生"),
                        () => (callFn(v13_bazi_analysis_elementRelation, <dynamic>[$e, get($to, "element")]) == "生"),
                      );
                    },
                  ]),
                };
              },
            ],
          );
        },
      ],
    ),
  };
  dynamic $dominant = (truth(relation((get(get($sorted, keyOf(0)), "score") * 5), ">=", ($total * 2)))
      ? get($sorted, keyOf(0))
      : null);
  dynamic $remedy = <String, dynamic>{
    "status": v13_bazi_analysis_evaluated,
    "method": "dominance-control-v1",
    "dominant": $dominant,
    "candidates": (truth($dominant)
        ? invoke(v13_bazi_analysis_elements, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $e = arg(argv, 0);
              return (callFn(v13_bazi_analysis_elementRelation, <dynamic>[$e, get($dominant, "element")]) == "克");
            },
          ])
        : <dynamic>[]),
  };
  dynamic $option = (dynamic self, List argv) {
    dynamic $method = arg(argv, 0);
    dynamic $candidates = arg(argv, 1);
    return <String, dynamic>{
      "status": v13_bazi_analysis_evaluated,
      "method": $method,
      "candidates": <dynamic>[
        ...valuesOf(construct(setFn, <dynamic>[$candidates])),
      ],
    };
  };
  dynamic $climateCandidates = <dynamic>[];
  if ((truth(($temperature == "偏寒")) || truth(($moisture == "偏湿")))) {
    invoke($climateCandidates, "push", <dynamic>["火"]);
  }
  if ((truth(($temperature == "偏热")) || truth(($moisture == "偏燥")))) {
    invoke($climateCandidates, "push", <dynamic>["水"]);
  }
  return <String, dynamic>{
    ...fields($strength),
    "patterns": $patterns,
    "climate": $climate,
    "mediation": $mediation,
    "remedy": $remedy,
    "usefulGod": <String, dynamic>{
      "monthPattern": callFn($option, <dynamic>[
        get($patterns, "method"),
        <dynamic>[get($primary, "element")],
      ]),
      "balancing": callFn($option, <dynamic>[get(get($strength, "dayMasterStrength"), "method"), $balancing]),
      "climate": callFn($option, <dynamic>[get($climate, "method"), $climateCandidates]),
      "remedy": callFn($option, <dynamic>[get($remedy, "method"), get($remedy, "candidates")]),
      "mediation": callFn($option, <dynamic>[
        get($mediation, "method"),
        invoke(get($mediation, "pairs"), "map", <dynamic>[
          (dynamic self, List argv) {
            final temp23 = arg(argv, 0);
            dynamic $bridge = get(temp23, "bridge");
            return $bridge;
          },
        ]),
      ]),
    },
  };
  return absent;
}

dynamic v13_bazi_analysis_wealth = <dynamic>["偏财", "正财"];
dynamic v13_bazi_analysis_seal = <dynamic>["偏印", "正印"];
dynamic v13_bazi_analysis_output = <dynamic>["食神", "伤官"];
dynamic v13_bazi_analysis_combinationRules = <dynamic>[
  <String, dynamic>{
    "id": "output-generates-wealth",
    "name": "食伤生财",
    "from": v13_bazi_analysis_output,
    "to": v13_bazi_analysis_wealth,
    "relation": "生",
  },
  <String, dynamic>{
    "id": "hurting-officer-generates-wealth",
    "name": "伤官生财",
    "from": <dynamic>["伤官"],
    "to": v13_bazi_analysis_wealth,
    "relation": "生",
  },
  <String, dynamic>{
    "id": "officer-generates-seal",
    "name": "官印相生",
    "from": <dynamic>["正官"],
    "to": v13_bazi_analysis_seal,
    "relation": "生",
  },
  <String, dynamic>{
    "id": "killing-generates-seal",
    "name": "杀印相生",
    "from": <dynamic>["七杀"],
    "to": v13_bazi_analysis_seal,
    "relation": "生",
  },
  <String, dynamic>{
    "id": "wealth-generates-officer",
    "name": "财官相生",
    "from": v13_bazi_analysis_wealth,
    "to": <dynamic>["正官"],
    "relation": "生",
  },
  <String, dynamic>{
    "id": "hurting-officer-controls-officer",
    "name": "伤官见官",
    "from": <dynamic>["伤官"],
    "to": <dynamic>["正官"],
    "relation": "克",
  },
  <String, dynamic>{
    "id": "officer-and-killing",
    "name": "官杀混杂",
    "from": <dynamic>["正官"],
    "to": <dynamic>["七杀"],
    "relation": "同类",
  },
  <String, dynamic>{
    "id": "wealth-controls-seal",
    "name": "财星破印",
    "from": v13_bazi_analysis_wealth,
    "to": v13_bazi_analysis_seal,
    "relation": "克",
  },
  <String, dynamic>{
    "id": "partial-seal-controls-food",
    "name": "枭印夺食",
    "from": <dynamic>["偏印"],
    "to": <dynamic>["食神"],
    "relation": "克",
  },
  <String, dynamic>{
    "id": "food-controls-killing",
    "name": "食神制杀",
    "from": <dynamic>["食神"],
    "to": <dynamic>["七杀"],
    "relation": "克",
  },
  <String, dynamic>{
    "id": "seal-supports-day-master",
    "name": "印绶护身",
    "from": v13_bazi_analysis_seal,
    "to": <dynamic>["日主"],
    "relation": "生",
  },
];
dynamic v13_bazi_analysis_buildL2(dynamic self, List argv) {
  dynamic $l1 = arg(argv, 0);
  dynamic $chart = arg(argv, 1);
  final temp24 = $l1;
  dynamic $dayMaster = get(temp24, "dayMaster");
  dynamic $pillars = get(temp24, "pillars");
  dynamic $tenGodIndex = get(temp24, "tenGodIndex");
  final temp25 = valuesOf($pillars).toList();
  dynamic $day = arg(temp25, 2);
  dynamic $evidenceFor = (dynamic self, List argv) {
    dynamic $names = arg(argv, 0);
    return invoke(
      invoke($tenGodIndex, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $god = arg(argv, 0);
          return invoke($names, "includes", <dynamic>[get($god, "name")]);
        },
      ]),
      "flatMap",
      <dynamic>[
        (dynamic self, List argv) {
          final temp26 = arg(argv, 0);
          dynamic $name = get(temp26, "name");
          dynamic $exposed = get(temp26, "exposed");
          dynamic $hidden = get(temp26, "hidden");
          return <dynamic>[
            ...valuesOf(
              invoke($exposed, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $occurrence = arg(argv, 0);
                  return <String, dynamic>{...fields($occurrence), "tenGod": $name, "origin": "stem"};
                },
              ]),
            ),
            ...valuesOf(
              invoke($hidden, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $occurrence = arg(argv, 0);
                  return <String, dynamic>{...fields($occurrence), "tenGod": $name, "origin": "hidden_stem"};
                },
              ]),
            ),
          ];
        },
      ],
    );
  };
  dynamic $relations = callFn(v13_bazi_analysis_stemBranchRelations, <dynamic>[$pillars]);
  dynamic $tenGodStructures = invoke(v13_bazi_analysis_combinationRules, "map", <dynamic>[
    (dynamic self, List argv) {
      final temp27 = arg(argv, 0);
      dynamic $id = get(temp27, "id");
      dynamic $name = get(temp27, "name");
      dynamic $from = get(temp27, "from");
      dynamic $to = get(temp27, "to");
      dynamic $relation = get(temp27, "relation");
      dynamic $sources = callFn($evidenceFor, <dynamic>[$from]);
      dynamic $targets = (truth(invoke($to, "includes", <dynamic>["日主"]))
          ? <dynamic>[
              <String, dynamic>{
                "position": get($day, "position"),
                "ganZhi": get($day, "ganZhi"),
                "stem": get(get($day, "stem"), "name"),
                "element": get(get($day, "stem"), "element"),
                "tenGod": "日主",
                "origin": "stem",
              },
            ]
          : callFn($evidenceFor, <dynamic>[$to]));
      dynamic $anchored = (dynamic self, List argv) {
        dynamic $value = arg(argv, 0);
        return either(
          (get($value, "origin") == "stem"),
          () => both(
            (get($value, "position") == "month"),
            () => (get($value, "stem") == get(get(get(get($l1, "monthCommand"), "hiddenStems"), keyOf(0)), "name")),
          ),
        );
      };
      dynamic $pairs = invoke($sources, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $a = arg(argv, 0);
          dynamic $sourceIndex = arg(argv, 1);
          return invoke($targets, "flatMap", <dynamic>[
            (dynamic self, List argv) {
              dynamic $b = arg(argv, 0);
              dynamic $targetIndex = arg(argv, 1);
              if (truth(
                (callFn(v13_bazi_analysis_elementRelation, <dynamic>[get($a, "element"), get($b, "element")]) !=
                    $relation),
              )) {
                return <dynamic>[];
              }
              return <dynamic>[
                <String, dynamic>{
                  "sourceIndex": $sourceIndex,
                  "targetIndex": $targetIndex,
                  "anchored": both(callFn($anchored, <dynamic>[$a]), () => callFn($anchored, <dynamic>[$b])),
                },
              ];
              return absent;
            },
          ]);
        },
      ]);
      dynamic $supported = invoke($pairs, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $pair = arg(argv, 0);
          return get($pair, "anchored");
        },
      ]);
      return <String, dynamic>{
        "id": $id,
        "name": $name,
        "status": v13_bazi_analysis_evaluated,
        "candidate": relation(get($pairs, "length"), ">", 0),
        "relation": $relation,
        "required": <String, dynamic>{"from": $from, "to": $to},
        "evidence": <String, dynamic>{"from": $sources, "to": $targets},
        "formation": <String, dynamic>{
          "status": v13_bazi_analysis_evaluated,
          "method": "visible-or-month-main-v1",
          "supported": $supported,
          "result": (truth($supported) ? "具备结构条件" : (truth(get($pairs, "length")) ? "仅见组合线索" : "缺少组合条件")),
          "pairs": $pairs,
        },
      };
      return absent;
    },
  ]);
  dynamic $hourPair = (dynamic self, List argv) {
    dynamic $pair = arg(argv, 0);
    return both(
      both(
        (get(get($pair, "positions"), "length") == 2),
        () => invoke(get($pair, "positions"), "includes", <dynamic>["day"]),
      ),
      () => invoke(get($pair, "positions"), "includes", <dynamic>["hour"]),
    );
  };
  return <String, dynamic>{
    "localStructures": <String, dynamic>{
      "status": v13_bazi_analysis_evaluated,
      "daySeat": <String, dynamic>{
        "dayStem": get(get($day, "stem"), "name"),
        "dayBranch": get(get($day, "branch"), "name"),
        "hiddenStems": get($day, "hiddenStems"),
        "hasWealth": invoke(get($day, "hiddenStems"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $s = arg(argv, 0);
            return invoke(v13_bazi_analysis_wealth, "includes", <dynamic>[get($s, "tenGod")]);
          },
        ]),
        "hasSeal": invoke(get($day, "hiddenStems"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $s = arg(argv, 0);
            return invoke(v13_bazi_analysis_seal, "includes", <dynamic>[get($s, "tenGod")]);
          },
        ]),
      },
      "exposed": invoke(
        invoke($pillars, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $p = arg(argv, 0);
            return (get($p, "position") != "day");
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $p = arg(argv, 0);
            return <String, dynamic>{
              "position": get($p, "position"),
              "stem": get(get($p, "stem"), "name"),
              "tenGod": get($p, "tenGod"),
            };
          },
        ],
      ),
      "roots": invoke($pillars, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $p = arg(argv, 0);
          return invoke(
            invoke(get($p, "hiddenStems"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $s = arg(argv, 0);
                return (get($s, "element") == get(get($dayMaster, "stem"), "element"));
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $s = arg(argv, 0);
                return <String, dynamic>{
                  ...fields($s),
                  "match": (truth((get($s, "name") == get(get($dayMaster, "stem"), "name")))
                      ? "same_stem"
                      : "same_element"),
                };
              },
            ],
          );
        },
      ]),
    },
    "tenGodStructures": $tenGodStructures,
    "stemBranchRelations": $relations,
    "assessments": callFn(v13_bazi_analysis_assessChart, <dynamic>[$l1, $relations, $tenGodStructures]),
    "specialStructures": <String, dynamic>{
      "shenSha": <String, dynamic>{
        "status": v13_bazi_analysis_evaluated,
        "version": get($chart, "shenShaRulesetVersion"),
        "byPillar": get($chart, "shenSha"),
      },
      "shenShaCombinations": <String, dynamic>{
        "status": v13_bazi_analysis_evaluated,
        "method": "same-pillar-shensha-v1",
        "matches": invoke(
          invoke($pillars, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $p = arg(argv, 0);
              return relation(get(get($p, "shenSha"), "length"), ">", 1);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              final temp28 = arg(argv, 0);
              dynamic $position = get(temp28, "position");
              dynamic $ganZhi = get(temp28, "ganZhi");
              dynamic $shenSha = get(temp28, "shenSha");
              return <String, dynamic>{"position": $position, "ganZhi": $ganZhi, "shenSha": $shenSha};
            },
          ],
        ),
      },
      "naYin": <String, dynamic>{
        "status": v13_bazi_analysis_evaluated,
        "method": "sexagenary-nayin-v1",
        "byPillar": invoke($pillars, "map", <dynamic>[
          (dynamic self, List argv) {
            final temp29 = arg(argv, 0);
            dynamic $position = get(temp29, "position");
            dynamic $ganZhi = get(temp29, "ganZhi");
            return <String, dynamic>{
              "position": $position,
              "ganZhi": $ganZhi,
              "name": fallback(get(get(lunarUtil, "NAYIN"), keyOf($ganZhi)), () => null),
            };
          },
        ]),
      },
      "dayHourCombinations": <String, dynamic>{
        "status": v13_bazi_analysis_evaluated,
        "method": "natal-day-hour-pair-v1",
        "day": get($chart, "day"),
        "hour": get($chart, "hour"),
        "stems": invoke(get($relations, "stems"), "filter", <dynamic>[$hourPair]),
        "branches": invoke(get($relations, "branches"), "filter", <dynamic>[$hourPair]),
      },
    },
  };
  return absent;
}

dynamic v13_bazi_analysis_analyzeBaZi(dynamic self, List argv) {
  dynamic $chart = arg(argv, 0);
  dynamic $L1 = callFn(v13_bazi_analysis_buildL1, <dynamic>[$chart]);
  dynamic $L2 = callFn(v13_bazi_analysis_buildL2, <dynamic>[$L1, $chart]);
  final temp30 = $chart;
  dynamic $year = get(temp30, "year");
  dynamic $month = get(temp30, "month");
  dynamic $day = get(temp30, "day");
  dynamic $hour = get(temp30, "hour");
  return <String, dynamic>{
    "method": "bazi",
    "scope": "natal",
    "calculationVersion": v13_bazi_analysis_baziAnalysisVersion,
    "pillars": <String, dynamic>{"year": $year, "month": $month, "day": $day, "hour": $hour},
    "L1": $L1,
    "L2": $L2,
  };
  return absent;
}
