// GENERATED from src/features/fortune/control/leo-transit-natal.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v72_leo_transit_natal_majorLongitudeAspects = invoke(
  v26_western_progressions_progressedAspects,
  "filter",
  <dynamic>[
    (dynamic self, List argv) {
      dynamic $aspect = arg(argv, 0);
      return invoke(<dynamic>[0, 60, 90, 120, 180], "includes", <dynamic>[get($aspect, "angle")]);
    },
  ],
);
dynamic v72_leo_transit_natal_exactLongitudePrecision = 0.000001;
dynamic v72_leo_transit_natal_leoNatalTransitPolicy = <String, dynamic>{
  "profile": "leo-transit-natal-witness-1928-v1",
  "zodiac": "tropical",
  "aspectProfile": get(v69_leo_natal_aspects_leoNatalAspectPolicy, "profile"),
  "rulerProfile": get(v68_leo_rulership_leoRulershipPolicy, "profile"),
  "angularHouses": <dynamic>[1, 4, 7, 10],
  "financialHouses": "second-house-occupants-before-cusp-ruler-with-separate-general-significators",
  "financialTestimony": v69_leo_natal_aspects_leoNatalFinancialProfile,
  "financialDirectionProfile": "leo-1906-second-house-current-direction-and-crossing-v1",
  "importanceProfile": "leo-natal-importance-1928-reference-v1",
  "ascendantDwadashamshaProfile": "leo-ascendant-dwadashamsha-zodiac-order-v1",
  "angularCuspPolicy": "leo-green-1906-five-degrees-before-angular-cusp",
  "risingDegreeOrb": get(v67_leo_source_context_leoSourcePolicy, "longitudeOrb"),
};
dynamic v72_leo_transit_natal_leoJupiterHousePolicy = <String, dynamic>{
  "profile": "leo-jupiter-house-ruler-context-v1",
  "zodiac": "tropical",
  "houseProfile": "leo-original-natal",
  "houseSystem": "placidus",
  "rulers": get(v68_leo_rulership_leoRulershipPolicy, "profile"),
  "natalAspects": get(v69_leo_natal_aspects_leoNatalAspectPolicy, "profile"),
  "supportingGeometry":
      "same-distinct-natal-ruler-pair-and-repeated-sextile-or-trine-in-a-secondary-to-natal-longitude-band",
  "annualRulers": "leo-jupiter-rulers-in-annual-chart-v1",
  "time": "actual-jupiter-house-band-split-at-matching-direction-and-anniversary-boundaries",
};
dynamic v72_leo_transit_natal_contacts(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $focus = arg(argv, 1);
  return invoke(get($natal, "bodies"), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $other = arg(argv, 0);
      return invoke(callFn(v69_leo_natal_aspects_readLeoGreenNatalAspects, <dynamic>[$focus, $other]), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $aspect = arg(argv, 0);
          return <String, dynamic>{"body": get($other, "body"), ...fields($aspect)};
        },
      ]);
    },
  ]);
  return absent;
}

dynamic v72_leo_transit_natal_preferredLongitudeOverParallel(dynamic self, List argv) {
  dynamic $allContacts = arg(argv, 0);
  return invoke($allContacts, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $parallel = arg(argv, 0);
      if (truth((get($parallel, "aspect") != "parallel"))) {
        return <dynamic>[];
      }
      dynamic $preferred = invoke($allContacts, "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $contact = arg(argv, 0);
          return both(
            (get($contact, "body") == get($parallel, "body")),
            () => callFn(v69_leo_natal_aspects_isLeoGreenStrongNatalLongitude, <dynamic>[$contact]),
          );
        },
      ]);
      return (truth($preferred)
          ? <dynamic>[
              <String, dynamic>{...fields($parallel), "preferredAspect": get($preferred, "aspect")},
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  return absent;
}

dynamic v72_leo_transit_natal_buildLeoTransitNatal(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $houses = arg(argv, 1);
  if ((truth((get(get($houses, "placidus"), "status") != "ready")) || truth((get($natal, "houseStatus") != "ready")))) {
    return absent;
  }
  dynamic $cusps = get(get($houses, "placidus"), "cusps");
  final temp1 = callFn(v73_leo_ascendant_readLeoAscendantDivision, <dynamic>[get($cusps, keyOf(0))]);
  dynamic $longitude = get(temp1, "longitude");
  dynamic $sign = get(temp1, "sign");
  dynamic $decan = get(temp1, "decan");
  dynamic $decanSign = get(temp1, "decanSign");
  dynamic $ascendantRuler = get(temp1, "signRuler");
  dynamic $ruler = get(temp1, "decanRuler");
  dynamic $ascendantDecan = <String, dynamic>{
    "longitude": $longitude,
    "sign": $sign,
    "decan": $decan,
    "decanSign": $decanSign,
    "ruler": $ruler,
  };
  dynamic $part = plus(invoke(mathClass, "floor", <dynamic>[(($longitude - (30 * $sign)) / 2.5)]), 1);
  dynamic $partSign = remainder((plus($sign, $part) - 1), 12);
  dynamic $ascendantDwadashamsha = <String, dynamic>{
    "longitude": $longitude,
    "sign": $sign,
    "part": $part,
    "partSign": $partSign,
    "ruler": callFn(v68_leo_rulership_readLeoSignRuler, <dynamic>[$partSign]),
  };
  dynamic $angularPlanets = invoke(get($natal, "bodies"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $body = arg(argv, 0);
      return invoke(v67_leo_source_context_leoStrengthHouses, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $house = arg(argv, 0);
          return ($house == get($body, "house"));
        },
      ]);
    },
  ]);
  dynamic $angularPositions = invoke($angularPlanets, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $body = arg(argv, 0);
      return callFn(v67_leo_source_context_measureNatalLeoAngularPosition, <dynamic>[$body, $cusps]);
    },
  ]);
  dynamic $rank = callFn(v67_leo_source_context_rankNatalLeoAngularPositions, <dynamic>[$angularPositions]);
  dynamic $soleAngularBody = (truth((get($rank, "basis") == "only-in-angular-house"))
      ? get(get($rank, "witness"), "body")
      : absent);
  dynamic $hasDisputedDignity = both(
    relation(get($angularPositions, "length"), ">", 1),
    () => invoke($angularPositions, "some", <dynamic>[
      (dynamic self, List argv) {
        final temp2 = arg(argv, 0);
        dynamic $body = get(temp2, "body");
        dynamic $sign = get(temp2, "sign");
        dynamic $distance = get(temp2, "distance");
        dynamic $dignityInQuestion = either(
          both(($sign == 10), () => either(($body == "Uranus"), () => ($body == "Venus"))),
          () => both(($sign == 11), () => ($body == "Neptune")),
        );
        return both(
          $dignityInQuestion,
          () => either(
            (!truth(get($rank, "witness"))),
            () => both(
              ($distance != absent),
              () => relation($distance, "<=", plus(get(get($rank, "witness"), "distance"), 1e-8)),
            ),
          ),
        );
        return absent;
      },
    ]),
  );
  dynamic $natalAngularStrength = (truth($hasDisputedDignity)
      ? <String, dynamic>{"basis": "disputed-dignity", "witness": absent}
      : $rank);
  dynamic $sun = invoke(get($natal, "bodies"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $body = arg(argv, 0);
      return (get($body, "body") == "Sun");
    },
  ]);
  dynamic $allSolarContacts = callFn(v72_leo_transit_natal_contacts, <dynamic>[$natal, $sun]);
  dynamic $soleSolarParallel =
      ((truth((get($allSolarContacts, "length") == 1)) &&
          truth((get(get($allSolarContacts, keyOf(0)), "aspect") == "parallel")))
      ? get($allSolarContacts, keyOf(0))
      : absent);
  dynamic $solarContacts = invoke($allSolarContacts, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $contact = arg(argv, 0);
      return (get($contact, "coordinate") == "longitude");
    },
  ]);
  dynamic $exactTenthHouseSolarAspects = invoke($solarContacts, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $contact = arg(argv, 0);
      return both(
        both(
          relation(get($contact, "difference"), "<=", v72_leo_transit_natal_exactLongitudePrecision),
          () => invoke(v72_leo_transit_natal_majorLongitudeAspects, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $aspect = arg(argv, 0);
              return (get($aspect, "type") == get($contact, "aspect"));
            },
          ]),
        ),
        () =>
            (maybeGet(
              invoke(get($natal, "bodies"), "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $body = arg(argv, 0);
                  return (get($body, "body") == get($contact, "body"));
                },
              ]),
              "house",
            ) ==
            10),
      );
    },
  ]);
  dynamic $closestDifference = invoke(mathClass, "min", <dynamic>[
    ...valuesOf(
      invoke($solarContacts, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $contact = arg(argv, 0);
          return get($contact, "difference");
        },
      ]),
    ),
  ]);
  dynamic $closestSolar = invoke($solarContacts, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $contact = arg(argv, 0);
      return relation(
        invoke(mathClass, "abs", <dynamic>[(get($contact, "difference") - $closestDifference)]),
        "<=",
        1e-9,
      );
    },
  ]);
  dynamic $solarParallelReplacements = callFn(v72_leo_transit_natal_preferredLongitudeOverParallel, <dynamic>[
    $allSolarContacts,
  ]);
  dynamic $rankableSolar = invoke($allSolarContacts, "every", <dynamic>[
    (dynamic self, List argv) {
      dynamic $contact = arg(argv, 0);
      return either(
        (get($contact, "coordinate") == "longitude"),
        () => invoke($solarParallelReplacements, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "body") == get($contact, "body"));
          },
        ]),
      );
    },
  ]);
  dynamic $isMajorLongitude = (dynamic self, List argv) {
    dynamic $contact = arg(argv, 0);
    return both(
      (get($contact, "coordinate") == "longitude"),
      () => invoke(v72_leo_transit_natal_majorLongitudeAspects, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $aspect = arg(argv, 0);
          return (get($aspect, "type") == get($contact, "aspect"));
        },
      ]),
    );
  };
  dynamic $isReviewedMinorLongitude = (dynamic self, List argv) {
    dynamic $contact = arg(argv, 0);
    return both(
      (get($contact, "coordinate") == "longitude"),
      () => invoke(<dynamic>["semisquare", "sesquiquadrate"], "includes", <dynamic>[get($contact, "aspect")]),
    );
  };
  dynamic $soleSolarDualCoordinateContacts =
      ((((!truth($rankableSolar) &&
                  truth(
                    (get(
                          construct(setFn, <dynamic>[
                            invoke($allSolarContacts, "map", <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $contact = arg(argv, 0);
                                return get($contact, "body");
                              },
                            ]),
                          ]),
                          "size",
                        ) ==
                        1),
                  )) &&
              truth(
                invoke($allSolarContacts, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $contact = arg(argv, 0);
                    return (get($contact, "aspect") == "parallel");
                  },
                ]),
              )) &&
          truth(
            invoke($solarContacts, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $contact = arg(argv, 0);
                return either(
                  callFn($isMajorLongitude, <dynamic>[$contact]),
                  () => callFn($isReviewedMinorLongitude, <dynamic>[$contact]),
                );
              },
            ]),
          ))
      ? $allSolarContacts
      : <dynamic>[]);
  dynamic $closestSolarBody =
      ((truth($rankableSolar) &&
          truth(
            (get(
                  construct(setFn, <dynamic>[
                    invoke($closestSolar, "map", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $contact = arg(argv, 0);
                        return get($contact, "body");
                      },
                    ]),
                  ]),
                  "size",
                ) ==
                1),
          ))
      ? $closestSolar
      : <dynamic>[]);
  dynamic $closestSolarMajor = invoke($closestSolarBody, "find", <dynamic>[$isMajorLongitude]);
  dynamic $closestSolarMinor = invoke($closestSolarBody, "find", <dynamic>[$isReviewedMinorLongitude]);
  dynamic $moon = invoke(get($natal, "bodies"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $body = arg(argv, 0);
      return (get($body, "body") == "Moon");
    },
  ]);
  dynamic $allLunarContacts = callFn(v72_leo_transit_natal_contacts, <dynamic>[$natal, $moon]);
  dynamic $lunarParallelReplacements = callFn(v72_leo_transit_natal_preferredLongitudeOverParallel, <dynamic>[
    $allLunarContacts,
  ]);
  dynamic $lunarContacts = invoke($allLunarContacts, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $contact = arg(argv, 0);
      return either(
        (get($contact, "aspect") != "parallel"),
        () => (!truth(
          invoke($lunarParallelReplacements, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "body") == get($contact, "body"));
            },
          ]),
        )),
      );
    },
  ]);
  dynamic $lunarBodyCount = get(
    construct(setFn, <dynamic>[
      invoke($lunarContacts, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $contact = arg(argv, 0);
          return get($contact, "body");
        },
      ]),
    ]),
    "size",
  );
  dynamic $isReviewedLunarLongitude = (dynamic self, List argv) {
    dynamic $contact = arg(argv, 0);
    return either(
      callFn($isMajorLongitude, <dynamic>[$contact]),
      () => callFn($isReviewedMinorLongitude, <dynamic>[$contact]),
    );
  };
  dynamic $hasLunarMinorAndParallel = both(
    invoke($lunarContacts, "some", <dynamic>[$isReviewedMinorLongitude]),
    () => invoke($lunarContacts, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $contact = arg(argv, 0);
        return (get($contact, "aspect") == "parallel");
      },
    ]),
  );
  dynamic $soleLunar = (truth(($lunarBodyCount == 1))
      ? invoke($lunarContacts, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $contact = arg(argv, 0);
            return either(
              callFn($isMajorLongitude, <dynamic>[$contact]),
              () => both(
                either((get($lunarContacts, "length") == 1), () => $hasLunarMinorAndParallel),
                () => either(
                  (get($contact, "aspect") == "parallel"),
                  () => callFn($isReviewedMinorLongitude, <dynamic>[$contact]),
                ),
              ),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $rankable = both(
    relation($lunarBodyCount, ">", 1),
    () => invoke($lunarContacts, "every", <dynamic>[
      (dynamic self, List argv) {
        dynamic $contact = arg(argv, 0);
        return (get($contact, "coordinate") == "longitude");
      },
    ]),
  );
  dynamic $lunarDifference = invoke(mathClass, "min", <dynamic>[
    ...valuesOf(
      invoke($lunarContacts, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $contact = arg(argv, 0);
          return get($contact, "difference");
        },
      ]),
    ),
  ]);
  dynamic $nearest = (truth($rankable)
      ? invoke($lunarContacts, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $contact = arg(argv, 0);
            return relation(
              invoke(mathClass, "abs", <dynamic>[(get($contact, "difference") - $lunarDifference)]),
              "<=",
              1e-9,
            );
          },
        ])
      : <dynamic>[]);
  dynamic $closestLunar =
      (truth(
        (get(
              construct(setFn, <dynamic>[
                invoke($nearest, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $contact = arg(argv, 0);
                    return get($contact, "body");
                  },
                ]),
              ]),
              "size",
            ) ==
            1),
      )
      ? invoke($nearest, "filter", <dynamic>[$isReviewedLunarLongitude])
      : <dynamic>[]);
  dynamic $hasRisingHouseOccupant = invoke(get($natal, "bodies"), "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $body = arg(argv, 0);
      return (get($body, "house") == 1);
    },
  ]);
  dynamic $risingDegreeContacts = (truth($hasRisingHouseOccupant)
      ? <dynamic>[]
      : invoke(get($natal, "bodies"), "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $body = arg(argv, 0);
            dynamic $distance = invoke(mathClass, "abs", <dynamic>[
              (remainder(plus((get($body, "longitude") - get($cusps, keyOf(0))), 540), 360) - 180),
            ]);
            return invoke(v72_leo_transit_natal_majorLongitudeAspects, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $aspect = arg(argv, 0);
                dynamic $difference = invoke(mathClass, "abs", <dynamic>[($distance - get($aspect, "angle"))]);
                dynamic $orb = get(v72_leo_transit_natal_leoNatalTransitPolicy, "risingDegreeOrb");
                return (truth(relation($difference, "<=", $orb))
                    ? <dynamic>[
                        <String, dynamic>{
                          "body": get($body, "body"),
                          "aspect": get($aspect, "type"),
                          "difference": $difference,
                          "orb": $orb,
                          "ascendantLongitude": get($cusps, keyOf(0)),
                        },
                      ]
                    : <dynamic>[]);
                return absent;
              },
            ]);
            return absent;
          },
        ]));
  dynamic $hasApproachingRisingPlanet = invoke(get($natal, "bodies"), "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $body = arg(argv, 0);
      return (maybeGet(
            callFn(v69_leo_natal_aspects_readLeoAngularCuspApproach, <dynamic>[$body, $cusps]),
            "nextHouse",
          ) ==
          1);
    },
  ]);
  final temp3 = valuesOf(
    invoke(
      invoke(get($natal, "bodies"), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $body = arg(argv, 0);
          return <String, dynamic>{
            "body": get($body, "body"),
            "distance": invoke(mathClass, "abs", <dynamic>[
              (remainder(plus((get($body, "longitude") - get($cusps, keyOf(9))), 540), 360) - 180),
            ]),
          };
        },
      ]),
      "sort",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $first = arg(argv, 0);
          dynamic $second = arg(argv, 1);
          return (get($first, "distance") - get($second, "distance"));
        },
      ],
    ),
  ).toList();
  dynamic $nearestTenth = arg(temp3, 0);
  dynamic $nextClosestTenth = arg(temp3, 1);
  dynamic $uniqueElevatedBody =
      (((truth($nearestTenth) && truth($nextClosestTenth)) &&
          truth(relation(plus(get($nearestTenth, "distance"), 1e-9), "<", get($nextClosestTenth, "distance"))))
      ? <String, dynamic>{
          "body": get($nearestTenth, "body"),
          "nextClosestBody": get($nextClosestTenth, "body"),
          "nextClosestDistance": get($nextClosestTenth, "distance"),
        }
      : absent);
  return <String, dynamic>{
    "ascendantRuler": $ascendantRuler,
    "ascendantDecan": $ascendantDecan,
    "ascendantDwadashamsha": $ascendantDwadashamsha,
    "soleAngularBody": $soleAngularBody,
    "natalAngularStrength": $natalAngularStrength,
    "closestSolar": $closestSolar,
    "closestSolarMajor": $closestSolarMajor,
    "closestSolarMinor": $closestSolarMinor,
    "soleSolarParallel": $soleSolarParallel,
    "soleSolarDualCoordinateContacts": $soleSolarDualCoordinateContacts,
    "exactTenthHouseSolarAspects": $exactTenthHouseSolarAspects,
    "soleLunar": $soleLunar,
    "closestLunar": $closestLunar,
    "uniqueElevatedBody": $uniqueElevatedBody,
    "lunarParallelReplacements": $lunarParallelReplacements,
    "risingDegreeContacts": $risingDegreeContacts,
    "hasRisingHouseOccupant": $hasRisingHouseOccupant,
    "hasApproachingRisingPlanet": $hasApproachingRisingPlanet,
    "natalAspectContacts": callFn(v69_leo_natal_aspects_readLeoNatalAspectContacts, <dynamic>[get($natal, "bodies")]),
    ...fields(callFn(v69_leo_natal_aspects_readLeoNatalFinancialAnchors, <dynamic>[get($natal, "bodies"), $cusps])),
    "bodies": get($natal, "bodies"),
    "cusps": $cusps,
    "cuspSigns": invoke($cusps, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $cusp = arg(argv, 0);
        return invoke(mathClass, "floor", <dynamic>[($cusp / 30)]);
      },
    ]),
  };
  return absent;
}

dynamic v72_leo_transit_natal_leoSolarNatalContacts(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $facts = arg(argv, 1);
  return invoke($facts, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $fact = arg(argv, 0);
      if ((((((truth((get($fact, "method") != "western")) || truth((get($fact, "scope") != "transit"))) ||
                      truth((get($fact, "factType") != "aspect_exact"))) ||
                  truth((get($fact, "completeness") != "complete"))) ||
              truth((get($fact, "sourceEngine") != "astronomy-engine"))) ||
          !truth(get($fact, "exactInstant")))) {
        return <dynamic>[];
      }
      dynamic $p = get($fact, "normalizedPayload");
      if ((((truth((maybeGet($p, "transitBody") != "Sun")) || truth((get($p, "natalTargetType") != "planet"))) ||
              truth((get($p, "aspectType") != "conjunction"))) ||
          truth((get($p, "zodiac") != "tropical")))) {
        return <dynamic>[];
      }
      dynamic $body = invoke(get($natal, "bodies"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $position = arg(argv, 0);
          return both(
            (get($position, "body") == get($p, "natalTargetId")),
            () => (get($position, "longitude") == get($p, "natalLongitude")),
          );
        },
      ]);
      dynamic $at = invoke(dateFn, "parse", <dynamic>[get($fact, "exactInstant")]);
      dynamic $start = invoke(dateFn, "parse", <dynamic>[get($fact, "activeFrom")]);
      dynamic $end = invoke(dateFn, "parse", <dynamic>[get($fact, "activeTo")]);
      if (((!truth($body) || truth((get($body, "house") == absent))) ||
          !(truth(relation($start, "<=", $at)) && truth(relation($at, "<", $end))))) {
        return <dynamic>[];
      }
      dynamic $isAscendantRuler = (get($body, "body") == get($natal, "ascendantRuler"));
      dynamic $isSoleAngularBody = (get($body, "body") == get($natal, "soleAngularBody"));
      final temp4 = get($natal, "natalAngularStrength");
      dynamic $basis = get(temp4, "basis");
      dynamic $witness = get(temp4, "witness");
      dynamic $isNatalAngularStrengthWitness = (truth(($basis == "disputed-dignity"))
          ? absent
          : (maybeGet($witness, "body") == get($body, "body")));
      dynamic $isAscendantDecanRuler = (get($body, "body") == get(get($natal, "ascendantDecan"), "ruler"));
      dynamic $isAscendantDwadashamshaRuler =
          (get($body, "body") == get(get($natal, "ascendantDwadashamsha"), "ruler"));
      dynamic $isAngular = invoke(get(v72_leo_transit_natal_leoNatalTransitPolicy, "angularHouses"), "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $house = arg(argv, 0);
          return ($house == get($body, "house"));
        },
      ]);
      dynamic $closestSolarAspects = invoke(get($natal, "closestSolar"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $closest = arg(argv, 0);
          return (get($closest, "body") == get($body, "body"));
        },
      ]);
      dynamic $hasUniqueClosestNatalSolarMajor =
          (maybeGet(get($natal, "closestSolarMajor"), "body") == get($body, "body"));
      dynamic $hasUniqueClosestNatalSolarMinor =
          (maybeGet(get($natal, "closestSolarMinor"), "body") == get($body, "body"));
      dynamic $soleSolarParallelAspect =
          (truth((maybeGet(get($natal, "soleSolarParallel"), "body") == get($body, "body")))
          ? get($natal, "soleSolarParallel")
          : absent);
      dynamic $soleSolarParallelCandidate = ($soleSolarParallelAspect != absent);
      dynamic $soleSolarDualCoordinateContacts =
          invoke(get($natal, "soleSolarDualCoordinateContacts"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              return (get($contact, "body") == get($body, "body"));
            },
          ]);
      dynamic $soleSolarDualCoordinateCandidate = relation(get($soleSolarDualCoordinateContacts, "length"), ">", 0);
      dynamic $exactNatalSolarAspectInTenthHouse = invoke(get($natal, "exactTenthHouseSolarAspects"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $contact = arg(argv, 0);
          return (get($contact, "body") == get($body, "body"));
        },
      ]);
      dynamic $soleLunarAspectContacts = invoke(get($natal, "soleLunar"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $contact = arg(argv, 0);
          return (get($contact, "body") == get($body, "body"));
        },
      ]);
      dynamic $soleLunarCandidate = relation(get($soleLunarAspectContacts, "length"), ">", 0);
      dynamic $closestLunarAspectContacts = invoke(get($natal, "closestLunar"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $contact = arg(argv, 0);
          return (get($contact, "body") == get($body, "body"));
        },
      ]);
      dynamic $closestLunarCandidate = relation(get($closestLunarAspectContacts, "length"), ">", 0);
      dynamic $risingDegreeAspects = invoke(get($natal, "risingDegreeContacts"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $contact = arg(argv, 0);
          return (get($contact, "body") == get($body, "body"));
        },
      ]);
      dynamic $closestSolarCandidate = relation(get($closestSolarAspects, "length"), ">", 0);
      dynamic $risingDegreeCandidate = relation(get($risingDegreeAspects, "length"), ">", 0);
      dynamic $exactRisingDegreeAspect = (truth(get($natal, "hasApproachingRisingPlanet"))
          ? absent
          : invoke($risingDegreeAspects, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $contact = arg(argv, 0);
                return relation(get($contact, "difference"), "<=", v72_leo_transit_natal_exactLongitudePrecision);
              },
            ]));
      dynamic $ordinaryNatalAngularOccupant = both($isAngular, () => ($isNatalAngularStrengthWitness != true));
      dynamic $angularCuspApproach = callFn(v69_leo_natal_aspects_readLeoAngularCuspApproach, <dynamic>[
        $body,
        get($natal, "cusps"),
      ]);
      dynamic $beforeAngularCuspCandidate = ($angularCuspApproach != absent);
      dynamic $hasNatalRisingCuspApproach = (maybeGet($angularCuspApproach, "nextHouse") == 1);
      dynamic $hasNearNatalSeventhOrTenthCuspWithoutRisingPlanet = both(
        both(
          (!truth(get($natal, "hasRisingHouseOccupant"))),
          () => (!truth(get($natal, "hasApproachingRisingPlanet"))),
        ),
        () => either(
          (maybeGet($angularCuspApproach, "nextHouse") == 7),
          () => (maybeGet($angularCuspApproach, "nextHouse") == 10),
        ),
      );
      dynamic $elevatedTenthCuspApproach =
          ((truth((maybeGet($angularCuspApproach, "nextHouse") == 10)) &&
              truth((maybeGet(get($natal, "uniqueElevatedBody"), "body") == get($body, "body"))))
          ? <String, dynamic>{
              ...fields($angularCuspApproach),
              "nextClosestBody": get(get($natal, "uniqueElevatedBody"), "nextClosestBody"),
              "nextClosestDistance": get(get($natal, "uniqueElevatedBody"), "nextClosestDistance"),
            }
          : absent);
      dynamic $natalAngularSameSignGroup = callFn(v69_leo_natal_aspects_readLeoNatalAngularSignGroup, <dynamic>[
        get($body, "body"),
        get($natal, "bodies"),
      ]);
      return <dynamic>[
        <String, dynamic>{
          "start": $start,
          "end": $end,
          "at": get($fact, "exactInstant"),
          "fact": $fact,
          "payload": <String, dynamic>{
            "natalTargetId": get($body, "body"),
            "natalHouse": get($body, "house"),
            "natalSign": get($body, "sign"),
            "natalLongitude": get($body, "longitude"),
            "ascendantRuler": get($natal, "ascendantRuler"),
            "isAscendantRuler": $isAscendantRuler,
            "isSoleAngularBody": $isSoleAngularBody,
            "isAngular": $isAngular,
            "closestSolarAspects": $closestSolarAspects,
            "risingDegreeAspects": $risingDegreeAspects,
            "isNatalAngularStrengthWitness": $isNatalAngularStrengthWitness,
            "ordinaryNatalAngularOccupant": $ordinaryNatalAngularOccupant,
            "natalAngularStrength": (truth($isNatalAngularStrengthWitness)
                ? <String, dynamic>{"basis": $basis, ...fields($witness)}
                : <String, dynamic>{"basis": $basis}),
            "hasExactNatalSolarAspectInTenthHouse": ($exactNatalSolarAspectInTenthHouse != absent),
            "exactNatalSolarAspectInTenthHouse": both(
              $exactNatalSolarAspectInTenthHouse,
              () => <String, dynamic>{
                "aspect": get($exactNatalSolarAspectInTenthHouse, "aspect"),
                "difference": get($exactNatalSolarAspectInTenthHouse, "difference"),
              },
            ),
            "soleLunarAspectContacts": $soleLunarAspectContacts,
            "soleLunarCandidate": $soleLunarCandidate,
            "closestLunarAspectContacts": $closestLunarAspectContacts,
            "closestLunarCandidate": $closestLunarCandidate,
            "lunarParallelReplacements": (truth($closestLunarCandidate)
                ? get($natal, "lunarParallelReplacements")
                : absent),
            "ascendantDecan": get($natal, "ascendantDecan"),
            "isAscendantDecanRuler": $isAscendantDecanRuler,
            "ascendantDwadashamsha": get($natal, "ascendantDwadashamsha"),
            "isAscendantDwadashamshaRuler": $isAscendantDwadashamshaRuler,
            "ascendantDwadashamshaProfile": get(
              v72_leo_transit_natal_leoNatalTransitPolicy,
              "ascendantDwadashamshaProfile",
            ),
            "importanceProfile": get(v72_leo_transit_natal_leoNatalTransitPolicy, "importanceProfile"),
            "closestSolarCandidate": $closestSolarCandidate,
            "hasUniqueClosestNatalSolarMajor": $hasUniqueClosestNatalSolarMajor,
            "hasUniqueClosestNatalSolarMinor": $hasUniqueClosestNatalSolarMinor,
            "risingDegreeCandidate": $risingDegreeCandidate,
            "hasExactRisingDegreeAspect": ($exactRisingDegreeAspect != absent),
            "exactRisingDegreeAspect": $exactRisingDegreeAspect,
            "soleSolarParallelCandidate": $soleSolarParallelCandidate,
            "soleSolarParallelAspect": $soleSolarParallelAspect,
            "soleSolarDualCoordinateCandidate": $soleSolarDualCoordinateCandidate,
            "soleSolarDualCoordinateContacts": $soleSolarDualCoordinateContacts,
            "angularCuspApproach": $angularCuspApproach,
            "beforeAngularCuspCandidate": $beforeAngularCuspCandidate,
            "hasNatalRisingCuspApproach": $hasNatalRisingCuspApproach,
            "hasNearNatalSeventhOrTenthCuspWithoutRisingPlanet": $hasNearNatalSeventhOrTenthCuspWithoutRisingPlanet,
            "hasNatalElevatedTenthCuspApproach": ($elevatedTenthCuspApproach != absent),
            "elevatedTenthCuspApproach": $elevatedTenthCuspApproach,
            "contactDeclinations": callFn(v67_leo_source_context_readLeoTransitDeclinations, <dynamic>[
              "Sun",
              $at,
              get($body, "declination"),
            ]),
            "hasNatalAngularSameSignGroup": ($natalAngularSameSignGroup != absent),
            "natalAngularSameSignGroup": $natalAngularSameSignGroup,
            "natalAspectProfile": get(v69_leo_natal_aspects_leoNatalAspectPolicy, "profile"),
            "natalTargetAspectContacts": invoke(get($natal, "natalAspectContacts"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return either(
                  (get($row, "first") == get($body, "body")),
                  () => (get($row, "second") == get($body, "body")),
                );
              },
            ]),
            "sameSignNatalBodies": invoke(
              invoke(get($natal, "bodies"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $other = arg(argv, 0);
                  return both(
                    (get($other, "body") != get($body, "body")),
                    () => (get($other, "sign") == get($body, "sign")),
                  );
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  final temp5 = arg(argv, 0);
                  dynamic $body = get(temp5, "body");
                  dynamic $house = get(temp5, "house");
                  return <String, dynamic>{"body": $body, "house": $house};
                },
              ],
            ),
            "ruledHouses": invoke(get($natal, "cuspSigns"), "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $sign = arg(argv, 0);
                dynamic $index = arg(argv, 1);
                return (truth((callFn(v68_leo_rulership_readLeoSignRuler, <dynamic>[$sign]) == get($body, "body")))
                    ? <dynamic>[plus($index, 1)]
                    : <dynamic>[]);
              },
            ]),
            "qualifiedCandidate": either(
              either(
                either(
                  either(
                    either(
                      either(
                        either(
                          either(
                            either(either($isAscendantRuler, () => $isAngular), () => $closestSolarCandidate),
                            () => $risingDegreeCandidate,
                          ),
                          () => $beforeAngularCuspCandidate,
                        ),
                        () => $isAscendantDecanRuler,
                      ),
                      () => $isAscendantDwadashamshaRuler,
                    ),
                    () => $soleLunarCandidate,
                  ),
                  () => $closestLunarCandidate,
                ),
                () => $soleSolarParallelCandidate,
              ),
              () => $soleSolarDualCoordinateCandidate,
            ),
          },
        },
      ];
      return absent;
    },
  ]);
  return absent;
}

dynamic v72_leo_transit_natal_sameDirectionPair(dynamic self, List argv) {
  dynamic $direction = arg(argv, 0);
  dynamic $first = arg(argv, 1);
  dynamic $other = arg(argv, 2);
  return both(
    ($first != $other),
    () => either(
      both((get($direction, "progressedBody") == $first), () => (get($direction, "natalTargetId") == $other)),
      () => both((get($direction, "progressedBody") == $other), () => (get($direction, "natalTargetId") == $first)),
    ),
  );
  return absent;
}

dynamic v72_leo_transit_natal_buildLeoSecondHouseContexts(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $houses = arg(argv, 1);
  dynamic $directions = arg(argv, 2);
  dynamic $transitFacts = defaultValue(arg(argv, 3), () => <dynamic>[]);
  final temp6 = callFn(v69_leo_natal_aspects_readLeoNatalFinancialTestimonies, <dynamic>[$natal]);
  dynamic $financialTestimonies = get(temp6, "financialTestimonies");
  dynamic $natalFinancialState = get(temp6, "natalFinancialState");
  dynamic $minorSecondHouseAfflictions = invoke(get($natal, "financialAnchors"), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp7 = arg(argv, 0);
      dynamic $first = get(temp7, "body");
      dynamic $contacts = get(temp7, "contacts");
      return invoke(
        invoke($contacts, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              (get($row, "coordinate") == "longitude"),
              () => either((get($row, "aspect") == "semisquare"), () => (get($row, "aspect") == "sesquiquadrate")),
            );
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return <String, dynamic>{"first": $first, ...fields($row)};
          },
        ],
      );
    },
  ]);
  dynamic $natalSecondHouseMinorAfflictionContacts = <dynamic>[
    ...valuesOf(
      invoke(
        construct(mapFn, <dynamic>[
          invoke($minorSecondHouseAfflictions, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return <dynamic>[
                plus(
                  plus(
                    invoke(
                      invoke(<dynamic>[get($row, "first"), get($row, "body")], "sort", <dynamic>[]),
                      "join",
                      <dynamic>[":"],
                    ),
                    ":",
                  ),
                  get($row, "aspect"),
                ),
                $row,
              ];
            },
          ]),
        ]),
        "values",
        <dynamic>[],
      ),
    ),
  ];
  dynamic $natalSecondHousePressureSources = invoke(get($natal, "financialAnchors"), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp8 = arg(argv, 0);
      dynamic $first = get(temp8, "body");
      dynamic $contacts = get(temp8, "contacts");
      return invoke(
        invoke($contacts, "filter", <dynamic>[v69_leo_natal_aspects_isLeoNatalSquareOrOpposition]),
        "flatMap",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $contact = arg(argv, 0);
            dynamic $sourceHouse = maybeGet(
              invoke(get($natal, "bodies"), "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $other = arg(argv, 0);
                  return (get($other, "body") == get($contact, "body"));
                },
              ]),
              "house",
            );
            return (truth(($sourceHouse == absent))
                ? <dynamic>[]
                : <dynamic>[
                    <String, dynamic>{"first": $first, ...fields($contact), "sourceHouse": $sourceHouse},
                  ]);
            return absent;
          },
        ],
      );
    },
  ]);
  dynamic $repetitions = invoke($directions, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $direction = arg(argv, 0);
      return both(
        both((get($direction, "targetKind") == "natal"), () => (get($direction, "coordinate") == "ecliptic_longitude")),
        () => invoke($financialTestimonies, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              (get($row, "aspect") == get($direction, "aspectType")),
              () => callFn(v72_leo_transit_natal_sameDirectionPair, <dynamic>[
                $direction,
                get($row, "first"),
                get($row, "body"),
              ]),
            );
          },
        ]),
      );
    },
  ]);
  dynamic $qualifiedDirections = invoke(
    callFn(v71_leo_direction_support_classifyLeoTopicDirections, <dynamic>[
      invoke($directions, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $band = arg(argv, 0);
          return both(
            both((get($band, "targetKind") == "natal"), () => (get($band, "progressedBody") != "Moon")),
            () => (get($band, "coordinate") == "ecliptic_longitude"),
          );
        },
      ]),
      "monthlyFinance",
    ]),
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $direction = arg(argv, 0);
        dynamic $roles = callFn(v69_leo_natal_aspects_leoNatalFinancialTargetRoles, <dynamic>[
          $natal,
          get($direction, "target"),
        ]);
        return (truth(get($roles, "length"))
            ? <dynamic>[
                <String, dynamic>{...fields($direction), "roles": $roles},
              ]
            : <dynamic>[]);
        return absent;
      },
    ],
  );
  dynamic $crossings = invoke($transitFacts, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $fact = arg(argv, 0);
      if (((((truth((get($fact, "method") != "western")) || truth((get($fact, "factType") != "aspect_exact"))) ||
                  truth((get($fact, "scope") != "transit"))) ||
              truth((get($fact, "completeness") != "complete"))) ||
          !truth(get($fact, "exactInstant")))) {
        return <dynamic>[];
      }
      dynamic $p = get($fact, "normalizedPayload");
      if ((((truth((maybeGet($p, "zodiac") != "tropical")) || truth((get($p, "aspectType") != "conjunction"))) ||
              truth((get($p, "natalTargetType") != "planet"))) ||
          (truth((get($p, "transitBody") != "Jupiter")) && truth((get($p, "transitBody") != "Saturn"))))) {
        return <dynamic>[];
      }
      dynamic $body = invoke(get($natal, "bodies"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $item = arg(argv, 0);
          return both(
            (get($item, "body") == get($p, "natalTargetId")),
            () => (get($item, "longitude") == get($p, "natalLongitude")),
          );
        },
      ]);
      dynamic $roles = (truth($body)
          ? callFn(v69_leo_natal_aspects_leoNatalFinancialTargetRoles, <dynamic>[$natal, get($body, "body")])
          : <dynamic>[]);
      return ((truth($body) && truth(get($roles, "length")))
          ? <dynamic>[
              <String, dynamic>{
                "transitBody": get($p, "transitBody"),
                "target": get($body, "body"),
                "roles": $roles,
                "exactAt": invoke(dateFn, "parse", <dynamic>[get($fact, "exactInstant")]),
                "motion": get($p, "transitMotion"),
                "sourceFactIds": get($fact, "sourceFactIds"),
              },
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  return invoke(get($houses, "transits"), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $transit = arg(argv, 0);
      dynamic $transitBody = get($transit, "body");
      if ((truth(($transitBody != "Saturn")) && truth(($transitBody != "Jupiter")))) {
        return <dynamic>[];
      }
      dynamic $relevantAspect = (truth(($transitBody == "Jupiter"))
          ? v69_leo_natal_aspects_isLeoNatalFinancialSupport
          : v69_leo_natal_aspects_isLeoNatalSquareOrOpposition);
      return invoke(
        invoke(get($transit, "placidusIntervals"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $interval = arg(argv, 0);
            return (get($interval, "natalHouse") == 2);
          },
        ]),
        "flatMap",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $interval = arg(argv, 0);
            dynamic $related = invoke($repetitions, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $direction = arg(argv, 0);
                return both(
                  both(
                    callFn($relevantAspect, <dynamic>[
                      <String, dynamic>{"aspect": get($direction, "aspectType")},
                    ]),
                    () => relation(get($interval, "start"), "<", get($direction, "end")),
                  ),
                  () => relation(get($direction, "start"), "<", get($interval, "end")),
                );
              },
            ]);
            dynamic $finance = invoke($qualifiedDirections, "filter", <dynamic>[
              (dynamic self, List argv) {
                final temp9 = arg(argv, 0);
                dynamic $band = get(temp9, "band");
                return both(
                  relation(get($interval, "start"), "<", get($band, "end")),
                  () => relation(get($band, "start"), "<", get($interval, "end")),
                );
              },
            ]);
            dynamic $boundaries = invoke(
              <dynamic>[
                ...valuesOf(
                  construct(setFn, <dynamic>[
                    <dynamic>[
                      get($interval, "start"),
                      get($interval, "end"),
                      ...valuesOf(
                        invoke(
                          <dynamic>[
                            ...valuesOf($related),
                            ...valuesOf(
                              invoke($finance, "map", <dynamic>[
                                (dynamic self, List argv) {
                                  final temp10 = arg(argv, 0);
                                  dynamic $band = get(temp10, "band");
                                  return $band;
                                },
                              ]),
                            ),
                          ],
                          "flatMap",
                          <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $direction = arg(argv, 0);
                              return <dynamic>[
                                invoke(mathClass, "max", <dynamic>[get($interval, "start"), get($direction, "start")]),
                                invoke(mathClass, "min", <dynamic>[get($interval, "end"), get($direction, "end")]),
                              ];
                            },
                          ],
                        ),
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
                dynamic $index = arg(argv, 1);
                dynamic $end = get($boundaries, keyOf(plus($index, 1)));
                dynamic $repeatingDirections = invoke(
                  invoke($related, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $direction = arg(argv, 0);
                      return both(
                        relation(get($direction, "start"), "<=", $start),
                        () => relation($end, "<=", get($direction, "end")),
                      );
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      final temp11 = arg(argv, 0);
                      dynamic $progressedBody = get(temp11, "progressedBody");
                      dynamic $natalTargetId = get(temp11, "natalTargetId");
                      dynamic $aspectType = get(temp11, "aspectType");
                      dynamic $exactTimes = get(temp11, "exactTimes");
                      return <String, dynamic>{
                        "progressedBody": $progressedBody,
                        "natalTargetId": $natalTargetId,
                        "aspectType": $aspectType,
                        "exactTimes": invoke($exactTimes, "filter", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $at = arg(argv, 0);
                            return both(relation($start, "<=", $at), () => relation($at, "<", $end));
                          },
                        ]),
                      };
                    },
                  ],
                );
                dynamic $financialDirections = invoke(
                  invoke($finance, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      final temp13 = arg(argv, 0);
                      dynamic $band = get(temp13, "band");
                      return both(
                        relation(get($band, "start"), "<=", $start),
                        () => relation($end, "<=", get($band, "end")),
                      );
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      final temp12 = arg(argv, 0);
                      dynamic $band = get(temp12, "band");
                      dynamic $context = omit(temp12, ["band"]);
                      return <String, dynamic>{
                        ...fields($context),
                        "exactTimes": invoke(get($band, "exactTimes"), "filter", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $at = arg(argv, 0);
                            return both(relation($start, "<=", $at), () => relation($at, "<", $end));
                          },
                        ]),
                      };
                    },
                  ],
                );
                dynamic $financialDirectionState = callFn(
                  v71_leo_direction_support_summarizeLeoDirectionNatures,
                  <dynamic>[
                    invoke($financialDirections, "map", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return get($row, "nature");
                      },
                    ]),
                  ],
                );
                dynamic $targetCrossings = invoke(
                  invoke($crossings, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $crossing = arg(argv, 0);
                      return both(
                        both(
                          (get($crossing, "transitBody") == $transitBody),
                          () => relation($start, "<=", get($crossing, "exactAt")),
                        ),
                        () => relation(get($crossing, "exactAt"), "<", $end),
                      );
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $crossing = arg(argv, 0);
                      return <String, dynamic>{
                        ...fields($crossing),
                        "sameTargetDirectionState": callFn(
                          v71_leo_direction_support_summarizeLeoDirectionNatures,
                          <dynamic>[
                            invoke(
                              invoke($financialDirections, "filter", <dynamic>[
                                (dynamic self, List argv) {
                                  dynamic $row = arg(argv, 0);
                                  return (get($row, "target") == get($crossing, "target"));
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
                          ],
                        ),
                      };
                    },
                  ],
                );
                return <String, dynamic>{
                  "start": $start,
                  "end": $end,
                  "transitBody": $transitBody,
                  "natalFinancialState": $natalFinancialState,
                  "financialTestimonies": $financialTestimonies,
                  "repeatingDirections": $repeatingDirections,
                  "natalSecondHouseMinorAfflictionContacts": (truth(($transitBody == "Saturn"))
                      ? $natalSecondHouseMinorAfflictionContacts
                      : absent),
                  "hasNatalSecondHouseMinorAffliction": (truth(($transitBody == "Saturn"))
                      ? relation(get($natalSecondHouseMinorAfflictionContacts, "length"), ">", 0)
                      : absent),
                  "natalSecondHousePressureSources": (truth(($transitBody == "Saturn"))
                      ? $natalSecondHousePressureSources
                      : absent),
                  "financialDirections": $financialDirections,
                  "financialDirectionState": $financialDirectionState,
                  "targetCrossings": $targetCrossings,
                };
                return absent;
              },
            ]);
            return absent;
          },
        ],
      );
      return absent;
    },
  ]);
  return absent;
}

dynamic v72_leo_transit_natal_buildLeoJupiterHouseContexts(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $houses = arg(argv, 1);
  dynamic $directions = arg(argv, 2);
  dynamic $annual = arg(argv, 3);
  dynamic $jupiter = invoke(get($houses, "transits"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $transit = arg(argv, 0);
      return (get($transit, "body") == "Jupiter");
    },
  ]);
  dynamic $first = invoke(get($natal, "bodies"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $body = arg(argv, 0);
      return (get($body, "body") == get($natal, "ascendantRuler"));
    },
  ]);
  if (((!truth($jupiter) || !truth($first)) || truth((get($first, "house") == absent)))) {
    return <dynamic>[];
  }
  return invoke(
    <dynamic>[7, 10],
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $natalHouse = arg(argv, 0);
        dynamic $cuspSign = get(get($natal, "cuspSigns"), keyOf(($natalHouse - 1)));
        dynamic $houseRuler = callFn(v68_leo_rulership_readLeoSignRuler, <dynamic>[$cuspSign]);
        dynamic $other = invoke(get($natal, "bodies"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $body = arg(argv, 0);
            return (get($body, "body") == $houseRuler);
          },
        ]);
        if ((!truth($other) || truth((get($other, "house") == absent)))) {
          return <dynamic>[];
        }
        dynamic $distinctRulers = (get($first, "body") != get($other, "body"));
        dynamic $natalAspects = callFn(v69_leo_natal_aspects_readLeoNatalAspects, <dynamic>[$first, $other]);
        dynamic $repeatsNatal = (dynamic self, List argv) {
          dynamic $aspectType = arg(argv, 0);
          return invoke($natalAspects, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $aspect = arg(argv, 0);
              return (get($aspect, "aspect") == $aspectType);
            },
          ]);
        };
        dynamic $directionsToRulers = invoke(
          invoke($directions, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $direction = arg(argv, 0);
              return both(
                both(
                  (get($direction, "targetKind") != "progressed"),
                  () => (get($direction, "coordinate") == "ecliptic_longitude"),
                ),
                () => callFn(v72_leo_transit_natal_sameDirectionPair, <dynamic>[
                  $direction,
                  get($first, "body"),
                  get($other, "body"),
                ]),
              );
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $direction = arg(argv, 0);
              return <String, dynamic>{
                ...fields($direction),
                "repeatsNatalAspect": callFn($repeatsNatal, <dynamic>[get($direction, "aspectType")]),
              };
            },
          ],
        );
        dynamic $annualPairs = fallback(
          maybeInvoke(maybeGet($annual, "frames"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $frame = arg(argv, 0);
              dynamic $firstSign = invoke(mathClass, "floor", <dynamic>[(get(get($frame, "cusps"), keyOf(0)) / 30)]);
              dynamic $houseSign = invoke(mathClass, "floor", <dynamic>[
                (get(get($frame, "cusps"), keyOf(($natalHouse - 1))) / 30),
              ]);
              dynamic $ascendantRuler = callFn(v68_leo_rulership_readLeoSignRuler, <dynamic>[$firstSign]);
              dynamic $houseRuler = callFn(v68_leo_rulership_readLeoSignRuler, <dynamic>[$houseSign]);
              dynamic $pairChecked = either(
                ($ascendantRuler == $houseRuler),
                () => callFn(v67_leo_source_context_canScanLeoProgressedPair, <dynamic>[$ascendantRuler, $houseRuler]),
              );
              dynamic $bands = (truth($pairChecked)
                  ? invoke(get($annual, "directions"), "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $direction = arg(argv, 0);
                        return both(
                          both(
                            both(
                              both(
                                (get($direction, "targetKind") == "progressed"),
                                () => (get($direction, "coordinate") == "ecliptic_longitude"),
                              ),
                              () => callFn(v72_leo_transit_natal_sameDirectionPair, <dynamic>[
                                $direction,
                                $ascendantRuler,
                                $houseRuler,
                              ]),
                            ),
                            () => relation(get($frame, "annualStart"), "<", get($direction, "end")),
                          ),
                          () => relation(get($direction, "start"), "<", get($frame, "annualEnd")),
                        );
                      },
                    ])
                  : absent);
              return <String, dynamic>{
                "annualStart": get($frame, "annualStart"),
                "annualEnd": get($frame, "annualEnd"),
                "firstSign": $firstSign,
                "houseSign": $houseSign,
                "ascendantRuler": $ascendantRuler,
                "houseRuler": $houseRuler,
                "bands": $bands,
              };
              return absent;
            },
          ]),
          () => <dynamic>[],
        );
        return invoke(
          invoke(get($jupiter, "placidusIntervals"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $interval = arg(argv, 0);
              return (get($interval, "natalHouse") == $natalHouse);
            },
          ]),
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $interval = arg(argv, 0);
              dynamic $related = invoke($directionsToRulers, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $direction = arg(argv, 0);
                  return both(
                    relation(get($direction, "start"), "<", get($interval, "end")),
                    () => relation(get($interval, "start"), "<", get($direction, "end")),
                  );
                },
              ]);
              dynamic $frames = invoke($annualPairs, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $frame = arg(argv, 0);
                  return both(
                    relation(get($frame, "annualStart"), "<", get($interval, "end")),
                    () => relation(get($interval, "start"), "<", get($frame, "annualEnd")),
                  );
                },
              ]);
              dynamic $cuts = invoke(
                <dynamic>[
                  ...valuesOf(
                    construct(setFn, <dynamic>[
                      <dynamic>[
                        get($interval, "start"),
                        get($interval, "end"),
                        ...valuesOf(
                          invoke($related, "flatMap", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $direction = arg(argv, 0);
                              return <dynamic>[
                                invoke(mathClass, "max", <dynamic>[get($interval, "start"), get($direction, "start")]),
                                invoke(mathClass, "min", <dynamic>[get($interval, "end"), get($direction, "end")]),
                              ];
                            },
                          ]),
                        ),
                        ...valuesOf(
                          invoke($frames, "flatMap", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $frame = arg(argv, 0);
                              dynamic $start = invoke(mathClass, "max", <dynamic>[
                                get($interval, "start"),
                                get($frame, "annualStart"),
                              ]);
                              dynamic $end = invoke(mathClass, "min", <dynamic>[
                                get($interval, "end"),
                                get($frame, "annualEnd"),
                              ]);
                              return <dynamic>[
                                $start,
                                $end,
                                ...valuesOf(
                                  invoke(
                                    invoke(fallback(get($frame, "bands"), () => <dynamic>[]), "filter", <dynamic>[
                                      (dynamic self, List argv) {
                                        dynamic $band = arg(argv, 0);
                                        return both(
                                          relation($start, "<", get($band, "end")),
                                          () => relation(get($band, "start"), "<", $end),
                                        );
                                      },
                                    ]),
                                    "flatMap",
                                    <dynamic>[
                                      (dynamic self, List argv) {
                                        dynamic $band = arg(argv, 0);
                                        return <dynamic>[
                                          invoke(mathClass, "max", <dynamic>[$start, get($band, "start")]),
                                          invoke(mathClass, "min", <dynamic>[$end, get($band, "end")]),
                                        ];
                                      },
                                    ],
                                  ),
                                ),
                              ];
                              return absent;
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
              return invoke(invoke($cuts, "slice", <dynamic>[0, (-1)]), "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $start = arg(argv, 0);
                  dynamic $index = arg(argv, 1);
                  dynamic $end = get($cuts, keyOf(plus($index, 1)));
                  dynamic $activeDirections = invoke(
                    invoke($related, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $direction = arg(argv, 0);
                        return both(
                          relation(get($direction, "start"), "<=", $start),
                          () => relation($end, "<=", get($direction, "end")),
                        );
                      },
                    ]),
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        final temp14 = arg(argv, 0);
                        dynamic $progressedBody = get(temp14, "progressedBody");
                        dynamic $natalTargetId = get(temp14, "natalTargetId");
                        dynamic $aspectType = get(temp14, "aspectType");
                        dynamic $coordinate = get(temp14, "coordinate");
                        dynamic $allowedOrb = get(temp14, "allowedOrb");
                        dynamic $exactTimes = get(temp14, "exactTimes");
                        dynamic $repeatsNatalAspect = get(temp14, "repeatsNatalAspect");
                        return <String, dynamic>{
                          "progressedBody": $progressedBody,
                          "natalTargetId": $natalTargetId,
                          "aspectType": $aspectType,
                          "coordinate": $coordinate,
                          "allowedOrb": $allowedOrb,
                          "repeatsNatalAspect": $repeatsNatalAspect,
                          "exactTimes": invoke($exactTimes, "filter", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $at = arg(argv, 0);
                              return both(relation($start, "<=", $at), () => relation($at, "<", $end));
                            },
                          ]),
                        };
                      },
                    ],
                  );
                  dynamic $frame = invoke($frames, "find", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $frame = arg(argv, 0);
                      return both(
                        relation(get($frame, "annualStart"), "<=", $start),
                        () => relation($end, "<=", get($frame, "annualEnd")),
                      );
                    },
                  ]);
                  dynamic $currentAnnual = maybeInvoke(maybeGet($frame, "bands"), "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $band = arg(argv, 0);
                      return both(
                        relation(get($band, "start"), "<=", $start),
                        () => relation($end, "<=", get($band, "end")),
                      );
                    },
                  ]);
                  dynamic $distinctAnnual = maybeInvoke($currentAnnual, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $band = arg(argv, 0);
                      dynamic $i = arg(argv, 1);
                      return (invoke($currentAnnual, "findIndex", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $other = arg(argv, 0);
                              return (get($other, "aspectType") == get($band, "aspectType"));
                            },
                          ]) ==
                          $i);
                    },
                  ]);
                  dynamic $annualRulers = both(
                    $frame,
                    () => <String, dynamic>{
                      "annualStart": get($frame, "annualStart"),
                      "annualEnd": get($frame, "annualEnd"),
                      "firstSign": get($frame, "firstSign"),
                      "houseSign": get($frame, "houseSign"),
                      "ascendantRuler": get($frame, "ascendantRuler"),
                      "houseRuler": get($frame, "houseRuler"),
                      "activeDirections": maybeInvoke($distinctAnnual, "map", <dynamic>[
                        (dynamic self, List argv) {
                          final temp15 = arg(argv, 0);
                          dynamic $progressedBody = get(temp15, "progressedBody");
                          dynamic $natalTargetId = get(temp15, "natalTargetId");
                          dynamic $aspectType = get(temp15, "aspectType");
                          dynamic $exactTimes = get(temp15, "exactTimes");
                          return <String, dynamic>{
                            "progressedBody": $progressedBody,
                            "targetId": $natalTargetId,
                            "aspectType": $aspectType,
                            "exactTimes": invoke($exactTimes, "filter", <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $at = arg(argv, 0);
                                return both(relation($start, "<=", $at), () => relation($at, "<", $end));
                              },
                            ]),
                          };
                        },
                      ]),
                    },
                  );
                  return <String, dynamic>{
                    "start": $start,
                    "end": $end,
                    "natalHouse": $natalHouse,
                    "cuspSign": $cuspSign,
                    "ascendantRuler": get($first, "body"),
                    "houseRuler": get($other, "body"),
                    "ascendantRulerHouse": get($first, "house"),
                    "houseRulerHouse": get($other, "house"),
                    "natalAspects": $natalAspects,
                    "activeDirections": $activeDirections,
                    "natalHasRulerAspect": relation(get($natalAspects, "length"), ">", 0),
                    "annualRulerProfile": (truth($annualRulers)
                        ? get(v72_leo_transit_natal_leoJupiterHousePolicy, "annualRulers")
                        : absent),
                    "annualRulers": $annualRulers,
                    "annualRulerHasContact": both(
                      $currentAnnual,
                      () => relation(get($currentAnnual, "length"), ">", 0),
                    ),
                    "annualRulerDirectionCandidate": maybeInvoke($currentAnnual, "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $direction = arg(argv, 0);
                        return both(
                          callFn($repeatsNatal, <dynamic>[get($direction, "aspectType")]),
                          () => invoke(
                            <dynamic>["sextile", "trine"],
                            "includes",
                            <dynamic>[get($direction, "aspectType")],
                          ),
                        );
                      },
                    ]),
                    "sameRulerDirectionCandidate": (truth($distinctRulers)
                        ? invoke($activeDirections, "some", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $direction = arg(argv, 0);
                              return both(
                                get($direction, "repeatsNatalAspect"),
                                () => invoke(
                                  <dynamic>["sextile", "trine"],
                                  "includes",
                                  <dynamic>[get($direction, "aspectType")],
                                ),
                              );
                            },
                          ])
                        : absent),
                  };
                  return absent;
                },
              ]);
              return absent;
            },
          ],
        );
        return absent;
      },
    ],
  );
  return absent;
}
