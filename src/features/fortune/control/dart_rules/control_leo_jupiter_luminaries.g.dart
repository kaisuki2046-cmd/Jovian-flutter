// GENERATED from src/features/fortune/control/leo-jupiter-luminaries.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v104_leo_jupiter_luminaries_bodies = <dynamic>[
  "Sun",
  "Moon",
  "Mercury",
  "Venus",
  "Mars",
  "Jupiter",
  "Saturn",
  "Uranus",
  "Neptune",
];
dynamic v104_leo_jupiter_luminaries_arc = (dynamic self, List argv) {
  dynamic $first = arg(argv, 0);
  dynamic $second = arg(argv, 1);
  return invoke(mathClass, "abs", <dynamic>[(remainder(plus(($first - $second), 540), 360) - 180)]);
};
dynamic v104_leo_jupiter_luminaries_exactLongitudePrecision = 0.000001;
dynamic v104_leo_jupiter_luminaries_leoJupiterLuminaryPolicy = <String, dynamic>{
  "profile": "leo-jupiter-luminary-natal-links-v1",
  "zodiac": "tropical",
  "bodies": "nine-bodies-known-to-the-1906-text-no-pluto-or-angles",
  "natalAspectOrb": v69_leo_natal_aspects_leoGreenNatalAspectProfile,
  "parallel": "absolute-declination-distance-either-hemisphere",
  "transit": "existing-product-conjunction-band-not-the-source-one-month-duration",
  "directions": "same-luminary-pair-and-reference-aspect-in-the-real-transit-intersection",
  "stationOrb": 2,
  "stationTimingProfile": "leo-1913-near-station-between-exact-passes-v1",
};
dynamic v104_leo_jupiter_luminaries_buildLeoLuminaryNatal(dynamic self, List argv) {
  dynamic $chart = arg(argv, 0);
  dynamic $natalHouseBodies = arg(argv, 1);
  dynamic $birth = callFn(v26_western_progressions_readProgressionBirth, <dynamic>[$chart]);
  if (truth((get($birth, "status") != "ready"))) {
    return <String, dynamic>{
      "status": get($birth, "status"),
      "policy": v104_leo_jupiter_luminaries_leoJupiterLuminaryPolicy,
    };
  }
  dynamic $archived = get(get(get(get($chart, "western"), "rawResult"), keyOf(0)), "positions");
  if (truth(
    invoke(v104_leo_jupiter_luminaries_bodies, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $body = arg(argv, 0);
        return (get(
              invoke($archived, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "planet") == $body);
                },
              ]),
              "length",
            ) !=
            1);
      },
    ]),
  )) {
    return <String, dynamic>{
      "status": "incomplete_or_duplicate_natal",
      "policy": v104_leo_jupiter_luminaries_leoJupiterLuminaryPolicy,
    };
  }
  dynamic $positions = invoke(v104_leo_jupiter_luminaries_bodies, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $body = arg(argv, 0);
      return <String, dynamic>{
        "body": $body,
        "longitude": get(
          invoke($archived, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "planet") == $body);
            },
          ]),
          "longitude",
        ),
        "declination": get(
          callFn(v67_leo_source_context_readLeoEquatorial, <dynamic>[$body, get($birth, "birthAt")]),
          "dec",
        ),
      };
    },
  ]);
  dynamic $hasHousePositions = both(
    (maybeGet($natalHouseBodies, "length") == get(v104_leo_jupiter_luminaries_bodies, "length")),
    () => invoke($natalHouseBodies, "every", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "house") != absent);
      },
    ]),
  );
  dynamic $luminaries = invoke(
    <dynamic>["Sun", "Moon"],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $luminary = arg(argv, 0);
        dynamic $target = invoke($positions, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "body") == $luminary);
          },
        ]);
        dynamic $others = invoke($positions, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "body") != $luminary);
          },
        ]);
        dynamic $natalAspects = invoke($others, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $other = arg(argv, 0);
            dynamic $separation = callFn(v104_leo_jupiter_luminaries_arc, <dynamic>[
              get($target, "longitude"),
              get($other, "longitude"),
            ]);
            dynamic $distances = invoke(v26_western_progressions_progressedAspects, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $aspect = arg(argv, 0);
                return <String, dynamic>{
                  "aspectType": get($aspect, "type"),
                  "angle": get($aspect, "angle"),
                  "difference": invoke(mathClass, "abs", <dynamic>[($separation - get($aspect, "angle"))]),
                };
              },
            ]);
            dynamic $minimum = invoke(mathClass, "min", <dynamic>[
              ...valuesOf(
                invoke($distances, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return get($row, "difference");
                  },
                ]),
              ),
            ]);
            return <String, dynamic>{
              "body": get($other, "body"),
              "longitude": get($other, "longitude"),
              "declination": get($other, "declination"),
              "separation": $separation,
              "aspectDistances": $distances,
              "closestAspects": invoke($distances, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return relation(
                    invoke(mathClass, "abs", <dynamic>[(get($row, "difference") - $minimum)]),
                    "<",
                    1e-10,
                  );
                },
              ]),
              "absoluteDeclinationDifference": callFn(v67_leo_source_context_leoParallelDifference, <dynamic>[
                get($target, "declination"),
                get($other, "declination"),
              ]),
              "sameHemisphere": ((truth((get($target, "declination") == 0)) || truth((get($other, "declination") == 0)))
                  ? absent
                  : (invoke(mathClass, "sign", <dynamic>[get($target, "declination")]) ==
                        invoke(mathClass, "sign", <dynamic>[get($other, "declination")]))),
            };
            return absent;
          },
        ]);
        dynamic $receivedNatalAspects = invoke($others, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $other = arg(argv, 0);
            return invoke(
              callFn(v69_leo_natal_aspects_readLeoGreenNatalAspects, <dynamic>[$target, $other]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $aspect = arg(argv, 0);
                  return <String, dynamic>{"body": get($other, "body"), ...fields($aspect)};
                },
              ],
            );
          },
        ]);
        dynamic $natalAngularSameSignGroup = (truth($hasHousePositions)
            ? callFn(v69_leo_natal_aspects_readLeoNatalAngularSignGroup, <dynamic>[$luminary, $natalHouseBodies])
            : absent);
        return <String, dynamic>{
          "luminary": $luminary,
          "natalLongitude": get($target, "longitude"),
          "natalDeclination": get($target, "declination"),
          "natalAspects": $natalAspects,
          "jupiterNatalPair": invoke($natalAspects, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "body") == "Jupiter");
            },
          ]),
          "receivedNatalAspects": $receivedNatalAspects,
          "hasReceivedNatalAspect": relation(get($receivedNatalAspects, "length"), ">", 0),
          "hasNatalAngularSameSignGroup": (truth($hasHousePositions) ? ($natalAngularSameSignGroup != absent) : absent),
          "natalAngularSameSignGroup": $natalAngularSameSignGroup,
          "jupiterNatalAspectCandidates": invoke(
            invoke($receivedNatalAspects, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "body") == "Jupiter");
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                final temp1 = arg(argv, 0);
                dynamic $_body = get(temp1, "body");
                dynamic $aspect = omit(temp1, ["body"]);
                return $aspect;
              },
            ],
          ),
        };
        return absent;
      },
    ],
  );
  return <String, dynamic>{
    "status": "ready",
    "policy": v104_leo_jupiter_luminaries_leoJupiterLuminaryPolicy,
    "birthAt": get($birth, "birthAt"),
    "clockSource": get($birth, "clockSource"),
    "positions": $positions,
    "luminaries": $luminaries,
  };
  return absent;
}

dynamic v104_leo_jupiter_luminaries_linkLeoJupiterLuminaries(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $facts = arg(argv, 1);
  if (truth((get($natal, "status") != "ready"))) {
    return <dynamic>[];
  }
  dynamic $verifiedBirthPositions = absent;
  dynamic $directions = invoke($facts, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $fact = arg(argv, 0);
      dynamic $p = get($fact, "normalizedPayload");
      if (((((((truth((get($fact, "method") != "western")) || truth((get($fact, "scope") != "progressed"))) ||
                          truth((get($fact, "completeness") != "complete"))) ||
                      truth((get($fact, "sourceEngine") != "astronomy-engine"))) ||
                  truth((maybeGet($p, "targetKind") != "natal"))) ||
              truth((get($p, "kind") != "secondary"))) ||
          truth((get($p, "progressionPolicy") != get(v26_western_progressions_progressionPolicy, "version"))))) {
        return <dynamic>[];
      }
      dynamic $sourceDirection = both(
        (get($fact, "factType") == "leo_progressed_aspect"),
        () => (get($p, "profile") == get(v67_leo_source_context_leoSourcePolicy, "profile")),
      );
      dynamic $directedJupiter = both(
        both(
          both(
            both(
              both(
                both((get($fact, "factType") == "progressed_aspect"), () => (get($p, "progressedBody") == "Jupiter")),
                () => (get($p, "zodiac") == "tropical"),
              ),
              () => (get($p, "coordinate") == "ecliptic_longitude"),
            ),
            () => (get($p, "allowedOrb") == get(v67_leo_source_context_leoSourcePolicy, "longitudeOrb")),
          ),
          () => either(
            both((get($p, "natalTargetId") == "Sun"), () => (get($p, "aspectType") == "conjunction")),
            () => both((get($p, "natalTargetId") == "Moon"), () => (get($p, "aspectType") == "trine")),
          ),
        ),
        () => invoke(get($natal, "luminaries"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $target = arg(argv, 0);
            return both(
              (get($target, "luminary") == get($p, "natalTargetId")),
              () => (get($target, "natalLongitude") == get($p, "natalLongitude")),
            );
          },
        ]),
      );
      if ((!truth($sourceDirection) && !truth($directedJupiter))) {
        return <dynamic>[];
      }
      return <dynamic>[
        <String, dynamic>{
          "fact": $fact,
          "p": $p,
          "start": invoke(dateFn, "parse", <dynamic>[get($fact, "activeFrom")]),
          "end": invoke(dateFn, "parse", <dynamic>[get($fact, "activeTo")]),
        },
      ];
      return absent;
    },
  ]);
  return invoke($facts, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $fact = arg(argv, 0);
      dynamic $p = get($fact, "normalizedPayload");
      if (((((((((((((((truth((get($fact, "method") != "western")) || truth((get($fact, "scope") != "transit"))) ||
                                                          truth((get($fact, "factType") != "aspect_interval"))) ||
                                                      truth((get($fact, "completeness") != "complete"))) ||
                                                  truth((get($fact, "sourceEngine") != "astronomy-engine"))) ||
                                              !truth(get($fact, "parentSignalId"))) ||
                                          !truth($p)) ||
                                      truth((get($p, "zodiac") != "tropical"))) ||
                                  truth((get($p, "transitBody") != "Jupiter"))) ||
                              truth((get($p, "natalTargetType") != "planet"))) ||
                          truth((get($p, "aspectType") != "conjunction"))) ||
                      truth((kindOf(get($p, "allowedOrb")) != "number"))) ||
                  !truth(invoke(numberFn, "isFinite", <dynamic>[get($p, "allowedOrb")]))) ||
              truth(relation(get($p, "allowedOrb"), "<=", 0))) ||
          truth(relation(get($p, "allowedOrb"), ">", 15)))) {
        return <dynamic>[];
      }
      dynamic $target = invoke(get($natal, "luminaries"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "luminary") == get($p, "natalTargetId"));
        },
      ]);
      dynamic $start = invoke(dateFn, "parse", <dynamic>[get($fact, "activeFrom")]);
      dynamic $end = invoke(dateFn, "parse", <dynamic>[get($fact, "activeTo")]);
      dynamic $episodeStart = (truth((kindOf(get($p, "episodeStartInstant")) == "string"))
          ? invoke(dateFn, "parse", <dynamic>[get($p, "episodeStartInstant")])
          : double.nan);
      if ((((((((!truth($target) || truth((get($p, "natalLongitude") != get($target, "natalLongitude")))) ||
                              !truth(invoke(numberFn, "isFinite", <dynamic>[$start]))) ||
                          !truth(invoke(numberFn, "isFinite", <dynamic>[$end]))) ||
                      truth(relation($start, "<=", get($natal, "birthAt")))) ||
                  truth(relation($start, ">=", $end))) ||
              !truth(invoke(numberFn, "isFinite", <dynamic>[$episodeStart]))) ||
          truth(relation($episodeStart, ">", $start)))) {
        return <dynamic>[];
      }
      final temp2 = $target;
      dynamic $hasNatalAngularSameSignGroup = get(temp2, "hasNatalAngularSameSignGroup");
      dynamic $natalAngularSameSignGroup = get(temp2, "natalAngularSameSignGroup");
      dynamic $luminaryDetails = omit(temp2, ["hasNatalAngularSameSignGroup", "natalAngularSameSignGroup"]);
      dynamic $exact = invoke($facts, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both(
            both(
              both(
                both(
                  both(
                    both(
                      both((get($row, "method") == "western"), () => (get($row, "factType") == "aspect_exact")),
                      () => (get($row, "parentSignalId") == get($fact, "parentSignalId")),
                    ),
                    () => (get($row, "completeness") == "complete"),
                  ),
                  () => get($row, "exactInstant"),
                ),
                () => relation($start, "<=", invoke(dateFn, "parse", <dynamic>[get($row, "exactInstant")])),
              ),
              () => relation(invoke(dateFn, "parse", <dynamic>[get($row, "exactInstant")]), "<", $end),
            ),
            () => callFn((dynamic self, List argv) {
              dynamic $data = get($row, "normalizedPayload");
              return both(
                both(
                  both(
                    (maybeGet($data, "transitBody") == "Jupiter"),
                    () => (maybeGet($data, "natalTargetId") == get($target, "luminary")),
                  ),
                  () => (maybeGet($data, "natalLongitude") == get($target, "natalLongitude")),
                ),
                () => (maybeGet($data, "aspectType") == "conjunction"),
              );
              return absent;
            }, <dynamic>[]),
          );
        },
      ]);
      dynamic $exactPasses = invoke(
        invoke(
          invoke($exact, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              dynamic $data = get($row, "normalizedPayload");
              return <String, dynamic>{
                "at": get($row, "exactInstant"),
                "direction": get($data, "transitMotion"),
                "passIndex": get($data, "passIndex"),
              };
              return absent;
            },
          ]),
          "sort",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $a = arg(argv, 0);
              dynamic $b = arg(argv, 1);
              return invoke(get($a, "at"), "localeCompare", <dynamic>[get($b, "at")]);
            },
          ],
        ),
        "filter",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            dynamic $i = arg(argv, 1);
            dynamic $all = arg(argv, 2);
            return either((!truth($i)), () => (get($row, "at") != get(get($all, keyOf(($i - 1))), "at")));
          },
        ],
      );
      dynamic $exactPassDeclinations = invoke($exactPasses, "map", <dynamic>[
        (dynamic self, List argv) {
          final temp3 = arg(argv, 0);
          dynamic $at = get(temp3, "at");
          return <String, dynamic>{
            "at": $at,
            ...fields(
              callFn(v67_leo_source_context_readLeoTransitDeclinations, <dynamic>[
                "Jupiter",
                invoke(dateFn, "parse", <dynamic>[$at]),
                get($target, "natalDeclination"),
              ]),
            ),
          };
        },
      ]);
      dynamic $episode = callFn(v24_solar_transits_readJupiterConjunctionEpisode, <dynamic>[
        $episodeStart,
        get($target, "natalLongitude"),
        get($p, "allowedOrb"),
      ]);
      dynamic $tolerance = get(v24_solar_transits_westernSearchPolicy, "stationToleranceMs");
      dynamic $verifiedEpisode =
          (((truth($episode) && truth(relation((get($episode, "start") - $tolerance), "<=", $start))) &&
              truth(relation($end, "<=", plus(get($episode, "end"), $tolerance))))
          ? $episode
          : absent);
      dynamic $nativePassage = (truth($verifiedEpisode)
          ? <String, dynamic>{
              "enteredAt": invoke(
                construct(dateFn, <dynamic>[get($verifiedEpisode, "start")]),
                "toISOString",
                <dynamic>[],
              ),
              "exitedAt": invoke(
                construct(dateFn, <dynamic>[get($verifiedEpisode, "end")]),
                "toISOString",
                <dynamic>[],
              ),
              "durationDays": ((get($verifiedEpisode, "end") - get($verifiedEpisode, "start")) / 86400000),
              "exactPasses": invoke(get($verifiedEpisode, "exact"), "map", <dynamic>[
                (dynamic self, List argv) {
                  final temp4 = arg(argv, 0);
                  dynamic $at = get(temp4, "at");
                  dynamic $direction = get(temp4, "direction");
                  dynamic $index = arg(argv, 1);
                  return <String, dynamic>{
                    "at": invoke(construct(dateFn, <dynamic>[$at]), "toISOString", <dynamic>[]),
                    "direction": $direction,
                    "passIndex": plus($index, 1),
                  };
                },
              ]),
            }
          : absent);
      dynamic $natalLuminaryStationWitnesses = maybeInvoke(maybeGet($verifiedEpisode, "stations"), "flatMap", <dynamic>[
        (dynamic self, List argv) {
          final temp5 = arg(argv, 0);
          dynamic $at = get(temp5, "at");
          dynamic $longitude = get(temp5, "longitude");
          dynamic $directionAfter = get(temp5, "directionAfter");
          if ((truth(relation($at, "<", $start)) || truth(relation($at, ">=", $end)))) {
            return <dynamic>[];
          }
          dynamic $distance = callFn(v104_leo_jupiter_luminaries_arc, <dynamic>[
            $longitude,
            get($target, "natalLongitude"),
          ]);
          return (truth(
                relation($distance, "<=", get(v104_leo_jupiter_luminaries_leoJupiterLuminaryPolicy, "stationOrb")),
              )
              ? <dynamic>[
                  <String, dynamic>{
                    "at": invoke(construct(dateFn, <dynamic>[$at]), "toISOString", <dynamic>[]),
                    "longitude": $longitude,
                    "distance": $distance,
                    "directionAfter": $directionAfter,
                  },
                ]
              : <dynamic>[]);
          return absent;
        },
      ]);
      dynamic $overlaps = invoke($directions, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $direction = arg(argv, 0);
          final temp6 = get($direction, "p");
          dynamic $progressedBody = get(temp6, "progressedBody");
          dynamic $natalTargetId = get(temp6, "natalTargetId");
          dynamic $aspectType = get(temp6, "aspectType");
          dynamic $coordinate = get(temp6, "coordinate");
          dynamic $other = (truth(($progressedBody == get($target, "luminary")))
              ? $natalTargetId
              : (truth(($natalTargetId == get($target, "luminary"))) ? $progressedBody : absent));
          dynamic $from = invoke(mathClass, "max", <dynamic>[$start, get($direction, "start")]);
          dynamic $to = invoke(mathClass, "min", <dynamic>[$end, get($direction, "end")]);
          if ((!truth(relation($from, "<", $to)) ||
              !truth(
                invoke(get($target, "receivedNatalAspects"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return both(
                      both((get($row, "body") == $other), () => (get($row, "aspect") == $aspectType)),
                      () => (truth((get($row, "coordinate") == "longitude"))
                          ? ($coordinate == "ecliptic_longitude")
                          : ($coordinate == "equatorial_declination_of_date")),
                    );
                  },
                ]),
              ))) {
            return <dynamic>[];
          }
          return <dynamic>[
            <String, dynamic>{
              "fact": get($direction, "fact"),
              "progressedBody": $progressedBody,
              "natalTargetId": $natalTargetId,
              "aspectType": $aspectType,
              "start": invoke(construct(dateFn, <dynamic>[$from]), "toISOString", <dynamic>[]),
              "endExclusive": invoke(construct(dateFn, <dynamic>[$to]), "toISOString", <dynamic>[]),
            },
          ];
          return absent;
        },
      ]);
      dynamic $directionsAtExactPasses = invoke($exactPasses, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          final temp7 = arg(argv, 0);
          dynamic $at = get(temp7, "at");
          return invoke(
            invoke($overlaps, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $direction = arg(argv, 0);
                return both(
                  relation(get($direction, "start"), "<=", $at),
                  () => relation($at, "<", get($direction, "endExclusive")),
                );
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                final temp8 = arg(argv, 0);
                dynamic $progressedBody = get(temp8, "progressedBody");
                dynamic $natalTargetId = get(temp8, "natalTargetId");
                dynamic $aspectType = get(temp8, "aspectType");
                return <String, dynamic>{
                  "at": $at,
                  "progressedBody": $progressedBody,
                  "natalTargetId": $natalTargetId,
                  "aspectType": $aspectType,
                };
              },
            ],
          );
        },
      ]);
      final temp9 = ((truth(get($exact, "length")) || truth(maybeGet($natalLuminaryStationWitnesses, "length")))
          ? callFn((dynamic self, List argv) {
              dynamic $birthPositions = ($verifiedBirthPositions =
                  ($verifiedBirthPositions ??
                  invoke(get($natal, "positions"), "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $position = arg(argv, 0);
                      return <String, dynamic>{
                        ...fields($position),
                        "longitude": get(
                          callFn(v67_leo_source_context_readLeoMovingPosition, <dynamic>[
                            get($position, "body"),
                            get($natal, "birthAt"),
                          ]),
                          "longitude",
                        ),
                      };
                    },
                  ])));
              dynamic $luminary = invoke($birthPositions, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $position = arg(argv, 0);
                  return (get($position, "body") == get($target, "luminary"));
                },
              ]);
              dynamic $jupiter = invoke($birthPositions, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $position = arg(argv, 0);
                  return (get($position, "body") == "Jupiter");
                },
              ]);
              dynamic $jupiterAspects = callFn(v69_leo_natal_aspects_readLeoGreenNatalAspects, <dynamic>[
                $luminary,
                $jupiter,
              ]);
              dynamic $hasNatalJupiterAspect = relation(get($jupiterAspects, "length"), ">", 0);
              dynamic $strongLongitude = invoke($jupiterAspects, "find", <dynamic>[
                v69_leo_natal_aspects_isLeoGreenStrongNatalLongitude,
              ]);
              dynamic $parallel = invoke($jupiterAspects, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $contact = arg(argv, 0);
                  return (get($contact, "aspect") == "parallel");
                },
              ]);
              dynamic $natalJupiterLongitudePriority = ((truth($strongLongitude) && truth($parallel))
                  ? <String, dynamic>{"longitude": $strongLongitude, "parallel": $parallel}
                  : absent);
              dynamic $hasReceivedNatalAspect = either(
                $hasNatalJupiterAspect,
                () => invoke($birthPositions, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $other = arg(argv, 0);
                    return both(
                      both((get($other, "body") != get($luminary, "body")), () => (get($other, "body") != "Jupiter")),
                      () => relation(
                        get(
                          callFn(v69_leo_natal_aspects_readLeoGreenNatalAspects, <dynamic>[$luminary, $other]),
                          "length",
                        ),
                        ">",
                        0,
                      ),
                    );
                  },
                ]),
              );
              dynamic $difference = invoke(mathClass, "abs", <dynamic>[
                (callFn(v104_leo_jupiter_luminaries_arc, <dynamic>[
                      get($luminary, "longitude"),
                      get($jupiter, "longitude"),
                    ]) -
                    120),
              ]);
              dynamic $hasExactNatalJupiterTrine = relation(
                $difference,
                "<=",
                v104_leo_jupiter_luminaries_exactLongitudePrecision,
              );
              dynamic $isExactPass = (dynamic self, List argv) {
                dynamic $at = arg(argv, 0);
                return relation(
                  callFn(v104_leo_jupiter_luminaries_arc, <dynamic>[
                    get(callFn(v67_leo_source_context_readLeoMovingPosition, <dynamic>["Jupiter", $at]), "longitude"),
                    get($luminary, "longitude"),
                  ]),
                  "<=",
                  v104_leo_jupiter_luminaries_exactLongitudePrecision,
                );
              };
              dynamic $verifiedPasses = invoke($exact, "flatMap", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  dynamic $at = invoke(dateFn, "parse", <dynamic>[get($row, "exactInstant")]);
                  dynamic $to = invoke(mathClass, "min", <dynamic>[
                    plus($at, 1000),
                    $end,
                    invoke(dateFn, "parse", <dynamic>[get($row, "activeTo")]),
                  ]);
                  if ((truth(relation($at, ">=", $to)) || !truth(callFn($isExactPass, <dynamic>[$at])))) {
                    return <dynamic>[];
                  }
                  dynamic $repeatedDirection = (dynamic self, List argv) {
                    dynamic $body = arg(argv, 0);
                    dynamic $target = arg(argv, 1);
                    dynamic $aspect = arg(argv, 2);
                    return invoke($overlaps, "find", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $direction = arg(argv, 0);
                        return both(
                          both(
                            both(
                              both(
                                both(
                                  both(
                                    both(
                                      both(
                                        (get($direction, "progressedBody") == $body),
                                        () => (get($direction, "natalTargetId") == $target),
                                      ),
                                      () => (get($direction, "aspectType") == $aspect),
                                    ),
                                    () => relation(get($direction, "start"), "<=", get($row, "exactInstant")),
                                  ),
                                  () => relation(get($row, "exactInstant"), "<", get($direction, "endExclusive")),
                                ),
                                () =>
                                    (get(get($direction, "fact"), "calculationRunId") == get($row, "calculationRunId")),
                              ),
                              () =>
                                  (get(get($direction, "fact"), "natalChartSnapshotId") ==
                                  get($row, "natalChartSnapshotId")),
                            ),
                            () => (get(get($direction, "fact"), "profileId") == get($row, "profileId")),
                          ),
                          () => (get(get($direction, "fact"), "periodType") == get($row, "periodType")),
                        );
                      },
                    ]);
                  };
                  dynamic $lunarParallel =
                      (((truth((get($luminary, "body") == "Moon")) && truth($parallel)) && !truth($strongLongitude))
                      ? callFn($repeatedDirection, <dynamic>["Moon", "Jupiter", "parallel"])
                      : absent);
                  dynamic $natalLunarLongitude = (truth((get($luminary, "body") == "Moon"))
                      ? invoke($jupiterAspects, "find", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $contact = arg(argv, 0);
                            return either(
                              (get($contact, "aspect") == "trine"),
                              () => (get($contact, "aspect") == "sextile"),
                            );
                          },
                        ])
                      : absent);
                  dynamic $lunarLongitude = both(
                    $natalLunarLongitude,
                    () => callFn($repeatedDirection, <dynamic>["Moon", "Jupiter", get($natalLunarLongitude, "aspect")]),
                  );
                  dynamic $repeatedMoonJupiterLongitude = ((truth($lunarLongitude) && truth($natalLunarLongitude))
                      ? callFn((dynamic self, List argv) {
                          dynamic $progressedLongitude = get(
                            callFn(v67_leo_source_context_readLeoMovingPosition, <dynamic>[
                              "Moon",
                              invoke(mathClass, "round", <dynamic>[
                                callFn(v26_western_progressions_progressionEpoch, <dynamic>[
                                  get($natal, "birthAt"),
                                  $at,
                                ]),
                              ]),
                            ]),
                            "longitude",
                          );
                          dynamic $angle = (truth((get($natalLunarLongitude, "aspect") == "trine")) ? 120 : 60);
                          dynamic $deviation = invoke(mathClass, "abs", <dynamic>[
                            (callFn(v104_leo_jupiter_luminaries_arc, <dynamic>[
                                  $progressedLongitude,
                                  get($jupiter, "longitude"),
                                ]) -
                                $angle),
                          ]);
                          if (truth(
                            relation($deviation, ">", get(v67_leo_source_context_leoSourcePolicy, "longitudeOrb")),
                          )) {
                            return absent;
                          }
                          return <String, dynamic>{
                            "aspect": get($natalLunarLongitude, "aspect"),
                            "natalDeviation": get($natalLunarLongitude, "difference"),
                            "progressedLongitude": $progressedLongitude,
                            "natalJupiterLongitude": get($jupiter, "longitude"),
                            "deviation": $deviation,
                          };
                          return absent;
                        }, <dynamic>[])
                      : absent);
                  dynamic $repeatedMoonJupiterParallel = ((truth($lunarParallel) && truth($parallel))
                      ? callFn((dynamic self, List argv) {
                          dynamic $progressedDeclination = get(
                            callFn(v67_leo_source_context_readLeoEquatorial, <dynamic>[
                              "Moon",
                              invoke(mathClass, "round", <dynamic>[
                                callFn(v26_western_progressions_progressionEpoch, <dynamic>[
                                  get($natal, "birthAt"),
                                  $at,
                                ]),
                              ]),
                            ]),
                            "dec",
                          );
                          dynamic $deviation = callFn(v67_leo_source_context_leoParallelDifference, <dynamic>[
                            $progressedDeclination,
                            get($jupiter, "declination"),
                          ]);
                          if (truth(
                            relation($deviation, ">", get(v67_leo_source_context_leoSourcePolicy, "parallelOrb")),
                          )) {
                            return absent;
                          }
                          return <String, dynamic>{
                            "natalDeviation": get($parallel, "difference"),
                            "progressedDeclination": $progressedDeclination,
                            "natalJupiterDeclination": get($jupiter, "declination"),
                            "deviation": $deviation,
                          };
                          return absent;
                        }, <dynamic>[])
                      : absent);
                  dynamic $directedAspect = (truth((get($luminary, "body") == "Sun")) ? "conjunction" : "trine");
                  dynamic $natalJupiterDirection = invoke($jupiterAspects, "find", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $contact = arg(argv, 0);
                      return (get($contact, "aspect") == $directedAspect);
                    },
                  ]);
                  dynamic $directedJupiter = both(
                    $natalJupiterDirection,
                    () => callFn($repeatedDirection, <dynamic>["Jupiter", get($luminary, "body"), $directedAspect]),
                  );
                  dynamic $repeatedProgressedJupiterToLuminary =
                      ((truth($directedJupiter) && truth($natalJupiterDirection))
                      ? callFn((dynamic self, List argv) {
                          dynamic $progressedLongitude = get(
                            callFn(v67_leo_source_context_readLeoMovingPosition, <dynamic>[
                              "Jupiter",
                              invoke(mathClass, "round", <dynamic>[
                                callFn(v26_western_progressions_progressionEpoch, <dynamic>[
                                  get($natal, "birthAt"),
                                  $at,
                                ]),
                              ]),
                            ]),
                            "longitude",
                          );
                          dynamic $angle = (truth(($directedAspect == "trine")) ? 120 : 0);
                          dynamic $deviation = invoke(mathClass, "abs", <dynamic>[
                            (callFn(v104_leo_jupiter_luminaries_arc, <dynamic>[
                                  $progressedLongitude,
                                  get($luminary, "longitude"),
                                ]) -
                                $angle),
                          ]);
                          if (truth(
                            relation($deviation, ">", get(v67_leo_source_context_leoSourcePolicy, "longitudeOrb")),
                          )) {
                            return absent;
                          }
                          return <String, dynamic>{
                            "aspect": $directedAspect,
                            "natalDeviation": get($natalJupiterDirection, "difference"),
                            "progressedLongitude": $progressedLongitude,
                            "natalLuminaryLongitude": get($luminary, "longitude"),
                            "deviation": $deviation,
                          };
                          return absent;
                        }, <dynamic>[])
                      : absent);
                  return <dynamic>[
                    <String, dynamic>{
                      "start": $at,
                      "end": $to,
                      "at": get($row, "exactInstant"),
                      "transit": $row,
                      "hasReceivedNatalAspect": $hasReceivedNatalAspect,
                      "hasNatalJupiterAspect": $hasNatalJupiterAspect,
                      "hasNatalAngularSameSignGroup": $hasNatalAngularSameSignGroup,
                      "natalAngularSameSignGroup": $natalAngularSameSignGroup,
                      "hasNatalJupiterLongitudePriority": ($natalJupiterLongitudePriority != absent),
                      "natalJupiterLongitudePriority": $natalJupiterLongitudePriority,
                      "hasExactNatalJupiterTrine": $hasExactNatalJupiterTrine,
                      "natalTrineDifference": (truth($hasExactNatalJupiterTrine) ? $difference : absent),
                      "repeatedMoonJupiterParallel": $repeatedMoonJupiterParallel,
                      "repeatedMoonJupiterLongitude": $repeatedMoonJupiterLongitude,
                      "repeatedProgressedJupiterToLuminary": $repeatedProgressedJupiterToLuminary,
                      "directionSourceFactIds": <dynamic>[
                        ...valuesOf(
                          construct(setFn, <dynamic>[
                            <dynamic>[
                              ...valuesOf(
                                (truth($repeatedMoonJupiterParallel)
                                    ? fallback(
                                        maybeGet(maybeGet($lunarParallel, "fact"), "sourceFactIds"),
                                        () => <dynamic>[],
                                      )
                                    : <dynamic>[]),
                              ),
                              ...valuesOf(
                                (truth($repeatedMoonJupiterLongitude)
                                    ? fallback(
                                        maybeGet(maybeGet($lunarLongitude, "fact"), "sourceFactIds"),
                                        () => <dynamic>[],
                                      )
                                    : <dynamic>[]),
                              ),
                              ...valuesOf(
                                (truth($repeatedProgressedJupiterToLuminary)
                                    ? fallback(
                                        maybeGet(maybeGet($directedJupiter, "fact"), "sourceFactIds"),
                                        () => <dynamic>[],
                                      )
                                    : <dynamic>[]),
                              ),
                            ],
                          ]),
                        ),
                      ],
                    },
                  ];
                  return absent;
                },
              ]);
              dynamic $verifiedStations = invoke(
                fallback($natalLuminaryStationWitnesses, () => <dynamic>[]),
                "flatMap",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $station = arg(argv, 0);
                    dynamic $at = invoke(dateFn, "parse", <dynamic>[get($station, "at")]);
                    dynamic $before = maybeInvoke(maybeGet($verifiedEpisode, "exact"), "findLast", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $pass = arg(argv, 0);
                        return relation(get($pass, "at"), "<", $at);
                      },
                    ]);
                    dynamic $after = maybeInvoke(maybeGet($verifiedEpisode, "exact"), "find", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $pass = arg(argv, 0);
                        return relation($at, "<", get($pass, "at"));
                      },
                    ]);
                    dynamic $separation = callFn(v104_leo_jupiter_luminaries_arc, <dynamic>[
                      get(callFn(v67_leo_source_context_readLeoMovingPosition, <dynamic>["Jupiter", $at]), "longitude"),
                      get($luminary, "longitude"),
                    ]);
                    if (((((((!truth($before) || !truth($after)) ||
                                        truth((get($before, "direction") == get($station, "directionAfter")))) ||
                                    truth((get($after, "direction") != get($station, "directionAfter")))) ||
                                truth(
                                  relation(
                                    $separation,
                                    ">",
                                    get(v104_leo_jupiter_luminaries_leoJupiterLuminaryPolicy, "stationOrb"),
                                  ),
                                )) ||
                            !truth(callFn($isExactPass, <dynamic>[get($before, "at")]))) ||
                        !truth(callFn($isExactPass, <dynamic>[get($after, "at")])))) {
                      return <dynamic>[];
                    }
                    return <dynamic>[
                      <String, dynamic>{
                        "start": $at,
                        "end": invoke(mathClass, "min", <dynamic>[plus($at, 1000), $end]),
                        "at": get($station, "at"),
                        "directionAfter": get($station, "directionAfter"),
                        "separation": $separation,
                        "before": invoke(construct(dateFn, <dynamic>[get($before, "at")]), "toISOString", <dynamic>[]),
                        "after": invoke(construct(dateFn, <dynamic>[get($after, "at")]), "toISOString", <dynamic>[]),
                        "hasReceivedNatalAspect": $hasReceivedNatalAspect,
                        "hasNatalJupiterAspect": $hasNatalJupiterAspect,
                      },
                    ];
                    return absent;
                  },
                ],
              );
              return <String, dynamic>{"verifiedPasses": $verifiedPasses, "verifiedStations": $verifiedStations};
              return absent;
            }, <dynamic>[])
          : <String, dynamic>{"verifiedPasses": <dynamic>[], "verifiedStations": <dynamic>[]});
      dynamic $verifiedPasses = get(temp9, "verifiedPasses");
      dynamic $verifiedStations = get(temp9, "verifiedStations");
      return <dynamic>[
        <String, dynamic>{
          "start": $start,
          "end": $end,
          "parentSignalId": get($fact, "parentSignalId"),
          "subjectIds": get($fact, "subjectIds"),
          "verifiedPasses": $verifiedPasses,
          "verifiedStations": $verifiedStations,
          "sourceFactIds": <dynamic>[
            ...valuesOf(
              construct(setFn, <dynamic>[
                invoke(
                  <dynamic>[
                    $fact,
                    ...valuesOf($exact),
                    ...valuesOf(
                      invoke($overlaps, "map", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return get($row, "fact");
                        },
                      ]),
                    ),
                  ],
                  "flatMap",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return get($row, "sourceFactIds");
                    },
                  ],
                ),
              ]),
            ),
          ],
          "payload": <String, dynamic>{
            "profile": get(v104_leo_jupiter_luminaries_leoJupiterLuminaryPolicy, "profile"),
            "zodiac": "tropical",
            "birthVerified": true,
            "natalAspectProfile": get(v104_leo_jupiter_luminaries_leoJupiterLuminaryPolicy, "natalAspectOrb"),
            "birthAt": invoke(construct(dateFn, <dynamic>[get($natal, "birthAt")]), "toISOString", <dynamic>[]),
            "clockSource": get($natal, "clockSource"),
            "positions": get($natal, "positions"),
            ...fields($luminaryDetails),
            "transitBody": "Jupiter",
            "transitConjunction": true,
            "productOrb": get($p, "allowedOrb"),
            "episodeStart": invoke(construct(dateFn, <dynamic>[$episodeStart]), "toISOString", <dynamic>[]),
            "enters": (get($p, "enters") == true),
            "exits": (get($p, "exits") == true),
            "exactPasses": $exactPasses,
            "exactPassDeclinations": $exactPassDeclinations,
            "hasExactInWindow": relation(get($exactPasses, "length"), ">", 0),
            "nativePassage": $nativePassage,
            "natalLuminaryStationWitnesses": $natalLuminaryStationWitnesses,
            "linkedTransitFactId": get($fact, "factId"),
            "repeatingDirections": invoke($overlaps, "map", <dynamic>[
              (dynamic self, List argv) {
                final temp10 = arg(argv, 0);
                dynamic $_fact = get(temp10, "fact");
                dynamic $direction = omit(temp10, ["fact"]);
                return $direction;
              },
            ]),
            "directionsAtExactPasses": $directionsAtExactPasses,
            "natalAspectOrbVerified": true,
            "sourceMonthDurationVerified": false,
            "directionsVerified": false,
          },
        },
      ];
      return absent;
    },
  ]);
  return absent;
}
