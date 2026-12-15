// GENERATED from src/features/synastry/control/ziwei-enrichment.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v128_ziwei_enrichment_allStars = (dynamic self, List argv) {
  dynamic $palace = arg(argv, 0);
  return <dynamic>[
    ...valuesOf(get($palace, "majorStars")),
    ...valuesOf(get($palace, "minorStars")),
    ...valuesOf(get($palace, "adjectiveStars")),
  ];
};
dynamic v128_ziwei_enrichment_natal(dynamic self, List argv) {
  dynamic $chart = arg(argv, 0);
  dynamic $person = arg(argv, 1);
  dynamic $direction = (truth(($person == "A")) ? "self_a" : "self_b");
  dynamic $evidence = <dynamic>[];
  dynamic $byBranch = callFn(v123_ziwei_facts_knownPalaces, <dynamic>[$chart]);
  for (final loop1 in valuesOf(invoke($byBranch, "values", <dynamic>[]))) {
    dynamic $palace = loop1;
    {
      final temp2 = $palace;
      dynamic $source = get(temp2, "name");
      dynamic $branch = get(temp2, "earthlyBranch");
      dynamic $sources = <dynamic>[
        ["", textOf($person), " ", textOf($source), " ", textOf($branch), ""].join(),
        ["", textOf($person), " 本命"].join(),
      ];
      dynamic $brightness = invoke(callFn(v128_ziwei_enrichment_allStars, <dynamic>[$palace]), "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $star = arg(argv, 0);
          return ((truth(get($star, "brightness")) && truth(get($star, "brightnessProfile")))
              ? <dynamic>[plus(plus(plus(get($star, "name"), "（"), get($star, "brightness")), "）")]
              : <dynamic>[]);
        },
      ]);
      invoke($evidence, "push", <dynamic>[
        <String, dynamic>{
          "rule": "ziwei-natal-palace",
          "direction": $direction,
          "sources": $sources,
          "observation": "本人宫位与原盘星曜",
          "facts": <String, dynamic>{
            "person": $person,
            "palace": $source,
            "branch": $branch,
            "majorStars": invoke(
              invoke(get($palace, "majorStars"), "map", <dynamic>[
                (dynamic self, List argv) {
                  final temp3 = arg(argv, 0);
                  dynamic $name = get(temp3, "name");
                  return $name;
                },
              ]),
              "join",
              <dynamic>["、"],
            ),
            "minorStars": invoke(
              invoke(get($palace, "minorStars"), "map", <dynamic>[
                (dynamic self, List argv) {
                  final temp4 = arg(argv, 0);
                  dynamic $name = get(temp4, "name");
                  return $name;
                },
              ]),
              "join",
              <dynamic>["、"],
            ),
            "adjectiveStars": invoke(
              invoke(get($palace, "adjectiveStars"), "map", <dynamic>[
                (dynamic self, List argv) {
                  final temp5 = arg(argv, 0);
                  dynamic $name = get(temp5, "name");
                  return $name;
                },
              ]),
              "join",
              <dynamic>["、"],
            ),
            "lifePalace": callFn(numberFn, <dynamic>[($branch == get($chart, "lifePalaceBranch"))]),
            "bodyPalace": callFn(numberFn, <dynamic>[($branch == get($chart, "bodyPalaceBranch"))]),
            ...fields(
              both(
                get($brightness, "length"),
                () => <String, dynamic>{
                  "starBrightness": invoke($brightness, "join", <dynamic>["、"]),
                },
              ),
            ),
          },
        },
      ]);
      for (final loop6 in valuesOf(callFn(v128_ziwei_enrichment_allStars, <dynamic>[$palace]))) {
        dynamic $star = loop6;
        {
          if (truth(get($star, "mutagen"))) {
            invoke($evidence, "push", <dynamic>[
              <String, dynamic>{
                "rule": "ziwei-natal-transformation",
                "direction": $direction,
                "sources": $sources,
                "observation": "本人原盘四化标记",
                "facts": <String, dynamic>{
                  "person": $person,
                  "palace": $source,
                  "branch": $branch,
                  "star": get($star, "name"),
                  "marker": get($star, "mutagen"),
                  ...fields(
                    both(
                      get($star, "mutagenOrigin"),
                      () => <String, dynamic>{"mutagenOrigin": get($star, "mutagenOrigin")},
                    ),
                  ),
                },
              },
            ]);
          }
        }
      }
      dynamic $opposite = callFn(v123_ziwei_facts_palaceAtOffset, <dynamic>[$palace, $byBranch, 6]);
      if ((truth((get(get($palace, "majorStars"), "length") == 0)) && truth($opposite))) {
        invoke($evidence, "push", <dynamic>[
          <String, dynamic>{
            "rule": "ziwei-empty-palace-context",
            "direction": $direction,
            "sources": <dynamic>[
              get($sources, keyOf(0)),
              [
                "",
                textOf($person),
                " ",
                textOf(get($opposite, "name")),
                " ",
                textOf(get($opposite, "earthlyBranch")),
                "",
              ].join(),
            ],
            "observation": "本宫无主星，对宫主星仅作独立参照，不搬入本宫",
            "facts": <String, dynamic>{
              "person": $person,
              "source": $source,
              "sourceBranch": $branch,
              "majorCount": 0,
              "target": get($opposite, "name"),
              "targetBranch": get($opposite, "earthlyBranch"),
              "targetMajorStars": invoke(
                invoke(get($opposite, "majorStars"), "map", <dynamic>[
                  (dynamic self, List argv) {
                    final temp7 = arg(argv, 0);
                    dynamic $name = get(temp7, "name");
                    return $name;
                  },
                ]),
                "join",
                <dynamic>["、"],
              ),
            },
          },
        ]);
      }
      dynamic $previous = callFn(v123_ziwei_facts_palaceAtOffset, <dynamic>[$palace, $byBranch, (-1)]);
      dynamic $next = callFn(v123_ziwei_facts_palaceAtOffset, <dynamic>[$palace, $byBranch, 1]);
      if ((truth($previous) && truth($next))) {
        invoke($evidence, "push", <dynamic>[
          <String, dynamic>{
            "rule": "ziwei-adjacent-palace-context",
            "direction": $direction,
            "sources": <dynamic>[
              [
                "",
                textOf($person),
                " ",
                textOf(get($previous, "name")),
                " ",
                textOf(get($previous, "earthlyBranch")),
                "",
              ].join(),
              [
                "",
                textOf($person),
                " ",
                textOf(get($next, "name")),
                " ",
                textOf(get($next, "earthlyBranch")),
                "",
              ].join(),
            ],
            "observation": "目标宫两侧相邻宫位的原盘星曜，不直接判定夹格",
            "facts": <String, dynamic>{
              "person": $person,
              "palace": $source,
              "branch": $branch,
              "previousPalace": get($previous, "name"),
              "previousBranch": get($previous, "earthlyBranch"),
              "previousStars": invoke(
                invoke(callFn(v128_ziwei_enrichment_allStars, <dynamic>[$previous]), "map", <dynamic>[
                  (dynamic self, List argv) {
                    final temp8 = arg(argv, 0);
                    dynamic $name = get(temp8, "name");
                    return $name;
                  },
                ]),
                "join",
                <dynamic>["、"],
              ),
              "nextPalace": get($next, "name"),
              "nextBranch": get($next, "earthlyBranch"),
              "nextStars": invoke(
                invoke(callFn(v128_ziwei_enrichment_allStars, <dynamic>[$next]), "map", <dynamic>[
                  (dynamic self, List argv) {
                    final temp9 = arg(argv, 0);
                    dynamic $name = get(temp9, "name");
                    return $name;
                  },
                ]),
                "join",
                <dynamic>["、"],
              ),
            },
          },
        ]);
      }
      for (final loop10 in valuesOf(
        callFn(v123_ziwei_facts_palaceSectors, <dynamic>[
          $palace,
          $byBranch,
          <dynamic>[0, 4, 8, 6],
        ]),
      )) {
        final temp11 = loop10;
        dynamic $target = get(temp11, "target");
        dynamic $geometry = get(temp11, "geometry");
        {
          invoke($evidence, "push", <dynamic>[
            <String, dynamic>{
              "rule": "ziwei-natal-sector",
              "direction": $direction,
              "sources": <dynamic>[
                get($sources, keyOf(0)),
                [
                  "",
                  textOf($person),
                  " ",
                  textOf(get($target, "name")),
                  " ",
                  textOf(get($target, "earthlyBranch")),
                  "",
                ].join(),
              ],
              "observation": ["本人三方四正 · ", textOf(get($geometry, "relation")), ""].join(),
              "facts": <String, dynamic>{
                "person": $person,
                "source": $source,
                "target": get($target, "name"),
                ...fields($geometry),
                "sourceStars": invoke(
                  invoke(callFn(v128_ziwei_enrichment_allStars, <dynamic>[$palace]), "map", <dynamic>[
                    (dynamic self, List argv) {
                      final temp12 = arg(argv, 0);
                      dynamic $name = get(temp12, "name");
                      return $name;
                    },
                  ]),
                  "join",
                  <dynamic>["、"],
                ),
                "targetStars": invoke(
                  invoke(callFn(v128_ziwei_enrichment_allStars, <dynamic>[$target]), "map", <dynamic>[
                    (dynamic self, List argv) {
                      final temp13 = arg(argv, 0);
                      dynamic $name = get(temp13, "name");
                      return $name;
                    },
                  ]),
                  "join",
                  <dynamic>["、"],
                ),
              },
            },
          ]);
        }
      }
    }
  }
  for (final loop14 in valuesOf(
    get(callFn(v123_ziwei_facts_compareZiweiDetails, <dynamic>[$chart, $chart, $person]), "evidence"),
  )) {
    final temp15 = loop14;
    dynamic $facts = get(temp15, "facts");
    {
      if (!truth(invoke(objectClass, "hasOwn", <dynamic>[$facts, "heavenlyStem"]))) {
        continue;
      }
      invoke($evidence, "push", <dynamic>[
        <String, dynamic>{
          "rule": "ziwei-natal-flight",
          "direction": $direction,
          "sources": <dynamic>[
            ["", textOf($person), " ", textOf(get($facts, "source")), ""].join(),
            ["", textOf($person), " ", textOf(get($facts, "nativeLanding")), ""].join(),
          ],
          "observation": "本人宫干飞化与落宫",
          "facts": <String, dynamic>{
            "person": $person,
            "source": get($facts, "source"),
            "sourceBranch": get($facts, "sourceBranch"),
            "heavenlyStem": get($facts, "heavenlyStem"),
            "star": get($facts, "star"),
            "marker": get($facts, "marker"),
            "target": get($facts, "nativeLanding"),
            "targetBranch": get($facts, "branch"),
          },
        },
      ]);
      if (truth((get($facts, "source") != get($facts, "nativeLanding")))) {
        continue;
      }
      dynamic $palace = (truth((kindOf(get($facts, "sourceBranch")) == "string"))
          ? invoke($byBranch, "get", <dynamic>[get($facts, "sourceBranch")])
          : absent);
      if (!truth($palace)) {
        continue;
      }
      invoke($evidence, "push", <dynamic>[
        <String, dynamic>{
          "rule": "ziwei-palace-self-transformation",
          "direction": $direction,
          "sources": <dynamic>[
            [
              "",
              textOf($person),
              " ",
              textOf(get($palace, "name")),
              " 宫干",
              textOf(get($facts, "heavenlyStem")),
              "",
            ].join(),
            ["", textOf($person), " ", textOf(get($palace, "name")), " ", textOf(get($facts, "star")), ""].join(),
          ],
          "observation": "宫干四化表所指星曜就在本宫",
          "facts": <String, dynamic>{
            "person": $person,
            "palace": get($palace, "name"),
            "branch": get($palace, "earthlyBranch"),
            "heavenlyStem": get($facts, "heavenlyStem"),
            "star": get($facts, "star"),
            "marker": get($facts, "marker"),
          },
        },
      ]);
      dynamic $native = invoke(callFn(v128_ziwei_enrichment_allStars, <dynamic>[$palace]), "find", <dynamic>[
        (dynamic self, List argv) {
          final temp16 = arg(argv, 0);
          dynamic $name = get(temp16, "name");
          return ($name == get($facts, "star"));
        },
      ]);
      if (truth(maybeGet($native, "mutagen"))) {
        invoke($evidence, "push", <dynamic>[
          <String, dynamic>{
            "rule": "ziwei-native-self-transformation-coexistence",
            "direction": $direction,
            "sources": <dynamic>[
              ["", textOf($person), " ", textOf(get($palace, "name")), " 本命标记"].join(),
              ["", textOf($person), " ", textOf(get($palace, "name")), " 宫干自化"].join(),
            ],
            "observation": "同星原盘四化标记与宫干自化并存，来源分别保留",
            "facts": <String, dynamic>{
              "person": $person,
              "palace": get($palace, "name"),
              "branch": get($palace, "earthlyBranch"),
              "star": get($facts, "star"),
              "natalMarker": get($native, "mutagen"),
              "flightMarker": get($facts, "marker"),
              "heavenlyStem": get($facts, "heavenlyStem"),
              ...fields(
                both(
                  get($native, "mutagenOrigin"),
                  () => <String, dynamic>{"mutagenOrigin": get($native, "mutagenOrigin")},
                ),
              ),
            },
          },
        ]);
      }
    }
  }
  return $evidence;
  return absent;
}

dynamic v128_ziwei_enrichment_enrichZiwei(dynamic self, List argv) {
  dynamic $a = arg(argv, 0);
  dynamic $b = arg(argv, 1);
  dynamic $evidence = <dynamic>[
    ...valuesOf(
      (truth((get(get($a, "ziwei"), "status") == "complete"))
          ? callFn(v128_ziwei_enrichment_natal, <dynamic>[get($a, "ziwei"), "A"])
          : <dynamic>[]),
    ),
    ...valuesOf(
      (truth((get(get($b, "ziwei"), "status") == "complete"))
          ? callFn(v128_ziwei_enrichment_natal, <dynamic>[get($b, "ziwei"), "B"])
          : <dynamic>[]),
    ),
  ];
  for (final loop17 in valuesOf(<dynamic>[
    <dynamic>[$a, $b, "A"],
    <dynamic>[$b, $a, "B"],
  ])) {
    final temp18 = valuesOf(loop17).toList();
    dynamic $source = arg(temp18, 0);
    dynamic $target = arg(temp18, 1);
    dynamic $person = arg(temp18, 2);
    {
      dynamic $direction = (truth(($person == "A")) ? "a_to_b" : "b_to_a");
      if (truth((get(get($target, "ziwei"), "status") != "complete"))) {
        continue;
      }
      dynamic $byBranch = callFn(v123_ziwei_facts_knownPalaces, <dynamic>[get($target, "ziwei")]);
      if ((truth((get(get($source, "ziwei"), "status") == "complete")) &&
          truth((get(get($source, "ziwei"), "rulesetVersion") == get(get($target, "ziwei"), "rulesetVersion"))))) {
        for (final loop19 in valuesOf(
          invoke(callFn(v123_ziwei_facts_knownPalaces, <dynamic>[get($source, "ziwei")]), "values", <dynamic>[]),
        )) {
          dynamic $palace = loop19;
          {
            dynamic $receiving = invoke($byBranch, "get", <dynamic>[get($palace, "earthlyBranch")]);
            if (!truth($receiving)) {
              continue;
            }
            for (final loop20 in valuesOf(<dynamic>[
              <dynamic>["major", get($palace, "majorStars")],
              <dynamic>["minor", get($palace, "minorStars")],
              <dynamic>["adjective", get($palace, "adjectiveStars")],
            ])) {
              final temp21 = valuesOf(loop20).toList();
              dynamic $category = arg(temp21, 0);
              dynamic $stars = arg(temp21, 1);
              {
                for (final loop22 in valuesOf($stars)) {
                  dynamic $star = loop22;
                  {
                    invoke($evidence, "push", <dynamic>[
                      <String, dynamic>{
                        "rule": "ziwei-star-overlay",
                        "direction": $direction,
                        "sources": <dynamic>[
                          [
                            "",
                            textOf($person),
                            " ",
                            textOf(get($palace, "name")),
                            " ",
                            textOf(get($star, "name")),
                            "",
                          ].join(),
                          [
                            "",
                            textOf((truth(($person == "A")) ? "B" : "A")),
                            " ",
                            textOf(get($receiving, "name")),
                            "",
                          ].join(),
                        ],
                        "observation": "星曜原盘位置与接收方同支宫位",
                        "facts": <String, dynamic>{
                          "source": get($palace, "name"),
                          "target": get($receiving, "name"),
                          "branch": get($palace, "earthlyBranch"),
                          "star": get($star, "name"),
                          "category": $category,
                          ...fields(
                            (truth(get($star, "mutagen"))
                                ? <String, dynamic>{"marker": get($star, "mutagen")}
                                : <String, dynamic>{}),
                          ),
                        },
                      },
                    ]);
                  }
                }
              }
            }
          }
        }
      }
      dynamic $year = (truth((get(get($source, "bazi"), "status") != "unavailable"))
          ? invoke(get(get($source, "bazi"), "pillars"), "find", <dynamic>[
              (dynamic self, List argv) {
                final temp23 = arg(argv, 0);
                dynamic $position = get(temp23, "position");
                return ($position == "year");
              },
            ])
          : absent);
      dynamic $landing = (truth(maybeGet($year, "branch"))
          ? invoke($byBranch, "get", <dynamic>[get($year, "branch")])
          : absent);
      if (((truth(maybeGet($year, "stem")) && truth(get($year, "branch"))) && truth($landing))) {
        invoke($evidence, "push", <dynamic>[
          <String, dynamic>{
            "rule": "ziwei-birth-year-overlay",
            "direction": $direction,
            "sources": <dynamic>[
              ["", textOf($person), " 八字年柱 ", textOf(get($year, "stem")), "", textOf(get($year, "branch")), ""].join(),
              ["", textOf((truth(($person == "A")) ? "B" : "A")), " ", textOf(get($landing, "name")), ""].join(),
            ],
            "observation": "对方年支在接收方盘内定位",
            "facts": <String, dynamic>{
              "yearStem": get($year, "stem"),
              "yearBranch": get($year, "branch"),
              "target": get($landing, "name"),
              "projectionAnchor": "confirmed-bazi-year-branch",
            },
          },
        ]);
      }
    }
  }
  return $evidence;
  return absent;
}
