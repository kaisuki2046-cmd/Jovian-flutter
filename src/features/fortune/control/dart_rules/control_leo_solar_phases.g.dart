// GENERATED from src/features/fortune/control/leo-solar-phases.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v116_leo_solar_phases_day = 86400000;
dynamic v116_leo_solar_phases_leoSolarPhasePolicy = <String, dynamic>{
  "profile": "leo-1906-solar-birthday-phases-v1",
  "yearBoundary": "progression-birthday",
  "zodiac": "tropical",
  "coordinate": "ecliptic_longitude",
};
dynamic v116_leo_solar_phases_leoSolarLunarPhasePolicy = "leo-1906-solar-lunar-phases-v1";
dynamic v116_leo_solar_phases_lunarConditionRules = construct(mapFn, <dynamic>[
  <dynamic>[
    <dynamic>[
      "Jupiter:conjunction",
      <String, dynamic>{"favourable": "favourable-context"},
    ],
    <dynamic>[
      "Jupiter:semisextile",
      <String, dynamic>{"favourable": "strengthened"},
    ],
    <dynamic>[
      "Jupiter:sesquiquadrate",
      <String, dynamic>{"adverse": "strengthened"},
    ],
    <dynamic>[
      "Mars:semisquare",
      <String, dynamic>{"favourable": "favourable-context", "adverse": "adverse-context"},
    ],
    <dynamic>[
      "Moon:semisextile",
      <String, dynamic>{"favourable": "strengthened"},
    ],
    <dynamic>[
      "Moon:trine",
      <String, dynamic>{"favourable": "strengthened"},
    ],
    <dynamic>[
      "Neptune:trine",
      <String, dynamic>{"reviewOtherDirections": "nature"},
    ],
    <dynamic>[
      "Saturn:semisextile",
      <String, dynamic>{"favourable": "strengthened", "reviewOtherDirections": "presence"},
    ],
    <dynamic>[
      "Saturn:semisquare",
      <String, dynamic>{"adverseTarget": "Saturn"},
    ],
    <dynamic>[
      "Saturn:quincunx",
      <String, dynamic>{"reviewSaturnFamilyContext": true},
    ],
    <dynamic>[
      "Saturn:opposition",
      <String, dynamic>{"adverse": "strengthened", "reviewSaturnFamilyContext": true},
    ],
    <dynamic>[
      "Uranus:semisextile",
      <String, dynamic>{"favourable": "strengthened"},
    ],
    <dynamic>[
      "Uranus:sesquiquadrate",
      <String, dynamic>{"favourable": "moderated", "adverse": "strengthened"},
    ],
  ],
]);
dynamic v116_leo_solar_phases_saturnLunarFamilyAspects = construct(setFn, <dynamic>[
  <dynamic>["conjunction", "square", "sesquiquadrate", "opposition"],
]);
dynamic v116_leo_solar_phases_saturnLunarSteadinessAspects = construct(setFn, <dynamic>[
  <dynamic>["sextile", "trine"],
]);
dynamic v116_leo_solar_phases_saturnLunarWeakSteadinessAspects = construct(setFn, <dynamic>[
  <dynamic>["semisextile", "quincunx"],
]);
dynamic v116_leo_solar_phases_phaseOffsets = <dynamic>[
  <dynamic>[(-1), "applying-year"],
  <dynamic>[0, "formation-year"],
  <dynamic>[1, "separating-year"],
];
dynamic v116_leo_solar_phases_bridgeTargets = <dynamic>["Jupiter", "Saturn", "Uranus", "Neptune"];
dynamic v116_leo_solar_phases_signedArc = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return (remainder(plus(remainder(plus($value, 180), 360), 360), 360) - 180);
};
dynamic v116_leo_solar_phases_findCrossing(dynamic self, List argv) {
  dynamic $errorAt = arg(argv, 0);
  dynamic $middle = arg(argv, 1);
  dynamic $birthAt = arg(argv, 2);
  dynamic $direction = arg(argv, 3);
  dynamic $previousAt = $middle;
  dynamic $previous = callFn($errorAt, <dynamic>[$middle]);
  {
    dynamic $days = 1;
    for (; truth(relation($days, "<=", 366)); ($days++)) {
      dynamic $at = invoke(mathClass, "max", <dynamic>[
        $birthAt,
        plus($middle, (($direction * $days) * v116_leo_solar_phases_day)),
      ]);
      dynamic $error = callFn($errorAt, <dynamic>[$at]);
      if (truth(relation(($direction * ($error - $previous)), "<=", 0))) {
        return absent;
      }
      if (truth(relation(($direction * $error), ">=", 0))) {
        dynamic $start = invoke(mathClass, "min", <dynamic>[$previousAt, $at]);
        dynamic $end = invoke(mathClass, "max", <dynamic>[$previousAt, $at]);
        while (truth(relation(($end - $start), ">", 1))) {
          dynamic $point = invoke(mathClass, "round", <dynamic>[(plus($start, $end) / 2)]);
          if (truth(relation(callFn($errorAt, <dynamic>[$point]), "<", 0))) {
            ($start = $point);
          } else {
            ($end = $point);
          }
        }
        return $end;
      }
      if (truth(($at == $birthAt))) {
        return absent;
      }
      ($previousAt = $at);
      ($previous = $error);
    }
  }
  return absent;
}

dynamic v116_leo_solar_phases_buildLeoSolarPhases(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $birthAt = arg(argv, 1);
  dynamic $natal = arg(argv, 2);
  dynamic $yearIndex = (dynamic self, List argv) {
    dynamic $at = arg(argv, 0);
    return invoke(mathClass, "floor", <dynamic>[
      ((callFn(v26_western_progressions_progressionEpoch, <dynamic>[$birthAt, $at]) - $birthAt) /
          v116_leo_solar_phases_day),
    ]);
  };
  dynamic $yearStart = (dynamic self, List argv) {
    dynamic $index = arg(argv, 0);
    return invoke(mathClass, "round", <dynamic>[
      callFn(v26_western_progressions_progressionRealTime, <dynamic>[
        $birthAt,
        plus($birthAt, ($index * v116_leo_solar_phases_day)),
      ]),
    ]);
  };
  dynamic $firstYear = callFn($yearIndex, <dynamic>[get($window, "start")]);
  dynamic $lastYear = callFn($yearIndex, <dynamic>[(get($window, "end") - 1)]);
  dynamic $search = <String, dynamic>{
    "start": callFn($yearStart, <dynamic>[
      invoke(mathClass, "max", <dynamic>[($firstYear - 1), 0]),
    ]),
    "end": callFn($yearStart, <dynamic>[plus($lastYear, 2)]),
  };
  dynamic $longitudes = construct(mapFn, <dynamic>[]);
  dynamic $longitudeAtEpoch = (dynamic self, List argv) {
    dynamic $body = arg(argv, 0);
    dynamic $epoch = arg(argv, 1);
    dynamic $positions = invoke($longitudes, "get", <dynamic>[$epoch]);
    if (!truth($positions)) {
      ($positions = construct(mapFn, <dynamic>[]));
      invoke($longitudes, "set", <dynamic>[$epoch, $positions]);
    }
    dynamic $value = invoke($positions, "get", <dynamic>[$body]);
    if (truth(($value == absent))) {
      ($value = get(callFn(v67_leo_source_context_readLeoMovingPosition, <dynamic>[$body, $epoch]), "longitude"));
      invoke($positions, "set", <dynamic>[$body, $value]);
    }
    return $value;
    return absent;
  };
  dynamic $longitude = (dynamic self, List argv) {
    dynamic $body = arg(argv, 0);
    dynamic $at = arg(argv, 1);
    return callFn($longitudeAtEpoch, <dynamic>[
      $body,
      invoke(mathClass, "round", <dynamic>[
        callFn(v26_western_progressions_progressionEpoch, <dynamic>[
          $birthAt,
          invoke(mathClass, "max", <dynamic>[$at, $birthAt]),
        ]),
      ]),
    ]);
  };
  dynamic $middle = invoke(mathClass, "round", <dynamic>[
    callFn(v26_western_progressions_progressionEpoch, <dynamic>[
      $birthAt,
      (plus(get($window, "start"), get($window, "end")) / 2),
    ]),
  ]);
  dynamic $observations = <dynamic>[];
  for (final loop1 in valuesOf($natal)) {
    dynamic $target = loop1;
    {
      if (truth((get($target, "body") == "Sun"))) {
        continue;
      }
      for (final loop2 in valuesOf(<dynamic>["natal", "progressed"])) {
        dynamic $targetKind = loop2;
        {
          dynamic $delta = (dynamic self, List argv) {
            dynamic $at = arg(argv, 0);
            return (callFn($longitude, <dynamic>["Sun", $at]) -
                (truth(($targetKind == "natal"))
                    ? get($target, "longitude")
                    : callFn($longitude, <dynamic>[get($target, "body"), $at])));
          };
          for (final loop3 in valuesOf(
            callFn(v26_western_progressions_scanProgressionLongitudePair, <dynamic>[$search, $delta, 0]),
          )) {
            final temp4 = loop3;
            dynamic $aspectType = get(temp4, "aspectType");
            dynamic $exactTimes = get(temp4, "exactTimes");
            {
              for (final loop5 in valuesOf($exactTimes)) {
                dynamic $formationAt = loop5;
                {
                  dynamic $formationYear = callFn($yearIndex, <dynamic>[$formationAt]);
                  for (final loop6 in valuesOf(v116_leo_solar_phases_phaseOffsets)) {
                    final temp7 = valuesOf(loop6).toList();
                    dynamic $offset = arg(temp7, 0);
                    dynamic $phase = arg(temp7, 1);
                    {
                      dynamic $age = plus($formationYear, $offset);
                      if ((truth(relation($age, "<", $firstYear)) || truth(relation($age, ">", $lastYear)))) {
                        continue;
                      }
                      dynamic $phaseStart = callFn($yearStart, <dynamic>[$age]);
                      dynamic $phaseEnd = callFn($yearStart, <dynamic>[plus($age, 1)]);
                      dynamic $start = invoke(mathClass, "max", <dynamic>[get($window, "start"), $phaseStart]);
                      dynamic $end = invoke(mathClass, "min", <dynamic>[get($window, "end"), $phaseEnd]);
                      if (truth(relation($start, "<", $end))) {
                        invoke($observations, "push", <dynamic>[
                          <String, dynamic>{
                            "start": $start,
                            "end": $end,
                            "phaseStart": $phaseStart,
                            "phaseEnd": $phaseEnd,
                            "formationAt": $formationAt,
                            "phase": $phase,
                            "natalTargetId": get($target, "body"),
                            "targetKind": $targetKind,
                            "aspectType": $aspectType,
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
      }
      dynamic $bridgeAspects =
          (truth(invoke(v116_leo_solar_phases_bridgeTargets, "includes", <dynamic>[get($target, "body")]))
          ? v26_western_progressions_progressedAspects
          : (truth((get($target, "body") == "Mars"))
                ? invoke(v26_western_progressions_progressedAspects, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $aspect = arg(argv, 0);
                      return (get($aspect, "type") == "quincunx");
                    },
                  ])
                : <dynamic>[]));
      for (final loop8 in valuesOf($bridgeAspects)) {
        final temp9 = loop8;
        dynamic $aspectType = get(temp9, "type");
        dynamic $angle = get(temp9, "angle");
        {
          dynamic $offsets = ((truth(($angle == 0)) || truth(($angle == 180)))
              ? <dynamic>[$angle]
              : <dynamic>[$angle, (-$angle)]);
          for (final loop10 in valuesOf($offsets)) {
            dynamic $offset = loop10;
            {
              dynamic $natalError = (dynamic self, List argv) {
                dynamic $at = arg(argv, 0);
                return callFn(v116_leo_solar_phases_signedArc, <dynamic>[
                  ((callFn($longitudeAtEpoch, <dynamic>["Sun", $at]) - get($target, "longitude")) - $offset),
                ]);
              };
              dynamic $progressedError = (dynamic self, List argv) {
                dynamic $at = arg(argv, 0);
                return callFn(v116_leo_solar_phases_signedArc, <dynamic>[
                  ((callFn($longitudeAtEpoch, <dynamic>["Sun", $at]) -
                          callFn($longitudeAtEpoch, <dynamic>[get($target, "body"), $at])) -
                      $offset),
                ]);
              };
              dynamic $passed = callFn($natalError, <dynamic>[$middle]);
              dynamic $approaching = callFn($progressedError, <dynamic>[$middle]);
              if (((truth(relation($passed, "<=", 0)) || truth(relation($approaching, ">=", 0))) ||
                  truth(relation(($passed - $approaching), ">=", 180)))) {
                continue;
              }
              dynamic $natalEpoch = callFn(v116_leo_solar_phases_findCrossing, <dynamic>[
                $natalError,
                $middle,
                $birthAt,
                (-1),
              ]);
              dynamic $progressedEpoch = callFn(v116_leo_solar_phases_findCrossing, <dynamic>[
                $progressedError,
                $middle,
                $birthAt,
                1,
              ]);
              if ((truth(($natalEpoch == absent)) || truth(($progressedEpoch == absent)))) {
                continue;
              }
              dynamic $natalFormationAt = invoke(mathClass, "round", <dynamic>[
                callFn(v26_western_progressions_progressionRealTime, <dynamic>[$birthAt, $natalEpoch]),
              ]);
              dynamic $formationAt = invoke(mathClass, "round", <dynamic>[
                callFn(v26_western_progressions_progressionRealTime, <dynamic>[$birthAt, $progressedEpoch]),
              ]);
              dynamic $phaseStart = callFn($yearStart, <dynamic>[
                plus(callFn($yearIndex, <dynamic>[$natalFormationAt]), 2),
              ]);
              dynamic $phaseEnd = callFn($yearStart, <dynamic>[
                (callFn($yearIndex, <dynamic>[$formationAt]) - 1),
              ]);
              dynamic $start = invoke(mathClass, "max", <dynamic>[get($window, "start"), $phaseStart]);
              dynamic $end = invoke(mathClass, "min", <dynamic>[get($window, "end"), $phaseEnd]);
              if (truth(relation($start, "<", $end))) {
                invoke($observations, "push", <dynamic>[
                  <String, dynamic>{
                    "start": $start,
                    "end": $end,
                    "phaseStart": $phaseStart,
                    "phaseEnd": $phaseEnd,
                    "formationAt": $formationAt,
                    "natalFormationAt": $natalFormationAt,
                    "phase": "natal-to-progressed",
                    "natalTargetId": get($target, "body"),
                    "targetKind": "progressed",
                    "aspectType": $aspectType,
                  },
                ]);
              }
            }
          }
        }
      }
    }
  }
  return $observations;
  return absent;
}

dynamic v116_leo_solar_phases_buildLeoSolarLunarPhases(dynamic self, List argv) {
  dynamic $phases = arg(argv, 0);
  dynamic $bands = arg(argv, 1);
  dynamic $lunarHouses = arg(argv, 2);
  dynamic $lunarBands = invoke($bands, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $band = arg(argv, 0);
      return (get($band, "progressedBody") == "Moon");
    },
  ]);
  return invoke($phases, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $phase = arg(argv, 0);
      dynamic $rule = invoke(v116_leo_solar_phases_lunarConditionRules, "get", <dynamic>[
        plus(plus(get($phase, "natalTargetId"), ":"), get($phase, "aspectType")),
      ]);
      if (!truth($rule)) {
        return <dynamic>[];
      }
      dynamic $concurrent = invoke($lunarBands, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $band = arg(argv, 0);
          return both(
            both(
              both(
                (fallback(get($band, "targetKind"), () => "natal") == get($phase, "targetKind")),
                () => relation(get($band, "start"), "<", get($phase, "end")),
              ),
              () => relation(get($phase, "start"), "<", get($band, "end")),
            ),
            () =>
                (!(((truth((get($phase, "targetKind") == "progressed")) &&
                            truth((get($phase, "natalTargetId") == "Moon"))) &&
                        truth((get($band, "natalTargetId") == "Sun"))) &&
                    truth((get($band, "aspectType") == get($phase, "aspectType"))))),
          );
        },
      ]);
      dynamic $saturnLunarLongitudeBands = (truth(get($rule, "reviewSaturnFamilyContext"))
          ? invoke($concurrent, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return both(
                  (get($band, "natalTargetId") == "Saturn"),
                  () => (get($band, "coordinate") == "ecliptic_longitude"),
                );
              },
            ])
          : absent);
      dynamic $saturnFamilyBands = maybeInvoke($saturnLunarLongitudeBands, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $band = arg(argv, 0);
          return invoke(v116_leo_solar_phases_saturnLunarFamilyAspects, "has", <dynamic>[get($band, "aspectType")]);
        },
      ]);
      dynamic $saturnEighthHouseBands =
          ((truth((get($phase, "natalTargetId") == "Saturn")) && truth((get($phase, "aspectType") == "quincunx")))
          ? maybeInvoke($lunarHouses, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $house = arg(argv, 0);
                return both(
                  both(
                    both((get($house, "house") == 8), () => (get($house, "targetKind") == get($phase, "targetKind"))),
                    () => relation(get($house, "start"), "<", get($phase, "end")),
                  ),
                  () => relation(get($phase, "start"), "<", get($house, "end")),
                );
              },
            ])
          : absent);
      dynamic $saturnSteadinessBands = (truth((get($phase, "aspectType") == "quincunx"))
          ? maybeInvoke($saturnLunarLongitudeBands, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return invoke(v116_leo_solar_phases_saturnLunarSteadinessAspects, "has", <dynamic>[
                  get($band, "aspectType"),
                ]);
              },
            ])
          : absent);
      dynamic $saturnWeakSteadinessBands = (truth((get($phase, "aspectType") == "quincunx"))
          ? maybeInvoke($saturnLunarLongitudeBands, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return invoke(v116_leo_solar_phases_saturnLunarWeakSteadinessAspects, "has", <dynamic>[
                  get($band, "aspectType"),
                ]);
              },
            ])
          : absent);
      dynamic $saturnPointEdges = (truth((get($phase, "aspectType") == "quincunx"))
          ? invoke(
              <dynamic>[
                ...valuesOf(fallback($saturnFamilyBands, () => <dynamic>[])),
                ...valuesOf(fallback($saturnSteadinessBands, () => <dynamic>[])),
                ...valuesOf(fallback($saturnWeakSteadinessBands, () => <dynamic>[])),
              ],
              "flatMap",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $band = arg(argv, 0);
                  dynamic $start = invoke(mathClass, "max", <dynamic>[get($phase, "start"), get($band, "start")]);
                  dynamic $end = invoke(mathClass, "min", <dynamic>[get($phase, "end"), get($band, "end")]);
                  return invoke(
                    invoke(get($band, "exactTimes"), "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $at = arg(argv, 0);
                        return both(relation($start, "<=", $at), () => relation($at, "<", $end));
                      },
                    ]),
                    "flatMap",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $at = arg(argv, 0);
                        return <dynamic>[
                          $at,
                          invoke(mathClass, "min", <dynamic>[plus($at, 1000), $end]),
                        ];
                      },
                    ],
                  );
                  return absent;
                },
              ],
            )
          : absent);
      dynamic $saturnFamilyParallelBands =
          ((truth((get($phase, "natalTargetId") == "Saturn")) && truth((get($phase, "aspectType") == "quincunx")))
          ? invoke($concurrent, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return both(
                  both(
                    both((get($band, "natalTargetId") == "Saturn"), () => (get($band, "aspectType") == "parallel")),
                    () => (get($band, "coordinate") == "equatorial_declination_of_date"),
                  ),
                  () => (get($band, "allowedOrb") == get(v67_leo_source_context_leoSourcePolicy, "parallelOrb")),
                );
              },
            ])
          : absent);
      dynamic $reviewsNeptuneTrineSupport = both(
        (get($phase, "natalTargetId") == "Neptune"),
        () => (get($phase, "aspectType") == "trine"),
      );
      dynamic $neptuneTrineVenusMarsOppositions = (truth($reviewsNeptuneTrineSupport)
          ? invoke($bands, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return both(
                  both(
                    both(
                      both(
                        both(
                          both(
                            (fallback(get($band, "targetKind"), () => "natal") == "natal"),
                            () => (get($band, "progressedBody") == "Venus"),
                          ),
                          () => (get($band, "natalTargetId") == "Mars"),
                        ),
                        () => (get($band, "aspectType") == "opposition"),
                      ),
                      () => (get($band, "coordinate") == "ecliptic_longitude"),
                    ),
                    () => relation(get($band, "start"), "<", get($phase, "end")),
                  ),
                  () => relation(get($phase, "start"), "<", get($band, "end")),
                );
              },
            ])
          : absent);
      dynamic $neptuneLunarSupportPasses = (truth($reviewsNeptuneTrineSupport)
          ? invoke($concurrent, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                if (((truth((get($band, "natalTargetId") != "Neptune")) ||
                        truth((get($band, "coordinate") != "ecliptic_longitude"))) ||
                    (truth((get($band, "aspectType") != "sextile")) && truth((get($band, "aspectType") != "trine"))))) {
                  return <dynamic>[];
                }
                return invoke(
                  invoke(get($band, "exactTimes"), "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $at = arg(argv, 0);
                      return both(
                        relation(
                          invoke(mathClass, "max", <dynamic>[get($phase, "start"), get($band, "start")]),
                          "<=",
                          $at,
                        ),
                        () => relation(
                          $at,
                          "<",
                          invoke(mathClass, "min", <dynamic>[get($phase, "end"), get($band, "end")]),
                        ),
                      );
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $at = arg(argv, 0);
                      return <String, dynamic>{
                        "start": $at,
                        "end": invoke(mathClass, "min", <dynamic>[
                          plus($at, 1000),
                          get($phase, "end"),
                          get($band, "end"),
                        ]),
                        "aspectType": get($band, "aspectType"),
                      };
                    },
                  ],
                );
                return absent;
              },
            ])
          : absent);
      dynamic $otherDirections = (truth(get($rule, "reviewOtherDirections"))
          ? invoke($bands, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return both(
                  (get($band, "progressedBody") != "Moon"),
                  () => callFn(v71_leo_direction_support_isConcurrentLeoDirection, <dynamic>[
                    <String, dynamic>{...fields($phase), "progressedBody": "Sun"},
                    $band,
                  ]),
                );
              },
            ])
          : <dynamic>[]);
      dynamic $classified = (truth((get($rule, "reviewOtherDirections") == "nature"))
          ? callFn(v71_leo_direction_support_classifyLeoDirections, <dynamic>[$otherDirections])
          : absent);
      dynamic $oppositeLayerBands = (truth($reviewsNeptuneTrineSupport)
          ? invoke($bands, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return both(
                  both(
                    (fallback(get($band, "targetKind"), () => "natal") != get($phase, "targetKind")),
                    () => relation(get($band, "start"), "<", get($phase, "end")),
                  ),
                  () => relation(get($phase, "start"), "<", get($band, "end")),
                );
              },
            ])
          : absent);
      dynamic $otherLayer = both(
        $oppositeLayerBands,
        () => callFn(v71_leo_direction_support_classifyLeoDirections, <dynamic>[
          invoke($oppositeLayerBands, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $band = arg(argv, 0);
              return (get($band, "progressedBody") != "Moon");
            },
          ]),
        ]),
      );
      dynamic $reviewedOppositeLayer = construct(mapFn, <dynamic>[
        maybeInvoke($otherLayer, "map", <dynamic>[
          (dynamic self, List argv) {
            final temp11 = arg(argv, 0);
            dynamic $band = get(temp11, "band");
            dynamic $nature = get(temp11, "nature");
            return <dynamic>[$band, $nature];
          },
        ]),
      ]);
      dynamic $oppositeLayerNatures = maybeInvoke($oppositeLayerBands, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $band = arg(argv, 0);
          return <String, dynamic>{
            "band": $band,
            "nature": (truth((get($band, "progressedBody") == "Moon"))
                ? callFn(v70_leo_lunar_conditions_leoLunarNature, <dynamic>[$band])
                : invoke($reviewedOppositeLayer, "get", <dynamic>[$band])),
          };
        },
      ]);
      dynamic $neptuneTrineOppositeAdverseBands = maybeInvoke(
        maybeInvoke($oppositeLayerNatures, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "nature") == "adverse");
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get($row, "band");
          },
        ],
      );
      dynamic $neptuneTrineOppositeUnreviewedBands = maybeInvoke(
        maybeInvoke($oppositeLayerNatures, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return either((get($row, "nature") == absent), () => (get($row, "nature") == "conditional"));
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get($row, "band");
          },
        ],
      );
      dynamic $crossLayerSolarPasses = both(
        $otherLayer,
        () => invoke($otherLayer, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp12 = arg(argv, 0);
            dynamic $band = get(temp12, "band");
            dynamic $contact = omit(temp12, ["band"]);
            if (((truth((get($contact, "body") != "Sun")) || truth((get($contact, "passage") != "p228"))) ||
                truth((get($band, "coordinate") != "ecliptic_longitude")))) {
              return <dynamic>[];
            }
            return invoke(
              invoke(
                invoke(get($band, "exactTimes"), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $at = arg(argv, 0);
                    return both(
                      relation(
                        invoke(mathClass, "max", <dynamic>[get($phase, "start"), get($band, "start")]),
                        "<=",
                        $at,
                      ),
                      () => relation(
                        $at,
                        "<",
                        invoke(mathClass, "min", <dynamic>[get($phase, "end"), get($band, "end")]),
                      ),
                    );
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $start = arg(argv, 0);
                    return <String, dynamic>{
                      "start": $start,
                      "end": invoke(mathClass, "min", <dynamic>[
                        plus($start, 1000),
                        get($phase, "end"),
                        get($band, "end"),
                      ]),
                      "contact": $contact,
                    };
                  },
                ],
              ),
              "filter",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $pass = arg(argv, 0);
                  return (!truth(
                    invoke($otherLayer, "some", <dynamic>[
                      (dynamic self, List argv) {
                        final temp14 = arg(argv, 0);
                        dynamic $contrary = get(temp14, "band");
                        dynamic $nature = get(temp14, "nature");
                        return both(
                          both(($nature == "adverse"), () => relation(get($contrary, "start"), "<", get($pass, "end"))),
                          () => relation(get($pass, "start"), "<", get($contrary, "end")),
                        );
                      },
                    ]),
                  ));
                },
              ],
            );
            return absent;
          },
        ]),
      );
      dynamic $edges = invoke(
        <dynamic>[
          ...valuesOf(
            construct(setFn, <dynamic>[
              <dynamic>[
                get($phase, "start"),
                get($phase, "end"),
                ...valuesOf(
                  invoke(
                    <dynamic>[
                      ...valuesOf($concurrent),
                      ...valuesOf($otherDirections),
                      ...valuesOf(fallback($neptuneTrineVenusMarsOppositions, () => <dynamic>[])),
                      ...valuesOf(fallback($neptuneTrineOppositeAdverseBands, () => <dynamic>[])),
                      ...valuesOf(fallback($neptuneTrineOppositeUnreviewedBands, () => <dynamic>[])),
                    ],
                    "flatMap",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $band = arg(argv, 0);
                        return <dynamic>[
                          invoke(mathClass, "max", <dynamic>[get($phase, "start"), get($band, "start")]),
                          invoke(mathClass, "min", <dynamic>[get($phase, "end"), get($band, "end")]),
                        ];
                      },
                    ],
                  ),
                ),
                ...valuesOf(fallback($saturnPointEdges, () => <dynamic>[])),
                ...valuesOf(
                  invoke(fallback($neptuneLunarSupportPasses, () => <dynamic>[]), "flatMap", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $pass = arg(argv, 0);
                      return <dynamic>[get($pass, "start"), get($pass, "end")];
                    },
                  ]),
                ),
                ...valuesOf(
                  invoke(fallback($crossLayerSolarPasses, () => <dynamic>[]), "flatMap", <dynamic>[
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
            dynamic $first = arg(argv, 0);
            dynamic $second = arg(argv, 1);
            return ($first - $second);
          },
        ],
      );
      return invoke(invoke($edges, "slice", <dynamic>[0, (-1)]), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $start = arg(argv, 0);
          dynamic $index = arg(argv, 1);
          dynamic $end = get($edges, keyOf(plus($index, 1)));
          dynamic $contacts = invoke(
            invoke($concurrent, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return both(relation(get($band, "start"), "<=", $start), () => relation($end, "<=", get($band, "end")));
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return <String, dynamic>{
                  "target": get($band, "natalTargetId"),
                  "aspectType": get($band, "aspectType"),
                  "nature": callFn(v70_leo_lunar_conditions_leoLunarNature, <dynamic>[$band]),
                };
              },
            ],
          );
          dynamic $targets = (dynamic self, List argv) {
            dynamic $nature = arg(argv, 0);
            return <dynamic>[
              ...valuesOf(
                construct(setFn, <dynamic>[
                  invoke(
                    invoke($contacts, "filter", <dynamic>[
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
          dynamic $sameLayerLunarState = callFn(v70_leo_lunar_conditions_summarizeLeoLunarNatures, <dynamic>[
            invoke($contacts, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $contact = arg(argv, 0);
                return get($contact, "nature");
              },
            ]),
          ]);
          dynamic $lunarFavourableTargets = callFn($targets, <dynamic>["favourable"]);
          dynamic $lunarAdverseTargets = callFn($targets, <dynamic>["adverse"]);
          dynamic $active = invoke($otherDirections, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $band = arg(argv, 0);
              return both(relation(get($band, "start"), "<=", $start), () => relation($end, "<=", get($band, "end")));
            },
          ]);
          dynamic $activeClassified = maybeInvoke($classified, "filter", <dynamic>[
            (dynamic self, List argv) {
              final temp15 = arg(argv, 0);
              dynamic $band = get(temp15, "band");
              return both(relation(get($band, "start"), "<=", $start), () => relation($end, "<=", get($band, "end")));
            },
          ]);
          dynamic $supportingDirections = maybeInvoke($activeClassified, "map", <dynamic>[
            (dynamic self, List argv) {
              final temp16 = arg(argv, 0);
              dynamic $_band = get(temp16, "band");
              dynamic $direction = omit(temp16, ["band"]);
              return $direction;
            },
          ]);
          dynamic $directionSupportState = both(
            $supportingDirections,
            () => callFn(v71_leo_direction_support_summarizeLeoDirectionNatures, <dynamic>[
              invoke($supportingDirections, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return get($row, "nature");
                },
              ]),
            ]),
          );
          dynamic $hasUnreviewedOtherDirection = both(
            $activeClassified,
            () => relation(get($activeClassified, "length"), "<", get($active, "length")),
          );
          dynamic $lunarQualification =
              ((truth(get($rule, "adverseTarget")) &&
                  truth(invoke($lunarAdverseTargets, "includes", <dynamic>[get($rule, "adverseTarget")])))
              ? "strengthened"
              : (truth(($sameLayerLunarState == "all_favourable"))
                    ? get($rule, "favourable")
                    : (truth(($sameLayerLunarState == "all_adverse")) ? get($rule, "adverse") : absent)));
          dynamic $saturnLunarExactContacts = (dynamic self, List argv) {
            dynamic $availableBands = arg(argv, 0);
            return maybeInvoke($availableBands, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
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
                        "target": "Saturn",
                        "aspectType": get($band, "aspectType"),
                        "exactAt": invoke(construct(dateFn, <dynamic>[$at]), "toISOString", <dynamic>[]),
                      };
                    },
                  ],
                );
              },
            ]);
          };
          dynamic $saturnLunarFamilyContextContacts = callFn($saturnLunarExactContacts, <dynamic>[$saturnFamilyBands]);
          dynamic $hasExactSaturnLunarEighthHouseContext = both(
            $saturnEighthHouseBands,
            () => maybeInvoke($saturnLunarFamilyContextContacts, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $contact = arg(argv, 0);
                dynamic $at = invoke(dateFn, "parse", <dynamic>[get($contact, "exactAt")]);
                return invoke($saturnEighthHouseBands, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $house = arg(argv, 0);
                    return both(
                      relation(get($house, "start"), "<=", $at),
                      () => relation($at, "<", get($house, "end")),
                    );
                  },
                ]);
                return absent;
              },
            ]),
          );
          dynamic $saturnLunarSteadinessContacts = callFn($saturnLunarExactContacts, <dynamic>[$saturnSteadinessBands]);
          dynamic $saturnLunarWeakSteadinessContacts = callFn($saturnLunarExactContacts, <dynamic>[
            $saturnWeakSteadinessBands,
          ]);
          dynamic $hasSaturnLunarFamilyParallelContext = maybeInvoke($saturnFamilyParallelBands, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $band = arg(argv, 0);
              return both(relation(get($band, "start"), "<=", $start), () => relation($end, "<=", get($band, "end")));
            },
          ]);
          dynamic $saturnLunarFamilyParallelContact = (truth($hasSaturnLunarFamilyParallelContext)
              ? <String, dynamic>{
                  "target": "Saturn",
                  "targetKind": get($phase, "targetKind"),
                  "aspectType": "parallel",
                  "allowedOrb": get(v67_leo_source_context_leoSourcePolicy, "parallelOrb"),
                  "coordinate": "equatorial_declination_of_date",
                }
              : absent);
          dynamic $neptuneTrineLunarSupportContacts = maybeInvoke(
            maybeInvoke($neptuneLunarSupportPasses, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pass = arg(argv, 0);
                return both(relation(get($pass, "start"), "<=", $start), () => relation($end, "<=", get($pass, "end")));
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $pass = arg(argv, 0);
                return <String, dynamic>{
                  "target": "Neptune",
                  "aspectType": get($pass, "aspectType"),
                  "exactAt": invoke(construct(dateFn, <dynamic>[get($pass, "start")]), "toISOString", <dynamic>[]),
                };
              },
            ],
          );
          dynamic $neptuneTrineCrossLayerSolarContacts = maybeInvoke(
            maybeInvoke($crossLayerSolarPasses, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pass = arg(argv, 0);
                return both(relation(get($pass, "start"), "<=", $start), () => relation($end, "<=", get($pass, "end")));
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $pass = arg(argv, 0);
                return <String, dynamic>{
                  ...fields(get($pass, "contact")),
                  "exactAt": invoke(construct(dateFn, <dynamic>[get($pass, "start")]), "toISOString", <dynamic>[]),
                };
              },
            ],
          );
          dynamic $hasExactNeptuneTrineCrossLayerSolarSupport = both(
            both(
              both($neptuneTrineCrossLayerSolarContacts, () => ($directionSupportState == "none")),
              () => ($hasUnreviewedOtherDirection == false),
            ),
            () => relation(get($neptuneTrineCrossLayerSolarContacts, "length"), ">", 0),
          );
          dynamic $lunarSupport = both(
            both(($directionSupportState == "none"), () => (get($lunarAdverseTargets, "length") == 0)),
            () => maybeGet($neptuneTrineLunarSupportContacts, keyOf(0)),
          );
          dynamic $neptuneTrineSupportType = (truth($reviewsNeptuneTrineSupport)
              ? (truth(($directionSupportState == "favourable"))
                    ? "major"
                    : (truth($lunarSupport)
                          ? (truth((get($lunarSupport, "aspectType") == "sextile")) ? "lunar-sextile" : "lunar-trine")
                          : (truth($hasExactNeptuneTrineCrossLayerSolarSupport) ? "cross-layer-solar" : "none")))
              : absent);
          dynamic $hasAdverseNeptuneTrineMoonContact = (truth($reviewsNeptuneTrineSupport)
              ? relation(get($lunarAdverseTargets, "length"), ">", 0)
              : absent);
          dynamic $hasOppositeLayerNeptuneTrineAdverseContact = maybeInvoke(
            $neptuneTrineOppositeAdverseBands,
            "some",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return both(relation(get($band, "start"), "<=", $start), () => relation($end, "<=", get($band, "end")));
              },
            ],
          );
          dynamic $hasOppositeLayerNeptuneTrineUnreviewedContact = maybeInvoke(
            $neptuneTrineOppositeUnreviewedBands,
            "some",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return both(relation(get($band, "start"), "<=", $start), () => relation($end, "<=", get($band, "end")));
              },
            ],
          );
          dynamic $hasNeptuneTrineVenusMarsOpposition = maybeInvoke(
            $neptuneTrineVenusMarsOppositions,
            "some",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return both(relation(get($band, "start"), "<=", $start), () => relation($end, "<=", get($band, "end")));
              },
            ],
          );
          return <String, dynamic>{
            ...fields($phase),
            "start": $start,
            "end": $end,
            "contacts": $contacts,
            "sameLayerLunarState": $sameLayerLunarState,
            "lunarQualification": $lunarQualification,
            "lunarFavourableTargets": $lunarFavourableTargets,
            "lunarAdverseTargets": $lunarAdverseTargets,
            "saturnLunarFamilyContextContacts": $saturnLunarFamilyContextContacts,
            "saturnLunarFamilyParallelContact": $saturnLunarFamilyParallelContact,
            "hasSaturnLunarFamilyParallelContext": $hasSaturnLunarFamilyParallelContext,
            "hasExactSaturnLunarFamilyContext": both(
              $saturnLunarFamilyContextContacts,
              () => relation(get($saturnLunarFamilyContextContacts, "length"), ">", 0),
            ),
            "hasExactSaturnLunarEighthHouseContext": $hasExactSaturnLunarEighthHouseContext,
            "saturnLunarSteadinessContacts": $saturnLunarSteadinessContacts,
            "hasExactSaturnLunarSteadinessContext": both(
              $saturnLunarSteadinessContacts,
              () => relation(get($saturnLunarSteadinessContacts, "length"), ">", 0),
            ),
            "saturnLunarWeakSteadinessContacts": $saturnLunarWeakSteadinessContacts,
            "hasExactSaturnLunarWeakSteadinessContext": both(
              $saturnLunarWeakSteadinessContacts,
              () => relation(get($saturnLunarWeakSteadinessContacts, "length"), ">", 0),
            ),
            "neptuneTrineSupportType": $neptuneTrineSupportType,
            "neptuneTrineLunarSupportContacts": $neptuneTrineLunarSupportContacts,
            "neptuneTrineCrossLayerSolarContacts": $neptuneTrineCrossLayerSolarContacts,
            "hasExactNeptuneTrineCrossLayerSolarSupport": $hasExactNeptuneTrineCrossLayerSolarSupport,
            "hasAdverseNeptuneTrineMoonContact": $hasAdverseNeptuneTrineMoonContact,
            "hasNeptuneTrineVenusMarsOpposition": $hasNeptuneTrineVenusMarsOpposition,
            "hasOppositeLayerNeptuneTrineAdverseContact": $hasOppositeLayerNeptuneTrineAdverseContact,
            "hasOppositeLayerNeptuneTrineUnreviewedContact": $hasOppositeLayerNeptuneTrineUnreviewedContact,
            "otherDirection": both(
              get($active, keyOf(0)),
              () => callFn(v71_leo_direction_support_describeLeoDirection, <dynamic>[get($active, keyOf(0))]),
            ),
            "supportingDirections": $supportingDirections,
            "directionSupportState": $directionSupportState,
            "hasUnreviewedOtherDirection": $hasUnreviewedOtherDirection,
          };
          return absent;
        },
      ]);
      return absent;
    },
  ]);
  return absent;
}
