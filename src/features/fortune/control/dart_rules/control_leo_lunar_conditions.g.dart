// GENERATED from src/features/fortune/control/leo-lunar-conditions.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v70_leo_lunar_conditions_leoLunarConditionPolicy = <String, dynamic>{
  "profile": "leo-1906-lunar-conditions-v1",
  "nature": "moon-chapter-by-recipient-and-aspect",
  "timing": "half-open-intersections-and-separate-natal-and-progressed-frames",
  "crossChart": "leo-1906-lunar-same-progressed-point-bridge-v1",
  "venusNeptune": "sextile-all-reviewed-contrary-directions-trine-reviewed-other-planet-pairs",
  "monthlyTheme": "leo-1906-lunar-exact-and-major-theme-v2",
  "mutualSupport": "leo-1906-mutual-support-by-slice-v1",
};
dynamic v70_leo_lunar_conditions_lunarNatureByTarget = <String, dynamic>{
  "Sun": <String, dynamic>{
    "favourable": <dynamic>["semisextile", "sextile", "trine"],
    "adverse": <dynamic>["semisquare", "square", "sesquiquadrate", "opposition"],
  },
  "Mercury": <String, dynamic>{
    "favourable": <dynamic>["semisextile", "sextile", "trine", "parallel"],
    "adverse": <dynamic>["semisquare", "square", "sesquiquadrate", "opposition"],
  },
  "Venus": <String, dynamic>{
    "favourable": <dynamic>["conjunction", "semisextile", "sextile", "trine", "parallel"],
    "adverse": <dynamic>["semisquare", "square", "opposition"],
  },
  "Mars": <String, dynamic>{
    "favourable": <dynamic>[],
    "adverse": <dynamic>["conjunction", "semisquare", "square", "sesquiquadrate", "opposition", "parallel"],
  },
  "Jupiter": <String, dynamic>{
    "favourable": <dynamic>["conjunction", "semisextile", "sextile", "trine", "parallel"],
    "adverse": <dynamic>["semisquare", "square"],
  },
  "Saturn": <String, dynamic>{
    "favourable": <dynamic>["semisextile", "sextile", "trine"],
    "adverse": <dynamic>["conjunction", "semisquare", "square", "sesquiquadrate", "opposition", "parallel"],
  },
  "Uranus": <String, dynamic>{
    "favourable": <dynamic>["sextile", "trine"],
    "adverse": <dynamic>["semisquare", "square", "sesquiquadrate"],
  },
  "Neptune": <String, dynamic>{"favourable": <dynamic>[], "adverse": <dynamic>[]},
};
dynamic v70_leo_lunar_conditions_leoLunarNature(dynamic self, List argv) {
  dynamic $band = arg(argv, 0);
  dynamic $target = get(v70_leo_lunar_conditions_lunarNatureByTarget, keyOf(get($band, "natalTargetId")));
  return (truth(maybeInvoke(maybeGet($target, "favourable"), "includes", <dynamic>[get($band, "aspectType")]))
      ? "favourable"
      : (truth(maybeInvoke(maybeGet($target, "adverse"), "includes", <dynamic>[get($band, "aspectType")]))
            ? "adverse"
            : "conditional"));
  return absent;
}

dynamic v70_leo_lunar_conditions_summarizeLeoLunarNatures(dynamic self, List argv) {
  dynamic $natures = arg(argv, 0);
  dynamic $favourable = invoke($natures, "includes", <dynamic>["favourable"]);
  dynamic $adverse = invoke($natures, "includes", <dynamic>["adverse"]);
  if (!truth(get($natures, "length"))) {
    return "none";
  }
  if ((truth($favourable) && truth($adverse))) {
    return "mixed";
  }
  if (truth(invoke($natures, "includes", <dynamic>["conditional"]))) {
    return "conditional";
  }
  return (truth($favourable) ? "all_favourable" : "all_adverse");
  return absent;
}

dynamic v70_leo_lunar_conditions_connectedAdverseSequences(dynamic self, List argv) {
  dynamic $base = arg(argv, 0);
  dynamic $concurrent = arg(argv, 1);
  dynamic $targetKind = fallback(get($base, "targetKind"), () => "natal");
  dynamic $bands = invoke(
    invoke($concurrent, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $moon = arg(argv, 0);
        return both(
          (fallback(get($moon, "targetKind"), () => "natal") == $targetKind),
          () => (callFn(v70_leo_lunar_conditions_leoLunarNature, <dynamic>[$moon]) == "adverse"),
        );
      },
    ]),
    "sort",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $first = arg(argv, 0);
        dynamic $second = arg(argv, 1);
        return (get($first, "start") - get($second, "start"));
      },
    ],
  );
  dynamic $sequences = <dynamic>[];
  for (final loop1 in valuesOf($bands)) {
    dynamic $band = loop1;
    {
      dynamic $witness = <String, dynamic>{
        "start": get($band, "start"),
        "target": get($band, "natalTargetId"),
        "aspectType": get($band, "aspectType"),
      };
      dynamic $key = ["", textOf(get($witness, "target")), ":", textOf(get($witness, "aspectType")), ""].join();
      dynamic $end = invoke(mathClass, "min", <dynamic>[get($base, "end"), get($band, "end")]);
      dynamic $current = invoke($sequences, "at", <dynamic>[(-1)]);
      if ((!truth($current) || truth(relation(get($current, "end"), "<", get($witness, "start"))))) {
        invoke($sequences, "push", <dynamic>[
          <String, dynamic>{
            "end": $end,
            "first": $witness,
            "initialContacts": construct(setFn, <dynamic>[
              <dynamic>[$key],
            ]),
          },
        ]);
        continue;
      }
      put($current, "end", invoke(mathClass, "max", <dynamic>[get($current, "end"), $end]));
      if (truth(get($current, "second"))) {
        continue;
      }
      if (truth((get(get($current, "first"), "start") == get($witness, "start")))) {
        invoke(get($current, "initialContacts"), "add", <dynamic>[$key]);
      } else {
        if (!truth(invoke(get($current, "initialContacts"), "has", <dynamic>[$key]))) {
          put($current, "second", $witness);
        }
      }
    }
  }
  return invoke($sequences, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp2 = arg(argv, 0);
      dynamic $end = get(temp2, "end");
      dynamic $first = get(temp2, "first");
      dynamic $second = get(temp2, "second");
      return (truth($second)
          ? <dynamic>[
              <String, dynamic>{"end": $end, "first": $first, "second": $second},
            ]
          : <dynamic>[]);
    },
  ]);
  return absent;
}

dynamic v70_leo_lunar_conditions_basesWithDirectionSupport = construct(setFn, <dynamic>[
  <dynamic>[
    "Venus:Jupiter:conjunction",
    "Moon:Mercury:conjunction",
    "Moon:Sun:quincunx",
    "Sun:Neptune:trine",
    "Venus:Jupiter:parallel",
    "Mercury:Saturn:parallel",
    "Moon:Venus:trine",
    "Sun:Neptune:sextile",
    "Mars:Saturn:square",
    "Mercury:Jupiter:sesquiquadrate",
    "Moon:Jupiter:sextile",
    "Moon:Jupiter:sesquiquadrate",
    "Moon:Jupiter:parallel",
    "Moon:Mars:semisquare",
    "Moon:Mars:sesquiquadrate",
    "Moon:Mars:parallel",
    "Moon:Mercury:sesquiquadrate",
    "Moon:Uranus:semisquare",
    "Moon:Uranus:sesquiquadrate",
    "Moon:Uranus:parallel",
    "Moon:Venus:opposition",
    "Mars:Uranus:sextile",
    "Mercury:Jupiter:trine",
    "Moon:Sun:square",
    "Moon:Venus:sesquiquadrate",
    "Sun:Saturn:parallel",
    "Venus:Saturn:parallel",
    "Moon:Uranus:quincunx",
    "Mars:Saturn:trine",
    "Mars:Saturn:opposition",
    "Mercury:Jupiter:quincunx",
    "Mercury:Jupiter:parallel",
    "Moon:Saturn:sesquiquadrate",
    "Moon:Sun:opposition",
    "Venus:Jupiter:semisextile",
    "Venus:Uranus:conjunction",
    "Mars:Saturn:conjunction",
    "Mars:Saturn:semisquare",
    "Sun:Uranus:square",
    "Venus:Jupiter:semisquare",
    "Venus:Jupiter:opposition",
    "Venus:Saturn:square",
    "Venus:Saturn:quincunx",
    "Mars:Jupiter:conjunction",
    "Mars:Jupiter:quincunx",
    "Venus:Mars:quincunx",
    "Sun:Jupiter:parallel",
    "Sun:Venus:parallel",
  ],
]);
dynamic v70_leo_lunar_conditions_basesWithOtherDirection = construct(setFn, <dynamic>[
  <dynamic>["Mercury:Mars:quincunx", "Mercury:Mars:parallel", "Moon:Mercury:parallel", "Sun:Saturn:semisextile"],
]);
dynamic v70_leo_lunar_conditions_isVenusNeptuneOtherPlanetPair = (dynamic self, List argv) {
  final temp3 = arg(argv, 0);
  dynamic $progressedBody = get(temp3, "progressedBody");
  dynamic $natalTargetId = get(temp3, "natalTargetId");
  return both(
    invoke(v67_leo_source_context_leoVenusNeptuneOtherBodies, "has", <dynamic>[$progressedBody]),
    () => invoke(v67_leo_source_context_leoVenusNeptuneOtherBodies, "has", <dynamic>[$natalTargetId]),
  );
};
dynamic v70_leo_lunar_conditions_leoAdversePlanetPairAspects = construct(setFn, <dynamic>[
  <dynamic>["semisquare", "square", "sesquiquadrate", "opposition"],
]);
dynamic v70_leo_lunar_conditions_leoFavourablePlanetPairAspects = construct(setFn, <dynamic>[
  <dynamic>["semisextile", "sextile", "trine"],
]);
dynamic v70_leo_lunar_conditions_monthlyLunarThemes = <String, dynamic>{
  "Moon:Mars:semisquare": "monthlyAttachment",
  "Moon:Mars:sesquiquadrate": "monthlyAttachment",
  "Moon:Mercury:sesquiquadrate": "monthlyAttachment",
  "Moon:Sun:square": "monthlyAttachment",
  "Moon:Sun:opposition": "monthlyAttachment",
  "Moon:Uranus:sesquiquadrate": "monthlyAttachment",
  "Moon:Uranus:quincunx": "monthlyAttachment",
  "Moon:Uranus:parallel": "monthlyAttachment",
  "Moon:Venus:conjunction": "monthlyAttachment",
  "Moon:Venus:semisextile": "monthlyAttachment",
  "Moon:Venus:semisquare": "monthlyAttachment",
  "Moon:Venus:sextile": "monthlyAttachment",
  "Moon:Venus:square": "monthlyAttachment",
  "Moon:Venus:trine": "monthlyAttachment",
  "Moon:Venus:sesquiquadrate": "monthlyAttachment",
  "Moon:Venus:quincunx": "monthlyAttachment",
  "Moon:Venus:opposition": "monthlyAttachment",
  "Moon:Jupiter:semisextile": "monthlyFinance",
  "Moon:Jupiter:semisquare": "monthlyFinance",
  "Moon:Saturn:semisextile": "monthlyFinance",
};
dynamic v70_leo_lunar_conditions_crossChartDirectionLinks(dynamic self, List argv) {
  dynamic $base = arg(argv, 0);
  dynamic $natalBridgeBands = arg(argv, 1);
  dynamic $directions = arg(argv, 2);
  dynamic $baseKind = fallback(get($base, "targetKind"), () => "natal");
  dynamic $matchingNatalAspects = (truth(($baseKind == "natal"))
      ? invoke($natalBridgeBands, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $band = arg(argv, 0);
            return both(
              both(
                both(
                  both(
                    (fallback(get($band, "targetKind"), () => "natal") == "natal"),
                    () => (get($band, "coordinate") == "ecliptic_longitude"),
                  ),
                  () => (get($band, "natalTargetId") == get($base, "natalTargetId")),
                ),
                () => relation(get($band, "start"), "<", get($base, "end")),
              ),
              () => relation(get($base, "start"), "<", get($band, "end")),
            );
          },
        ])
      : <dynamic>[]);
  return invoke($directions, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp4 = arg(argv, 0);
      dynamic $band = get(temp4, "band");
      dynamic $direction = omit(temp4, ["band"]);
      if (((truth((get($direction, "targetKind") == $baseKind)) ||
              truth(relation(get($band, "start"), ">=", get($base, "end")))) ||
          truth(relation(get($base, "start"), ">=", get($band, "end"))))) {
        return <dynamic>[];
      }
      dynamic $bridges = (truth(($baseKind == "natal"))
          ? invoke($matchingNatalAspects, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $bridge = arg(argv, 0);
                return either(
                  (get($bridge, "progressedBody") == get($band, "progressedBody")),
                  () => (get($bridge, "progressedBody") == get($band, "natalTargetId")),
                );
              },
            ])
          : ((truth((get($band, "coordinate") == "ecliptic_longitude")) &&
                    truth(
                      invoke(
                        <dynamic>[get($base, "progressedBody"), get($base, "natalTargetId")],
                        "includes",
                        <dynamic>[get($band, "progressedBody")],
                      ),
                    ))
                ? <dynamic>[$band]
                : <dynamic>[]));
      return invoke($bridges, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $bridge = arg(argv, 0);
          dynamic $start = invoke(mathClass, "max", <dynamic>[
            get($base, "start"),
            get($band, "start"),
            get($bridge, "start"),
          ]);
          dynamic $end = invoke(mathClass, "min", <dynamic>[get($base, "end"), get($band, "end"), get($bridge, "end")]);
          return (truth(relation($start, "<", $end))
              ? <dynamic>[
                  <String, dynamic>{
                    "start": $start,
                    "end": $end,
                    "direction": $direction,
                    "progressedPoint": get($bridge, "progressedBody"),
                    "natalContact": callFn(v71_leo_direction_support_describeLeoDirection, <dynamic>[$bridge]),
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

dynamic v70_leo_lunar_conditions_buildLeoLunarConditions(dynamic self, List argv) {
  dynamic $bands = arg(argv, 0);
  dynamic $solarDignities = defaultValue(arg(argv, 1), () => <dynamic>[]);
  dynamic $natalBridgeBands = defaultValue(arg(argv, 2), () => <dynamic>[]);
  dynamic $scannedProgressedPairs = arg(argv, 3);
  dynamic $slowContraryPairs = arg(argv, 4);
  dynamic $additionalNatalContraryPairs = arg(argv, 5);
  dynamic $lunarStudyHouses = arg(argv, 6);
  dynamic $moonBands = invoke($bands, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $band = arg(argv, 0);
      return (get($band, "progressedBody") == "Moon");
    },
  ]);
  dynamic $sunBands = invoke($bands, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $band = arg(argv, 0);
      return (get($band, "progressedBody") == "Sun");
    },
  ]);
  dynamic $sameChartSolar = invoke($sunBands, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $band = arg(argv, 0);
      return both((get($band, "targetKind") == "progressed"), () => (get($band, "natalTargetId") != "Moon"));
    },
  ]);
  dynamic $majorBands = invoke($bands, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $band = arg(argv, 0);
      return (get($band, "progressedBody") != "Moon");
    },
  ]);
  dynamic $progressedOtherPlanetPairs = both(
    $scannedProgressedPairs,
    () => invoke(
      <dynamic>[...valuesOf($scannedProgressedPairs), ...valuesOf(fallback($slowContraryPairs, () => <dynamic>[]))],
      "filter",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $band = arg(argv, 0);
          return both(
            (get($band, "targetKind") == "progressed"),
            () => (!(truth((get($band, "progressedBody") == "Sun")) && truth((get($band, "natalTargetId") == "Moon")))),
          );
        },
      ],
    ),
  );
  dynamic $classified = callFn(v71_leo_direction_support_classifyLeoDirections, <dynamic>[$majorBands]);
  dynamic $additionalJupiterDirections = maybeGet($additionalNatalContraryPairs, "venusJupiter");
  dynamic $venusJupiterMajorBands =
      (((truth($additionalJupiterDirections) && truth($progressedOtherPlanetPairs)) && truth($slowContraryPairs))
      ? invoke(
          <dynamic>[
            ...valuesOf(
              invoke($majorBands, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $band = arg(argv, 0);
                  return (get($band, "targetKind") != "progressed");
                },
              ]),
            ),
            ...valuesOf($additionalJupiterDirections),
            ...valuesOf($progressedOtherPlanetPairs),
          ],
          "filter",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $band = arg(argv, 0);
              return (get($band, "progressedBody") != "Moon");
            },
          ],
        )
      : absent);
  dynamic $venusJupiterClassified = both(
    $venusJupiterMajorBands,
    () => callFn(v71_leo_direction_support_classifyLeoDirections, <dynamic>[$venusJupiterMajorBands]),
  );
  dynamic $natalSextileCounterNatures = both(
    maybeGet($additionalNatalContraryPairs, "sextile"),
    () => callFn(v71_leo_direction_support_classifyLeoDirections, <dynamic>[
      <dynamic>[...valuesOf(get($additionalNatalContraryPairs, "sextile"))],
    ]),
  );
  dynamic $directionNatures = construct(mapFn, <dynamic>[
    invoke(
      <dynamic>[
        ...valuesOf($classified),
        ...valuesOf(fallback($natalSextileCounterNatures, () => <dynamic>[])),
        ...valuesOf(fallback($venusJupiterClassified, () => <dynamic>[])),
      ],
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          final temp5 = arg(argv, 0);
          dynamic $band = get(temp5, "band");
          dynamic $nature = get(temp5, "nature");
          return <dynamic>[$band, $nature];
        },
      ],
    ),
  ]);
  dynamic $speculation = callFn(v71_leo_direction_support_classifyLeoTopicDirections, <dynamic>[$bands, "speculation"]);
  dynamic $travel = callFn(v71_leo_direction_support_classifyLeoTopicDirections, <dynamic>[$bands, "travel"]);
  dynamic $correspondence = callFn(v71_leo_direction_support_classifyLeoTopicDirections, <dynamic>[
    $bands,
    "correspondence",
  ]);
  dynamic $friendship = callFn(v71_leo_direction_support_classifyLeoTopicDirections, <dynamic>[$bands, "friendship"]);
  dynamic $study = callFn(v71_leo_direction_support_classifyLeoTopicDirections, <dynamic>[$moonBands, "study"]);
  dynamic $dispute = callFn(v71_leo_direction_support_classifyLeoTopicDirections, <dynamic>[$moonBands, "dispute"]);
  dynamic $metaphysical = callFn(v71_leo_direction_support_classifyLeoTopicDirections, <dynamic>[
    $moonBands,
    "metaphysical",
  ]);
  dynamic $uranianMetaphysicalMutual = invoke($classified, "filter", <dynamic>[
    (dynamic self, List argv) {
      final temp6 = arg(argv, 0);
      dynamic $body = get(temp6, "body");
      dynamic $target = get(temp6, "target");
      dynamic $targetKind = get(temp6, "targetKind");
      dynamic $aspectType = get(temp6, "aspectType");
      dynamic $nature = get(temp6, "nature");
      return both(
        both(
          both(both(($body == "Mercury"), () => ($target == "Uranus")), () => ($targetKind == "natal")),
          () => ($nature == "favourable"),
        ),
        () => either(($aspectType == "sextile"), () => ($aspectType == "trine")),
      );
    },
  ]);
  dynamic $relocation = callFn(v71_leo_direction_support_classifyLeoTopicDirections, <dynamic>[
    $moonBands,
    "relocation",
  ]);
  dynamic $monthlyMajorCandidates = <String, dynamic>{
    "monthlyAttachment": callFn(v71_leo_direction_support_classifyLeoTopicDirections, <dynamic>[
      $majorBands,
      "monthlyAttachment",
    ]),
    "monthlyFinance": callFn(v71_leo_direction_support_classifyLeoTopicDirections, <dynamic>[
      $majorBands,
      "monthlyFinance",
    ]),
  };
  dynamic $mutual = invoke($classified, "filter", <dynamic>[
    (dynamic self, List argv) {
      final temp7 = arg(argv, 0);
      dynamic $body = get(temp7, "body");
      dynamic $target = get(temp7, "target");
      return both(both(($body != "Sun"), () => ($target != "Sun")), () => ($target != "Moon"));
    },
  ]);
  return invoke($bands, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $base = arg(argv, 0);
      dynamic $targetKind = fallback(get($base, "targetKind"), () => "natal");
      dynamic $overlapsBase = (dynamic self, List argv) {
        dynamic $band = arg(argv, 0);
        return both(
          relation(get($base, "start"), "<", get($band, "end")),
          () => relation(get($band, "start"), "<", get($base, "end")),
        );
      };
      dynamic $concurrent = invoke($moonBands, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $moon = arg(argv, 0);
          if (!truth(callFn($overlapsBase, <dynamic>[$moon]))) {
            return false;
          }
          if ((truth((fallback(get($moon, "targetKind"), () => "natal") != $targetKind)) ||
              truth((get($moon, "aspectType") != get($base, "aspectType"))))) {
            return true;
          }
          dynamic $repeatsBase = both(
            (get($base, "progressedBody") == "Moon"),
            () => (get($moon, "natalTargetId") == get($base, "natalTargetId")),
          );
          dynamic $mirrorsBase = both(
            both(($targetKind == "progressed"), () => (get($base, "natalTargetId") == "Moon")),
            () => (get($moon, "natalTargetId") == get($base, "progressedBody")),
          );
          return both((!truth($repeatsBase)), () => (!truth($mirrorsBase)));
          return absent;
        },
      ]);
      dynamic $checksLuminaries = both(
        both((get($base, "progressedBody") == "Mars"), () => (get($base, "natalTargetId") == "Saturn")),
        () => either((get($base, "aspectType") == "semisquare"), () => (get($base, "aspectType") == "sesquiquadrate")),
      );
      dynamic $solarLinks = (truth($checksLuminaries)
          ? invoke($sunBands, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $sun = arg(argv, 0);
                return both(
                  callFn($overlapsBase, <dynamic>[$sun]),
                  () => callFn(v67_leo_source_context_leoContactSharesEndpoint, <dynamic>[$base, $sun]),
                );
              },
            ])
          : <dynamic>[]);
      dynamic $checksAdverseSequence = either(
        both(
          both((get($base, "progressedBody") == "Mars"), () => (get($base, "natalTargetId") == "Jupiter")),
          () => (get($base, "aspectType") == "opposition"),
        ),
        () => both(
          both((get($base, "progressedBody") == "Mercury"), () => (get($base, "natalTargetId") == "Uranus")),
          () => (get($base, "aspectType") == "quincunx"),
        ),
      );
      dynamic $adverseSequences = (truth($checksAdverseSequence)
          ? callFn(v70_leo_lunar_conditions_connectedAdverseSequences, <dynamic>[$base, $concurrent])
          : absent);
      dynamic $baseKey = invoke(
        <dynamic>[get($base, "progressedBody"), get($base, "natalTargetId"), get($base, "aspectType")],
        "join",
        <dynamic>[":"],
      );
      dynamic $checksNeptuneLunarSupport = both(
        ($targetKind == "natal"),
        () => ($baseKey == "Mercury:Neptune:semisextile"),
      );
      dynamic $neptuneLunarSupport = (truth($checksNeptuneLunarSupport)
          ? invoke($concurrent, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return both(
                  both(
                    (fallback(get($band, "targetKind"), () => "natal") == "natal"),
                    () => (get($band, "natalTargetId") == "Neptune"),
                  ),
                  () => either((get($band, "aspectType") == "sextile"), () => (get($band, "aspectType") == "trine")),
                );
              },
            ])
          : absent);
      dynamic $venusUranusLunarReview = ($baseKey == "Venus:Uranus:quincunx");
      dynamic $reviewsMarsJupiterQuincunx = both(
        both(($baseKey == "Mars:Jupiter:quincunx"), () => (get($base, "coordinate") == "ecliptic_longitude")),
        () => (get($base, "allowedOrb") == get(v67_leo_source_context_leoSourcePolicy, "longitudeOrb")),
      );
      dynamic $reviewsMarsSaturnParallel = both(
        both(
          ($baseKey == "Mars:Saturn:parallel"),
          () => (get($base, "coordinate") == "equatorial_declination_of_date"),
        ),
        () => (get($base, "allowedOrb") == get(v67_leo_source_context_leoSourcePolicy, "parallelOrb")),
      );
      dynamic $checksExactMarsSaturnEndpoints = both(
        ($targetKind == "natal"),
        () => ($baseKey == "Mars:Saturn:semisquare"),
      );
      dynamic $passesInBase = (dynamic self, List argv) {
        dynamic $band = arg(argv, 0);
        dynamic $start = invoke(mathClass, "max", <dynamic>[get($base, "start"), get($band, "start")]);
        dynamic $end = invoke(mathClass, "min", <dynamic>[get($base, "end"), get($band, "end")]);
        return invoke(
          invoke(get($band, "exactTimes"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $at = arg(argv, 0);
              return both(relation($start, "<=", $at), () => relation($at, "<", $end));
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $at = arg(argv, 0);
              return <String, dynamic>{
                "start": $at,
                "end": invoke(mathClass, "min", <dynamic>[plus($at, 1000), $end]),
                "target": get($band, "natalTargetId"),
              };
            },
          ],
        );
        return absent;
      };
      dynamic $marsSaturnParallelTrinePasses = (truth($reviewsMarsSaturnParallel)
          ? invoke($majorBands, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return (((((truth((get($band, "progressedBody") == "Mars")) &&
                                    truth((get($band, "natalTargetId") == "Saturn"))) &&
                                truth((get($band, "targetKind") == $targetKind))) &&
                            truth((get($band, "aspectType") == "trine"))) &&
                        truth((get($band, "coordinate") == "ecliptic_longitude")))
                    ? callFn($passesInBase, <dynamic>[$band])
                    : <dynamic>[]);
              },
            ])
          : absent);
      dynamic $passesAtSharedEndpoint = (dynamic self, List argv) {
        dynamic $band = arg(argv, 0);
        return (truth(callFn(v67_leo_source_context_leoContactSharesEndpoint, <dynamic>[$base, $band]))
            ? callFn($passesInBase, <dynamic>[$band])
            : <dynamic>[]);
      };
      dynamic $endpointPasses = ((truth($venusUranusLunarReview) || truth($checksExactMarsSaturnEndpoints))
          ? invoke($concurrent, "flatMap", <dynamic>[$passesAtSharedEndpoint])
          : absent);
      dynamic $uranianLunarParallelBands = (truth($venusUranusLunarReview)
          ? invoke($concurrent, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return both(
                  both(
                    both(
                      both((get($band, "targetKind") == $targetKind), () => (get($band, "natalTargetId") == "Uranus")),
                      () => (get($band, "aspectType") == "parallel"),
                    ),
                    () => (get($band, "coordinate") == "equatorial_declination_of_date"),
                  ),
                  () => (get($band, "allowedOrb") == get(v67_leo_source_context_leoSourcePolicy, "parallelOrb")),
                );
              },
            ])
          : absent);
      dynamic $venusLunarParallelBands = (truth($venusUranusLunarReview)
          ? invoke($concurrent, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return both(
                  both(
                    both(
                      both((get($band, "targetKind") == "progressed"), () => (get($band, "natalTargetId") == "Venus")),
                      () => (get($band, "aspectType") == "parallel"),
                    ),
                    () => (get($band, "coordinate") == "equatorial_declination_of_date"),
                  ),
                  () => (get($band, "allowedOrb") == get(v67_leo_source_context_leoSourcePolicy, "parallelOrb")),
                );
              },
            ])
          : absent);
      dynamic $solarEndpointPasses = (truth($checksExactMarsSaturnEndpoints)
          ? invoke($solarLinks, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return invoke(callFn($passesAtSharedEndpoint, <dynamic>[$band]), "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $pass = arg(argv, 0);
                    return <String, dynamic>{
                      ...fields($pass),
                      "direction": callFn(v71_leo_direction_support_describeLeoDirection, <dynamic>[$band]),
                    };
                  },
                ]);
              },
            ])
          : absent);
      dynamic $uranianOppositionBands = (truth($venusUranusLunarReview)
          ? invoke($sunBands, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return both(
                  both(
                    both(
                      both(callFn($overlapsBase, <dynamic>[$band]), () => (get($band, "natalTargetId") == "Uranus")),
                      () => (get($band, "aspectType") == "opposition"),
                    ),
                    () => (get($band, "coordinate") == "ecliptic_longitude"),
                  ),
                  () => callFn(v67_leo_source_context_leoContactSharesEndpoint, <dynamic>[$base, $band]),
                );
              },
            ])
          : absent);
      dynamic $uranianOppositionPasses = maybeInvoke($uranianOppositionBands, "flatMap", <dynamic>[$passesInBase]);
      dynamic $venusNeptuneSensitivityPasses = (truth($venusUranusLunarReview)
          ? invoke($majorBands, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                if (((((truth((get($band, "progressedBody") != get($base, "progressedBody"))) ||
                                !truth(get($band, "targetKind"))) ||
                            truth((get($band, "natalTargetId") != "Neptune"))) ||
                        truth((get($band, "aspectType") != "square"))) ||
                    truth((get($band, "coordinate") != "ecliptic_longitude")))) {
                  return <dynamic>[];
                }
                return invoke(callFn($passesInBase, <dynamic>[$band]), "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $pass = arg(argv, 0);
                    return <String, dynamic>{
                      ...fields($pass),
                      "direction": callFn(v71_leo_direction_support_describeLeoDirection, <dynamic>[$band]),
                    };
                  },
                ]);
                return absent;
              },
            ])
          : absent);
      dynamic $moonNeptuneSensitivityPasses = (truth($venusUranusLunarReview)
          ? invoke($concurrent, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                if ((((truth((fallback(get($band, "targetKind"), () => "natal") != $targetKind)) ||
                            truth((get($band, "natalTargetId") != "Neptune"))) ||
                        (truth((get($band, "aspectType") != "semisquare")) &&
                            truth((get($band, "aspectType") != "square")))) ||
                    truth((get($band, "coordinate") != "ecliptic_longitude")))) {
                  return <dynamic>[];
                }
                return invoke(callFn($passesInBase, <dynamic>[$band]), "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $pass = arg(argv, 0);
                    return <String, dynamic>{
                      ...fields($pass),
                      "direction": callFn(v71_leo_direction_support_describeLeoDirection, <dynamic>[$band]),
                    };
                  },
                ]);
                return absent;
              },
            ])
          : absent);
      dynamic $venusUranusParallelBands = (truth($venusUranusLunarReview)
          ? invoke($majorBands, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return both(
                  both(
                    both(
                      both(
                        both(
                          both(
                            (get($band, "progressedBody") == "Venus"),
                            () => (get($band, "targetKind") == $targetKind),
                          ),
                          () => (get($band, "natalTargetId") == "Uranus"),
                        ),
                        () => (get($band, "aspectType") == "parallel"),
                      ),
                      () => (get($band, "coordinate") == "equatorial_declination_of_date"),
                    ),
                    () => (get($band, "allowedOrb") == get(v67_leo_source_context_leoSourcePolicy, "parallelOrb")),
                  ),
                  () => callFn($overlapsBase, <dynamic>[$band]),
                );
              },
            ])
          : absent);
      dynamic $uranianMetaphysicalSolarPasses = (truth(($baseKey == "Sun:Uranus:parallel"))
          ? invoke($sunBands, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                if (truth((get($band, "natalTargetId") != "Uranus"))) {
                  return <dynamic>[];
                }
                dynamic $quincunx = both(
                  both(
                    both((get($band, "targetKind") == $targetKind), () => (get($band, "aspectType") == "quincunx")),
                    () => (get($band, "coordinate") == "ecliptic_longitude"),
                  ),
                  () => (get($band, "hasNatalUranusAffliction") == false),
                );
                dynamic $passage =
                    ((truth((get($band, "aspectType") == "semisextile")) &&
                        truth((get($band, "coordinate") == "ecliptic_longitude")))
                    ? "p278"
                    : (truth((get($band, "aspectType") == "sextile"))
                          ? "p280"
                          : (truth((get($band, "aspectType") == "trine"))
                                ? "p282"
                                : (truth($quincunx) ? "p284" : absent))));
                if (!truth($passage)) {
                  return <dynamic>[];
                }
                return invoke(callFn($passesAtSharedEndpoint, <dynamic>[$band]), "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $pass = arg(argv, 0);
                    return <String, dynamic>{
                      ...fields($pass),
                      "direction": <String, dynamic>{
                        ...fields(callFn(v71_leo_direction_support_describeLeoDirection, <dynamic>[$band])),
                        "passage": $passage,
                      },
                    };
                  },
                ]);
                return absent;
              },
            ])
          : absent);
      dynamic $uranianMetaphysicalMercuryPasses = (truth(($baseKey == "Sun:Uranus:parallel"))
          ? invoke($majorBands, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                if ((((truth((get($band, "progressedBody") != "Mercury")) ||
                            truth((get($band, "natalTargetId") != "Uranus"))) ||
                        truth((get($band, "targetKind") != $targetKind))) ||
                    truth((get($band, "coordinate") != "ecliptic_longitude")))) {
                  return <dynamic>[];
                }
                dynamic $passage =
                    ((truth(($targetKind == "natal")) && truth((get($band, "aspectType") == "semisextile")))
                    ? "p118"
                    : ((truth(($targetKind == "progressed")) && truth((get($band, "aspectType") == "sextile")))
                          ? "p120"
                          : ((truth(($targetKind == "progressed")) && truth((get($band, "aspectType") == "trine")))
                                ? "p122"
                                : absent)));
                return (truth($passage)
                    ? invoke(callFn($passesAtSharedEndpoint, <dynamic>[$band]), "map", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $pass = arg(argv, 0);
                          return <String, dynamic>{
                            ...fields($pass),
                            "direction": <String, dynamic>{
                              ...fields(callFn(v71_leo_direction_support_describeLeoDirection, <dynamic>[$band])),
                              "passage": $passage,
                            },
                          };
                        },
                      ])
                    : <dynamic>[]);
                return absent;
              },
            ])
          : absent);
      dynamic $uranianMetaphysicalMoonBands = (truth(($baseKey == "Sun:Uranus:parallel"))
          ? invoke($concurrent, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return both(
                  both(
                    both((get($band, "natalTargetId") == "Uranus"), () => (get($band, "targetKind") == $targetKind)),
                    () => (get($band, "coordinate") == "ecliptic_longitude"),
                  ),
                  () => either((get($band, "aspectType") == "sextile"), () => (get($band, "aspectType") == "trine")),
                );
              },
            ])
          : absent);
      dynamic $describeUranianMoonDirection = (dynamic self, List argv) {
        dynamic $band = arg(argv, 0);
        return <String, dynamic>{
          ...fields(callFn(v71_leo_direction_support_describeLeoDirection, <dynamic>[$band])),
          "passage": (truth((get($band, "aspectType") == "sextile")) ? "p208" : "p210"),
        };
      };
      dynamic $uranianMetaphysicalMoonPasses = maybeInvoke($uranianMetaphysicalMoonBands, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $band = arg(argv, 0);
          return invoke(callFn($passesInBase, <dynamic>[$band]), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pass = arg(argv, 0);
              return <String, dynamic>{
                ...fields($pass),
                "direction": callFn($describeUranianMoonDirection, <dynamic>[$band]),
              };
            },
          ]);
        },
      ]);
      dynamic $reviewsSunUranusParallel = both(
        both(($baseKey == "Sun:Uranus:parallel"), () => (get($base, "coordinate") == "equatorial_declination_of_date")),
        () => (get($base, "allowedOrb") == get(v67_leo_source_context_leoSourcePolicy, "parallelOrb")),
      );
      dynamic $uranianMoonStudyHouses = (truth($reviewsSunUranusParallel)
          ? maybeInvoke($lunarStudyHouses, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  both(
                    (get($row, "targetKind") == $targetKind),
                    () => relation(get($row, "start"), "<", get($base, "end")),
                  ),
                  () => relation(get($base, "start"), "<", get($row, "end")),
                );
              },
            ])
          : absent);
      dynamic $uranianMetaphysicalMinorMoonPasses = (truth($reviewsSunUranusParallel)
          ? invoke($concurrent, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return ((((truth((get($band, "natalTargetId") == "Uranus")) &&
                                truth((get($band, "targetKind") == $targetKind))) &&
                            truth((get($band, "coordinate") == "ecliptic_longitude"))) &&
                        truth((get($band, "aspectType") == "semisextile")))
                    ? invoke(callFn($passesInBase, <dynamic>[$band]), "map", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $pass = arg(argv, 0);
                          return <String, dynamic>{
                            ...fields($pass),
                            "direction": <String, dynamic>{
                              ...fields(callFn(v71_leo_direction_support_describeLeoDirection, <dynamic>[$band])),
                              "passage": "p206",
                            },
                          };
                        },
                      ])
                    : <dynamic>[]);
              },
            ])
          : absent);
      dynamic $uranianMetaphysicalMoonConjunctionPasses = (truth($reviewsSunUranusParallel)
          ? invoke($concurrent, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return ((((truth((get($band, "natalTargetId") == "Uranus")) &&
                                truth((get($band, "targetKind") == $targetKind))) &&
                            truth((get($band, "coordinate") == "ecliptic_longitude"))) &&
                        truth((get($band, "aspectType") == "conjunction")))
                    ? invoke(callFn($passesInBase, <dynamic>[$band]), "map", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $pass = arg(argv, 0);
                          return <String, dynamic>{
                            ...fields($pass),
                            "direction": <String, dynamic>{
                              ...fields(callFn(v71_leo_direction_support_describeLeoDirection, <dynamic>[$band])),
                              "passage": "p205",
                            },
                          };
                        },
                      ])
                    : <dynamic>[]);
              },
            ])
          : absent);
      dynamic $uranianMetaphysicalVenusPasses = (truth($reviewsSunUranusParallel)
          ? invoke($majorBands, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return (((((truth((get($band, "progressedBody") == "Venus")) &&
                                    truth((get($band, "natalTargetId") == "Uranus"))) &&
                                truth((get($band, "aspectType") == "trine"))) &&
                            truth((get($band, "coordinate") == "ecliptic_longitude"))) &&
                        truth((get($band, "targetKind") == $targetKind)))
                    ? invoke(callFn($passesAtSharedEndpoint, <dynamic>[$band]), "map", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $pass = arg(argv, 0);
                          return <String, dynamic>{
                            ...fields($pass),
                            "direction": <String, dynamic>{
                              ...fields(callFn(v71_leo_direction_support_describeLeoDirection, <dynamic>[$band])),
                              "passage": "p338",
                            },
                          };
                        },
                      ])
                    : <dynamic>[]);
              },
            ])
          : absent);
      dynamic $checksAdverseMoonEndpoint = either(
        either($reviewsMarsSaturnParallel, () => $reviewsMarsJupiterQuincunx),
        () => both(
          ($targetKind == "natal"),
          () => either(($baseKey == "Mars:Jupiter:square"), () => ($baseKey == "Mars:Saturn:semisquare")),
        ),
      );
      dynamic $adverseMoonEndpointPasses = (truth($checksAdverseMoonEndpoint)
          ? invoke($concurrent, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                dynamic $marsSaturnLunarParallel = both(
                  both(
                    both(($baseKey == "Mars:Saturn:parallel"), () => (get($band, "aspectType") == "parallel")),
                    () => (get($band, "coordinate") == "equatorial_declination_of_date"),
                  ),
                  () => (get($band, "allowedOrb") == get(v67_leo_source_context_leoSourcePolicy, "parallelOrb")),
                );
                if (((!truth(get($band, "targetKind")) ||
                        (truth((get($band, "coordinate") != "ecliptic_longitude")) &&
                            !truth($marsSaturnLunarParallel))) ||
                    truth((callFn(v70_leo_lunar_conditions_leoLunarNature, <dynamic>[$band]) != "adverse")))) {
                  return <dynamic>[];
                }
                return invoke(callFn($passesAtSharedEndpoint, <dynamic>[$band]), "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $pass = arg(argv, 0);
                    return <String, dynamic>{
                      ...fields($pass),
                      "direction": callFn(v71_leo_direction_support_describeLeoDirection, <dynamic>[$band]),
                    };
                  },
                ]);
                return absent;
              },
            ])
          : absent);
      dynamic $marsSaturnLunarParallelBands =
          ((truth($reviewsMarsSaturnParallel) && truth(($scannedProgressedPairs != absent)))
          ? invoke($concurrent, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return both(
                  both(
                    both(
                      both(get($band, "targetKind"), () => (get($band, "aspectType") == "parallel")),
                      () => (get($band, "coordinate") == "equatorial_declination_of_date"),
                    ),
                    () => (get($band, "allowedOrb") == get(v67_leo_source_context_leoSourcePolicy, "parallelOrb")),
                  ),
                  () => callFn(v67_leo_source_context_leoContactSharesEndpoint, <dynamic>[$base, $band]),
                );
              },
            ])
          : absent);
      dynamic $isMoonNeptuneSquare = (dynamic self, List argv) {
        dynamic $band = arg(argv, 0);
        return both(
          both((get($band, "natalTargetId") == "Neptune"), () => (get($band, "aspectType") == "square")),
          () => (get($band, "coordinate") == "ecliptic_longitude"),
        );
      };
      dynamic $isProgressedMoonNeptuneSquare = (dynamic self, List argv) {
        dynamic $band = arg(argv, 0);
        return both((get($band, "targetKind") == "progressed"), () => callFn($isMoonNeptuneSquare, <dynamic>[$band]));
      };
      dynamic $reviewsMoonNeptuneSquare = both(
        ($targetKind == "natal"),
        () => either(($baseKey == "Mars:Jupiter:quincunx"), () => ($baseKey == "Mars:Saturn:parallel")),
      );
      dynamic $natalMoonNeptuneSquarePasses = (truth($reviewsMoonNeptuneSquare)
          ? invoke($concurrent, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return ((truth((get($band, "targetKind") == "natal")) &&
                        truth(callFn($isMoonNeptuneSquare, <dynamic>[$band])))
                    ? callFn($passesInBase, <dynamic>[$band])
                    : <dynamic>[]);
              },
            ])
          : absent);
      dynamic $neptuneLunarMinorAdversePasses =
          (((truth($reviewsMarsSaturnParallel) || truth($reviewsMarsJupiterQuincunx)) &&
              truth(($scannedProgressedPairs != absent)))
          ? invoke($concurrent, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                if ((((!truth(get($band, "targetKind")) || truth((get($band, "natalTargetId") != "Neptune"))) ||
                        truth((get($band, "coordinate") != "ecliptic_longitude"))) ||
                    (truth((get($band, "aspectType") != "semisquare")) &&
                        truth((get($band, "aspectType") != "sesquiquadrate"))))) {
                  return <dynamic>[];
                }
                return invoke(callFn($passesInBase, <dynamic>[$band]), "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $pass = arg(argv, 0);
                    return <String, dynamic>{...fields($pass), "band": $band};
                  },
                ]);
                return absent;
              },
            ])
          : absent);
      dynamic $otherAdverseMoonPasses = (dynamic self, List argv) {
        dynamic $includeProgressedNeptuneSquare = arg(argv, 0);
        return invoke($concurrent, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $band = arg(argv, 0);
            if ((((!truth(get($band, "targetKind")) || truth((get($band, "coordinate") != "ecliptic_longitude"))) ||
                    truth(callFn(v67_leo_source_context_leoContactSharesEndpoint, <dynamic>[$base, $band]))) ||
                (truth((callFn(v70_leo_lunar_conditions_leoLunarNature, <dynamic>[$band]) != "adverse")) &&
                    !(truth($includeProgressedNeptuneSquare) &&
                        truth(callFn($isProgressedMoonNeptuneSquare, <dynamic>[$band])))))) {
              return <dynamic>[];
            }
            return invoke(callFn($passesInBase, <dynamic>[$band]), "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pass = arg(argv, 0);
                return <String, dynamic>{
                  ...fields($pass),
                  "direction": callFn(v71_leo_direction_support_describeLeoDirection, <dynamic>[$band]),
                };
              },
            ]);
            return absent;
          },
        ]);
      };
      dynamic $marsSaturnOtherMoonPasses =
          ((truth($reviewsMarsSaturnParallel) && truth(($scannedProgressedPairs != absent)))
          ? callFn($otherAdverseMoonPasses, <dynamic>[true])
          : absent);
      dynamic $marsJupiterOtherMoonPasses =
          ((truth($reviewsMarsJupiterQuincunx) && truth(($scannedProgressedPairs != absent)))
          ? callFn($otherAdverseMoonPasses, <dynamic>[false])
          : absent);
      dynamic $marsJupiterAdverseLunarParallelBands = both(
        $marsJupiterOtherMoonPasses,
        () => invoke($concurrent, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $band = arg(argv, 0);
            return both(
              both(
                both(
                  both(get($band, "targetKind"), () => (get($band, "aspectType") == "parallel")),
                  () => (get($band, "coordinate") == "equatorial_declination_of_date"),
                ),
                () => (get($band, "allowedOrb") == get(v67_leo_source_context_leoSourcePolicy, "parallelOrb")),
              ),
              () => (callFn(v70_leo_lunar_conditions_leoLunarNature, <dynamic>[$band]) == "adverse"),
            );
          },
        ]),
      );
      dynamic $checksFavourableMovingMoon = both(
        ($targetKind == "natal"),
        () => either(($baseKey == "Mercury:Jupiter:quincunx"), () => ($baseKey == "Venus:Jupiter:conjunction")),
      );
      dynamic $favourableMovingMoonPasses = (truth($checksFavourableMovingMoon)
          ? invoke($concurrent, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                if (((truth((get($band, "targetKind") != "progressed")) ||
                        truth((get($band, "coordinate") != "ecliptic_longitude"))) ||
                    truth((callFn(v70_leo_lunar_conditions_leoLunarNature, <dynamic>[$band]) != "favourable")))) {
                  return <dynamic>[];
                }
                return invoke(callFn($passesAtSharedEndpoint, <dynamic>[$band]), "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $pass = arg(argv, 0);
                    return <String, dynamic>{
                      ...fields($pass),
                      "direction": callFn(v71_leo_direction_support_describeLeoDirection, <dynamic>[$band]),
                    };
                  },
                ]);
                return absent;
              },
            ])
          : absent);
      dynamic $favourableNatalMoonPasses =
          ((truth(($targetKind == "natal")) && truth(($baseKey == "Venus:Jupiter:conjunction")))
          ? invoke($concurrent, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                if (((truth((get($band, "targetKind") != "natal")) ||
                        truth((get($band, "coordinate") != "ecliptic_longitude"))) ||
                    !truth(
                      invoke(
                        <dynamic>["conjunction", "sextile", "trine"],
                        "includes",
                        <dynamic>[get($band, "aspectType")],
                      ),
                    ))) {
                  return <dynamic>[];
                }
                return invoke(callFn($passesAtSharedEndpoint, <dynamic>[$band]), "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $pass = arg(argv, 0);
                    return <String, dynamic>{
                      ...fields($pass),
                      "direction": callFn(v71_leo_direction_support_describeLeoDirection, <dynamic>[$band]),
                    };
                  },
                ]);
                return absent;
              },
            ])
          : absent);
      dynamic $neptuneLunarContraryPasses =
          ((truth(($targetKind == "natal")) && truth(($baseKey == "Venus:Neptune:sextile")))
          ? invoke($concurrent, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                if (((truth((get($band, "targetKind") != "natal")) ||
                        truth((get($band, "coordinate") != "ecliptic_longitude"))) ||
                    truth((get($band, "aspectType") != "sesquiquadrate")))) {
                  return <dynamic>[];
                }
                return invoke(callFn($passesAtSharedEndpoint, <dynamic>[$band]), "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $pass = arg(argv, 0);
                    return <String, dynamic>{
                      ...fields($pass),
                      "direction": callFn(v71_leo_direction_support_describeLeoDirection, <dynamic>[$band]),
                    };
                  },
                ]);
                return absent;
              },
            ])
          : absent);
      dynamic $observesFormation = both(
        (get($base, "coordinate") == "ecliptic_longitude"),
        () => either(
          either(
            either(($baseKey == "Moon:Uranus:quincunx"), () => $venusUranusLunarReview),
            () => $reviewsMarsJupiterQuincunx,
          ),
          () => both(
            ($targetKind == "natal"),
            () => either(
              either(
                either(
                  either(
                    either(
                      either(
                        either(($baseKey == "Mars:Saturn:trine"), () => ($baseKey == "Mars:Saturn:semisquare")),
                        () => ($baseKey == "Mars:Jupiter:square"),
                      ),
                      () => ($baseKey == "Mercury:Jupiter:quincunx"),
                    ),
                    () => ($baseKey == "Mercury:Uranus:quincunx"),
                  ),
                  () => ($baseKey == "Venus:Jupiter:conjunction"),
                ),
                () => ($baseKey == "Venus:Neptune:sextile"),
              ),
              () => ($baseKey == "Venus:Neptune:trine"),
            ),
          ),
        ),
      );
      dynamic $formationPasses = (truth($observesFormation)
          ? invoke(
              invoke(get($base, "exactTimes"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $at = arg(argv, 0);
                  return both(relation(get($base, "start"), "<=", $at), () => relation($at, "<", get($base, "end")));
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $at = arg(argv, 0);
                  return <String, dynamic>{
                    "start": $at,
                    "end": invoke(mathClass, "min", <dynamic>[plus($at, 1000), get($base, "end")]),
                  };
                },
              ],
            )
          : <dynamic>[]);
      dynamic $exactPasses = <dynamic>[
        ...valuesOf(fallback($endpointPasses, () => <dynamic>[])),
        ...valuesOf(fallback($solarEndpointPasses, () => <dynamic>[])),
        ...valuesOf(fallback($uranianOppositionPasses, () => <dynamic>[])),
        ...valuesOf(fallback($uranianMetaphysicalSolarPasses, () => <dynamic>[])),
        ...valuesOf(fallback($venusNeptuneSensitivityPasses, () => <dynamic>[])),
        ...valuesOf(fallback($moonNeptuneSensitivityPasses, () => <dynamic>[])),
        ...valuesOf(fallback($uranianMetaphysicalMercuryPasses, () => <dynamic>[])),
        ...valuesOf(fallback($uranianMetaphysicalMoonPasses, () => <dynamic>[])),
        ...valuesOf(fallback($uranianMetaphysicalMinorMoonPasses, () => <dynamic>[])),
        ...valuesOf(fallback($uranianMetaphysicalMoonConjunctionPasses, () => <dynamic>[])),
        ...valuesOf(fallback($uranianMetaphysicalVenusPasses, () => <dynamic>[])),
        ...valuesOf(fallback($adverseMoonEndpointPasses, () => <dynamic>[])),
        ...valuesOf(fallback($favourableMovingMoonPasses, () => <dynamic>[])),
        ...valuesOf(fallback($favourableNatalMoonPasses, () => <dynamic>[])),
        ...valuesOf(fallback($neptuneLunarContraryPasses, () => <dynamic>[])),
        ...valuesOf(fallback($natalMoonNeptuneSquarePasses, () => <dynamic>[])),
        ...valuesOf(fallback($marsSaturnOtherMoonPasses, () => <dynamic>[])),
        ...valuesOf(fallback($marsJupiterOtherMoonPasses, () => <dynamic>[])),
        ...valuesOf(fallback($neptuneLunarMinorAdversePasses, () => <dynamic>[])),
        ...valuesOf(fallback($marsSaturnParallelTrinePasses, () => <dynamic>[])),
        ...valuesOf($formationPasses),
      ];
      dynamic $uranianSensitivity = (truth(($baseKey == "Moon:Uranus:quincunx"))
          ? invoke($sunBands, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return both(
                  both((get($band, "natalTargetId") == "Uranus"), () => (get($band, "aspectType") == "opposition")),
                  () => callFn(v71_leo_direction_support_isConcurrentLeoDirection, <dynamic>[$base, $band]),
                );
              },
            ])
          : absent);
      dynamic $monthlyLunarTheme = get(v70_leo_lunar_conditions_monthlyLunarThemes, keyOf($baseKey));
      dynamic $monthlyMajor = both(
        $monthlyLunarTheme,
        () => callFn(v71_leo_direction_support_supportingLeoDirections, <dynamic>[
          $base,
          get($monthlyMajorCandidates, keyOf($monthlyLunarTheme)),
        ]),
      );
      dynamic $lunarJupiterSextile = both(($targetKind == "natal"), () => ($baseKey == "Moon:Jupiter:sextile"));
      dynamic $lunarJupiterParallel = ($baseKey == "Moon:Jupiter:parallel");
      dynamic $marsNeptuneTrine = both(($targetKind == "natal"), () => ($baseKey == "Mars:Neptune:trine"));
      dynamic $mercuryJupiter = both(
        both(($targetKind == "natal"), () => (get($base, "progressedBody") == "Mercury")),
        () => (get($base, "natalTargetId") == "Jupiter"),
      );
      dynamic $mercuryJupiterSemisextile = both($mercuryJupiter, () => (get($base, "aspectType") == "semisextile"));
      dynamic $mercuryJupiterSextile = both($mercuryJupiter, () => (get($base, "aspectType") == "sextile"));
      dynamic $mercuryJupiterOpposition = both($mercuryJupiter, () => (get($base, "aspectType") == "opposition"));
      dynamic $mercurySaturn = both(
        both(($targetKind == "natal"), () => (get($base, "progressedBody") == "Mercury")),
        () => (get($base, "natalTargetId") == "Saturn"),
      );
      dynamic $mercurySaturnSemisextile = both($mercurySaturn, () => (get($base, "aspectType") == "semisextile"));
      dynamic $mercurySaturnTrine = both($mercurySaturn, () => (get($base, "aspectType") == "trine"));
      dynamic $mercurySaturnOpposition = both($mercurySaturn, () => (get($base, "aspectType") == "opposition"));
      dynamic $mercuryUranus = both(
        both(($targetKind == "natal"), () => (get($base, "progressedBody") == "Mercury")),
        () => (get($base, "natalTargetId") == "Uranus"),
      );
      dynamic $mercuryUranusSemisextile = both($mercuryUranus, () => (get($base, "aspectType") == "semisextile"));
      dynamic $mercuryUranusTrine = both($mercuryUranus, () => (get($base, "aspectType") == "trine"));
      dynamic $mercuryUranusSesquiquadrate = both($mercuryUranus, () => (get($base, "aspectType") == "sesquiquadrate"));
      dynamic $mercuryUranusParallel = both($mercuryUranus, () => (get($base, "aspectType") == "parallel"));
      dynamic $mercuryVenus = both(
        both(($targetKind == "natal"), () => (get($base, "progressedBody") == "Mercury")),
        () => (get($base, "natalTargetId") == "Venus"),
      );
      dynamic $mercuryVenusSemisquare = both($mercuryVenus, () => (get($base, "aspectType") == "semisquare"));
      dynamic $mercuryVenusSocial = both(
        $mercuryVenus,
        () =>
            invoke(<dynamic>["conjunction", "semisquare", "parallel"], "includes", <dynamic>[get($base, "aspectType")]),
      );
      dynamic $mercurySupport = (dynamic self, List argv) {
        dynamic $directions = arg(argv, 0);
        return invoke(
          callFn(v71_leo_direction_support_supportingLeoDirections, <dynamic>[$base, $directions]),
          "filter",
          <dynamic>[
            (dynamic self, List argv) {
              final temp8 = arg(argv, 0);
              dynamic $body = get(temp8, "body");
              return either($mercuryJupiterSemisextile, () => ($body == "Moon"));
            },
          ],
        );
      };
      dynamic $principalFor = (dynamic self, List argv) {
        dynamic $directions = arg(argv, 0);
        return invoke(
          callFn(v71_leo_direction_support_supportingLeoDirections, <dynamic>[$base, $directions]),
          "filter",
          <dynamic>[
            (dynamic self, List argv) {
              final temp9 = arg(argv, 0);
              dynamic $body = get(temp9, "body");
              return ($body != "Moon");
            },
          ],
        );
      };
      dynamic $speculationCandidates = (truth($lunarJupiterSextile)
          ? callFn($principalFor, <dynamic>[$speculation])
          : ((truth($mercurySaturnTrine) || truth($mercuryUranusTrine))
                ? callFn($mercurySupport, <dynamic>[$speculation])
                : ((truth(($targetKind == "natal")) &&
                          (truth(($baseKey == "Mars:Jupiter:trine")) || truth($marsNeptuneTrine)))
                      ? callFn(v71_leo_direction_support_supportingLeoDirections, <dynamic>[$base, $speculation])
                      : absent)));
      dynamic $travelCandidates = ((truth($mercuryUranusSesquiquadrate) || truth($mercuryUranusParallel))
          ? callFn($mercurySupport, <dynamic>[$travel])
          : ((truth($marsNeptuneTrine) || truth($mercuryJupiterSemisextile))
                ? callFn(v71_leo_direction_support_supportingLeoDirections, <dynamic>[$base, $travel])
                : absent));
      dynamic $correspondenceCandidates =
          (((((((truth($mercuryJupiterSemisextile) || truth($mercuryJupiterOpposition)) ||
                              truth($mercurySaturnTrine)) ||
                          truth($mercurySaturnOpposition)) ||
                      truth($mercuryUranusTrine)) ||
                  truth($mercuryUranusSesquiquadrate)) ||
              truth($mercuryVenusSemisquare))
          ? callFn($mercurySupport, <dynamic>[$correspondence])
          : absent);
      dynamic $friendshipCandidates = (truth($lunarJupiterSextile)
          ? callFn($principalFor, <dynamic>[$friendship])
          : (((((truth($mercuryJupiterSemisextile) || truth($mercuryJupiterSextile)) ||
                            truth($mercuryJupiterOpposition)) ||
                        truth($mercuryUranusSesquiquadrate)) ||
                    truth($mercuryVenusSocial))
                ? callFn($mercurySupport, <dynamic>[$friendship])
                : absent));
      dynamic $studyCandidates =
          (((truth($mercurySaturnSemisextile) || truth($mercurySaturnTrine)) || truth($mercurySaturnOpposition))
          ? callFn(v71_leo_direction_support_supportingLeoDirections, <dynamic>[$base, $study])
          : absent);
      dynamic $disputeCandidates = (truth($mercurySaturnOpposition)
          ? callFn(v71_leo_direction_support_supportingLeoDirections, <dynamic>[$base, $dispute])
          : absent);
      dynamic $metaphysicalCandidates = (truth(($baseKey == "Sun:Uranus:parallel"))
          ? invoke($metaphysical, "filter", <dynamic>[
              (dynamic self, List argv) {
                final temp10 = arg(argv, 0);
                dynamic $band = get(temp10, "band");
                return both(
                  both((get($band, "natalTargetId") == "Uranus"), () => callFn($overlapsBase, <dynamic>[$band])),
                  () => callFn(v67_leo_source_context_leoContactSharesEndpoint, <dynamic>[$base, $band]),
                );
              },
            ])
          : ((truth($mercuryUranusSemisextile) || truth($mercuryUranusTrine))
                ? callFn(v71_leo_direction_support_supportingLeoDirections, <dynamic>[$base, $metaphysical])
                : absent));
      dynamic $uranianMetaphysicalMutualCandidates =
          ((truth(($baseKey == "Sun:Uranus:parallel")) && truth(($targetKind == "natal")))
          ? callFn(v71_leo_direction_support_supportingLeoDirections, <dynamic>[$base, $uranianMetaphysicalMutual])
          : absent);
      dynamic $relocationCandidates = ((truth($mercuryUranusSesquiquadrate) || truth($mercuryUranusParallel))
          ? callFn(v71_leo_direction_support_supportingLeoDirections, <dynamic>[$base, $relocation])
          : absent);
      dynamic $checksCrossChart = either(
        ($baseKey == "Moon:Mercury:conjunction"),
        () => both(($targetKind == "natal"), () => ($baseKey == "Moon:Sun:quincunx")),
      );
      dynamic $crossChartLinks = (truth($checksCrossChart)
          ? callFn(v70_leo_lunar_conditions_crossChartDirectionLinks, <dynamic>[$base, $natalBridgeBands, $classified])
          : absent);
      dynamic $progressedSolar = (truth(($baseKey == "Moon:Sun:parallel"))
          ? invoke($sameChartSolar, "filter", <dynamic>[$overlapsBase])
          : absent);
      dynamic $solarPlacements = both(
        $progressedSolar,
        () => invoke($solarDignities, "filter", <dynamic>[$overlapsBase]),
      );
      dynamic $natalSolarMarsSupport = (truth(($baseKey == "Sun:Mars:semisextile"))
          ? invoke($classified, "filter", <dynamic>[
              (dynamic self, List argv) {
                final temp11 = arg(argv, 0);
                dynamic $band = get(temp11, "band");
                dynamic $nature = get(temp11, "nature");
                return both(
                  both(
                    both(
                      both(
                        ($nature == "favourable"),
                        () => (fallback(get($band, "targetKind"), () => "natal") == "natal"),
                      ),
                      () => callFn($overlapsBase, <dynamic>[$band]),
                    ),
                    () => either(
                      ($targetKind == "progressed"),
                      () => callFn(v71_leo_direction_support_isConcurrentLeoDirection, <dynamic>[$base, $band]),
                    ),
                  ),
                  () => either(
                    either(
                      (get($band, "progressedBody") == "Sun"),
                      () => both((get($band, "progressedBody") == "Mars"), () => ($targetKind == "progressed")),
                    ),
                    () => both((get($band, "natalTargetId") == "Mars"), () => ($targetKind == "natal")),
                  ),
                );
              },
            ])
          : absent);
      dynamic $checksLunarBridge = ($baseKey == "Venus:Jupiter:conjunction");
      dynamic $reviewsMutualSupport = either(
        $checksFavourableMovingMoon,
        () => both(($targetKind == "natal"), () => ($baseKey == "Mars:Saturn:trine")),
      );
      dynamic $checksBothCharts = both(
        both($checksLunarBridge, () => ($targetKind == "natal")),
        () => ($venusJupiterMajorBands != absent),
      );
      dynamic $venusJupiterSupportScope = (truth($checksBothCharts) ? "both-chart-planetary-pairs" : absent);
      dynamic $isRelevantDirection = (dynamic self, List argv) {
        dynamic $band = arg(argv, 0);
        return ((truth($checksBothCharts) && truth((get($band, "targetKind") == "progressed")))
            ? callFn($overlapsBase, <dynamic>[$band])
            : callFn(v71_leo_direction_support_isConcurrentLeoDirection, <dynamic>[$base, $band]));
      };
      dynamic $majorReviewBands = (truth($checksBothCharts) ? $venusJupiterMajorBands : $majorBands);
      dynamic $unreviewedMutualMajor = (truth($reviewsMutualSupport)
          ? maybeInvoke($majorReviewBands, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return both(
                  (!truth(invoke($directionNatures, "has", <dynamic>[$band]))),
                  () => callFn($isRelevantDirection, <dynamic>[$band]),
                );
              },
            ])
          : absent);
      dynamic $sourceDirections = (truth($checksBothCharts)
          ? $venusJupiterClassified
          : (truth(($baseKey == "Venus:Uranus:conjunction")) ? $mutual : $classified));
      dynamic $directionCandidates =
          (truth(invoke(v70_leo_lunar_conditions_basesWithDirectionSupport, "has", <dynamic>[$baseKey]))
          ? maybeInvoke($sourceDirections, "filter", <dynamic>[
              (dynamic self, List argv) {
                final temp12 = arg(argv, 0);
                dynamic $band = get(temp12, "band");
                return callFn($isRelevantDirection, <dynamic>[$band]);
              },
            ])
          : absent);
      dynamic $supporting = fallback($natalSolarMarsSupport, () => $directionCandidates);
      if (truth(($baseKey == "Sun:Jupiter:parallel"))) {
        ($supporting = maybeInvoke($directionCandidates, "filter", <dynamic>[
          (dynamic self, List argv) {
            final temp13 = arg(argv, 0);
            dynamic $body = get(temp13, "body");
            dynamic $target = get(temp13, "target");
            dynamic $aspectType = get(temp13, "aspectType");
            return both(
              ($aspectType == "square"),
              () => either(
                both(($body == "Sun"), () => ($target == "Jupiter")),
                () => both(both(($targetKind == "progressed"), () => ($body == "Jupiter")), () => ($target == "Sun")),
              ),
            );
          },
        ]));
      }
      if ((truth(($baseKey == "Sun:Uranus:square")) || truth(($baseKey == "Sun:Venus:parallel")))) {
        ($supporting = maybeInvoke($directionCandidates, "filter", <dynamic>[
          (dynamic self, List argv) {
            final temp14 = arg(argv, 0);
            dynamic $band = get(temp14, "band");
            return either(
              either(
                (get($band, "progressedBody") == get($base, "progressedBody")),
                () => both(
                  ($targetKind == "progressed"),
                  () => (get($band, "progressedBody") == get($base, "natalTargetId")),
                ),
              ),
              () => callFn(v67_leo_source_context_leoContactSharesEndpoint, <dynamic>[$base, $band]),
            );
          },
        ]));
      }
      dynamic $otherMajor = (truth(invoke(v70_leo_lunar_conditions_basesWithOtherDirection, "has", <dynamic>[$baseKey]))
          ? invoke($majorBands, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return callFn(v71_leo_direction_support_isConcurrentLeoDirection, <dynamic>[$base, $band]);
              },
            ])
          : absent);
      dynamic $contraryScope =
          (((truth(($targetKind == "natal")) && truth((get($base, "progressedBody") == "Venus"))) &&
              truth((get($base, "natalTargetId") == "Neptune")))
          ? (truth((get($base, "aspectType") == "sextile"))
                ? "reviewed-directions"
                : (truth((get($base, "aspectType") == "trine")) ? "other-planet-pairs" : absent))
          : absent);
      dynamic $scansAllNatalPairs = both(
        ($contraryScope == "reviewed-directions"),
        () => (maybeGet($additionalNatalContraryPairs, "sextile") != absent),
      );
      dynamic $additionalCounterpairs = (truth($scansAllNatalPairs)
          ? get($additionalNatalContraryPairs, "sextile")
          : (truth(($contraryScope == "other-planet-pairs"))
                ? maybeGet($additionalNatalContraryPairs, "trine")
                : absent));
      dynamic $natalOtherPlanetPairScope = (truth(($additionalCounterpairs != absent))
          ? (truth($scansAllNatalPairs) ? "all-other-directed-pairs" : "non-luminary-unrelated-directed-pairs")
          : absent);
      dynamic $natalCounterpairs = (truth($additionalCounterpairs)
          ? <dynamic>[...valuesOf($majorBands), ...valuesOf($additionalCounterpairs)]
          : $majorBands);
      dynamic $consideredMajor = both(
        $contraryScope,
        () => invoke($natalCounterpairs, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $band = arg(argv, 0);
            return both(
              callFn(v71_leo_direction_support_isConcurrentLeoDirection, <dynamic>[$base, $band]),
              () => either(
                ($contraryScope == "reviewed-directions"),
                () => callFn(v70_leo_lunar_conditions_isVenusNeptuneOtherPlanetPair, <dynamic>[$band]),
              ),
            );
          },
        ]),
      );
      dynamic $scanEveryOtherPair = both(
        ($contraryScope == "reviewed-directions"),
        () => ($slowContraryPairs != absent),
      );
      dynamic $progressedOtherPlanetPairScope =
          (((truth($contraryScope) && truth($progressedOtherPlanetPairs)) && truth(($slowContraryPairs != absent)))
          ? (truth($scanEveryOtherPair) ? "all-other-pairs" : "non-luminary-unrelated-pairs")
          : absent);
      dynamic $consideredProgressed = both(
        $contraryScope,
        () => maybeInvoke($progressedOtherPlanetPairs, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $band = arg(argv, 0);
            return both(
              callFn($overlapsBase, <dynamic>[$band]),
              () => either(
                $scanEveryOtherPair,
                () => callFn(v70_leo_lunar_conditions_isVenusNeptuneOtherPlanetPair, <dynamic>[$band]),
              ),
            );
          },
        ]),
      );
      dynamic $sourceBands = <dynamic>[
        ...valuesOf($concurrent),
        ...valuesOf($solarLinks),
        ...valuesOf(
          fallback(
            maybeInvoke($supporting, "map", <dynamic>[
              (dynamic self, List argv) {
                final temp15 = arg(argv, 0);
                dynamic $band = get(temp15, "band");
                return $band;
              },
            ]),
            () => <dynamic>[],
          ),
        ),
        ...valuesOf(fallback($otherMajor, () => <dynamic>[])),
        ...valuesOf(fallback($uranianSensitivity, () => <dynamic>[])),
        ...valuesOf(fallback($uranianOppositionBands, () => <dynamic>[])),
        ...valuesOf(fallback($venusUranusParallelBands, () => <dynamic>[])),
        ...valuesOf(fallback($unreviewedMutualMajor, () => <dynamic>[])),
        ...valuesOf(fallback($progressedSolar, () => <dynamic>[])),
        ...valuesOf(fallback($solarPlacements, () => <dynamic>[])),
        ...valuesOf(fallback($consideredMajor, () => <dynamic>[])),
        ...valuesOf(fallback($consideredProgressed, () => <dynamic>[])),
        ...valuesOf(fallback($crossChartLinks, () => <dynamic>[])),
        ...valuesOf(
          fallback(
            maybeInvoke($speculationCandidates, "map", <dynamic>[
              (dynamic self, List argv) {
                final temp16 = arg(argv, 0);
                dynamic $band = get(temp16, "band");
                return $band;
              },
            ]),
            () => <dynamic>[],
          ),
        ),
        ...valuesOf(
          fallback(
            maybeInvoke($travelCandidates, "map", <dynamic>[
              (dynamic self, List argv) {
                final temp17 = arg(argv, 0);
                dynamic $band = get(temp17, "band");
                return $band;
              },
            ]),
            () => <dynamic>[],
          ),
        ),
        ...valuesOf(
          fallback(
            maybeInvoke($correspondenceCandidates, "map", <dynamic>[
              (dynamic self, List argv) {
                final temp18 = arg(argv, 0);
                dynamic $band = get(temp18, "band");
                return $band;
              },
            ]),
            () => <dynamic>[],
          ),
        ),
        ...valuesOf(
          fallback(
            maybeInvoke($friendshipCandidates, "map", <dynamic>[
              (dynamic self, List argv) {
                final temp19 = arg(argv, 0);
                dynamic $band = get(temp19, "band");
                return $band;
              },
            ]),
            () => <dynamic>[],
          ),
        ),
        ...valuesOf(
          fallback(
            maybeInvoke($studyCandidates, "map", <dynamic>[
              (dynamic self, List argv) {
                final temp20 = arg(argv, 0);
                dynamic $band = get(temp20, "band");
                return $band;
              },
            ]),
            () => <dynamic>[],
          ),
        ),
        ...valuesOf(
          fallback(
            maybeInvoke($monthlyMajor, "map", <dynamic>[
              (dynamic self, List argv) {
                final temp21 = arg(argv, 0);
                dynamic $band = get(temp21, "band");
                return $band;
              },
            ]),
            () => <dynamic>[],
          ),
        ),
        ...valuesOf(
          fallback(
            maybeInvoke($disputeCandidates, "map", <dynamic>[
              (dynamic self, List argv) {
                final temp22 = arg(argv, 0);
                dynamic $band = get(temp22, "band");
                return $band;
              },
            ]),
            () => <dynamic>[],
          ),
        ),
        ...valuesOf(
          fallback(
            maybeInvoke($metaphysicalCandidates, "map", <dynamic>[
              (dynamic self, List argv) {
                final temp23 = arg(argv, 0);
                dynamic $band = get(temp23, "band");
                return $band;
              },
            ]),
            () => <dynamic>[],
          ),
        ),
        ...valuesOf(
          fallback(
            maybeInvoke($uranianMetaphysicalMutualCandidates, "map", <dynamic>[
              (dynamic self, List argv) {
                final temp24 = arg(argv, 0);
                dynamic $band = get(temp24, "band");
                return $band;
              },
            ]),
            () => <dynamic>[],
          ),
        ),
        ...valuesOf(
          fallback(
            maybeInvoke($relocationCandidates, "map", <dynamic>[
              (dynamic self, List argv) {
                final temp25 = arg(argv, 0);
                dynamic $band = get(temp25, "band");
                return $band;
              },
            ]),
            () => <dynamic>[],
          ),
        ),
      ];
      dynamic $boundaries = invoke(
        <dynamic>[
          ...valuesOf(
            construct(setFn, <dynamic>[
              <dynamic>[
                get($base, "start"),
                get($base, "end"),
                ...valuesOf(
                  invoke(
                    <dynamic>[
                      ...valuesOf($sourceBands),
                      ...valuesOf(fallback($uranianMoonStudyHouses, () => <dynamic>[])),
                    ],
                    "flatMap",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $band = arg(argv, 0);
                        return <dynamic>[
                          invoke(mathClass, "max", <dynamic>[get($base, "start"), get($band, "start")]),
                          invoke(mathClass, "min", <dynamic>[get($base, "end"), get($band, "end")]),
                        ];
                      },
                    ],
                  ),
                ),
                ...valuesOf(
                  invoke($exactPasses, "flatMap", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $pass = arg(argv, 0);
                      return <dynamic>[get($pass, "start"), get($pass, "end")];
                    },
                  ]),
                ),
              ],
            ]),
          ),
        ],
        "sort",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $a = arg(argv, 0);
            dynamic $b = arg(argv, 1);
            return ($a - $b);
          },
        ],
      );
      return invoke(invoke($boundaries, "slice", <dynamic>[0, (-1)]), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $start = arg(argv, 0);
          dynamic $i = arg(argv, 1);
          dynamic $end = get($boundaries, keyOf(plus($i, 1)));
          dynamic $active = invoke($concurrent, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $moon = arg(argv, 0);
              return both(relation(get($moon, "start"), "<=", $start), () => relation($end, "<=", get($moon, "end")));
            },
          ]);
          dynamic $contacts = invoke($active, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $moon = arg(argv, 0);
              return <String, dynamic>{
                "target": get($moon, "natalTargetId"),
                "targetKind": fallback(get($moon, "targetKind"), () => "natal"),
                "aspectType": get($moon, "aspectType"),
                "nature": callFn(v70_leo_lunar_conditions_leoLunarNature, <dynamic>[$moon]),
                "exactTimes": invoke(get($moon, "exactTimes"), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $at = arg(argv, 0);
                    return both(relation($start, "<=", $at), () => relation($at, "<", $end));
                  },
                ]),
              };
            },
          ]);
          dynamic $natalState = callFn(v70_leo_lunar_conditions_summarizeLeoLunarNatures, <dynamic>[
            invoke(
              invoke($contacts, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $contact = arg(argv, 0);
                  return (get($contact, "targetKind") == "natal");
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $contact = arg(argv, 0);
                  return get($contact, "nature");
                },
              ],
            ),
          ]);
          dynamic $progressedState = callFn(v70_leo_lunar_conditions_summarizeLeoLunarNatures, <dynamic>[
            invoke(
              invoke($contacts, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $contact = arg(argv, 0);
                  return (get($contact, "targetKind") == "progressed");
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $contact = arg(argv, 0);
                  return get($contact, "nature");
                },
              ],
            ),
          ]);
          dynamic $sameLayerLunarState = (truth(($targetKind == "natal")) ? $natalState : $progressedState);
          dynamic $sameLayer = invoke($contacts, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              return (get($contact, "targetKind") == $targetKind);
            },
          ]);
          dynamic $targetsWithNature = (dynamic self, List argv) {
            dynamic $nature = arg(argv, 0);
            return <dynamic>[
              ...valuesOf(
                construct(setFn, <dynamic>[
                  invoke(
                    invoke($sameLayer, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $contact = arg(argv, 0);
                        return (get($contact, "nature") == $nature);
                      },
                    ]),
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $contact = arg(argv, 0);
                        return get($contact, "target");
                      },
                    ],
                  ),
                ]),
              ),
            ];
          };
          dynamic $linkedMoon = invoke($active, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $moon = arg(argv, 0);
              return callFn(v67_leo_source_context_leoContactSharesEndpoint, <dynamic>[$base, $moon]);
            },
          ]);
          dynamic $mercuryNeptuneLunarSupportState = (truth($checksNeptuneLunarSupport)
              ? callFn(v70_leo_lunar_conditions_summarizeLeoLunarNatures, <dynamic>[
                  invoke($linkedMoon, "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $moon = arg(argv, 0);
                      return (truth(maybeInvoke($neptuneLunarSupport, "includes", <dynamic>[$moon]))
                          ? "favourable"
                          : callFn(v70_leo_lunar_conditions_leoLunarNature, <dynamic>[$moon]));
                    },
                  ]),
                ])
              : absent);
          dynamic $favourableNatalNeptuneLunarContacts = maybeInvoke(
            maybeInvoke($neptuneLunarSupport, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $moon = arg(argv, 0);
                return both(relation(get($moon, "start"), "<=", $start), () => relation($end, "<=", get($moon, "end")));
              },
            ]),
            "map",
            <dynamic>[v71_leo_direction_support_describeLeoDirection],
          );
          dynamic $luminaryLinks = (truth($checksLuminaries)
              ? invoke(
                  <dynamic>[
                    ...valuesOf($linkedMoon),
                    ...valuesOf(
                      invoke($solarLinks, "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $sun = arg(argv, 0);
                          return both(
                            relation(get($sun, "start"), "<=", $start),
                            () => relation($end, "<=", get($sun, "end")),
                          );
                        },
                      ]),
                    ),
                  ],
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $band = arg(argv, 0);
                      return <String, dynamic>{
                        "body": get($band, "progressedBody"),
                        "target": get($band, "natalTargetId"),
                        "targetKind": fallback(get($band, "targetKind"), () => "natal"),
                        "aspectType": get($band, "aspectType"),
                      };
                    },
                  ],
                )
              : absent);
          dynamic $exactSolarEndpointContacts = maybeInvoke(
            maybeInvoke($solarEndpointPasses, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pass = arg(argv, 0);
                return (get($pass, "start") == $start);
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $pass = arg(argv, 0);
                return get($pass, "direction");
              },
            ],
          );
          dynamic $adverseSequence = maybeInvoke($adverseSequences, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $sequence = arg(argv, 0);
              return both(
                relation(get(get($sequence, "second"), "start"), "<=", $start),
                () => relation($end, "<=", get($sequence, "end")),
              );
            },
          ]);
          dynamic $otherDirections = maybeInvoke($supporting, "filter", <dynamic>[
            (dynamic self, List argv) {
              final temp26 = arg(argv, 0);
              dynamic $band = get(temp26, "band");
              return both(relation(get($band, "start"), "<=", $start), () => relation($end, "<=", get($band, "end")));
            },
          ]);
          dynamic $directionSupportState = both(
            $otherDirections,
            () => callFn(v71_leo_direction_support_summarizeLeoDirectionNatures, <dynamic>[
              invoke($otherDirections, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return get($row, "nature");
                },
              ]),
            ]),
          );
          dynamic $solarDirections = maybeInvoke($otherDirections, "filter", <dynamic>[
            (dynamic self, List argv) {
              final temp27 = arg(argv, 0);
              dynamic $body = get(temp27, "body");
              dynamic $target = get(temp27, "target");
              dynamic $targetKind = get(temp27, "targetKind");
              return either(($body == "Sun"), () => both(($targetKind == "progressed"), () => ($target == "Sun")));
            },
          ]);
          dynamic $solarCanStrengthen = either(
            ($baseKey == "Moon:Sun:opposition"),
            () => ($baseKey == "Moon:Sun:square"),
          );
          dynamic $sameLayerSolarDirectionState = ((truth($solarCanStrengthen) && truth($solarDirections))
              ? callFn(v71_leo_direction_support_summarizeLeoDirectionNatures, <dynamic>[
                  invoke($solarDirections, "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return get($row, "nature");
                    },
                  ]),
                ])
              : absent);
          dynamic $concurrentSolarJupiterSquare = (truth(($baseKey == "Sun:Jupiter:parallel"))
              ? maybeInvoke($solarDirections, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $direction = arg(argv, 0);
                    return both(
                      (get($direction, "aspectType") == "square"),
                      () => either(
                        both((get($direction, "body") == "Sun"), () => (get($direction, "target") == "Jupiter")),
                        () => both(
                          both(($targetKind == "progressed"), () => (get($direction, "body") == "Jupiter")),
                          () => (get($direction, "target") == "Sun"),
                        ),
                      ),
                    );
                  },
                ])
              : absent);
          dynamic $hasCleanLunarJupiterSupport = (truth($lunarJupiterParallel)
              ? either(
                  both(
                    ($sameLayerLunarState == "all_favourable"),
                    () => invoke(
                      <dynamic>["favourable", "none"],
                      "includes",
                      <dynamic>[fallback($directionSupportState, () => "none")],
                    ),
                  ),
                  () => both(($sameLayerLunarState == "none"), () => ($directionSupportState == "favourable")),
                )
              : absent);
          dynamic $activeDirections = (dynamic self, List argv) {
            dynamic $candidates = arg(argv, 0);
            return maybeInvoke(
              maybeInvoke($candidates, "filter", <dynamic>[
                (dynamic self, List argv) {
                  final temp29 = arg(argv, 0);
                  dynamic $band = get(temp29, "band");
                  return both(
                    relation(get($band, "start"), "<=", $start),
                    () => relation($end, "<=", get($band, "end")),
                  );
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  final temp28 = arg(argv, 0);
                  dynamic $_band = get(temp28, "band");
                  dynamic $direction = omit(temp28, ["band"]);
                  return $direction;
                },
              ],
            );
          };
          dynamic $monthlyThemeEvidence = both(
            $monthlyLunarTheme,
            () => callFn((dynamic self, List argv) {
              dynamic $majorDirections = fallback(
                callFn($activeDirections, <dynamic>[$monthlyMajor]),
                () => <dynamic>[],
              );
              dynamic $lunarExactTimes = invoke(get($base, "exactTimes"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $at = arg(argv, 0);
                  return both(relation($start, "<=", $at), () => relation($at, "<", $end));
                },
              ]);
              dynamic $lunarNature = callFn(v70_leo_lunar_conditions_leoLunarNature, <dynamic>[$base]);
              dynamic $majorState = callFn(v71_leo_direction_support_summarizeLeoDirectionNatures, <dynamic>[
                invoke($majorDirections, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $direction = arg(argv, 0);
                    return get($direction, "nature");
                  },
                ]),
              ]);
              return <String, dynamic>{
                "topic": $monthlyLunarTheme,
                "lunarExactTimes": $lunarExactTimes,
                "lunarNature": $lunarNature,
                "majorDirections": $majorDirections,
                "majorState": $majorState,
                "hasExact": relation(get($lunarExactTimes, "length"), ">", 0),
                "hasUnopposedMajorSupport": both(($targetKind == "natal"), () => ($majorState == $lunarNature)),
              };
              return absent;
            }, <dynamic>[]),
          );
          dynamic $uranianSensitivityDirection = (truth(maybeGet($monthlyThemeEvidence, "hasExact"))
              ? maybeInvoke($uranianSensitivity, "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $band = arg(argv, 0);
                    return both(
                      relation(get($band, "start"), "<=", $start),
                      () => relation($end, "<=", get($band, "end")),
                    );
                  },
                ])
              : absent);
          dynamic $concurrentUranianSensitivityDirection = both(
            $uranianSensitivityDirection,
            () => callFn(v71_leo_direction_support_describeLeoDirection, <dynamic>[$uranianSensitivityDirection]),
          );
          dynamic $monthlyStrengthened = (truth($solarCanStrengthen)
              ? ($sameLayerSolarDirectionState == "adverse")
              : (truth(($baseKey == "Moon:Venus:trine"))
                    ? (maybeGet($monthlyThemeEvidence, "majorState") == "favourable")
                    : (truth(
                            invoke(
                              <dynamic>[
                                "Moon:Mars:sesquiquadrate",
                                "Moon:Uranus:parallel",
                                "Moon:Venus:sesquiquadrate",
                                "Moon:Venus:opposition",
                              ],
                              "includes",
                              <dynamic>[$baseKey],
                            ),
                          )
                          ? ($directionSupportState == "adverse")
                          : absent)));
          dynamic $monthlyLunarQualification =
              (((truth(($monthlyStrengthened == absent)) || !truth($monthlyThemeEvidence)) ||
                  !(truth((get($base, "aspectType") == "parallel")) || truth(get($monthlyThemeEvidence, "hasExact"))))
              ? absent
              : (truth($monthlyStrengthened) ? "strengthened" : "base"));
          dynamic $speculationDirections = callFn($activeDirections, <dynamic>[$speculationCandidates]);
          dynamic $travelDirections = callFn($activeDirections, <dynamic>[$travelCandidates]);
          dynamic $correspondenceDirections = callFn($activeDirections, <dynamic>[$correspondenceCandidates]);
          dynamic $friendshipDirections = callFn($activeDirections, <dynamic>[$friendshipCandidates]);
          dynamic $studyDirections = callFn($activeDirections, <dynamic>[$studyCandidates]);
          dynamic $disputeDirections = callFn($activeDirections, <dynamic>[$disputeCandidates]);
          dynamic $metaphysicalDirections = callFn($activeDirections, <dynamic>[$metaphysicalCandidates]);
          dynamic $uranianMetaphysicalMutualDirections = callFn($activeDirections, <dynamic>[
            $uranianMetaphysicalMutualCandidates,
          ]);
          dynamic $uranianMetaphysicalSolarPass = maybeInvoke($uranianMetaphysicalSolarPasses, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pass = arg(argv, 0);
              return both(relation(get($pass, "start"), "<=", $start), () => relation($end, "<=", get($pass, "end")));
            },
          ]);
          dynamic $uranianMetaphysicalSolarDirection = maybeGet($uranianMetaphysicalSolarPass, "direction");
          dynamic $uranianMetaphysicalMercuryPass = maybeInvoke($uranianMetaphysicalMercuryPasses, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pass = arg(argv, 0);
              return both(relation(get($pass, "start"), "<=", $start), () => relation($end, "<=", get($pass, "end")));
            },
          ]);
          dynamic $uranianMetaphysicalMercuryDirection = maybeGet($uranianMetaphysicalMercuryPass, "direction");
          dynamic $uranianMetaphysicalMoonDirection = maybeGet(
            maybeInvoke($uranianMetaphysicalMoonPasses, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pass = arg(argv, 0);
                return both(relation(get($pass, "start"), "<=", $start), () => relation($end, "<=", get($pass, "end")));
              },
            ]),
            "direction",
          );
          dynamic $uranianMetaphysicalMinorMoonDirection = maybeGet(
            maybeInvoke($uranianMetaphysicalMinorMoonPasses, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pass = arg(argv, 0);
                return both(relation(get($pass, "start"), "<=", $start), () => relation($end, "<=", get($pass, "end")));
              },
            ]),
            "direction",
          );
          dynamic $uranianMetaphysicalMoonConjunction = maybeGet(
            maybeInvoke($uranianMetaphysicalMoonConjunctionPasses, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pass = arg(argv, 0);
                return both(relation(get($pass, "start"), "<=", $start), () => relation($end, "<=", get($pass, "end")));
              },
            ]),
            "direction",
          );
          dynamic $uranianLunarWitnessAt = (dynamic self, List argv) {
            dynamic $instant = arg(argv, 0);
            dynamic $band = maybeInvoke($uranianMetaphysicalMoonBands, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(relation(get($row, "start"), "<=", $instant), () => relation($end, "<=", get($row, "end")));
              },
            ]);
            return both($band, () => callFn($describeUranianMoonDirection, <dynamic>[$band]));
            return absent;
          };
          dynamic $uranianMetaphysicalMercuryLunarDirection =
              (truth((maybeGet(maybeGet($uranianMetaphysicalMercuryPass, "direction"), "passage") == "p118"))
              ? callFn($uranianLunarWitnessAt, <dynamic>[get($uranianMetaphysicalMercuryPass, "start")])
              : absent);
          dynamic $uranianMetaphysicalSolarLunarDirection =
              (truth((maybeGet(maybeGet($uranianMetaphysicalSolarPass, "direction"), "passage") == "p278"))
              ? callFn($uranianLunarWitnessAt, <dynamic>[get($uranianMetaphysicalSolarPass, "start")])
              : absent);
          dynamic $uranianMetaphysicalVenusDirection = maybeGet(
            maybeInvoke($uranianMetaphysicalVenusPasses, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pass = arg(argv, 0);
                return both(relation(get($pass, "start"), "<=", $start), () => relation($end, "<=", get($pass, "end")));
              },
            ]),
            "direction",
          );
          dynamic $adverseMoonEndpointAt = (dynamic self, List argv) {
            dynamic $layer = arg(argv, 0);
            return maybeGet(
              maybeInvoke($adverseMoonEndpointPasses, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $pass = arg(argv, 0);
                  return both(
                    both(
                      (get(get($pass, "direction"), "targetKind") == $layer),
                      () => relation(get($pass, "start"), "<=", $start),
                    ),
                    () => relation($end, "<=", get($pass, "end")),
                  );
                },
              ]),
              "direction",
            );
          };
          dynamic $exactAdverseMoonToNatalEndpoint = callFn($adverseMoonEndpointAt, <dynamic>["natal"]);
          dynamic $exactAdverseMoonToProgressedEndpoint = callFn($adverseMoonEndpointAt, <dynamic>["progressed"]);
          dynamic $onlyAdverseMoon = invoke(
            <dynamic>[$natalState, $progressedState],
            "every",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $state = arg(argv, 0);
                return either(($state == "none"), () => ($state == "all_adverse"));
              },
            ],
          );
          dynamic $marsSaturnAdverseLunarParallelContacts = maybeInvoke(
            maybeInvoke($marsSaturnLunarParallelBands, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return both(relation(get($band, "start"), "<=", $start), () => relation($end, "<=", get($band, "end")));
              },
            ]),
            "map",
            <dynamic>[v71_leo_direction_support_describeLeoDirection],
          );
          dynamic $hasCleanAdverseMoonNeptuneActivation = both(
            both(
              $natalMoonNeptuneSquarePasses,
              () => invoke($natalMoonNeptuneSquarePasses, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $pass = arg(argv, 0);
                  return both(
                    relation(get($pass, "start"), "<=", $start),
                    () => relation($end, "<=", get($pass, "end")),
                  );
                },
              ]),
            ),
            () => invoke($active, "every", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return either(
                  callFn($isMoonNeptuneSquare, <dynamic>[$band]),
                  () => (callFn(v70_leo_lunar_conditions_leoLunarNature, <dynamic>[$band]) == "adverse"),
                );
              },
            ]),
          );
          dynamic $exactCleanMarsSaturnAdverseMoon = maybeGet(
            maybeInvoke($marsSaturnOtherMoonPasses, "find", <dynamic>[
              (dynamic self, List argv) {
                final temp30 = arg(argv, 0);
                dynamic $passAt = get(temp30, "start");
                dynamic $passEnd = get(temp30, "end");
                dynamic $direction = get(temp30, "direction");
                if ((truth(relation($passAt, ">", $start)) || truth(relation($end, ">", $passEnd)))) {
                  return false;
                }
                if (truth($onlyAdverseMoon)) {
                  return true;
                }
                return both(
                  both(
                    both(
                      (get($direction, "targetKind") == "progressed"),
                      () => (get($direction, "target") == "Neptune"),
                    ),
                    () => (get($direction, "aspectType") == "square"),
                  ),
                  () => invoke($active, "every", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $band = arg(argv, 0);
                      return either(
                        callFn($isProgressedMoonNeptuneSquare, <dynamic>[$band]),
                        () => (callFn(v70_leo_lunar_conditions_leoLunarNature, <dynamic>[$band]) == "adverse"),
                      );
                    },
                  ]),
                );
                return absent;
              },
            ]),
            "direction",
          );
          dynamic $exactCleanMarsJupiterOtherAdverseMoon = (truth($onlyAdverseMoon)
              ? maybeGet(
                  maybeInvoke($marsJupiterOtherMoonPasses, "find", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $pass = arg(argv, 0);
                      return both(
                        relation(get($pass, "start"), "<=", $start),
                        () => relation($end, "<=", get($pass, "end")),
                      );
                    },
                  ]),
                  "direction",
                )
              : absent);
          dynamic $exactNeptuneMinorAdverse = maybeInvoke($neptuneLunarMinorAdversePasses, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pass = arg(argv, 0);
              return both(relation(get($pass, "start"), "<=", $start), () => relation($end, "<=", get($pass, "end")));
            },
          ]);
          dynamic $cleanNeptuneMinorAdverse =
              ((truth(maybeGet($exactNeptuneMinorAdverse, "length")) &&
                  truth(
                    invoke($active, "every", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $band = arg(argv, 0);
                        return either(
                          (callFn(v70_leo_lunar_conditions_leoLunarNature, <dynamic>[$band]) == "adverse"),
                          () => invoke($exactNeptuneMinorAdverse, "some", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $pass = arg(argv, 0);
                              return (get($pass, "band") == $band);
                            },
                          ]),
                        );
                      },
                    ]),
                  ))
              ? $exactNeptuneMinorAdverse
              : absent);
          dynamic $neptuneSemisquare = maybeInvoke($cleanNeptuneMinorAdverse, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pass = arg(argv, 0);
              return (get(get($pass, "band"), "aspectType") == "semisquare");
            },
          ]);
          dynamic $neptuneSesquiquadrate = maybeInvoke($cleanNeptuneMinorAdverse, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pass = arg(argv, 0);
              return (get(get($pass, "band"), "aspectType") == "sesquiquadrate");
            },
          ]);
          dynamic $exactCleanNeptuneLunarSemisquare = both(
            $neptuneSemisquare,
            () => callFn(v71_leo_direction_support_describeLeoDirection, <dynamic>[get($neptuneSemisquare, "band")]),
          );
          dynamic $exactCleanNeptuneLunarSesquiquadrate = both(
            $neptuneSesquiquadrate,
            () =>
                callFn(v71_leo_direction_support_describeLeoDirection, <dynamic>[get($neptuneSesquiquadrate, "band")]),
          );
          dynamic $marsJupiterAdverseLunarParallelContacts = maybeInvoke(
            maybeInvoke($marsJupiterAdverseLunarParallelBands, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return both(relation(get($band, "start"), "<=", $start), () => relation($end, "<=", get($band, "end")));
              },
            ]),
            "map",
            <dynamic>[v71_leo_direction_support_describeLeoDirection],
          );
          dynamic $hasMarsSaturnReviewedMixedOrFavourableMoon = (truth($reviewsMarsSaturnParallel)
              ? both(
                  invoke($contacts, "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $contact = arg(argv, 0);
                      return (get($contact, "nature") == "favourable");
                    },
                  ]),
                  () => (!truth(
                    invoke($contacts, "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $contact = arg(argv, 0);
                        return (get($contact, "nature") == "conditional");
                      },
                    ]),
                  )),
                )
              : absent);
          dynamic $marsSaturnNatalLunarActivation = either(
            either(
              ($sameLayerLunarState == "all_adverse"),
              () => both(
                either(($sameLayerLunarState == "mixed"), () => ($sameLayerLunarState == "conditional")),
                () => callFn(booleanFn, <dynamic>[$exactAdverseMoonToNatalEndpoint]),
              ),
            ),
            () => both(
              ($progressedState == "all_adverse"),
              () => callFn(booleanFn, <dynamic>[$exactAdverseMoonToProgressedEndpoint]),
            ),
          );
          dynamic $hasMarsSaturnAdverseLunarActivation = (truth($reviewsMarsSaturnParallel)
              ? (truth(($targetKind == "progressed"))
                    ? callFn(booleanFn, <dynamic>[$exactAdverseMoonToProgressedEndpoint])
                    : $marsSaturnNatalLunarActivation)
              : absent);
          dynamic $exactFavourableMoonToNatalEndpoint = maybeGet(
            maybeInvoke($favourableNatalMoonPasses, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pass = arg(argv, 0);
                return both(relation(get($pass, "start"), "<=", $start), () => relation($end, "<=", get($pass, "end")));
              },
            ]),
            "direction",
          );
          dynamic $exactFavourableMoonToProgressedEndpoint = maybeGet(
            maybeInvoke($favourableMovingMoonPasses, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pass = arg(argv, 0);
                return both(relation(get($pass, "start"), "<=", $start), () => relation($end, "<=", get($pass, "end")));
              },
            ]),
            "direction",
          );
          dynamic $relocationDirections = callFn($activeDirections, <dynamic>[$relocationCandidates]);
          dynamic $topicState = (dynamic self, List argv) {
            dynamic $directions = arg(argv, 0);
            return both(
              $directions,
              () => callFn(v71_leo_direction_support_summarizeLeoDirectionNatures, <dynamic>[
                invoke($directions, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return get($row, "nature");
                  },
                ]),
              ]),
            );
          };
          dynamic $speculationState = (dynamic self, List argv) {
            dynamic $lunar = arg(argv, 0);
            return both(
              $speculationDirections,
              () => callFn(v71_leo_direction_support_summarizeLeoDirectionNatures, <dynamic>[
                invoke(
                  invoke($speculationDirections, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      final temp31 = arg(argv, 0);
                      dynamic $body = get(temp31, "body");
                      return (($body == "Moon") == $lunar);
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return get($row, "nature");
                    },
                  ],
                ),
              ]),
            );
          };
          dynamic $crossChartDirections = maybeInvoke(
            maybeInvoke($crossChartLinks, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $link = arg(argv, 0);
                return both(relation(get($link, "start"), "<=", $start), () => relation($end, "<=", get($link, "end")));
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                final temp32 = arg(argv, 0);
                dynamic $direction = get(temp32, "direction");
                dynamic $progressedPoint = get(temp32, "progressedPoint");
                dynamic $natalContact = get(temp32, "natalContact");
                return <String, dynamic>{
                  "direction": $direction,
                  "progressedPoint": $progressedPoint,
                  "natalContact": $natalContact,
                };
              },
            ],
          );
          dynamic $crossChartSupportState = both(
            $crossChartDirections,
            () => callFn(v71_leo_direction_support_summarizeLeoDirectionNatures, <dynamic>[
              invoke($crossChartDirections, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return get(get($row, "direction"), "nature");
                },
              ]),
            ]),
          );
          dynamic $otherDirection = maybeInvoke($otherMajor, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $band = arg(argv, 0);
              return both(relation(get($band, "start"), "<=", $start), () => relation($end, "<=", get($band, "end")));
            },
          ]);
          dynamic $progressedSolarContacts = maybeInvoke(
            maybeInvoke($progressedSolar, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return both(relation(get($band, "start"), "<=", $start), () => relation($end, "<=", get($band, "end")));
              },
            ]),
            "map",
            <dynamic>[v71_leo_direction_support_describeLeoDirection],
          );
          dynamic $progressedSolarDignity = maybeGet(
            maybeInvoke($solarPlacements, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return both(relation(get($band, "start"), "<=", $start), () => relation($end, "<=", get($band, "end")));
              },
            ]),
            "dignity",
          );
          dynamic $lunarBridge = ((truth($checksLunarBridge) && truth($otherDirections))
              ? callFn(v71_leo_direction_support_linkLeoSupportingDirection, <dynamic>[
                  $linkedMoon,
                  $active,
                  $otherDirections,
                ])
              : absent);
          dynamic $activeUnreviewedMutual = maybeInvoke($unreviewedMutualMajor, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $band = arg(argv, 0);
              return both(relation(get($band, "start"), "<=", $start), () => relation($end, "<=", get($band, "end")));
            },
          ]);
          dynamic $unreviewedMutualMajorDirections = maybeInvoke($activeUnreviewedMutual, "map", <dynamic>[
            v71_leo_direction_support_describeLeoDirection,
          ]);
          dynamic $hasUnreviewedMutualMajorDirection = both(
            $unreviewedMutualMajorDirections,
            () => relation(get($unreviewedMutualMajorDirections, "length"), ">", 0),
          );
          dynamic $unreviewedLunarBridge = both(
            relation(get($linkedMoon, "length"), ">", 0),
            () => maybeInvoke($activeUnreviewedMutual, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $direction = arg(argv, 0);
                return invoke($active, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $contact = arg(argv, 0);
                    return callFn(v67_leo_source_context_leoContactSharesEndpoint, <dynamic>[$direction, $contact]);
                  },
                ]);
              },
            ]),
          );
          dynamic $venusJupiterLunarLinkState = ((truth($checksLunarBridge) && truth($reviewsMutualSupport))
              ? (truth($lunarBridge)
                    ? "linked"
                    : ((!truth($venusJupiterSupportScope) || truth($unreviewedLunarBridge))
                          ? "unreviewed"
                          : "no-reviewed-link"))
              : absent);
          dynamic $lunarSupportNeedsReview = either(
            ($sameLayerLunarState == "mixed"),
            () => ($sameLayerLunarState == "conditional"),
          );
          dynamic $venusJupiterLunarSupport = both(
            ($venusJupiterLunarLinkState != absent),
            () => either(
              either(
                ($sameLayerLunarState == "all_favourable"),
                () => both(
                  $lunarSupportNeedsReview,
                  () => callFn(booleanFn, <dynamic>[$exactFavourableMoonToNatalEndpoint]),
                ),
              ),
              () => both(
                ($progressedState == "all_favourable"),
                () => callFn(booleanFn, <dynamic>[$exactFavourableMoonToProgressedEndpoint]),
              ),
            ),
          );
          dynamic $venusJupiterEffectState = (truth(($venusJupiterLunarLinkState == absent))
              ? absent
              : (truth($lunarBridge)
                    ? "linked-support"
                    : (truth($venusJupiterLunarSupport)
                          ? "lunar-support"
                          : (((truth(($directionSupportState == "favourable")) &&
                                        truth(($venusJupiterLunarLinkState == "no-reviewed-link"))) &&
                                    !truth($lunarSupportNeedsReview))
                                ? "indirect-candidate"
                                : (((truth(($venusJupiterLunarLinkState == "unreviewed")) ||
                                              truth(($directionSupportState == "mixed"))) ||
                                          truth($lunarSupportNeedsReview))
                                      ? "unreviewed"
                                      : "basic")))));
          dynamic $exactNeptuneLunarContrary = maybeGet(
            maybeInvoke($neptuneLunarContraryPasses, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pass = arg(argv, 0);
                return both(relation(get($pass, "start"), "<=", $start), () => relation($end, "<=", get($pass, "end")));
              },
            ]),
            "direction",
          );
          dynamic $venusNeptuneAt = (dynamic self, List argv) {
            dynamic $layer = arg(argv, 0);
            return maybeGet(
              maybeInvoke($venusNeptuneSensitivityPasses, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $pass = arg(argv, 0);
                  return both(
                    both(
                      (get(get($pass, "direction"), "targetKind") == $layer),
                      () => relation(get($pass, "start"), "<=", $start),
                    ),
                    () => relation($end, "<=", get($pass, "end")),
                  );
                },
              ]),
              "direction",
            );
          };
          dynamic $venusNeptuneSensitivityDirection = callFn($venusNeptuneAt, <dynamic>["natal"]);
          dynamic $progressedVenusNeptuneSensitivityDirection = callFn($venusNeptuneAt, <dynamic>["progressed"]);
          dynamic $moonNeptuneSensitivityDirection = maybeGet(
            maybeInvoke($moonNeptuneSensitivityPasses, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pass = arg(argv, 0);
                return both(relation(get($pass, "start"), "<=", $start), () => relation($end, "<=", get($pass, "end")));
              },
            ]),
            "direction",
          );
          dynamic $hasVenusUranusParallelAtFormation = both(
            both(
              $venusUranusParallelBands,
              () => invoke($formationPasses, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $pass = arg(argv, 0);
                  return both(
                    relation($start, "<=", get($pass, "start")),
                    () => relation(get($pass, "start"), "<", $end),
                  );
                },
              ]),
            ),
            () => invoke($venusUranusParallelBands, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return both(relation(get($band, "start"), "<=", $start), () => relation($end, "<=", get($band, "end")));
              },
            ]),
          );
          dynamic $contraryCandidates = both(
            $consideredMajor,
            () => <dynamic>[
              ...valuesOf(
                invoke(
                  invoke($consideredMajor, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $band = arg(argv, 0);
                      return both(
                        relation(get($band, "start"), "<=", $start),
                        () => relation($end, "<=", get($band, "end")),
                      );
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $band = arg(argv, 0);
                      return <String, dynamic>{
                        ...fields(callFn(v71_leo_direction_support_describeLeoDirection, <dynamic>[$band])),
                        "nature": invoke($directionNatures, "get", <dynamic>[$band]),
                      };
                    },
                  ],
                ),
              ),
              ...valuesOf(
                (truth(($contraryScope == "reviewed-directions"))
                    ? invoke($sameLayer, "map", <dynamic>[
                        (dynamic self, List argv) {
                          final temp33 = arg(argv, 0);
                          dynamic $nature = get(temp33, "nature");
                          dynamic $target = get(temp33, "target");
                          dynamic $targetKind = get(temp33, "targetKind");
                          dynamic $aspectType = get(temp33, "aspectType");
                          return <String, dynamic>{
                            "body": "Moon",
                            "target": $target,
                            "targetKind": $targetKind,
                            "aspectType": $aspectType,
                            "nature":
                                ((truth((maybeGet($exactNeptuneLunarContrary, "target") == $target)) &&
                                    truth((get($exactNeptuneLunarContrary, "aspectType") == $aspectType)))
                                ? "adverse"
                                : $nature),
                          };
                        },
                      ])
                    : <dynamic>[]),
              ),
            ],
          );
          dynamic $contraryDirections = maybeInvoke($contraryCandidates, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "nature") == "adverse");
            },
          ]);
          dynamic $unreviewedContraryDirections = maybeInvoke($contraryCandidates, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return either((!truth(get($row, "nature"))), () => (get($row, "nature") == "conditional"));
            },
          ]);
          dynamic $contraryReviewState = both(
            $contraryDirections,
            () => (truth(get($contraryDirections, "length"))
                ? "adverse"
                : (truth(maybeGet($unreviewedContraryDirections, "length")) ? "unreviewed" : "clear")),
          );
          dynamic $contraryDecisionReady =
              ((truth($contraryReviewState) && truth(($contraryReviewState != "unreviewed"))) ? true : absent);
          dynamic $progressedPlanetPairs = both(
            $consideredProgressed,
            () => invoke($consideredProgressed, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return both(relation(get($band, "start"), "<=", $start), () => relation($end, "<=", get($band, "end")));
              },
            ]),
          );
          dynamic $progressedOtherPlanetContraryDirections = maybeInvoke(
            maybeInvoke($progressedPlanetPairs, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return invoke(v70_leo_lunar_conditions_leoAdversePlanetPairAspects, "has", <dynamic>[
                  get($band, "aspectType"),
                ]);
              },
            ]),
            "map",
            <dynamic>[v71_leo_direction_support_describeLeoDirection],
          );
          dynamic $progressedOtherPlanetUnreviewedDirections = maybeInvoke(
            maybeInvoke($progressedPlanetPairs, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return both(
                  (!truth(
                    invoke(v70_leo_lunar_conditions_leoAdversePlanetPairAspects, "has", <dynamic>[
                      get($band, "aspectType"),
                    ]),
                  )),
                  () => (!truth(
                    invoke(v70_leo_lunar_conditions_leoFavourablePlanetPairAspects, "has", <dynamic>[
                      get($band, "aspectType"),
                    ]),
                  )),
                );
              },
            ]),
            "map",
            <dynamic>[v71_leo_direction_support_describeLeoDirection],
          );
          dynamic $progressedOtherPlanetContraryReviewState = both(
            $progressedOtherPlanetContraryDirections,
            () => (truth(get($progressedOtherPlanetContraryDirections, "length"))
                ? "adverse"
                : (truth(maybeGet($progressedOtherPlanetUnreviewedDirections, "length")) ? "unreviewed" : "clear")),
          );
          dynamic $exactLunarLinkedBodies = both(
            $endpointPasses,
            () => <dynamic>[
              ...valuesOf(
                construct(setFn, <dynamic>[
                  invoke(
                    invoke($endpointPasses, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $pass = arg(argv, 0);
                        return (get($pass, "start") == $start);
                      },
                    ]),
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $pass = arg(argv, 0);
                        return get($pass, "target");
                      },
                    ],
                  ),
                ]),
              ),
            ],
          );
          dynamic $moonUranusParallel = maybeInvoke($uranianLunarParallelBands, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $band = arg(argv, 0);
              return both(relation(get($band, "start"), "<=", $start), () => relation($end, "<=", get($band, "end")));
            },
          ]);
          dynamic $uranianLunarParallelActivation = both(
            $moonUranusParallel,
            () => <String, dynamic>{
              ...fields(callFn(v71_leo_direction_support_describeLeoDirection, <dynamic>[$moonUranusParallel])),
              "passage": "p214",
            },
          );
          dynamic $moonVenusParallel = maybeInvoke($venusLunarParallelBands, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $band = arg(argv, 0);
              return both(relation(get($band, "start"), "<=", $start), () => relation($end, "<=", get($band, "end")));
            },
          ]);
          dynamic $venusLunarParallelActivation = both(
            $moonVenusParallel,
            () => <String, dynamic>{
              ...fields(callFn(v71_leo_direction_support_describeLeoDirection, <dynamic>[$moonVenusParallel])),
              "passage": "p224",
            },
          );
          dynamic $hasUranianMoonSolarActivation = both(
            $uranianOppositionBands,
            () => callFn(booleanFn, <dynamic>[
              both(
                either(
                  either(maybeGet($exactLunarLinkedBodies, "length"), () => $moonUranusParallel),
                  () => $moonVenusParallel,
                ),
                () => invoke($uranianOppositionBands, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $band = arg(argv, 0);
                    return both(
                      relation(get($band, "start"), "<=", $start),
                      () => relation($end, "<=", get($band, "end")),
                    );
                  },
                ]),
              ),
            ]),
          );
          dynamic $moonStudyHouse = maybeInvoke($uranianMoonStudyHouses, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(relation(get($row, "start"), "<=", $start), () => relation($end, "<=", get($row, "end")));
            },
          ]);
          dynamic $sunUranusParallelBackgroundOnly = (truth($reviewsSunUranusParallel)
              ? both(
                  both(
                    both(
                      both(
                        both(
                          both(
                            both(
                              both(
                                (maybeGet($metaphysicalDirections, "length") == 0),
                                () => (!truth(maybeGet($uranianMetaphysicalMutualDirections, "length"))),
                              ),
                              () => (!truth($uranianMetaphysicalSolarDirection)),
                            ),
                            () => (!truth($uranianMetaphysicalMercuryDirection)),
                          ),
                          () => (!truth($uranianMetaphysicalMoonDirection)),
                        ),
                        () => (!truth($uranianMetaphysicalMinorMoonDirection)),
                      ),
                      () => (!truth($uranianMetaphysicalMoonConjunction)),
                    ),
                    () => (!truth($uranianMetaphysicalVenusDirection)),
                  ),
                  () => (!truth($moonStudyHouse)),
                )
              : absent);
          return <String, dynamic>{
            "start": $start,
            "end": $end,
            "base": $base,
            "contacts": $contacts,
            "natalState": $natalState,
            "progressedState": $progressedState,
            "sameLayerLunarState": $sameLayerLunarState,
            "hasCleanLunarJupiterSupport": $hasCleanLunarJupiterSupport,
            "hasMarsSaturnReviewedMixedOrFavourableMoon": $hasMarsSaturnReviewedMixedOrFavourableMoon,
            "hasMarsSaturnTrineAtParallel": maybeInvoke($marsSaturnParallelTrinePasses, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pass = arg(argv, 0);
                return both(relation(get($pass, "start"), "<=", $start), () => relation($end, "<=", get($pass, "end")));
              },
            ]),
            "hasMarsSaturnAdverseLunarActivation": $hasMarsSaturnAdverseLunarActivation,
            "marsSaturnAdverseLunarParallelContacts": $marsSaturnAdverseLunarParallelContacts,
            "hasMarsSaturnAdverseLunarParallelActivation": both(
              both($marsSaturnAdverseLunarParallelContacts, () => $onlyAdverseMoon),
              () => relation(get($marsSaturnAdverseLunarParallelContacts, "length"), ">", 0),
            ),
            "exactCleanMarsSaturnAdverseMoon": $exactCleanMarsSaturnAdverseMoon,
            "hasExactCleanMarsSaturnAdverseMoon": both(
              $marsSaturnOtherMoonPasses,
              () => callFn(booleanFn, <dynamic>[$exactCleanMarsSaturnAdverseMoon]),
            ),
            "exactCleanMarsJupiterOtherAdverseMoon": $exactCleanMarsJupiterOtherAdverseMoon,
            "hasExactCleanMarsJupiterOtherAdverseMoon": both(
              $marsJupiterOtherMoonPasses,
              () => callFn(booleanFn, <dynamic>[$exactCleanMarsJupiterOtherAdverseMoon]),
            ),
            "exactCleanNeptuneLunarSesquiquadrate": $exactCleanNeptuneLunarSesquiquadrate,
            "hasExactCleanNeptuneLunarSesquiquadrate": both(
              $neptuneLunarMinorAdversePasses,
              () => callFn(booleanFn, <dynamic>[$exactCleanNeptuneLunarSesquiquadrate]),
            ),
            "exactCleanNeptuneLunarSemisquare": $exactCleanNeptuneLunarSemisquare,
            "hasExactCleanNeptuneLunarSemisquare":
                ((truth($reviewsMarsJupiterQuincunx) || truth($reviewsMarsSaturnParallel))
                ? callFn(booleanFn, <dynamic>[$exactCleanNeptuneLunarSemisquare])
                : absent),
            "marsJupiterAdverseLunarParallelContacts": $marsJupiterAdverseLunarParallelContacts,
            "hasMarsJupiterAdverseLunarParallelActivation": both(
              both($marsJupiterAdverseLunarParallelContacts, () => $onlyAdverseMoon),
              () => relation(get($marsJupiterAdverseLunarParallelContacts, "length"), ">", 0),
            ),
            "monthlyThemeEvidence": $monthlyThemeEvidence,
            "monthlyLunarQualification": $monthlyLunarQualification,
            "hasOtherSameLayerLunarContacts": relation(get($sameLayer, "length"), ">", 0),
            "lunarFavourableTargets": callFn($targetsWithNature, <dynamic>["favourable"]),
            "lunarAdverseTargets": callFn($targetsWithNature, <dynamic>["adverse"]),
            "lunarLinkedBodies": <dynamic>[
              ...valuesOf(
                construct(setFn, <dynamic>[
                  invoke($linkedMoon, "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $moon = arg(argv, 0);
                      return get($moon, "natalTargetId");
                    },
                  ]),
                ]),
              ),
            ],
            "exactLunarLinkedBodies": $exactLunarLinkedBodies,
            "hasUranianMoonSolarActivation": $hasUranianMoonSolarActivation,
            "uranianLunarParallelActivation": $uranianLunarParallelActivation,
            "hasUranianLunarParallelActivation": both(
              $uranianLunarParallelBands,
              () => callFn(booleanFn, <dynamic>[$uranianLunarParallelActivation]),
            ),
            "venusLunarParallelActivation": $venusLunarParallelActivation,
            "hasVenusLunarParallelActivation": both(
              $venusLunarParallelBands,
              () => callFn(booleanFn, <dynamic>[$venusLunarParallelActivation]),
            ),
            "exactSolarLinkedBodies": both(
              $exactSolarEndpointContacts,
              () => <dynamic>[
                ...valuesOf(
                  construct(setFn, <dynamic>[
                    invoke($exactSolarEndpointContacts, "map", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $contact = arg(argv, 0);
                        return get($contact, "target");
                      },
                    ]),
                  ]),
                ),
              ],
            ),
            "exactSolarEndpointContacts": $exactSolarEndpointContacts,
            "exactUranianSensitivityDirection": maybeInvoke($uranianOppositionPasses, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pass = arg(argv, 0);
                return (get($pass, "start") == $start);
              },
            ]),
            "venusNeptuneSensitivityDirection": $venusNeptuneSensitivityDirection,
            "hasExactVenusNeptuneSensitivityDirection": both(
              $venusNeptuneSensitivityPasses,
              () => callFn(booleanFn, <dynamic>[$venusNeptuneSensitivityDirection]),
            ),
            "progressedVenusNeptuneSensitivityDirection": $progressedVenusNeptuneSensitivityDirection,
            "hasExactProgressedVenusNeptuneSensitivityDirection": both(
              $venusNeptuneSensitivityPasses,
              () => callFn(booleanFn, <dynamic>[$progressedVenusNeptuneSensitivityDirection]),
            ),
            "moonNeptuneSensitivityDirection": $moonNeptuneSensitivityDirection,
            "hasExactMoonNeptuneSensitivityDirection": both(
              $moonNeptuneSensitivityPasses,
              () => callFn(booleanFn, <dynamic>[$moonNeptuneSensitivityDirection]),
            ),
            "hasVenusUranusParallelAtFormation": $hasVenusUranusParallelAtFormation,
            "concurrentUranianSensitivityDirection": $concurrentUranianSensitivityDirection,
            "hasConcurrentUranianSensitivityDirection": both(
              $uranianSensitivity,
              () => callFn(booleanFn, <dynamic>[$concurrentUranianSensitivityDirection]),
            ),
            "favourableNatalNeptuneLunarContacts": $favourableNatalNeptuneLunarContacts,
            "hasFavourableNatalNeptuneLunarContact": both(
              $favourableNatalNeptuneLunarContacts,
              () => relation(get($favourableNatalNeptuneLunarContacts, "length"), ">", 0),
            ),
            "mercuryNeptuneLunarSupportState": $mercuryNeptuneLunarSupportState,
            "hasFavourableLunarLink": invoke($linkedMoon, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $moon = arg(argv, 0);
                return (callFn(v70_leo_lunar_conditions_leoLunarNature, <dynamic>[$moon]) == "favourable");
              },
            ]),
            "directionSupportState": $directionSupportState,
            "supportingDirections": maybeInvoke($otherDirections, "map", <dynamic>[
              (dynamic self, List argv) {
                final temp34 = arg(argv, 0);
                dynamic $_band = get(temp34, "band");
                dynamic $direction = omit(temp34, ["band"]);
                return $direction;
              },
            ]),
            "mutualSupportReviewProfile": (truth($reviewsMutualSupport)
                ? get(v70_leo_lunar_conditions_leoLunarConditionPolicy, "mutualSupport")
                : absent),
            "unreviewedMutualMajorDirections": $unreviewedMutualMajorDirections,
            "hasUnreviewedMutualMajorDirection": $hasUnreviewedMutualMajorDirection,
            "venusJupiterSupportScope": $venusJupiterSupportScope,
            "venusJupiterLunarLinkState": $venusJupiterLunarLinkState,
            "venusJupiterEffectState": $venusJupiterEffectState,
            "speculationDirections": $speculationDirections,
            "speculationLunarState": callFn($speculationState, <dynamic>[true]),
            "speculationMajorState": callFn($speculationState, <dynamic>[false]),
            "speculationDirectionState": ((truth($marsNeptuneTrine) && truth($speculationDirections))
                ? callFn(v71_leo_direction_support_summarizeLeoDirectionNatures, <dynamic>[
                    invoke($speculationDirections, "map", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return get($row, "nature");
                      },
                    ]),
                  ])
                : absent),
            "travelDirections": $travelDirections,
            "travelDirectionState": callFn($topicState, <dynamic>[$travelDirections]),
            "correspondenceDirections": $correspondenceDirections,
            "correspondenceDirectionState": callFn($topicState, <dynamic>[$correspondenceDirections]),
            "friendshipDirections": $friendshipDirections,
            "friendshipDirectionState": callFn($topicState, <dynamic>[$friendshipDirections]),
            "studyDirections": $studyDirections,
            "studyDirectionState": callFn($topicState, <dynamic>[$studyDirections]),
            "disputeDirections": $disputeDirections,
            "disputeDirectionState": callFn($topicState, <dynamic>[$disputeDirections]),
            "metaphysicalDirections": $metaphysicalDirections,
            "metaphysicalDirectionState": callFn($topicState, <dynamic>[$metaphysicalDirections]),
            "sunUranusParallelBackgroundOnly": $sunUranusParallelBackgroundOnly,
            "uranianMetaphysicalMutualDirections": $uranianMetaphysicalMutualDirections,
            "hasUranianMetaphysicalMutualDirection": both(
              $uranianMetaphysicalMutualDirections,
              () => relation(get($uranianMetaphysicalMutualDirections, "length"), ">", 0),
            ),
            "uranianMetaphysicalSolarDirection": $uranianMetaphysicalSolarDirection,
            "hasExactUranianMetaphysicalSolarDirection": both(
              $uranianMetaphysicalSolarPasses,
              () => callFn(booleanFn, <dynamic>[$uranianMetaphysicalSolarDirection]),
            ),
            "uranianMetaphysicalSolarLunarDirection": $uranianMetaphysicalSolarLunarDirection,
            "hasUranianMetaphysicalSolarLunarWitness": both(
              $uranianMetaphysicalSolarPasses,
              () => callFn(booleanFn, <dynamic>[$uranianMetaphysicalSolarLunarDirection]),
            ),
            "uranianMetaphysicalMercuryDirection": $uranianMetaphysicalMercuryDirection,
            "hasExactUranianMetaphysicalMercuryDirection": both(
              $uranianMetaphysicalMercuryPasses,
              () => callFn(booleanFn, <dynamic>[$uranianMetaphysicalMercuryDirection]),
            ),
            "uranianMetaphysicalMoonDirection": $uranianMetaphysicalMoonDirection,
            "hasExactUranianMetaphysicalMoonDirection": both(
              $uranianMetaphysicalMoonPasses,
              () => callFn(booleanFn, <dynamic>[$uranianMetaphysicalMoonDirection]),
            ),
            "hasVerifiedUranianMetaphysicalMoonHouse": (truth($reviewsSunUranusParallel)
                ? callFn(booleanFn, <dynamic>[$moonStudyHouse])
                : absent),
            "uranianMetaphysicalMoonHouse": maybeGet($moonStudyHouse, "house"),
            "uranianMetaphysicalMoonHouseProfile": maybeGet($moonStudyHouse, "houseProfile"),
            "uranianMetaphysicalMinorMoonDirection": $uranianMetaphysicalMinorMoonDirection,
            "hasExactUranianMetaphysicalMinorMoonDirection": both(
              $uranianMetaphysicalMinorMoonPasses,
              () => callFn(booleanFn, <dynamic>[$uranianMetaphysicalMinorMoonDirection]),
            ),
            "uranianMetaphysicalMoonConjunction": $uranianMetaphysicalMoonConjunction,
            "hasExactUranianMetaphysicalMoonConjunction": both(
              $uranianMetaphysicalMoonConjunctionPasses,
              () => callFn(booleanFn, <dynamic>[$uranianMetaphysicalMoonConjunction]),
            ),
            "uranianMetaphysicalMercuryLunarDirection": $uranianMetaphysicalMercuryLunarDirection,
            "hasUranianMetaphysicalMercuryLunarWitness": both(
              $uranianMetaphysicalMercuryPasses,
              () => callFn(booleanFn, <dynamic>[$uranianMetaphysicalMercuryLunarDirection]),
            ),
            "uranianMetaphysicalVenusDirection": $uranianMetaphysicalVenusDirection,
            "hasExactUranianMetaphysicalVenusDirection": both(
              $uranianMetaphysicalVenusPasses,
              () => callFn(booleanFn, <dynamic>[$uranianMetaphysicalVenusDirection]),
            ),
            "exactAdverseMoonToNatalEndpoint": $exactAdverseMoonToNatalEndpoint,
            "hasExactAdverseMoonToNatalEndpoint": both(
              $adverseMoonEndpointPasses,
              () => callFn(booleanFn, <dynamic>[$exactAdverseMoonToNatalEndpoint]),
            ),
            "exactAdverseMoonToProgressedEndpoint": $exactAdverseMoonToProgressedEndpoint,
            "hasExactAdverseMoonToProgressedEndpoint": both(
              $adverseMoonEndpointPasses,
              () => callFn(booleanFn, <dynamic>[$exactAdverseMoonToProgressedEndpoint]),
            ),
            "hasCleanAdverseMoonNeptuneActivation": $hasCleanAdverseMoonNeptuneActivation,
            "exactFavourableMoonToNatalEndpoint": $exactFavourableMoonToNatalEndpoint,
            "hasExactFavourableMoonToNatalEndpoint": both(
              $favourableNatalMoonPasses,
              () => callFn(booleanFn, <dynamic>[$exactFavourableMoonToNatalEndpoint]),
            ),
            "exactFavourableMoonToProgressedEndpoint": $exactFavourableMoonToProgressedEndpoint,
            "hasExactFavourableMoonToProgressedEndpoint": both(
              $favourableMovingMoonPasses,
              () => callFn(booleanFn, <dynamic>[$exactFavourableMoonToProgressedEndpoint]),
            ),
            "relocationDirections": $relocationDirections,
            "relocationDirectionState": callFn($topicState, <dynamic>[$relocationDirections]),
            "crossChartSupportState": $crossChartSupportState,
            "crossChartDirections": $crossChartDirections,
            "hasAdverseSolarDirection": maybeInvoke($solarDirections, "some", <dynamic>[
              (dynamic self, List argv) {
                final temp35 = arg(argv, 0);
                dynamic $nature = get(temp35, "nature");
                return ($nature == "adverse");
              },
            ]),
            "concurrentSolarJupiterSquare": $concurrentSolarJupiterSquare,
            "sameLayerSolarDirectionState": $sameLayerSolarDirectionState,
            "hasOtherSameLayerDirection": both($otherMajor, () => callFn(booleanFn, <dynamic>[$otherDirection])),
            "otherDirection": both(
              $otherDirection,
              () => callFn(v71_leo_direction_support_describeLeoDirection, <dynamic>[$otherDirection]),
            ),
            "contraryScope": $contraryScope,
            "contraryDirections": $contraryDirections,
            "unreviewedContraryDirections": $unreviewedContraryDirections,
            "contraryReviewState": $contraryReviewState,
            "contraryDecisionReady": $contraryDecisionReady,
            "exactNeptuneLunarContrary": $exactNeptuneLunarContrary,
            "natalOtherPlanetPairScope": $natalOtherPlanetPairScope,
            "hasReviewedContraryDirection": both(
              $contraryDirections,
              () => relation(get($contraryDirections, "length"), ">", 0),
            ),
            "progressedOtherPlanetPairScope": $progressedOtherPlanetPairScope,
            "progressedOtherPlanetContraryReviewState": $progressedOtherPlanetContraryReviewState,
            "progressedOtherPlanetContraryDirections": $progressedOtherPlanetContraryDirections,
            "progressedOtherPlanetUnreviewedDirections": $progressedOtherPlanetUnreviewedDirections,
            "progressedSolarContacts": $progressedSolarContacts,
            "hasProgressedSolarContact": both(
              $progressedSolarContacts,
              () => relation(get($progressedSolarContacts, "length"), ">", 0),
            ),
            "progressedSolarDignity": $progressedSolarDignity,
            "lunarBridge": $lunarBridge,
            "hasLunarBridge": (truth($checksLunarBridge) ? callFn(booleanFn, <dynamic>[$lunarBridge]) : absent),
            "adverseSequence": $adverseSequence,
            "hasSameLayerAdverseSequence": both(
              $adverseSequences,
              () => callFn(booleanFn, <dynamic>[$adverseSequence]),
            ),
            "luminaryLinks": $luminaryLinks,
            "luminaryLinkedBodies": both(
              $luminaryLinks,
              () => <dynamic>[
                ...valuesOf(
                  construct(setFn, <dynamic>[
                    invoke($luminaryLinks, "map", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $link = arg(argv, 0);
                        return get($link, "target");
                      },
                    ]),
                  ]),
                ),
              ],
            ),
          };
          return absent;
        },
      ]);
      return absent;
    },
  ]);
  return absent;
}
