// GENERATED from src/features/synastry/control/western-enrichment.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v129_western_enrichment_elements = <dynamic>["火", "土", "风", "水"];
dynamic v129_western_enrichment_modalities = <dynamic>["基本", "固定", "变动"];
dynamic v129_western_enrichment_variant = "short-arc-ecliptic-midpoint-v1";
dynamic v129_western_enrichment_supported = (dynamic self, List argv) {
  dynamic $chart = arg(argv, 0);
  return both(
    both(
      both((get($chart, "status") == "complete"), () => (get($chart, "rulesetVersion") == "tropical-whole-sign-v1")),
      () => (get($chart, "zodiac") == "tropical"),
    ),
    () => (get($chart, "houseSystem") == "whole-sign"),
  );
};
dynamic v129_western_enrichment_compositeMidpoint(dynamic self, List argv) {
  dynamic $first = arg(argv, 0);
  dynamic $second = arg(argv, 1);
  dynamic $measurement = callFn(v124_western_facts_measureLongitudes, <dynamic>[$first, $second]);
  if (!truth($measurement)) {
    return null;
  }
  final temp1 = $measurement;
  dynamic $firstLongitude = get(temp1, "firstLongitude");
  dynamic $secondLongitude = get(temp1, "secondLongitude");
  dynamic $separation = get(temp1, "degrees");
  dynamic $delta =
      (callFn(v124_western_facts_normalize, <dynamic>[plus(($secondLongitude - $firstLongitude), 180)]) - 180);
  dynamic $ambiguous = relation(invoke(mathClass, "abs", <dynamic>[($separation - 180)]), "<=", 1e-9);
  dynamic $midpoint = callFn(v124_western_facts_normalize, <dynamic>[plus($firstLongitude, ($delta / 2))]);
  dynamic $longitude = (truth($ambiguous)
      ? invoke(mathClass, "min", <dynamic>[
          $midpoint,
          callFn(v124_western_facts_normalize, <dynamic>[plus($midpoint, 180)]),
        ])
      : $midpoint);
  return <String, dynamic>{
    "longitude": $longitude,
    "alternateLongitude": callFn(v124_western_facts_normalize, <dynamic>[plus($longitude, 180)]),
    "separation": $separation,
    "status": (truth($ambiguous) ? "ambiguous" : "unique"),
  };
  return absent;
}

dynamic v129_western_enrichment_natal(dynamic self, List argv) {
  dynamic $chart = arg(argv, 0);
  dynamic $person = arg(argv, 1);
  dynamic $evidence = <dynamic>[];
  dynamic $direction = (truth(($person == "A")) ? "self_a" : "self_b");
  dynamic $valid = get($chart, "positions");
  for (final loop2 in valuesOf($valid)) {
    final temp3 = loop2;
    dynamic $planet = get(temp3, "planet");
    dynamic $longitude = get(temp3, "longitude");
    {
      dynamic $sign = callFn(v124_western_facts_signIndex, <dynamic>[$longitude]);
      invoke($evidence, "push", <dynamic>[
        <String, dynamic>{
          "rule": "western-natal-placement",
          "direction": $direction,
          "sources": <dynamic>[
            ["", textOf($person), " ", textOf(get(v124_western_facts_planetLabels, keyOf($planet))), ""].join(),
            ["", textOf($person), " 本命"].join(),
          ],
          "observation": "本人星座、元素、模式与整宫位置",
          "facts": <String, dynamic>{
            "person": $person,
            "planet": $planet,
            "longitude": $longitude,
            "sign": $sign,
            "element": get(v129_western_enrichment_elements, keyOf(remainder($sign, 4))),
            "modality": get(v129_western_enrichment_modalities, keyOf(remainder($sign, 3))),
            ...fields(
              (truth(invoke(numberFn, "isFinite", <dynamic>[get($chart, "ascendant")]))
                  ? <String, dynamic>{
                      "house": plus(
                        remainder(
                          plus(($sign - callFn(v124_western_facts_signIndex, <dynamic>[get($chart, "ascendant")])), 12),
                          12,
                        ),
                        1,
                      ),
                    }
                  : <String, dynamic>{}),
            ),
          },
        },
      ]);
    }
  }
  for (final loop4 in valuesOf(callFn(v124_western_facts_axes, <dynamic>[$chart]))) {
    final temp5 = loop4;
    dynamic $axis = get(temp5, "axis");
    dynamic $longitude = get(temp5, "longitude");
    {
      invoke($evidence, "push", <dynamic>[
        <String, dynamic>{
          "rule": "western-natal-axis",
          "direction": $direction,
          "sources": <dynamic>[
            ["", textOf($person), " ", textOf($axis), ""].join(),
            ["", textOf($person), " 本命"].join(),
          ],
          "observation": "本人角轴",
          "facts": <String, dynamic>{
            "person": $person,
            "axis": $axis,
            "longitude": $longitude,
            "sign": callFn(v124_western_facts_signIndex, <dynamic>[$longitude]),
          },
        },
      ]);
    }
  }
  for (final loop6 in valuesOf(callFn(v124_western_facts_houseRulers, <dynamic>[$chart]))) {
    final temp7 = loop6;
    dynamic $house = get(temp7, "house");
    dynamic $sign = get(temp7, "sign");
    dynamic $planet = get(temp7, "planet");
    dynamic $longitude = get(temp7, "longitude");
    {
      invoke($evidence, "push", <dynamic>[
        <String, dynamic>{
          "rule": "western-natal-house-ruler",
          "direction": $direction,
          "sources": <dynamic>[
            ["", textOf($person), " 第", textOf($house), "宫"].join(),
            ["", textOf($person), " 宫主星 ", textOf(get(v124_western_facts_planetLabels, keyOf($planet))), ""].join(),
          ],
          "observation": "本人传统宫主星与落宫",
          "facts": <String, dynamic>{
            "person": $person,
            "house": $house,
            "sign": $sign,
            "ruler": $planet,
            "longitude": $longitude,
            "rulerHouse": plus(
              remainder(
                plus(
                  (callFn(v124_western_facts_signIndex, <dynamic>[$longitude]) -
                      callFn(v124_western_facts_signIndex, <dynamic>[get($chart, "ascendant")])),
                  12,
                ),
                12,
              ),
              1,
            ),
            "rulership": "traditional-domicile-v1",
          },
        },
      ]);
    }
  }
  {
    dynamic $left = 0;
    for (; truth(relation($left, "<", get($valid, "length"))); ($left++)) {
      {
        dynamic $right = plus($left, 1);
        for (; truth(relation($right, "<", get($valid, "length"))); ($right++)) {
          dynamic $first = get($valid, keyOf($left));
          dynamic $second = get($valid, keyOf($right));
          dynamic $aspect = callFn(v124_western_facts_findAspect, <dynamic>[
            get($first, "longitude"),
            get($second, "longitude"),
          ]);
          if (!truth($aspect)) {
            continue;
          }
          invoke($evidence, "push", <dynamic>[
            <String, dynamic>{
              "rule": "western-natal-aspect",
              "direction": $direction,
              "sources": <dynamic>[
                [
                  "",
                  textOf($person),
                  " ",
                  textOf(get(v124_western_facts_planetLabels, keyOf(get($first, "planet")))),
                  "",
                ].join(),
                [
                  "",
                  textOf($person),
                  " ",
                  textOf(get(v124_western_facts_planetLabels, keyOf(get($second, "planet")))),
                  "",
                ].join(),
              ],
              "observation": ["本人相位 · ", textOf(get($aspect, "label")), ""].join(),
              "facts": <String, dynamic>{
                "person": $person,
                "first": get($first, "planet"),
                "second": get($second, "planet"),
                "firstLongitude": get($aspect, "firstLongitude"),
                "secondLongitude": get($aspect, "secondLongitude"),
                ...fields(get($aspect, "facts")),
              },
            },
          ]);
        }
      }
    }
  }
  for (final loop8 in valuesOf(<dynamic>[
    <dynamic>["element", v129_western_enrichment_elements],
    <dynamic>["modality", v129_western_enrichment_modalities],
  ])) {
    final temp9 = valuesOf(loop8).toList();
    dynamic $dimension = arg(temp9, 0);
    dynamic $labels = arg(temp9, 1);
    {
      for (final loop10 in valuesOf(invoke($labels, "entries", <dynamic>[]))) {
        final temp11 = valuesOf(loop10).toList();
        dynamic $index = arg(temp11, 0);
        dynamic $label = arg(temp11, 1);
        {
          invoke($evidence, "push", <dynamic>[
            <String, dynamic>{
              "rule": "western-natal-distribution",
              "direction": $direction,
              "sources": <dynamic>[
                ["", textOf($person), " 本命星座"].join(),
                ["", textOf($person), " 等权计数"].join(),
              ],
              "observation": ["本人", textOf($label), "分布"].join(),
              "facts": <String, dynamic>{
                "person": $person,
                "dimension": $dimension,
                "label": $label,
                "total": get($valid, "length"),
                "weighting": "equal-body-count-v1",
                "count": get(
                  invoke($valid, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      final temp12 = arg(argv, 0);
                      dynamic $longitude = get(temp12, "longitude");
                      return (remainder(
                            callFn(v124_western_facts_signIndex, <dynamic>[$longitude]),
                            get($labels, "length"),
                          ) ==
                          $index);
                    },
                  ]),
                  "length",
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

dynamic v129_western_enrichment_enrichWestern(dynamic self, List argv) {
  dynamic $left = arg(argv, 0);
  dynamic $right = arg(argv, 1);
  dynamic $a = (truth(callFn(v129_western_enrichment_supported, <dynamic>[$left]))
      ? callFn(v124_western_facts_knownLongitudes, <dynamic>[$left])
      : null);
  dynamic $b = (truth(callFn(v129_western_enrichment_supported, <dynamic>[$right]))
      ? callFn(v124_western_facts_knownLongitudes, <dynamic>[$right])
      : null);
  dynamic $aNatal = (truth($a) ? callFn(v129_western_enrichment_natal, <dynamic>[$a, "A"]) : <dynamic>[]);
  dynamic $bNatal = (truth($b) ? callFn(v129_western_enrichment_natal, <dynamic>[$b, "B"]) : <dynamic>[]);
  dynamic $evidence = <dynamic>[...valuesOf($aNatal), ...valuesOf($bNatal)];
  if ((!truth($a) || !truth($b))) {
    return $evidence;
  }
  for (final loop13 in valuesOf(<dynamic>[
    <dynamic>[$b, $aNatal, "A"],
    <dynamic>[$a, $bNatal, "B"],
  ])) {
    final temp14 = valuesOf(loop13).toList();
    dynamic $source = arg(temp14, 0);
    dynamic $native = arg(temp14, 1);
    dynamic $person = arg(temp14, 2);
    {
      dynamic $direction = (truth(($person == "A")) ? "b_to_a" : "a_to_b");
      for (final loop15 in valuesOf(
        invoke($native, "filter", <dynamic>[
          (dynamic self, List argv) {
            final temp16 = arg(argv, 0);
            dynamic $rule = get(temp16, "rule");
            return ($rule == "western-natal-aspect");
          },
        ]),
      )) {
        dynamic $aspect = loop15;
        {
          dynamic $facts = get($aspect, "facts");
          for (final loop17 in valuesOf(<dynamic>[
            <dynamic>[get($facts, "first"), get($facts, "second"), get($facts, "firstLongitude")],
            <dynamic>[get($facts, "second"), get($facts, "first"), get($facts, "secondLongitude")],
          ])) {
            final temp18 = valuesOf(loop17).toList();
            dynamic $nativePlanet = arg(temp18, 0);
            dynamic $nativeOther = arg(temp18, 1);
            dynamic $longitude = arg(temp18, 2);
            {
              for (final loop19 in valuesOf(get($source, "positions"))) {
                dynamic $incoming = loop19;
                {
                  dynamic $contact = callFn(v124_western_facts_findAspect, <dynamic>[
                    get($incoming, "longitude"),
                    callFn(numberFn, <dynamic>[$longitude]),
                  ]);
                  if (!truth($contact)) {
                    continue;
                  }
                  invoke($evidence, "push", <dynamic>[
                    <String, dynamic>{
                      "rule": "western-natal-activation",
                      "direction": $direction,
                      "sources": <dynamic>[
                        [
                          "",
                          textOf((truth(($person == "A")) ? "B" : "A")),
                          " ",
                          textOf(get(v124_western_facts_planetLabels, keyOf(get($incoming, "planet")))),
                          "",
                        ].join(),
                        ["", textOf($person), " ", textOf($nativePlanet), "—", textOf($nativeOther), "本命相位"].join(),
                      ],
                      "observation": "外来星体接触已有本命相位的一端",
                      "facts": <String, dynamic>{
                        "nativePlanet": $nativePlanet,
                        "nativeOther": $nativeOther,
                        "incomingPlanet": get($incoming, "planet"),
                        "nativeAngle": get($facts, "angle"),
                        "nativeDeviation": get($facts, "deviation"),
                        "nativeOrb": get($facts, "orb"),
                        "crossAngle": get(get($contact, "facts"), "angle"),
                        "crossDeviation": get(get($contact, "facts"), "deviation"),
                        "crossOrb": get(get($contact, "facts"), "orb"),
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
  }
  dynamic $midpoints = invoke(get($a, "positions"), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $left = arg(argv, 0);
      dynamic $right = invoke(get($b, "positions"), "find", <dynamic>[
        (dynamic self, List argv) {
          final temp20 = arg(argv, 0);
          dynamic $planet = get(temp20, "planet");
          return ($planet == get($left, "planet"));
        },
      ]);
      dynamic $midpoint = both(
        $right,
        () => callFn(v129_western_enrichment_compositeMidpoint, <dynamic>[
          get($left, "longitude"),
          get($right, "longitude"),
        ]),
      );
      if ((!truth($right) || !truth($midpoint))) {
        return <dynamic>[];
      }
      return <dynamic>[
        <String, dynamic>{
          "planet": get($left, "planet"),
          "aLongitude": get($left, "longitude"),
          "bLongitude": get($right, "longitude"),
          ...fields($midpoint),
        },
      ];
      return absent;
    },
  ]);
  for (final loop21 in valuesOf($midpoints)) {
    dynamic $midpoint = loop21;
    {
      invoke($evidence, "push", <dynamic>[
        <String, dynamic>{
          "rule": "western-composite-midpoint",
          "direction": "whole",
          "sources": <dynamic>[
            ["A ", textOf(get(v124_western_facts_planetLabels, keyOf(get($midpoint, "planet")))), ""].join(),
            ["B ", textOf(get(v124_western_facts_planetLabels, keyOf(get($midpoint, "planet")))), ""].join(),
          ],
          "observation": (truth((get($midpoint, "status") == "ambiguous")) ? "组合中点180度歧义，两分支并列" : "关系整体短弧组合星位"),
          "facts": <String, dynamic>{...fields($midpoint), "variant": v129_western_enrichment_variant},
        },
      ]);
    }
  }
  dynamic $unique = invoke($midpoints, "filter", <dynamic>[
    (dynamic self, List argv) {
      final temp22 = arg(argv, 0);
      dynamic $status = get(temp22, "status");
      return ($status == "unique");
    },
  ]);
  {
    dynamic $left = 0;
    for (; truth(relation($left, "<", get($unique, "length"))); ($left++)) {
      {
        dynamic $right = plus($left, 1);
        for (; truth(relation($right, "<", get($unique, "length"))); ($right++)) {
          dynamic $first = get($unique, keyOf($left));
          dynamic $second = get($unique, keyOf($right));
          dynamic $aspect = callFn(v124_western_facts_findAspect, <dynamic>[
            get($first, "longitude"),
            get($second, "longitude"),
          ]);
          if (!truth($aspect)) {
            continue;
          }
          invoke($evidence, "push", <dynamic>[
            <String, dynamic>{
              "rule": "western-composite-aspect",
              "direction": "whole",
              "sources": <dynamic>[
                ["关系整体 ", textOf(get(v124_western_facts_planetLabels, keyOf(get($first, "planet")))), ""].join(),
                ["关系整体 ", textOf(get(v124_western_facts_planetLabels, keyOf(get($second, "planet")))), ""].join(),
              ],
              "observation": ["组合星位相位 · ", textOf(get($aspect, "label")), ""].join(),
              "facts": <String, dynamic>{
                "first": get($first, "planet"),
                "second": get($second, "planet"),
                "firstLongitude": get($aspect, "firstLongitude"),
                "secondLongitude": get($aspect, "secondLongitude"),
                ...fields(get($aspect, "facts")),
                "variant": v129_western_enrichment_variant,
              },
            },
          ]);
        }
      }
    }
  }
  for (final loop23 in valuesOf(<dynamic>[
    <dynamic>[$a, "A"],
    <dynamic>[$b, "B"],
  ])) {
    final temp24 = valuesOf(loop23).toList();
    dynamic $chart = arg(temp24, 0);
    dynamic $person = arg(temp24, 1);
    {
      for (final loop25 in valuesOf(get($chart, "positions"))) {
        dynamic $natal = loop25;
        {
          for (final loop26 in valuesOf($unique)) {
            dynamic $composite = loop26;
            {
              dynamic $aspect = callFn(v124_western_facts_findAspect, <dynamic>[
                get($natal, "longitude"),
                get($composite, "longitude"),
              ]);
              if (!truth($aspect)) {
                continue;
              }
              invoke($evidence, "push", <dynamic>[
                <String, dynamic>{
                  "rule": "western-composite-natal-aspect",
                  "direction": (truth(($person == "A")) ? "self_a" : "self_b"),
                  "sources": <dynamic>[
                    [
                      "关系整体 ",
                      textOf(get(v124_western_facts_planetLabels, keyOf(get($composite, "planet")))),
                      "",
                    ].join(),
                    [
                      "",
                      textOf($person),
                      " ",
                      textOf(get(v124_western_facts_planetLabels, keyOf(get($natal, "planet")))),
                      "",
                    ].join(),
                  ],
                  "observation": ["关系整体星位与本人本命相位 · ", textOf(get($aspect, "label")), ""].join(),
                  "facts": <String, dynamic>{
                    "person": $person,
                    "natalPlanet": get($natal, "planet"),
                    "compositePlanet": get($composite, "planet"),
                    "natalLongitude": get($aspect, "firstLongitude"),
                    "compositeLongitude": get($aspect, "secondLongitude"),
                    ...fields(get($aspect, "facts")),
                    "variant": v129_western_enrichment_variant,
                  },
                },
              ]);
            }
          }
        }
      }
    }
  }
  return $evidence;
  return absent;
}
