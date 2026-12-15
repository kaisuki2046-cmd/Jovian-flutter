// GENERATED from src/features/fortune/control/leo-ascendant.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v73_leo_ascendant_leoAscendantPolicy = <String, dynamic>{
  "profile": "leo-ascendant-natal-decan-context-v1",
  "sourceProfile": "leo-1906-source-context-v1",
  "zodiac": "tropical",
  "hierarchy": "natal-before-progressed-sign-before-decan",
  "decans": "same-triplicity-zodiac-order-half-open-ten-degrees",
  "rulershipBasis": "leo-1928-fourth-edition-explicit-sign-table",
  "editionCaution": "supporting-same-author-edition-not-claimed-identical-1906-table",
  "wholeSign": "first-decan-text-applies-to-whole-sign-plus-active-decan-modifier",
  "simultaneity": "all-active-leo-aspects-at-each-half-open-intersection",
  "directionProfile": "leo-ascendant-classified-directions-by-chart-v1",
  "houseDirectionProfile": "leo-ascendant-classified-natal-house-directions-v1",
  "piscesProfile": "leo-pisces-natal-jupiter-and-ic-dsc-v1",
  "significance": "source-tendencies-for-verified-pairs-not-natal-promise-or-human-qualification",
};
dynamic v73_leo_ascendant_normalize = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return remainder(plus(remainder($value, 360), 360), 360);
};
dynamic v73_leo_ascendant_readLeoAscendantDivision(dynamic self, List argv) {
  dynamic $longitude = arg(argv, 0);
  if (((!truth(invoke(numberFn, "isFinite", <dynamic>[$longitude])) || truth(relation($longitude, "<", 0))) ||
      truth(relation($longitude, ">=", 360)))) {
    throw construct(errorFn, <dynamic>["Invalid Leo ascendant longitude"]);
  }
  dynamic $sign = invoke(mathClass, "floor", <dynamic>[($longitude / 30)]);
  dynamic $decan = plus(invoke(mathClass, "floor", <dynamic>[(remainder($longitude, 30) / 10)]), 1);
  dynamic $decanSign = remainder(plus($sign, (4 * ($decan - 1))), 12);
  return <String, dynamic>{
    "longitude": $longitude,
    "sign": $sign,
    "decan": $decan,
    "decanSign": $decanSign,
    "signRuler": callFn(v68_leo_rulership_readLeoSignRuler, <dynamic>[$sign]),
    "decanRuler": callFn(v68_leo_rulership_readLeoSignRuler, <dynamic>[$decanSign]),
  };
  return absent;
}

dynamic v73_leo_ascendant_splitLeoAscendantContext(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $ascendants = arg(argv, 1);
  dynamic $aspects = arg(argv, 2);
  dynamic $natal = arg(argv, 3);
  dynamic $natalLongitude = arg(argv, 4);
  dynamic $cusps = arg(argv, 5);
  dynamic $validRange = (dynamic self, List argv) {
    dynamic $range = arg(argv, 0);
    return both(
      both(
        invoke(numberFn, "isSafeInteger", <dynamic>[get($range, "start")]),
        () => invoke(numberFn, "isSafeInteger", <dynamic>[get($range, "end")]),
      ),
      () => relation(get($range, "start"), "<", get($range, "end")),
    );
  };
  if ((((((!truth(callFn($validRange, <dynamic>[$window])) || truth((get($cusps, "length") != 12))) ||
                  !truth(
                    invoke($cusps, "every", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $value = arg(argv, 0);
                        return both(
                          both(invoke(numberFn, "isFinite", <dynamic>[$value]), () => relation($value, ">=", 0)),
                          () => relation($value, "<", 360),
                        );
                      },
                    ]),
                  )) ||
              truth(($natalLongitude != get($cusps, keyOf(0))))) ||
          truth(
            invoke($ascendants, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                dynamic $i = arg(argv, 1);
                return either(
                  (!truth(callFn($validRange, <dynamic>[$row]))),
                  () => both(
                    relation($i, ">", 0),
                    () => relation(get($row, "start"), "<", get(get($ascendants, keyOf(($i - 1))), "end")),
                  ),
                );
              },
            ]),
          )) ||
      truth(
        invoke($aspects, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return either(
              either(
                either(
                  (!truth(callFn($validRange, <dynamic>[$row]))),
                  () => (!truth(invoke(numberFn, "isFinite", <dynamic>[get($row, "allowedOrb")]))),
                ),
                () => relation(get($row, "allowedOrb"), "<=", 0),
              ),
              () => invoke(get($row, "exactTimes"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $at = arg(argv, 0);
                  return either(
                    either(
                      (!truth(invoke(numberFn, "isFinite", <dynamic>[$at]))),
                      () => relation($at, "<", get($row, "start")),
                    ),
                    () => relation($at, ">=", get($row, "end")),
                  );
                },
              ]),
            );
          },
        ]),
      ))) {
    throw construct(errorFn, <dynamic>["Invalid Leo ascendant context"]);
  }
  dynamic $natalDivision = callFn(v73_leo_ascendant_readLeoAscendantDivision, <dynamic>[$natalLongitude]);
  for (final loop1 in valuesOf(<dynamic>[
    "Sun",
    "Moon",
    "Mercury",
    "Venus",
    "Mars",
    "Jupiter",
    "Saturn",
    "Uranus",
    "Neptune",
  ])) {
    dynamic $body = loop1;
    {
      dynamic $matches = invoke(get($natal, "bodies"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "body") == $body);
        },
      ]);
      if (((((((truth((get($matches, "length") != 1)) ||
                              !truth(
                                invoke(numberFn, "isFinite", <dynamic>[get(get($matches, keyOf(0)), "longitude")]),
                              )) ||
                          truth(relation(get(get($matches, keyOf(0)), "longitude"), "<", 0))) ||
                      truth(relation(get(get($matches, keyOf(0)), "longitude"), ">=", 360))) ||
                  !truth(invoke(numberFn, "isFinite", <dynamic>[get(get($matches, keyOf(0)), "declination")]))) ||
              truth(
                relation(invoke(mathClass, "abs", <dynamic>[get(get($matches, keyOf(0)), "declination")]), ">", 90),
              )) ||
          truth(
            (get(get($matches, keyOf(0)), "sign") !=
                invoke(mathClass, "floor", <dynamic>[(get(get($matches, keyOf(0)), "longitude") / 30)])),
          ))) {
        throw construct(errorFn, <dynamic>["Invalid Leo natal bodies"]);
      }
    }
  }
  dynamic $sun = invoke(get($natal, "bodies"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $body = arg(argv, 0);
      return (get($body, "body") == "Sun");
    },
  ]);
  dynamic $jupiter = invoke(get($natal, "bodies"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $body = arg(argv, 0);
      return (get($body, "body") == "Jupiter");
    },
  ]);
  dynamic $sunInIcDscArc = relation(
    callFn(v73_leo_ascendant_normalize, <dynamic>[(get($sun, "longitude") - get($cusps, keyOf(3)))]),
    "<",
    callFn(v73_leo_ascendant_normalize, <dynamic>[(get($cusps, keyOf(6)) - get($cusps, keyOf(3)))]),
  );
  dynamic $jupiterAspects =
      (truth(
        invoke($ascendants, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "sign") == 11);
          },
        ]),
      )
      ? invoke(
          invoke(get($natal, "bodies"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $body = arg(argv, 0);
              return ($body != $jupiter);
            },
          ]),
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $body = arg(argv, 0);
              return invoke(
                callFn(v69_leo_natal_aspects_readLeoNatalAspects, <dynamic>[$jupiter, $body]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $aspect = arg(argv, 0);
                    return <String, dynamic>{
                      ...fields($aspect),
                      "first": get($jupiter, "body"),
                      "second": get($body, "body"),
                    };
                  },
                ],
              );
            },
          ],
        )
      : <dynamic>[]);
  dynamic $natalJupiterSupportive = invoke($jupiterAspects, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return either((get($row, "aspect") == "sextile"), () => (get($row, "aspect") == "trine"));
    },
  ]);
  dynamic $natalJupiterHard = invoke($jupiterAspects, "filter", <dynamic>[
    v69_leo_natal_aspects_isLeoNatalSquareOrOpposition,
  ]);
  dynamic $piscesNatalCondition = (!truth($sunInIcDscArc)
      ? "sun_outside_arc"
      : ((truth(relation(get($natalJupiterSupportive, "length"), ">", 0)) && !truth(get($natalJupiterHard, "length")))
            ? "candidate"
            : absent));
  dynamic $classified = construct(mapFn, <dynamic>[
    invoke(callFn(v71_leo_direction_support_classifyLeoDirections, <dynamic>[$aspects]), "map", <dynamic>[
      (dynamic self, List argv) {
        final temp2 = arg(argv, 0);
        dynamic $band = get(temp2, "band");
        dynamic $nature = get(temp2, "nature");
        return <dynamic>[$band, $nature];
      },
    ]),
  ]);
  dynamic $houseAnchors = invoke(
    <dynamic>[2, 5, 10],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $house = arg(argv, 0);
        dynamic $cuspSign = invoke(mathClass, "floor", <dynamic>[(get($cusps, keyOf(($house - 1))) / 30)]);
        dynamic $ruler = callFn(v68_leo_rulership_readLeoSignRuler, <dynamic>[$cuspSign]);
        dynamic $occupants = invoke(
          invoke(get($natal, "bodies"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $body = arg(argv, 0);
              return (callFn(v36_western_houses_zodiacalHouse, <dynamic>[get($body, "longitude"), $cusps]) == $house);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $body = arg(argv, 0);
              return get($body, "body");
            },
          ],
        );
        return <String, dynamic>{
          "house": $house,
          "cuspSign": $cuspSign,
          "ruler": $ruler,
          "occupants": $occupants,
          "targets": (truth(get($occupants, "length")) ? $occupants : <dynamic>[$ruler]),
        };
        return absent;
      },
    ],
  );
  return invoke($ascendants, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $ascendant = arg(argv, 0);
      dynamic $progressed = callFn(v73_leo_ascendant_readLeoAscendantDivision, <dynamic>[get($ascendant, "longitude")]);
      if ((truth((get($progressed, "sign") != get($ascendant, "sign"))) ||
          truth((get($progressed, "decan") != get($ascendant, "decan"))))) {
        throw construct(errorFn, <dynamic>["Inconsistent Leo ascendant division"]);
      }
      dynamic $start = invoke(mathClass, "max", <dynamic>[get($window, "start"), get($ascendant, "start")]);
      dynamic $end = invoke(mathClass, "min", <dynamic>[get($window, "end"), get($ascendant, "end")]);
      if (truth(relation($start, ">=", $end))) {
        return <dynamic>[];
      }
      dynamic $candidates = invoke($aspects, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $aspect = arg(argv, 0);
          dynamic $sourceBandIndex = arg(argv, 1);
          return ((truth(relation(get($aspect, "start"), "<", $end)) &&
                  truth(relation($start, "<", get($aspect, "end"))))
              ? <dynamic>[
                  <String, dynamic>{
                    ...fields($aspect),
                    "sourceBandIndex": $sourceBandIndex,
                    "nature": (truth((get($aspect, "progressedBody") == "Moon"))
                        ? callFn(v70_leo_lunar_conditions_leoLunarNature, <dynamic>[$aspect])
                        : invoke($classified, "get", <dynamic>[$aspect])),
                  },
                ]
              : <dynamic>[]);
        },
      ]);
      dynamic $cuts = invoke(
        <dynamic>[
          ...valuesOf(
            construct(setFn, <dynamic>[
              <dynamic>[
                $start,
                $end,
                ...valuesOf(
                  invoke($candidates, "flatMap", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $aspect = arg(argv, 0);
                      return <dynamic>[
                        invoke(mathClass, "max", <dynamic>[$start, get($aspect, "start")]),
                        invoke(mathClass, "min", <dynamic>[$end, get($aspect, "end")]),
                      ];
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
      dynamic $involved = construct(setFn, <dynamic>[
        <dynamic>[
          get($natalDivision, "signRuler"),
          get($natalDivision, "decanRuler"),
          get($progressed, "signRuler"),
          get($progressed, "decanRuler"),
        ],
      ]);
      dynamic $rulerPositions = invoke(get($natal, "bodies"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $body = arg(argv, 0);
          return invoke($involved, "has", <dynamic>[get($body, "body")]);
        },
      ]);
      dynamic $career = (get($progressed, "sign") == 9);
      dynamic $earnings = both($career, () => (get($progressed, "decan") == 2));
      dynamic $speculation = both((get($progressed, "sign") == 4), () => (get($progressed, "decan") == 2));
      dynamic $relevantHouses = invoke($houseAnchors, "filter", <dynamic>[
        (dynamic self, List argv) {
          final temp3 = arg(argv, 0);
          dynamic $house = get(temp3, "house");
          return either(
            either(both(($house == 2), () => $earnings), () => both(($house == 5), () => $speculation)),
            () => both(($house == 10), () => $career),
          );
        },
      ]);
      return invoke(invoke($cuts, "slice", <dynamic>[0, (-1)]), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $from = arg(argv, 0);
          dynamic $i = arg(argv, 1);
          dynamic $to = get($cuts, keyOf(plus($i, 1)));
          dynamic $directions = invoke(
            invoke($candidates, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $aspect = arg(argv, 0);
                return both(
                  relation(get($aspect, "start"), "<=", $from),
                  () => relation($to, "<=", get($aspect, "end")),
                );
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $aspect = arg(argv, 0);
                return <String, dynamic>{
                  "progressedBody": get($aspect, "progressedBody"),
                  "natalTargetId": get($aspect, "natalTargetId"),
                  "targetKind": fallback(get($aspect, "targetKind"), () => "natal"),
                  "aspectType": get($aspect, "aspectType"),
                  "nature": get($aspect, "nature"),
                  "coordinate": get($aspect, "coordinate"),
                  "allowedOrb": get($aspect, "allowedOrb"),
                  "sourceBandIndex": get($aspect, "sourceBandIndex"),
                  "involvesRuler": either(
                    invoke($involved, "has", <dynamic>[get($aspect, "progressedBody")]),
                    () => invoke($involved, "has", <dynamic>[get($aspect, "natalTargetId")]),
                  ),
                  "exactTimes": invoke(get($aspect, "exactTimes"), "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $at = arg(argv, 0);
                      return both(relation($from, "<=", $at), () => relation($at, "<", $to));
                    },
                  ]),
                };
              },
            ],
          );
          dynamic $natalDirections = invoke($directions, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "targetKind") == "natal");
            },
          ]);
          dynamic $progressedDirections = invoke($directions, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "targetKind") == "progressed");
            },
          ]);
          dynamic $natalMercuryUranusDirectionState = (truth((get($progressed, "sign") == 10))
              ? callFn(v71_leo_direction_support_summarizeLeoDirectionNatures, <dynamic>[
                  invoke(
                    invoke($natalDirections, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return both(
                          both(
                            (get($row, "progressedBody") == "Mercury"),
                            () => (get($row, "natalTargetId") == "Uranus"),
                          ),
                          () => invoke(
                            <dynamic>["sextile", "square", "trine"],
                            "includes",
                            <dynamic>[get($row, "aspectType")],
                          ),
                        );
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
                ])
              : absent);
          dynamic $favourableTargets = (dynamic self, List argv) {
            dynamic $layer = arg(argv, 0);
            return <dynamic>[
              ...valuesOf(
                construct(setFn, <dynamic>[
                  invoke(
                    invoke($layer, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return (get($row, "nature") == "favourable");
                      },
                    ]),
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return get($row, "natalTargetId");
                      },
                    ],
                  ),
                ]),
              ),
            ];
          };
          dynamic $natalHouseDirections = invoke($relevantHouses, "map", <dynamic>[
            (dynamic self, List argv) {
              final temp4 = arg(argv, 0);
              dynamic $targets = get(temp4, "targets");
              dynamic $anchor = omit(temp4, ["targets"]);
              return <String, dynamic>{
                ...fields($anchor),
                "contacts": invoke(
                  invoke($natalDirections, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return both(
                        invoke($targets, "includes", <dynamic>[get($row, "natalTargetId")]),
                        () => either((get($row, "nature") == "favourable"), () => (get($row, "nature") == "adverse")),
                      );
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      final temp5 = arg(argv, 0);
                      dynamic $progressedBody = get(temp5, "progressedBody");
                      dynamic $natalTargetId = get(temp5, "natalTargetId");
                      dynamic $aspectType = get(temp5, "aspectType");
                      dynamic $nature = get(temp5, "nature");
                      return <String, dynamic>{
                        "progressedBody": $progressedBody,
                        "natalTargetId": $natalTargetId,
                        "aspectType": $aspectType,
                        "nature": $nature,
                      };
                    },
                  ],
                ),
              };
            },
          ]);
          dynamic $directionReview = (truth($speculation)
              ? <String, dynamic>{
                  "hasAdverse": invoke($directions, "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get($row, "nature") == "adverse");
                    },
                  ]),
                  "hasUnresolved": invoke($directions, "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return both((get($row, "nature") != "favourable"), () => (get($row, "nature") != "adverse"));
                    },
                  ]),
                }
              : absent);
          dynamic $pisces = (get($progressed, "sign") == 11);
          return <String, dynamic>{
            "start": $from,
            "end": $to,
            "profile": get(v73_leo_ascendant_leoAscendantPolicy, "profile"),
            "zodiac": get(v73_leo_ascendant_leoAscendantPolicy, "zodiac"),
            "hierarchy": get(v73_leo_ascendant_leoAscendantPolicy, "hierarchy"),
            "rulershipBasis": get(v73_leo_ascendant_leoAscendantPolicy, "rulershipBasis"),
            "natalContextReady": true,
            "natalLongitude": $natalLongitude,
            "natalSign": get($natalDivision, "sign"),
            "natalDecan": get($natalDivision, "decan"),
            "natalDecanSign": get($natalDivision, "decanSign"),
            "natalSignRuler": get($natalDivision, "signRuler"),
            "natalDecanRuler": get($natalDivision, "decanRuler"),
            ...fields($progressed),
            "longitudeSampleAt": plus(
              get($ascendant, "start"),
              ((get($ascendant, "end") - get($ascendant, "start")) / 2),
            ),
            "wholeSignApplies": true,
            "decanModifier": (get($progressed, "decan") != 1),
            "rulerPositions": $rulerPositions,
            "natalSunHouse": get($natal, "sunHouse"),
            "dayChart": get($natal, "dayChart"),
            "sunInIcDscArc": $sunInIcDscArc,
            "piscesProfile": (truth($pisces) ? get(v73_leo_ascendant_leoAscendantPolicy, "piscesProfile") : absent),
            "piscesNatalCondition": (truth($pisces) ? $piscesNatalCondition : absent),
            "natalJupiterAspectProfile": (truth($pisces)
                ? get(v69_leo_natal_aspects_leoNatalAspectPolicy, "profile")
                : absent),
            "natalJupiterSupportive": (truth($pisces) ? $natalJupiterSupportive : absent),
            "natalJupiterHard": (truth($pisces) ? $natalJupiterHard : absent),
            "natalJupiterSeparations": (truth($pisces)
                ? invoke(
                    invoke(get($natal, "bodies"), "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $body = arg(argv, 0);
                        return (get($body, "body") != "Jupiter");
                      },
                    ]),
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $body = arg(argv, 0);
                        return <String, dynamic>{
                          "body": get($body, "body"),
                          "longitudeSeparation": invoke(mathClass, "abs", <dynamic>[
                            (remainder(plus((get($body, "longitude") - get($jupiter, "longitude")), 540), 360) - 180),
                          ]),
                          "absoluteDeclinationDifference": invoke(mathClass, "abs", <dynamic>[
                            (invoke(mathClass, "abs", <dynamic>[get($body, "declination")]) -
                                invoke(mathClass, "abs", <dynamic>[get($jupiter, "declination")])),
                          ]),
                        };
                      },
                    ],
                  )
                : absent),
            "directionProfile": get(v73_leo_ascendant_leoAscendantPolicy, "directionProfile"),
            "directions": $directions,
            "houseDirectionProfile": (truth(get($relevantHouses, "length"))
                ? get(v73_leo_ascendant_leoAscendantPolicy, "houseDirectionProfile")
                : absent),
            "natalHouseDirections": (truth(get($relevantHouses, "length")) ? $natalHouseDirections : absent),
            "natalHousesWithClassifiedDirections": (truth(get($relevantHouses, "length"))
                ? invoke(
                    invoke($natalHouseDirections, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return get(get($row, "contacts"), "length");
                      },
                    ]),
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return get($row, "house");
                      },
                    ],
                  )
                : absent),
            "natalHousesWithFavourableDirections": (truth(get($relevantHouses, "length"))
                ? invoke(
                    invoke($natalHouseDirections, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return invoke(get($row, "contacts"), "some", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $contact = arg(argv, 0);
                            return (get($contact, "nature") == "favourable");
                          },
                        ]);
                      },
                    ]),
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return get($row, "house");
                      },
                    ],
                  )
                : absent),
            "hasAdverseAscendantDirection": maybeGet($directionReview, "hasAdverse"),
            "hasUnresolvedAscendantDirection": maybeGet($directionReview, "hasUnresolved"),
            "natalDirectionState": callFn(v71_leo_direction_support_summarizeLeoDirectionNatures, <dynamic>[
              invoke($natalDirections, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return get($row, "nature");
                },
              ]),
            ]),
            "progressedDirectionState": callFn(v71_leo_direction_support_summarizeLeoDirectionNatures, <dynamic>[
              invoke($progressedDirections, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return get($row, "nature");
                },
              ]),
            ]),
            "natalMercuryUranusDirectionState": $natalMercuryUranusDirectionState,
            "natalFavourableDirectionTargets": callFn($favourableTargets, <dynamic>[$natalDirections]),
            "progressedFavourableDirectionTargets": callFn($favourableTargets, <dynamic>[$progressedDirections]),
            "clippedStart": (get($ascendant, "start") == get($window, "start")),
            "clippedEnd": (get($ascendant, "end") == get($window, "end")),
            "geometryOnly": true,
          };
          return absent;
        },
      ]);
      return absent;
    },
  ]);
  return absent;
}

dynamic v73_leo_ascendant_buildLeoAscendantContext(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $houses = arg(argv, 1);
  dynamic $leo = arg(argv, 2);
  if ((((((((!truth(hasKey($houses, "ascendant")) || !truth(get($houses, "ascendant"))) ||
                          !truth(get($houses, "frame"))) ||
                      truth((maybeGet(get($houses, "placidus"), "status") != "ready"))) ||
                  truth((get($leo, "status") != "ready"))) ||
              truth(
                (get(get($leo, "policy"), "profile") != get(v73_leo_ascendant_leoAscendantPolicy, "sourceProfile")),
              )) ||
          truth((get(get($houses, "frame"), "birthAt") != get($leo, "birthAt")))) ||
      truth((get(get($leo, "natalContext"), "houseStatus") != "ready")))) {
    return <String, dynamic>{"status": "unavailable", "policy": v73_leo_ascendant_leoAscendantPolicy};
  }
  dynamic $ascendant = get(get($leo, "natalContext"), "ascendantLongitude");
  dynamic $cusps = get(get($houses, "placidus"), "cusps");
  if (((truth(($ascendant == absent)) ||
          truth(
            relation(
              invoke(mathClass, "abs", <dynamic>[
                (remainder(plus(($ascendant - get($cusps, keyOf(0))), 540), 360) - 180),
              ]),
              ">",
              1e-7,
            ),
          )) ||
      truth(
        invoke(get(get($leo, "natalContext"), "bodies"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $body = arg(argv, 0);
            return (get($body, "house") !=
                callFn(v36_western_houses_zodiacalHouse, <dynamic>[get($body, "longitude"), $cusps]));
          },
        ]),
      ))) {
    return <String, dynamic>{"status": "unavailable", "policy": v73_leo_ascendant_leoAscendantPolicy};
  }
  return <String, dynamic>{
    "status": "ready",
    "policy": v73_leo_ascendant_leoAscendantPolicy,
    "intervals": callFn(v73_leo_ascendant_splitLeoAscendantContext, <dynamic>[
      $window,
      get($houses, "ascendant"),
      <dynamic>[...valuesOf(get($leo, "intervals")), ...valuesOf(get($leo, "progressedPairs"))],
      get($leo, "natalContext"),
      get($cusps, keyOf(0)),
      $cusps,
    ]),
  };
  return absent;
}
