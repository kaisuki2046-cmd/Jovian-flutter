// GENERATED from src/features/fortune/control/bazi-calculation.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v33_bazi_calculation_version = "fortune-bazi-layers-beijing-sect2-v2";
dynamic v33_bazi_calculation_hourMs = 3600000;
dynamic v33_bazi_calculation_dayMs = (24 * v33_bazi_calculation_hourMs);
dynamic v33_bazi_calculation_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v33_bazi_calculation_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v33_bazi_calculation_positions = <dynamic>["year", "month", "day", "hour"];
dynamic v33_bazi_calculation_util = lunarUtil;
dynamic v33_bazi_calculation_stemCombinations = <dynamic>["甲己", "乙庚", "丙辛", "丁壬", "戊癸"];
dynamic v33_bazi_calculation_stemPairs = <dynamic>[
  <String, dynamic>{"kind": "天干五合", "pairs": v33_bazi_calculation_stemCombinations},
  <String, dynamic>{
    "kind": "天干四冲",
    "pairs": <dynamic>["甲庚", "乙辛", "丙壬", "丁癸"],
  },
];
dynamic v33_bazi_calculation_liuHeBranches = <dynamic>["子丑", "寅亥", "卯戌", "辰酉", "巳申", "午未"];
dynamic v33_bazi_calculation_branchPairs = <dynamic>[
  <String, dynamic>{"kind": "六合", "pairs": v33_bazi_calculation_liuHeBranches},
  <String, dynamic>{
    "kind": "六冲",
    "pairs": <dynamic>["子午", "丑未", "寅申", "卯酉", "辰戌", "巳亥"],
  },
  <String, dynamic>{
    "kind": "六害",
    "pairs": <dynamic>["子未", "丑午", "寅巳", "卯辰", "申亥", "酉戌"],
  },
  <String, dynamic>{
    "kind": "六破",
    "pairs": <dynamic>["子酉", "丑辰", "寅亥", "卯午", "巳申", "未戌"],
  },
  <String, dynamic>{
    "kind": "相刑",
    "pairs": <dynamic>["子卯", "寅巳", "巳申", "申寅", "丑戌", "戌未", "未丑", "辰辰", "午午", "酉酉", "亥亥"],
  },
];
dynamic v33_bazi_calculation_branchGroups = <dynamic>[
  <String, dynamic>{
    "kind": "三合",
    "groups": <dynamic>["申子辰", "亥卯未", "寅午戌", "巳酉丑"],
  },
  <String, dynamic>{
    "kind": "三会",
    "groups": <dynamic>["亥子丑", "寅卯辰", "巳午未", "申酉戌"],
  },
  <String, dynamic>{
    "kind": "三刑",
    "groups": <dynamic>["寅巳申", "丑戌未"],
  },
];
dynamic v33_bazi_calculation_stemStars = <String, dynamic>{
  "天乙贵人": <dynamic>["丑未", "子申", "亥酉", "亥酉", "丑未", "子申", "丑未", "寅午", "巳卯", "巳卯"],
  "文昌贵人": <dynamic>[...valuesOf("巳午申酉申酉亥子寅卯")],
};
dynamic v33_bazi_calculation_groupStars = <dynamic>[
  <String, dynamic>{"branches": "申子辰", "驿马": "寅", "将星": "子", "华盖": "辰", "桃花": "酉"},
  <String, dynamic>{"branches": "寅午戌", "驿马": "申", "将星": "午", "华盖": "戌", "桃花": "卯"},
  <String, dynamic>{"branches": "巳酉丑", "驿马": "亥", "将星": "酉", "华盖": "丑", "桃花": "午"},
  <String, dynamic>{"branches": "亥卯未", "驿马": "巳", "将星": "卯", "华盖": "未", "桃花": "子"},
];
dynamic v33_bazi_calculation_smthHorseBranch(dynamic self, List argv) {
  dynamic $yearBranch = arg(argv, 0);
  return maybeGet(
    invoke(v33_bazi_calculation_groupStars, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $group = arg(argv, 0);
        return invoke(get($group, "branches"), "includes", <dynamic>[$yearBranch]);
      },
    ]),
    "驿马",
  );
  return absent;
}

dynamic v33_bazi_calculation_smthCanopyBranch(dynamic self, List argv) {
  dynamic $yearBranch = arg(argv, 0);
  return maybeGet(
    invoke(v33_bazi_calculation_groupStars, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $group = arg(argv, 0);
        return invoke(get($group, "branches"), "includes", <dynamic>[$yearBranch]);
      },
    ]),
    "华盖",
  );
  return absent;
}

dynamic v33_bazi_calculation_baziLiuHePartner(dynamic self, List argv) {
  dynamic $branch = arg(argv, 0);
  if (truth((get($branch, "length") != 1))) {
    return absent;
  }
  return maybeInvoke(
    invoke(v33_bazi_calculation_liuHeBranches, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return invoke($pair, "includes", <dynamic>[$branch]);
      },
    ]),
    "replace",
    <dynamic>[$branch, ""],
  );
  return absent;
}

dynamic v33_bazi_calculation_luBranches = "寅卯巳午巳午申酉亥子";
dynamic v33_bazi_calculation_smthLuNextBranch(dynamic self, List argv) {
  dynamic $stem = arg(argv, 0);
  if (((truth((kindOf($stem) != "string")) || truth((get($stem, "length") != 1))) ||
      !truth(invoke(v33_bazi_calculation_stems, "includes", <dynamic>[$stem])))) {
    throw construct(errorFn, <dynamic>["Invalid source stem"]);
  }
  dynamic $luBranch = get(
    v33_bazi_calculation_luBranches,
    keyOf(invoke(v33_bazi_calculation_stems, "indexOf", <dynamic>[$stem])),
  );
  return <String, dynamic>{
    "luBranch": $luBranch,
    "bladeBranch": get(
      v33_bazi_calculation_branches,
      keyOf(remainder(plus(invoke(v33_bazi_calculation_branches, "indexOf", <dynamic>[$luBranch]), 1), 12)),
    ),
  };
  return absent;
}

dynamic v33_bazi_calculation_moonVirtueRules = <dynamic>[
  <String, dynamic>{"branches": "寅午戌", "stem": "丙", "partner": "辛", "taboo": "壬"},
  <String, dynamic>{"branches": "亥卯未", "stem": "甲", "partner": "己", "taboo": "庚"},
  <String, dynamic>{"branches": "申子辰", "stem": "壬", "partner": "丁", "taboo": "戊"},
  <String, dynamic>{"branches": "巳酉丑", "stem": "庚", "partner": "乙", "taboo": "丙"},
];
dynamic v33_bazi_calculation_smthMoonVirtueRule(dynamic self, List argv) {
  dynamic $monthBranch = arg(argv, 0);
  return invoke(v33_bazi_calculation_moonVirtueRules, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        (get($monthBranch, "length") == 1),
        () => invoke(get($row, "branches"), "includes", <dynamic>[$monthBranch]),
      );
    },
  ]);
  return absent;
}

dynamic v33_bazi_calculation_smthMoonVirtueStem(dynamic self, List argv) {
  dynamic $monthBranch = arg(argv, 0);
  return maybeGet(callFn(v33_bazi_calculation_smthMoonVirtueRule, <dynamic>[$monthBranch]), "stem");
  return absent;
}

dynamic v33_bazi_calculation_heavenVirtueStems = <String, dynamic>{
  "寅": "丁",
  "辰": "壬",
  "巳": "辛",
  "未": "甲",
  "申": "癸",
  "戌": "丙",
  "亥": "乙",
  "丑": "庚",
};
dynamic v33_bazi_calculation_heavenVirtueTaboos = "癸寅戊丁巳庚己申壬辛亥丙";
dynamic v33_bazi_calculation_heavenVirtueTrigrams = <String, dynamic>{
  "卯": <String, dynamic>{"trigram": "坤", "yuanhai": "申", "kaoyuan": "未"},
  "午": <String, dynamic>{"trigram": "乾", "yuanhai": "亥", "kaoyuan": "戌"},
  "酉": <String, dynamic>{"trigram": "艮", "yuanhai": "寅", "kaoyuan": "丑"},
  "子": <String, dynamic>{"trigram": "巽", "yuanhai": "巳", "kaoyuan": "辰"},
};
dynamic v33_bazi_calculation_smthHeavenVirtue(dynamic self, List argv) {
  dynamic $monthBranch = arg(argv, 0);
  dynamic $trigram = get(v33_bazi_calculation_heavenVirtueTrigrams, keyOf($monthBranch));
  dynamic $readings = (truth($trigram)
      ? <dynamic>[
          <String, dynamic>{"basis": "yuanhai", "value": get($trigram, "yuanhai")},
          <String, dynamic>{"basis": "kaoyuan", "value": get($trigram, "kaoyuan")},
        ]
      : <dynamic>[
          <String, dynamic>{"basis": "stem", "value": get(v33_bazi_calculation_heavenVirtueStems, keyOf($monthBranch))},
        ]);
  return <String, dynamic>{"trigram": maybeGet($trigram, "trigram"), "readings": $readings};
  return absent;
}

dynamic v33_bazi_calculation_smthHeavenVirtueTaboo(dynamic self, List argv) {
  dynamic $monthBranch = arg(argv, 0);
  return (truth((get($monthBranch, "length") == 1))
      ? get(v33_bazi_calculation_heavenVirtueTaboos, keyOf(invoke("寅卯辰巳午未申酉戌亥子丑", "indexOf", <dynamic>[$monthBranch])))
      : absent);
  return absent;
}

dynamic v33_bazi_calculation_smthHeavenVirtueStemRule(dynamic self, List argv) {
  dynamic $monthBranch = arg(argv, 0);
  dynamic $stem = get(v33_bazi_calculation_heavenVirtueStems, keyOf($monthBranch));
  dynamic $taboo = callFn(v33_bazi_calculation_smthHeavenVirtueTaboo, <dynamic>[$monthBranch]);
  dynamic $partner = both(
    $stem,
    () => maybeInvoke(
      invoke(v33_bazi_calculation_stemCombinations, "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $pair = arg(argv, 0);
          return invoke($pair, "includes", <dynamic>[$stem]);
        },
      ]),
      "replace",
      <dynamic>[$stem, ""],
    ),
  );
  return (((truth($stem) && truth($partner)) && truth($taboo))
      ? <String, dynamic>{"stem": $stem, "partner": $partner, "taboo": $taboo}
      : absent);
  return absent;
}

dynamic v33_bazi_calculation_flowShenSha(dynamic self, List argv) {
  dynamic $pillars = arg(argv, 0);
  dynamic $branch = arg(argv, 1);
  dynamic $found = construct(mapFn, <dynamic>[]);
  dynamic $match(dynamic self, List argv) {
    dynamic $name = arg(argv, 0);
    dynamic $source = arg(argv, 1);
    dynamic $targets = arg(argv, 2);
    if (truth(maybeInvoke($targets, "includes", <dynamic>[$branch]))) {
      invoke($found, "set", <dynamic>[
        $name,
        <dynamic>[
          ...valuesOf(fallback(invoke($found, "get", <dynamic>[$name]), () => <dynamic>[])),
          $source,
        ],
      ]);
    }
    return absent;
  }

  for (final loop1 in valuesOf(<dynamic>["year", "day"])) {
    dynamic $source = loop1;
    {
      dynamic $pillar = get($pillars, keyOf($source));
      if (!truth($pillar)) {
        continue;
      }
      dynamic $stem = invoke(v33_bazi_calculation_stems, "indexOf", <dynamic>[get($pillar, keyOf(0))]);
      for (final loop2 in valuesOf(invoke(objectClass, "entries", <dynamic>[v33_bazi_calculation_stemStars]))) {
        final temp3 = valuesOf(loop2).toList();
        dynamic $name = arg(temp3, 0);
        dynamic $targets = arg(temp3, 1);
        {
          callFn($match, <dynamic>[$name, $source, get($targets, keyOf($stem))]);
        }
      }
      callFn($match, <dynamic>[
        "空亡",
        $source,
        invoke(v33_bazi_calculation_util, "getXunKong", <dynamic>[$pillar]),
      ]);
      dynamic $group = invoke(v33_bazi_calculation_groupStars, "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $item = arg(argv, 0);
          return invoke(get($item, "branches"), "includes", <dynamic>[get($pillar, keyOf(1))]);
        },
      ]);
      if (truth($group)) {
        final temp4 = $group;
        dynamic $_ = get(temp4, "branches");
        dynamic $stars = omit(temp4, ["branches"]);
        for (final loop5 in valuesOf(invoke(objectClass, "entries", <dynamic>[$stars]))) {
          final temp6 = valuesOf(loop5).toList();
          dynamic $name = arg(temp6, 0);
          dynamic $targets = arg(temp6, 1);
          {
            callFn($match, <dynamic>[$name, $source, $targets]);
          }
        }
      }
      if (truth(($source == "day"))) {
        callFn($match, <dynamic>["禄神", $source, get("寅卯巳午巳午申酉亥子", keyOf($stem))]);
      }
    }
  }
  return invoke(
    <dynamic>[...valuesOf($found)],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp7 = valuesOf(arg(argv, 0)).toList();
        dynamic $name = arg(temp7, 0);
        dynamic $sources = arg(temp7, 1);
        return <String, dynamic>{"name": $name, "sources": $sources};
      },
    ],
  );
  return absent;
}

dynamic v33_bazi_calculation_describeBaZiStem(dynamic self, List argv) {
  dynamic $stem = arg(argv, 0);
  dynamic $dayStem = arg(argv, 1);
  return <String, dynamic>{
    "stem": $stem,
    "stemElement": get(get(v33_bazi_calculation_util, "WU_XING_GAN"), keyOf($stem)),
    "tenGod": (truth($dayStem)
        ? get(get(v33_bazi_calculation_util, "SHI_SHEN"), keyOf(plus($dayStem, $stem)))
        : absent),
  };
  return absent;
}

dynamic v33_bazi_calculation_elementOrder = "木火土金水";
dynamic v33_bazi_calculation_elementalRelations = <dynamic>["同五行", "前生后", "前克后", "后克前", "后生前"];
dynamic v33_bazi_calculation_elementDistance(dynamic self, List argv) {
  dynamic $from = arg(argv, 0);
  dynamic $to = arg(argv, 1);
  return ((truth($from) && truth($to))
      ? remainder(
          plus(
            (invoke(v33_bazi_calculation_elementOrder, "indexOf", <dynamic>[$to]) -
                invoke(v33_bazi_calculation_elementOrder, "indexOf", <dynamic>[$from])),
            5,
          ),
          5,
        )
      : absent);
  return absent;
}

dynamic v33_bazi_calculation_baziElementRelation(dynamic self, List argv) {
  dynamic $from = arg(argv, 0);
  dynamic $to = arg(argv, 1);
  dynamic $distance = callFn(v33_bazi_calculation_elementDistance, <dynamic>[$from, $to]);
  return (truth(($distance == absent)) ? absent : get(v33_bazi_calculation_elementalRelations, keyOf($distance)));
  return absent;
}

dynamic v33_bazi_calculation_baziStemControls(dynamic self, List argv) {
  dynamic $source = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  return (callFn(v33_bazi_calculation_elementDistance, <dynamic>[
        get(get(v33_bazi_calculation_util, "WU_XING_GAN"), keyOf($source)),
        get(get(v33_bazi_calculation_util, "WU_XING_GAN"), keyOf($target)),
      ]) ==
      2);
  return absent;
}

dynamic v33_bazi_calculation_baziStemFeeds(dynamic self, List argv) {
  dynamic $source = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  return (callFn(v33_bazi_calculation_elementDistance, <dynamic>[
        get(get(v33_bazi_calculation_util, "WU_XING_GAN"), keyOf($source)),
        get(get(v33_bazi_calculation_util, "WU_XING_GAN"), keyOf($target)),
      ]) ==
      1);
  return absent;
}

dynamic v33_bazi_calculation_smthNaYinBirthBranches = <String, dynamic>{
  "木": "亥",
  "火": "寅",
  "土": "申",
  "金": "巳",
  "水": "申",
};
dynamic v33_bazi_calculation_smthNaYinPhase(dynamic self, List argv) {
  dynamic $element = arg(argv, 0);
  dynamic $branch = arg(argv, 1);
  dynamic $birth = get(v33_bazi_calculation_smthNaYinBirthBranches, keyOf($element));
  dynamic $index = invoke(v33_bazi_calculation_branches, "indexOf", <dynamic>[$branch]);
  return (((truth($birth) && truth((get($branch, "length") == 1))) && truth(relation($index, ">=", 0)))
      ? get(
          get(v33_bazi_calculation_util, "CHANG_SHENG"),
          keyOf(
            remainder(plus(($index - invoke(v33_bazi_calculation_branches, "indexOf", <dynamic>[$birth])), 12), 12),
          ),
        )
      : absent);
  return absent;
}

dynamic v33_bazi_calculation_describeBaZiPillar(dynamic self, List argv) {
  dynamic $pillar = arg(argv, 0);
  dynamic $dayStem = arg(argv, 1);
  final temp8 = valuesOf($pillar).toList();
  dynamic $stem = arg(temp8, 0);
  dynamic $branch = arg(temp8, 1);
  dynamic $index = invoke(v33_bazi_calculation_branches, "indexOf", <dynamic>[$branch]);
  dynamic $phase = (truth(($dayStem == absent))
      ? absent
      : get(
          get(v33_bazi_calculation_util, "CHANG_SHENG"),
          keyOf(
            remainder(
              plus(
                plus(
                  get(get(v33_bazi_calculation_util, "CHANG_SHENG_OFFSET"), keyOf($dayStem)),
                  (truth(remainder(invoke(v33_bazi_calculation_stems, "indexOf", <dynamic>[$dayStem]), 2))
                      ? (-$index)
                      : $index),
                ),
                12,
              ),
              12,
            ),
          ),
        ));
  return <String, dynamic>{
    "pillar": $pillar,
    ...fields(callFn(v33_bazi_calculation_describeBaZiStem, <dynamic>[$stem, $dayStem])),
    "branch": $branch,
    "branchElement": get(get(v33_bazi_calculation_util, "WU_XING_ZHI"), keyOf($branch)),
    "naYin": get(get(v33_bazi_calculation_util, "NAYIN"), keyOf($pillar)),
    "xun": invoke(v33_bazi_calculation_util, "getXun", <dynamic>[$pillar]),
    "voidBranches": invoke(v33_bazi_calculation_util, "getXunKong", <dynamic>[$pillar]),
    "phase": $phase,
    "hiddenStems": invoke(
      fallback(get(get(v33_bazi_calculation_util, "ZHI_HIDE_GAN"), keyOf($branch)), () => <dynamic>[]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $hidden = arg(argv, 0);
          return <String, dynamic>{
            "stem": $hidden,
            "element": get(get(v33_bazi_calculation_util, "WU_XING_GAN"), keyOf($hidden)),
            "tenGod": (truth($dayStem)
                ? get(get(v33_bazi_calculation_util, "SHI_SHEN"), keyOf(plus($dayStem, $hidden)))
                : absent),
          };
        },
      ],
    ),
  };
  return absent;
}

dynamic v33_bazi_calculation_baziNatalVoidSources(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $branch = arg(argv, 1);
  return invoke(
    <dynamic>["year", "day"],
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $basis = arg(argv, 0);
        dynamic $details = callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($natal, keyOf($basis))]);
        return (truth(invoke(get($details, "voidBranches"), "includes", <dynamic>[$branch]))
            ? <dynamic>[
                <String, dynamic>{"basis": $basis, "xun": get($details, "xun")},
              ]
            : <dynamic>[]);
        return absent;
      },
    ],
  );
  return absent;
}

dynamic v33_bazi_calculation_baziColumnRoles(dynamic self, List argv) {
  dynamic $column = arg(argv, 0);
  dynamic $pillar = arg(argv, 1);
  dynamic $dayMaster = arg(argv, 2);
  dynamic $data = callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$pillar, $dayMaster]);
  dynamic $coordinates = <String, dynamic>{"column": $column, "pillar": $pillar};
  dynamic $hidden = invoke(get($data, "hiddenStems"), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      dynamic $index = arg(argv, 1);
      return <String, dynamic>{
        ...fields($coordinates),
        "stem": get($row, "stem"),
        "element": get($row, "element"),
        "god": get($row, "tenGod"),
        "placement": (truth(($index == 0)) ? "main_qi" : "other_hidden"),
      };
    },
  ]);
  if (truth(($column == "day"))) {
    return $hidden;
  }
  return <dynamic>[
    <String, dynamic>{
      ...fields($coordinates),
      "stem": get($data, "stem"),
      "element": get($data, "stemElement"),
      "god": get($data, "tenGod"),
      "placement": "stem",
    },
    ...valuesOf($hidden),
  ];
  return absent;
}

dynamic v33_bazi_calculation_baziInteractions(dynamic self, List argv) {
  dynamic $pillars = arg(argv, 0);
  dynamic $pairs = <dynamic>[];
  dynamic $elemental = <dynamic>[];
  invoke($pillars, "forEach", <dynamic>[
    (dynamic self, List argv) {
      dynamic $first = arg(argv, 0);
      dynamic $index = arg(argv, 1);
      for (final loop9 in valuesOf(invoke($pillars, "slice", <dynamic>[plus($index, 1)]))) {
        dynamic $second = loop9;
        {
          for (final loop10 in valuesOf(
            invoke(<dynamic>[v33_bazi_calculation_stemPairs, v33_bazi_calculation_branchPairs], "entries", <dynamic>[]),
          )) {
            final temp11 = valuesOf(loop10).toList();
            dynamic $part = arg(temp11, 0);
            dynamic $rules = arg(temp11, 1);
            {
              dynamic $values = plus(
                get(get($first, "pillar"), keyOf($part)),
                get(get($second, "pillar"), keyOf($part)),
              );
              dynamic $reverse = plus(
                get(get($second, "pillar"), keyOf($part)),
                get(get($first, "pillar"), keyOf($part)),
              );
              for (final loop12 in valuesOf($rules)) {
                dynamic $rule = loop12;
                {
                  if ((truth(invoke(get($rule, "pairs"), "includes", <dynamic>[$values])) ||
                      truth(invoke(get($rule, "pairs"), "includes", <dynamic>[$reverse])))) {
                    invoke($pairs, "push", <dynamic>[
                      <String, dynamic>{
                        "kind": get($rule, "kind"),
                        "members": <dynamic>[get($first, "id"), get($second, "id")],
                        "values": $values,
                      },
                    ]);
                  }
                }
              }
              dynamic $elements = (truth(($part == 0))
                  ? get(v33_bazi_calculation_util, "WU_XING_GAN")
                  : get(v33_bazi_calculation_util, "WU_XING_ZHI"));
              dynamic $from = get($elements, keyOf(get($values, keyOf(0))));
              dynamic $to = get($elements, keyOf(get($values, keyOf(1))));
              dynamic $kind = callFn(v33_bazi_calculation_baziElementRelation, <dynamic>[$from, $to]);
              if (truth($kind)) {
                invoke($elemental, "push", <dynamic>[
                  <String, dynamic>{
                    "part": (truth(($part == 0)) ? "stem" : "branch"),
                    "from": get($first, "id"),
                    "to": get($second, "id"),
                    "elements": <dynamic>[$from, $to],
                    "kind": $kind,
                  },
                ]);
              }
            }
          }
          if (truth((get($first, "pillar") == get($second, "pillar")))) {
            invoke($pairs, "push", <dynamic>[
              <String, dynamic>{
                "kind": "同柱",
                "members": <dynamic>[get($first, "id"), get($second, "id")],
                "values": get($first, "pillar"),
              },
            ]);
          }
        }
      }
      return absent;
    },
  ]);
  dynamic $groups = invoke(v33_bazi_calculation_branchGroups, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $rule = arg(argv, 0);
      return invoke(get($rule, "groups"), "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $values = arg(argv, 0);
          dynamic $byBranch = invoke(
            <dynamic>[...valuesOf($values)],
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $branch = arg(argv, 0);
                return invoke(
                  invoke($pillars, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $item = arg(argv, 0);
                      return (get(get($item, "pillar"), keyOf(1)) == $branch);
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $item = arg(argv, 0);
                      return get($item, "id");
                    },
                  ],
                );
              },
            ],
          );
          return (truth(
                invoke($byBranch, "every", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $matches = arg(argv, 0);
                    return get($matches, "length");
                  },
                ]),
              )
              ? <dynamic>[
                  <String, dynamic>{"kind": get($rule, "kind"), "values": $values, "byBranch": $byBranch},
                ]
              : <dynamic>[]);
          return absent;
        },
      ]);
    },
  ]);
  return <String, dynamic>{"pairs": $pairs, "groups": $groups, "elemental": $elemental};
  return absent;
}

dynamic v33_bazi_calculation_flowTimelines(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $year = <dynamic>[];
  dynamic $month = <dynamic>[];
  dynamic $day = <dynamic>[];
  dynamic $hour = <dynamic>[];
  dynamic $append = (dynamic self, List argv) {
    dynamic $items = arg(argv, 0);
    dynamic $start = arg(argv, 1);
    dynamic $end = arg(argv, 2);
    dynamic $pillar = arg(argv, 3);
    dynamic $boundary = arg(argv, 4);
    dynamic $previous = invoke($items, "at", <dynamic>[(-1)]);
    if (truth((maybeGet($previous, "pillar") == $pillar))) {
      put($previous, "end", $end);
    } else {
      invoke($items, "push", <dynamic>[
        <String, dynamic>{"start": $start, "end": $end, "pillar": $pillar, "boundary": $boundary},
      ]);
    }
    return absent;
  };
  dynamic $boundary = absent;
  {
    dynamic $start = get($window, "start");
    for (; truth(relation($start, "<", get($window, "end")));) {
      dynamic $next = callFn(v28_fortune_preview_nextSolarBoundary, <dynamic>[$start]);
      dynamic $end = invoke(mathClass, "min", <dynamic>[get($window, "end"), get($next, "time")]);
      dynamic $lunar = callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[$start]);
      callFn($append, <dynamic>[$year, $start, $end, invoke($lunar, "getYearInGanZhiExact", <dynamic>[]), $boundary]);
      callFn($append, <dynamic>[$month, $start, $end, invoke($lunar, "getMonthInGanZhiExact", <dynamic>[]), $boundary]);
      ($boundary = get($next, "name"));
      ($start = $end);
    }
  }
  dynamic $lateZiOffset = (9 * v33_bazi_calculation_hourMs);
  dynamic $dayStart =
      ((invoke(mathClass, "floor", <dynamic>[
            (plus(get($window, "start"), $lateZiOffset) / v33_bazi_calculation_dayMs),
          ]) *
          v33_bazi_calculation_dayMs) -
      $lateZiOffset);
  {
    dynamic $at = $dayStart;
    for (; truth(relation($at, "<", get($window, "end"))); ($at = plus($at, v33_bazi_calculation_dayMs))) {
      dynamic $pillar = invoke(
        callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[$at]),
        "getDayInGanZhiExact",
        <dynamic>[],
      );
      callFn($append, <dynamic>[
        $day,
        invoke(mathClass, "max", <dynamic>[$at, get($window, "start")]),
        invoke(mathClass, "min", <dynamic>[plus($at, v33_bazi_calculation_dayMs), get($window, "end")]),
        $pillar,
        (truth(relation($at, ">=", get($window, "start"))) ? "晚子换日" : absent),
      ]);
      dynamic $firstStem =
          (remainder(invoke(v33_bazi_calculation_stems, "indexOf", <dynamic>[get($pillar, keyOf(0))]), 5) * 2);
      {
        dynamic $branch = 0;
        for (; truth(relation($branch, "<", 12)); ($branch = plus($branch, 1))) {
          dynamic $start = invoke(mathClass, "max", <dynamic>[
            get($window, "start"),
            plus($at, (($branch * 2) * v33_bazi_calculation_hourMs)),
          ]);
          dynamic $end = invoke(mathClass, "min", <dynamic>[
            get($window, "end"),
            plus($at, ((plus($branch, 1) * 2) * v33_bazi_calculation_hourMs)),
          ]);
          if (truth(relation($start, "<", $end))) {
            callFn($append, <dynamic>[
              $hour,
              $start,
              $end,
              plus(
                get(v33_bazi_calculation_stems, keyOf(remainder(plus($firstStem, $branch), 10))),
                get(v33_bazi_calculation_branches, keyOf($branch)),
              ),
            ]);
          }
        }
      }
    }
  }
  return <String, dynamic>{"year": $year, "month": $month, "day": $day, "hour": $hour};
  return absent;
}

dynamic v33_bazi_calculation_buildLuckDirections(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $birthAt = invoke(dateFn, "parse", <dynamic>[get($natal, "utc")]);
  if (!truth(invoke(numberFn, "isFinite", <dynamic>[$birthAt]))) {
    return <dynamic>[];
  }
  dynamic $lunar = callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[$birthAt]);
  if ((truth((invoke($lunar, "getYearInGanZhiExact", <dynamic>[]) != get($natal, "year"))) ||
      truth((invoke($lunar, "getMonthInGanZhiExact", <dynamic>[]) != get($natal, "month"))))) {
    return <dynamic>[];
  }
  dynamic $yunCalculator = $lunar;
  dynamic $hourIndex = invoke(get(v33_bazi_calculation_util, "JIA_ZI"), "indexOf", <dynamic>[get($natal, "hour")]);
  dynamic $directions = invoke(
    <dynamic>[0, 1],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $gender = arg(argv, 0);
        dynamic $yun = invoke(invoke($yunCalculator, "getEightChar", <dynamic>[]), "getYun", <dynamic>[$gender, 2]);
        dynamic $forward = invoke($yun, "isForward", <dynamic>[]);
        dynamic $date = invoke($yun, "getStartSolar", <dynamic>[]);
        dynamic $parse = (dynamic self, List argv) {
          dynamic $solar = arg(argv, 0);
          return invoke(dateFn, "parse", <dynamic>[
            plus(invoke(invoke($solar, "toYmdHms", <dynamic>[]), "replace", <dynamic>[" ", "T"]), "+08:00"),
          ]);
        };
        dynamic $stages = invoke(invoke($yun, "getDaYun", <dynamic>[13]), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $stage = arg(argv, 0);
            dynamic $index = invoke($stage, "getIndex", <dynamic>[]);
            dynamic $pillar = invoke($stage, "getGanZhi", <dynamic>[]);
            return <String, dynamic>{
              "index": $index,
              "pillar": (truth($pillar)
                  ? callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
                      $pillar,
                      get(get($natal, "day"), keyOf(0)),
                    ])
                  : null),
              "start": (truth($index)
                  ? callFn($parse, <dynamic>[
                      invoke($date, "nextYear", <dynamic>[(($index - 1) * 10)]),
                    ])
                  : $birthAt),
              "end": callFn($parse, <dynamic>[
                invoke($date, "nextYear", <dynamic>[($index * 10)]),
              ]),
              "engineStartYear": invoke($stage, "getStartYear", <dynamic>[]),
              "engineEndYear": invoke($stage, "getEndYear", <dynamic>[]),
              "startAge": invoke($stage, "getStartAge", <dynamic>[]),
              "endAge": invoke($stage, "getEndAge", <dynamic>[]),
              "years": invoke(invoke($stage, "getLiuNian", <dynamic>[]), "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $item = arg(argv, 0);
                  dynamic $age = invoke($item, "getAge", <dynamic>[]);
                  dynamic $minor = (truth(relation($hourIndex, "<", 0))
                      ? absent
                      : get(
                          get(v33_bazi_calculation_util, "JIA_ZI"),
                          keyOf(
                            remainder(
                              plus(plus($hourIndex, remainder((truth($forward) ? $age : (-$age)), 60)), 60),
                              60,
                            ),
                          ),
                        ));
                  return <String, dynamic>{
                    "year": invoke($item, "getYear", <dynamic>[]),
                    "age": $age,
                    "pillar": invoke($item, "getGanZhi", <dynamic>[]),
                    "minor": $minor,
                    "months": invoke(invoke($item, "getLiuYue", <dynamic>[]), "map", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $month = arg(argv, 0);
                        return invoke($month, "getGanZhi", <dynamic>[]);
                      },
                    ]),
                  };
                  return absent;
                },
              ]),
            };
            return absent;
          },
        ]);
        return <String, dynamic>{
          "genderBasis": (truth(($gender == 1)) ? "男" : "女"),
          "direction": (truth($forward) ? "forward" : "backward"),
          "start": callFn($parse, <dynamic>[$date]),
          "offset": <String, dynamic>{
            "years": invoke($yun, "getStartYear", <dynamic>[]),
            "months": invoke($yun, "getStartMonth", <dynamic>[]),
            "days": invoke($yun, "getStartDay", <dynamic>[]),
            "hours": invoke($yun, "getStartHour", <dynamic>[]),
          },
          "stages": $stages,
        };
        return absent;
      },
    ],
  );
  dynamic $archived = get($natal, "luckPeriods");
  dynamic $stated = get($natal, "luckContext");
  dynamic $matches = invoke($directions, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $direction = arg(argv, 0);
      if ((!truth(invoke(arrayFn, "isArray", <dynamic>[$archived])) || truth((get($archived, "length") != 10)))) {
        return false;
      }
      if ((truth($stated) &&
          ((((truth((get($stated, "profile") != "lunar-javascript-beijing-jie-sect2-v1")) ||
                          truth(
                            (get($stated, "gender") !=
                                (truth((get($direction, "genderBasis") == "男")) ? "male" : "female")),
                          )) ||
                      truth((get($stated, "direction") != get($direction, "direction")))) ||
                  !truth(invoke(arrayFn, "isArray", <dynamic>[get($stated, "periods")]))) ||
              truth((get(get($stated, "periods"), "length") != get($archived, "length")))))) {
        return false;
      }
      return invoke($archived, "every", <dynamic>[
        (dynamic self, List argv) {
          dynamic $item = arg(argv, 0);
          dynamic $index = arg(argv, 1);
          dynamic $stage = get(get($direction, "stages"), keyOf(plus($index, 1)));
          dynamic $disclosed = maybeGet(maybeGet($stated, "periods"), keyOf($index));
          return both(
            both(
              both(
                (maybeGet($item, "ganZhi") == maybeGet(get($stage, "pillar"), "pillar")),
                () => (get($item, "startAge") == get($stage, "startAge")),
              ),
              () => (get($item, "endAge") == get($stage, "endAge")),
            ),
            () => either(
              (!truth($stated)),
              () => both(
                both(
                  both(
                    both(
                      (maybeGet($disclosed, "ganZhi") == get($item, "ganZhi")),
                      () => (get($disclosed, "startAge") == get($item, "startAge")),
                    ),
                    () => (get($disclosed, "endAge") == get($item, "endAge")),
                  ),
                  () => (invoke(dateFn, "parse", <dynamic>[get($disclosed, "start")]) == get($stage, "start")),
                ),
                () => (invoke(dateFn, "parse", <dynamic>[get($disclosed, "endExclusive")]) == get($stage, "end")),
              ),
            ),
          );
          return absent;
        },
      ]);
      return absent;
    },
  ]);
  return invoke($directions, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $direction = arg(argv, 0);
      return <String, dynamic>{
        ...fields($direction),
        "confirmed": both((get($matches, "length") == 1), () => (get($matches, keyOf(0)) == $direction)),
        "selectionPolicy": "archived-table-recomputed-sect2-v1",
      };
    },
  ]);
  return absent;
}

dynamic v33_bazi_calculation_currentFacts(dynamic self, List argv) {
  dynamic $at = arg(argv, 0);
  dynamic $current = arg(argv, 1);
  dynamic $pillars = arg(argv, 2);
  dynamic $directions = arg(argv, 3);
  dynamic $layers = invoke(objectClass, "fromEntries", <dynamic>[
    invoke(v33_bazi_calculation_positions, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $layer = arg(argv, 0);
        dynamic $flow = get($current, keyOf($layer));
        return <dynamic>[
          $layer,
          both(
            $flow,
            () => <String, dynamic>{
              ...fields($flow),
              ...fields(
                callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
                  get($flow, "pillar"),
                  maybeGet(get($pillars, "day"), keyOf(0)),
                ]),
              ),
              "shenSha": callFn(v33_bazi_calculation_flowShenSha, <dynamic>[
                $pillars,
                get(get($flow, "pillar"), keyOf(1)),
              ]),
            },
          ),
        ];
        return absent;
      },
    ]),
  ]);
  dynamic $items = invoke(v33_bazi_calculation_positions, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $layer = arg(argv, 0);
      dynamic $native = get($pillars, keyOf($layer));
      dynamic $flow = maybeGet(get($current, keyOf($layer)), "pillar");
      return <dynamic>[
        ...valuesOf(
          (truth($native)
              ? <dynamic>[
                  <String, dynamic>{"id": plus("natal:", $layer), "pillar": $native},
                ]
              : <dynamic>[]),
        ),
        ...valuesOf(
          (truth($flow)
              ? <dynamic>[
                  <String, dynamic>{"id": plus("flow:", $layer), "pillar": $flow},
                ]
              : <dynamic>[]),
        ),
      ];
      return absent;
    },
  ]);
  return <String, dynamic>{
    "layers": $layers,
    "interactions": callFn(v33_bazi_calculation_baziInteractions, <dynamic>[$items]),
    "luck": invoke($directions, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $direction = arg(argv, 0);
        dynamic $stage = invoke(get($direction, "stages"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $item = arg(argv, 0);
            return both(relation(get($item, "start"), "<=", $at), () => relation($at, "<", get($item, "end")));
          },
        ]);
        return <String, dynamic>{
          "direction": get($direction, "direction"),
          "genderBasis": get($direction, "genderBasis"),
          "stageIndex": maybeGet($stage, "index"),
          "confirmed": get($direction, "confirmed"),
          "selectionPolicy": get($direction, "selectionPolicy"),
          "interactions": (truth(maybeGet($stage, "pillar"))
              ? callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
                  <dynamic>[
                    ...valuesOf($items),
                    <String, dynamic>{"id": "luck", "pillar": get(get($stage, "pillar"), "pillar")},
                  ],
                ])
              : null),
        };
        return absent;
      },
    ]),
  };
  return absent;
}

dynamic v33_bazi_calculation_buildBaZiCalculation(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $at = arg(argv, 1);
  dynamic $snapshot = arg(argv, 2);
  dynamic $legacy = arg(argv, 3);
  if ((((!truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "start")])) ||
              !truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "end")]))) ||
          !(truth(relation(get($window, "start"), "<=", $at)) && truth(relation($at, "<", get($window, "end"))))) ||
      truth(relation((get($window, "end") - get($window, "start")), ">", (368 * v33_bazi_calculation_dayMs))))) {
    throw construct(errorFn, <dynamic>["Invalid BaZi window or reference instant"]);
  }
  dynamic $chart = maybeGet($snapshot, "bazi");
  dynamic $compatible = both(
    both((maybeGet($chart, "engineName") == "lunar-javascript"), () => (get($chart, "engineVersion") == "1.7.8")),
    () => (get($chart, "rulesetVersion") == "utc8-jie-local-civil-late-zi-next-v1"),
  );
  dynamic $timelines = callFn(v33_bazi_calculation_flowTimelines, <dynamic>[$window]);
  dynamic $current = invoke(objectClass, "fromEntries", <dynamic>[
    invoke(v33_bazi_calculation_positions, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $layer = arg(argv, 0);
        return <dynamic>[
          $layer,
          invoke(get($timelines, keyOf($layer)), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $interval = arg(argv, 0);
              return both(
                relation(get($interval, "start"), "<=", $at),
                () => relation($at, "<", get($interval, "end")),
              );
            },
          ]),
        ];
      },
    ]),
  ]);
  dynamic $candidates = (truth($compatible)
      ? invoke(get($chart, "rawResult"), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $natal = arg(argv, 0);
            dynamic $index = arg(argv, 1);
            dynamic $directions = invoke(
              callFn(v33_bazi_calculation_buildLuckDirections, <dynamic>[$natal]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $direction = arg(argv, 0);
                  return <String, dynamic>{
                    ...fields($direction),
                    "confirmed": both(
                      both(get($direction, "confirmed"), () => (maybeGet($snapshot, "timeKnown") == true)),
                      () => (get(get($chart, "rawResult"), "length") == 1),
                    ),
                  };
                },
              ],
            );
            dynamic $natalPillars = invoke(v33_bazi_calculation_positions, "map", <dynamic>[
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
            ]);
            return <String, dynamic>{
              "candidateId": $index,
              "natal": $natal,
              "natalPillars": $natalPillars,
              "directions": $directions,
              "current": callFn(v33_bazi_calculation_currentFacts, <dynamic>[$at, $current, $natal, $directions]),
            };
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $legacyDay = (truth(maybeGet(maybeGet($chart, "rawResult"), "length"))
      ? absent
      : maybeGet($legacy, "pillar"));
  dynamic $stableNatal = invoke(objectClass, "fromEntries", <dynamic>[
    invoke(v33_bazi_calculation_positions, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $layer = arg(argv, 0);
        return <dynamic>[
          $layer,
          ((truth(get($candidates, "length")) &&
                  truth(
                    invoke($candidates, "every", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $item = arg(argv, 0);
                        return (get(get($item, "natal"), keyOf($layer)) ==
                            get(get(get($candidates, keyOf(0)), "natal"), keyOf($layer)));
                      },
                    ]),
                  ))
              ? get(get(get($candidates, keyOf(0)), "natal"), keyOf($layer))
              : (truth(($layer == "day")) ? $legacyDay : absent)),
        ];
      },
    ]),
  ]);
  dynamic $dayMasters = <dynamic>[
    ...valuesOf(
      construct(setFn, <dynamic>[
        <dynamic>[
          ...valuesOf(
            invoke($candidates, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $candidate = arg(argv, 0);
                return get(get(get($candidate, "natal"), "day"), keyOf(0));
              },
            ]),
          ),
          ...valuesOf((truth($legacyDay) ? <dynamic>[get($legacyDay, keyOf(0))] : <dynamic>[])),
        ],
      ]),
    ),
  ];
  dynamic $pillarReference = invoke(get(v33_bazi_calculation_util, "JIA_ZI"), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pillar = arg(argv, 0);
      return <String, dynamic>{
        ...fields(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$pillar])),
        "byDayMaster": invoke($dayMasters, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $stem = arg(argv, 0);
            final temp13 = callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$pillar, $stem]);
            dynamic $tenGod = get(temp13, "tenGod");
            dynamic $phase = get(temp13, "phase");
            dynamic $hiddenStems = get(temp13, "hiddenStems");
            return <String, dynamic>{"stem": $stem, "tenGod": $tenGod, "phase": $phase, "hiddenStems": $hiddenStems};
            return absent;
          },
        ]),
      };
    },
  ]);
  return <String, dynamic>{
    "version": v33_bazi_calculation_version,
    "engineVersion": "1.7.8",
    "flowShenShaRules": "fortune-flow-shensha-year-day-v1",
    "natalRules": (truth($compatible) ? get($chart, "rulesetVersion") : absent),
    "timeKnown": fallback(maybeGet($snapshot, "timeKnown"), () => maybeGet($legacy, "timeKnown")),
    "window": $window,
    "at": $at,
    "timelines": $timelines,
    "pillarReference": $pillarReference,
    "candidates": $candidates,
    "stableNatal": $stableNatal,
    "current": callFn(v33_bazi_calculation_currentFacts, <dynamic>[$at, $current, $stableNatal, <dynamic>[]]),
    "natalStatus": (truth(get($candidates, "length"))
        ? "available"
        : (truth(maybeGet(maybeGet($chart, "rawResult"), "length"))
              ? "unsupported"
              : (truth($legacyDay) ? "legacy-day" : "missing"))),
  };
  return absent;
}
