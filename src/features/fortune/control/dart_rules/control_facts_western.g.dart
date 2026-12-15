// GENERATED from src/features/fortune/control/facts/western.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v115_western_westernFacts(dynamic self, List argv) {
  dynamic $writer = arg(argv, 0);
  dynamic $time = arg(argv, 1);
  dynamic $reference = arg(argv, 2);
  dynamic $returnLocation = arg(argv, 3);
  final temp1 = $time;
  dynamic $window = get(temp1, "window");
  dynamic $referenceAt = get(temp1, "referenceAt");
  dynamic $chart = maybeGet($reference, "chart");
  dynamic $result = callFn(v24_solar_transits_buildWesternCalculation, <dynamic>[
    $window,
    $referenceAt,
    maybeGet($chart, "western"),
    absent,
    <String, dynamic>{
      "anglesReliable": both(
        (maybeGet($chart, "timeKnown") == true),
        () => (get(get(get($chart, "western"), "rawResult"), "length") == 1),
      ),
      "includeOppositeAxes": false,
    },
  ]);
  for (final loop2 in valuesOf(get($result, "candidates"))) {
    dynamic $candidate = loop2;
    {
      dynamic $raw = invoke($writer, "raw", <dynamic>[
        <String, dynamic>{"natal": get($candidate, "natal"), "targets": get($candidate, "targets")},
      ]);
      for (final loop3 in valuesOf(get($candidate, "targets"))) {
        dynamic $target = loop3;
        {
          invoke($writer, "add", <dynamic>[
            $window,
            <String, dynamic>{
              "scope": "natal",
              "factType": "natal_position",
              "subjectIds": <dynamic>[plus("western:candidate:", get($candidate, "candidateId")), get($target, "id")],
              "normalizedPayload": <String, dynamic>{
                "body": get($target, "id"),
                "longitude": get($target, "longitude"),
                "zodiac": "tropical",
                "houseSystem": (truth(get($result, "anglesReliable")) ? "whole-sign" : absent),
                "natalHouse": (truth(get($result, "anglesReliable"))
                    ? plus(
                        remainder(
                          plus(
                            (invoke(mathClass, "floor", <dynamic>[(get($target, "longitude") / 30)]) -
                                invoke(mathClass, "floor", <dynamic>[
                                  (get(get($candidate, "natal"), "ascendant") / 30),
                                ])),
                            12,
                          ),
                          12,
                        ),
                        1,
                      )
                    : absent),
              },
            },
            $raw,
          ]);
        }
      }
    }
  }
  dynamic $solarReturns = callFn(v86_lilly_returns_buildLillySolarReturnPositions, <dynamic>[
    $window,
    (truth((get($result, "natalStatus") == "ready")) ? $chart : absent),
  ]);
  dynamic $locatedReturn = (truth((get(get($time, "displayWindow"), "periodType") == "year"))
      ? callFn(v86_lilly_returns_buildLillyLocatedReturn, <dynamic>[$window, $chart, $solarReturns, $returnLocation])
      : absent);
  dynamic $seventhReturn = maybeGet($locatedReturn, "seventh");
  dynamic $locatedSource = absent;
  for (final loop4 in valuesOf($solarReturns)) {
    dynamic $item = loop4;
    {
      dynamic $raw = invoke($writer, "raw", <dynamic>[$item]);
      dynamic $located = (maybeGet($locatedReturn, "returnAt") == get($item, "returnAt"));
      if (truth($located)) {
        ($locatedSource = $raw);
      }
      invoke($writer, "add", <dynamic>[
        $item,
        <String, dynamic>{
          "scope": "yearly",
          "factType": "solar_return",
          "subjectIds": <dynamic>["Sun", "solar-return"],
          "normalizedPayload": <String, dynamic>{
            ...fields($item),
            "returnAt": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($item, "returnAt")]),
            "returnEnd": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($item, "returnEnd")]),
            "zodiac": "tropical",
            "returnAngles": (truth($located) ? "regiomontanus_verified" : "unavailable"),
            "traditionalDignities": "unavailable",
            "houseSystem": (truth($located) ? "regiomontanus" : "unavailable"),
            "returnLocalFrame": (truth($located) ? get(v86_lilly_returns_lillyReturnPolicy, "localFrame") : absent),
            "saturnMidheavenApproachStatus": (truth($located)
                ? get($locatedReturn, "saturnMidheavenApproachStatus")
                : absent),
          },
        },
        $raw,
      ]);
      if (truth((maybeGet($seventhReturn, "returnAt") == get($item, "returnAt")))) {
        final temp5 = $seventhReturn;
        dynamic $start = get(temp5, "start");
        dynamic $end = get(temp5, "end");
        dynamic $returnAt = get(temp5, "returnAt");
        dynamic $returnEnd = get(temp5, "returnEnd");
        dynamic $comparison = omit(temp5, ["start", "end", "returnAt", "returnEnd"]);
        invoke($writer, "add", <dynamic>[
          <String, dynamic>{"start": $start, "end": $end},
          <String, dynamic>{
            "scope": "yearly",
            "factType": "lilly_return_seventh_context",
            "subjectIds": <dynamic>["western:candidate:0", "lilly-return-ascendant", "natal-seventh-cusp"],
            "normalizedPayload": <String, dynamic>{
              ...fields($comparison),
              "returnAt": callFn(v19_fact_time_context_isoUtc, <dynamic>[$returnAt]),
              "returnEnd": callFn(v19_fact_time_context_isoUtc, <dynamic>[$returnEnd]),
            },
          },
          $raw,
        ]);
      }
    }
  }
  dynamic $lilly = callFn(v86_lilly_returns_buildLillyReturnContext, <dynamic>[
    $window,
    $chart,
    $solarReturns,
    $locatedReturn,
  ]);
  for (final loop6 in valuesOf(get($lilly, "contexts"))) {
    dynamic $item = loop6;
    {
      dynamic $raw = invoke($writer, "raw", <dynamic>[
        <String, dynamic>{"policy": get($lilly, "policy"), "context": $item},
      ]);
      dynamic $sources = ((truth(get($item, "returnLocalFrame")) && truth($locatedSource))
          ? <dynamic>[$raw, $locatedSource]
          : <dynamic>[$raw]);
      invoke($writer, "add", <dynamic>[
        $item,
        <String, dynamic>{
          "scope": "yearly",
          "factType": "lilly_return_context",
          "subjectIds": <dynamic>["western:candidate:0", "lilly-return", get($item, "pair")],
          "normalizedPayload": <String, dynamic>{
            ...fields($item),
            "birthAt": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($item, "birthAt")]),
            "returnAt": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($item, "returnAt")]),
            "returnEnd": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($item, "returnEnd")]),
          },
        },
        ...valuesOf($sources),
      ]);
    }
  }
  dynamic $premise = (dynamic self, List argv) {
    dynamic $ids = arg(argv, 0);
    return <String, dynamic>{...fields(get(v23_context_factPolicies, "western")), "subjectIds": $ids};
  };
  dynamic $aspectTypes = <String, dynamic>{
    "0": "conjunction",
    "60": "sextile",
    "90": "square",
    "120": "trine",
    "180": "opposition",
  };
  dynamic $checkTransitObservations = both(
    both(
      both((get(get($time, "displayWindow"), "periodType") == "year"), () => (get($result, "natalStatus") == "ready")),
      () => (maybeGet($chart, "timeKnown") == true),
    ),
    () => (get(get($result, "candidates"), "length") == 1),
  );
  for (final loop7 in valuesOf(get($result, "natalContacts"))) {
    dynamic $group = loop7;
    {
      dynamic $ids = <dynamic>[get($group, "planet"), get($group, "target")];
      dynamic $source = invoke($writer, "raw", <dynamic>[$group]);
      for (final loop8 in valuesOf(get($group, "aspects"))) {
        dynamic $aspect = loop8;
        {
          dynamic $identity = invoke(
            <dynamic>[get($group, "planet"), get($group, "target"), get($aspect, "angle"), get($aspect, "offset")],
            "join",
            <dynamic>[":"],
          );
          dynamic $data = <String, dynamic>{
            ...fields(callFn($premise, <dynamic>[$ids])),
            "aspectType": get($aspectTypes, keyOf(get($aspect, "angle"))),
            "exactAngle": get($aspect, "angle"),
            "slowTransit": invoke(v24_solar_transits_slowTransitBodies, "has", <dynamic>[get($group, "planet")]),
            "allowedOrb": get($aspect, "allowedOrb"),
            "natalLongitude": get($group, "natalLongitude"),
            "transitBody": get($group, "planet"),
            "natalTargetId": get($group, "target"),
            "natalTargetType":
                (truth(invoke(<dynamic>["ASC", "MC", "DSC", "IC"], "includes", <dynamic>[get($group, "target")]))
                ? "angle"
                : "planet"),
          };
          if (truth($checkTransitObservations)) {
            for (final loop9 in valuesOf(get($aspect, "exact"))) {
              dynamic $pass = loop9;
              {
                if ((truth(relation(get($pass, "at"), "<", get($window, "start"))) ||
                    truth(relation(get($pass, "at"), ">=", get($window, "end"))))) {
                  continue;
                }
                dynamic $observation = callFn(v96_heindel_source_context_readHeindelTransitObservation, <dynamic>[
                  get($group, "planet"),
                  get($group, "target"),
                  get($data, "aspectType"),
                  get($pass, "direction"),
                ]);
                if (!truth($observation)) {
                  continue;
                }
                invoke($writer, "add", <dynamic>[
                  <String, dynamic>{
                    "start": get($pass, "at"),
                    "end": invoke(mathClass, "min", <dynamic>[plus(get($pass, "at"), 1000), get($window, "end")]),
                  },
                  <String, dynamic>{
                    "scope": "transit",
                    "factType": "heindel_transit_observation",
                    "subjectIds": $ids,
                    "exactInstant": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($pass, "at")]),
                    "timePrecision": "second",
                    "normalizedPayload": <String, dynamic>{
                      "profile": get(v96_heindel_source_context_heindelSourcePolicy, "transitObservationProfile"),
                      "zodiac": "tropical",
                      "transitBody": get($group, "planet"),
                      "natalTargetId": get($group, "target"),
                      "aspectType": get($data, "aspectType"),
                      "transitMotion": get($pass, "direction"),
                      "observation": $observation,
                    },
                  },
                  $source,
                ]);
              }
            }
          }
          dynamic $passes = construct(setFn, <dynamic>[]);
          for (final loop10 in valuesOf(get($aspect, "orbWindows"))) {
            dynamic $band = loop10;
            {
              dynamic $anchor = (truth((get($band, "episodeStart") == absent))
                  ? plus("clipped:", get($band, "start"))
                  : invoke(mathClass, "round", <dynamic>[(get($band, "episodeStart") / 1000)]));
              dynamic $parentSignalId = plus(plus(plus("western:", $identity), ":"), $anchor);
              invoke($writer, "add", <dynamic>[
                $band,
                <String, dynamic>{
                  "scope": "transit",
                  "factType": "aspect_interval",
                  "subjectIds": $ids,
                  "parentSignalId": $parentSignalId,
                  "completeness": (truth((get($band, "episodeStart") == absent)) ? "partial" : "complete"),
                  "normalizedPayload": <String, dynamic>{
                    ...fields($data),
                    ...fields($band),
                    "sampleInstant": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($band, "sampleAt")]),
                    "episodeStartInstant": (truth((get($band, "episodeStart") == absent))
                        ? absent
                        : callFn(v19_fact_time_context_isoUtc, <dynamic>[get($band, "episodeStart")])),
                    "actualAngle": callFn(v115_western_angleDistance, <dynamic>[
                      get($band, "transitLongitude"),
                      get($group, "natalLongitude"),
                    ]),
                    "ingressInstant": (truth(get($band, "enters"))
                        ? callFn(v19_fact_time_context_isoUtc, <dynamic>[get($band, "start")])
                        : absent),
                    "egressInstant": (truth(get($band, "exits"))
                        ? callFn(v19_fact_time_context_isoUtc, <dynamic>[get($band, "end")])
                        : absent),
                  },
                },
                $source,
              ]);
              dynamic $exact = invoke(get($aspect, "exact"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $item = arg(argv, 0);
                  return both(
                    relation(get($band, "start"), "<=", get($item, "at")),
                    () => relation(get($item, "at"), "<", get($band, "end")),
                  );
                },
              ]);
              invoke($exact, "forEach", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $pass = arg(argv, 0);
                  dynamic $index = arg(argv, 1);
                  invoke($passes, "add", <dynamic>[get($pass, "at")]);
                  dynamic $retrogradeLoop = both(
                    get($pass, "retrogradeLoop"),
                    () => <String, dynamic>{
                      "turns": invoke(get(get($pass, "retrogradeLoop"), "turns"), "map", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $turn = arg(argv, 0);
                          return <String, dynamic>{
                            ...fields($turn),
                            "at": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($turn, "at")]),
                          };
                        },
                      ]),
                      "passes": invoke(get(get($pass, "retrogradeLoop"), "passes"), "map", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $point = arg(argv, 0);
                          return <String, dynamic>{
                            ...fields($point),
                            "at": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($point, "at")]),
                          };
                        },
                      ]),
                    },
                  );
                  invoke($writer, "add", <dynamic>[
                    $band,
                    <String, dynamic>{
                      "scope": "transit",
                      "factType": "aspect_exact",
                      "subjectIds": $ids,
                      "parentSignalId": $parentSignalId,
                      "exactInstant": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($pass, "at")]),
                      "timePrecision": "second",
                      "normalizedPayload": <String, dynamic>{
                        ...fields($data),
                        ...fields($pass),
                        "retrogradeLoop": $retrogradeLoop,
                        "transitMotion": get($pass, "direction"),
                        "applying": false,
                        "separating": false,
                        "actualAngle": callFn(v115_western_angleDistance, <dynamic>[
                          get($pass, "transitLongitude"),
                          get($group, "natalLongitude"),
                        ]),
                        "passIndex": (truth((get($band, "episodeStart") == absent))
                            ? absent
                            : plus(plus(get($band, "earlierPasses"), $index), 1)),
                      },
                    },
                    $source,
                  ]);
                  return absent;
                },
              ]);
            }
          }
          for (final loop11 in valuesOf(get($aspect, "exact"))) {
            dynamic $pass = loop11;
            {
              if (!truth(invoke($passes, "has", <dynamic>[get($pass, "at")]))) {
                invoke($writer, "add", <dynamic>[
                  $window,
                  <String, dynamic>{
                    "scope": "transit",
                    "factType": "aspect_exact",
                    "subjectIds": $ids,
                    "parentSignalId": plus(plus(plus("western:", $identity), ":"), get($pass, "at")),
                    "exactInstant": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($pass, "at")]),
                    "timePrecision": "second",
                    "completeness": "partial",
                    "warnings": <dynamic>["精确点缺少已验证的相位有效区间"],
                    "normalizedPayload": <String, dynamic>{
                      ...fields($data),
                      "at": get($pass, "at"),
                      "direction": get($pass, "direction"),
                      "transitLongitude": get($pass, "transitLongitude"),
                      "orb": get($pass, "orb"),
                      "actualAngle": callFn(v115_western_angleDistance, <dynamic>[
                        get($pass, "transitLongitude"),
                        get($group, "natalLongitude"),
                      ]),
                      "transitMotion": get($pass, "direction"),
                      "applying": false,
                      "separating": false,
                    },
                  },
                  $source,
                ]);
              }
            }
          }
        }
      }
    }
  }
  for (final loop12 in valuesOf(get($result, "candidates"))) {
    dynamic $candidate = loop12;
    {
      for (final loop13 in valuesOf(get($candidate, "transits"))) {
        dynamic $body = loop13;
        {
          dynamic $ids = <dynamic>[plus("western:candidate:", get($candidate, "candidateId")), get($body, "planet")];
          dynamic $source = invoke($writer, "raw", <dynamic>[
            <String, dynamic>{
              ...fields($body),
              "candidateId": get($candidate, "candidateId"),
              "referenceAt": $referenceAt,
              "natal": get($candidate, "targets"),
            },
          ]);
          for (final loop14 in valuesOf(get($body, "aspects"))) {
            dynamic $aspect = loop14;
            {
              invoke($writer, "add", <dynamic>[
                $window,
                <String, dynamic>{
                  "scope": "transit",
                  "factType": "aspect_reference",
                  "subjectIds": <dynamic>[...valuesOf($ids), get($aspect, "target")],
                  "completeness": (truth(get($result, "anglesReliable")) ? "complete" : "partial"),
                  "normalizedPayload": <String, dynamic>{
                    ...fields($aspect),
                    "at": callFn(v19_fact_time_context_isoUtc, <dynamic>[$referenceAt]),
                  },
                },
                $source,
              ]);
            }
          }
          if (truth((get($body, "houseAtStart") == null))) {
            continue;
          }
          dynamic $changes = <dynamic>[
            <String, dynamic>{"at": get($window, "start"), "house": get($body, "houseAtStart"), "initial": true},
            ...valuesOf(
              invoke(get($body, "houseIngresses"), "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $item = arg(argv, 0);
                  return <String, dynamic>{...fields($item), "initial": false};
                },
              ]),
            ),
          ];
          invoke($changes, "forEach", <dynamic>[
            (dynamic self, List argv) {
              final temp15 = arg(argv, 0);
              dynamic $at = get(temp15, "at");
              dynamic $house = get(temp15, "house");
              dynamic $initial = get(temp15, "initial");
              dynamic $index = arg(argv, 1);
              dynamic $end = fallback(maybeGet(get($changes, keyOf(plus($index, 1))), "at"), () => get($window, "end"));
              if (truth(relation($at, ">=", $end))) {
                return absent;
              }
              invoke($writer, "add", <dynamic>[
                <String, dynamic>{"start": $at, "end": $end},
                <String, dynamic>{
                  "scope": "transit",
                  "factType": "house_interval",
                  "subjectIds": $ids,
                  "normalizedPayload": <String, dynamic>{
                    "transitBody": get($body, "planet"),
                    "natalHouse": $house,
                    "houseSystem": "whole-sign",
                    "ingressInstant": (truth($initial) ? absent : callFn(v19_fact_time_context_isoUtc, <dynamic>[$at])),
                    "egressInstant": (truth(($end == get($window, "end")))
                        ? absent
                        : callFn(v19_fact_time_context_isoUtc, <dynamic>[$end])),
                  },
                },
                $source,
              ]);
              return absent;
            },
          ]);
        }
      }
    }
  }
  for (final loop16 in valuesOf(get($result, "sky"))) {
    dynamic $position = loop16;
    {
      invoke($writer, "add", <dynamic>[
        $window,
        <String, dynamic>{
          "scope": "transit",
          "factType": "sky_position",
          "subjectIds": <dynamic>[get($position, "planet")],
          "normalizedPayload": <String, dynamic>{
            ...fields($position),
            "at": callFn(v19_fact_time_context_isoUtc, <dynamic>[$referenceAt]),
          },
        },
        invoke($writer, "raw", <dynamic>[$position]),
      ]);
    }
  }
  for (final loop17 in valuesOf(get($result, "motion"))) {
    dynamic $motion = loop17;
    {
      dynamic $source = invoke($writer, "raw", <dynamic>[$motion]);
      for (final loop18 in valuesOf(<dynamic>[
        <dynamic>["sign_ingress", get($motion, "ingresses")],
        <dynamic>["station", get($motion, "stations")],
      ])) {
        final temp19 = valuesOf(loop18).toList();
        dynamic $type = arg(temp19, 0);
        dynamic $events = arg(temp19, 1);
        {
          for (final loop20 in valuesOf($events)) {
            dynamic $event = loop20;
            {
              invoke($writer, "add", <dynamic>[
                $window,
                <String, dynamic>{
                  "scope": "transit",
                  "factType": $type,
                  "exactInstant": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($event, "at")]),
                  "timePrecision": "second",
                  "subjectIds": <dynamic>[get($motion, "planet")],
                  "normalizedPayload": $event,
                },
                $source,
              ]);
            }
          }
        }
      }
      for (final loop21 in valuesOf(get($motion, "stations"))) {
        dynamic $station = loop21;
        {
          for (final loop22 in valuesOf(get($result, "timelineTargets"))) {
            dynamic $target = loop22;
            {
              dynamic $separation = callFn(v115_western_angleDistance, <dynamic>[
                get($station, "longitude"),
                get($target, "longitude"),
              ]);
              if (truth(relation($separation, ">", 3))) {
                continue;
              }
              invoke($writer, "add", <dynamic>[
                $window,
                <String, dynamic>{
                  "scope": "transit",
                  "factType": "station_natal_contact",
                  "subjectIds": <dynamic>[get($motion, "planet"), get($target, "id")],
                  "exactInstant": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($station, "at")]),
                  "timePrecision": "second",
                  "normalizedPayload": <String, dynamic>{
                    "transitBody": get($motion, "planet"),
                    "natalTargetId": get($target, "id"),
                    "natalLongitude": get($target, "longitude"),
                    "stationLongitude": get($station, "longitude"),
                    "separation": $separation,
                    "exactConjunction": relation($separation, "<=", 0.000001),
                    "numericalTolerance": 0.000001,
                    "slowTransit": invoke(v24_solar_transits_slowTransitBodies, "has", <dynamic>[
                      get($motion, "planet"),
                    ]),
                    "directionAfter": get($station, "directionAfter"),
                    "zodiac": "tropical",
                  },
                },
                $source,
              ]);
            }
          }
        }
      }
    }
  }
  dynamic $moon = invoke($writer, "raw", <dynamic>[get($result, "moon")]);
  for (final loop23 in valuesOf(get(get($result, "moon"), "phases"))) {
    dynamic $phase = loop23;
    {
      invoke($writer, "add", <dynamic>[
        $window,
        <String, dynamic>{
          "scope": "transit",
          "factType": "moon_phase",
          "exactInstant": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($phase, "at")]),
          "timePrecision": "second",
          "subjectIds": <dynamic>["Moon", "Sun"],
          "normalizedPayload": $phase,
        },
        $moon,
      ]);
    }
  }
  for (final loop24 in valuesOf(
    invoke(get(get($result, "moon"), "phases"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $phase = arg(argv, 0);
        return (get($phase, "angle") == 0);
      },
    ]),
  )) {
    dynamic $phase = loop24;
    {
      dynamic $longitude = callFn(v24_solar_transits_readTransitLongitude, <dynamic>["Sun", get($phase, "at")]);
      for (final loop25 in valuesOf(get($result, "timelineTargets"))) {
        dynamic $target = loop25;
        {
          dynamic $separation = callFn(v115_western_angleDistance, <dynamic>[$longitude, get($target, "longitude")]);
          invoke($writer, "add", <dynamic>[
            $window,
            <String, dynamic>{
              "scope": "transit",
              "factType": "new_moon_natal_contact",
              "subjectIds": <dynamic>["Moon", "Sun", get($target, "id")],
              "exactInstant": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($phase, "at")]),
              "timePrecision": "second",
              "normalizedPayload": <String, dynamic>{
                "longitude": $longitude,
                "natalTargetId": get($target, "id"),
                "natalLongitude": get($target, "longitude"),
                "separation": $separation,
                "exactConjunction": relation($separation, "<=", 0.000001),
                "numericalTolerance": 0.000001,
                "zodiac": "tropical",
              },
            },
            $moon,
          ]);
        }
      }
    }
  }
  dynamic $lunations = (truth((get($result, "natalStatus") == "ready"))
      ? callFn(v63_western_time_links_buildLunationWindows, <dynamic>[$window])
      : <dynamic>[]);
  dynamic $lunationRawIds = construct(mapFn, <dynamic>[]);
  for (final loop26 in valuesOf($lunations)) {
    dynamic $row = loop26;
    {
      dynamic $newMoonAt = callFn(v19_fact_time_context_isoUtc, <dynamic>[get($row, "newMoonAt")]);
      dynamic $raw = invoke($writer, "raw", <dynamic>[$row]);
      invoke($lunationRawIds, "set", <dynamic>[$newMoonAt, $raw]);
      invoke($writer, "add", <dynamic>[
        $row,
        <String, dynamic>{
          "scope": "transit",
          "factType": "lunation_window",
          "subjectIds": <dynamic>["Sun", "Moon"],
          "exactInstant":
              ((truth(relation(get($window, "start"), "<=", get($row, "newMoonAt"))) &&
                  truth(relation(get($row, "newMoonAt"), "<", get($window, "end"))))
              ? $newMoonAt
              : absent),
          "normalizedPayload": <String, dynamic>{
            ...fields($row),
            "newMoonAt": $newMoonAt,
            "nextNewMoonAt": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($row, "nextNewMoonAt")]),
          },
        },
        $raw,
      ]);
    }
  }
  for (final loop27 in valuesOf(get($result, "skyAspects"))) {
    dynamic $pair = loop27;
    {
      dynamic $source = invoke($writer, "raw", <dynamic>[$pair]);
      for (final loop28 in valuesOf(get($pair, "aspects"))) {
        dynamic $aspect = loop28;
        {
          for (final loop29 in valuesOf(get($aspect, "orbWindows"))) {
            dynamic $band = loop29;
            {
              invoke($writer, "add", <dynamic>[
                $band,
                <String, dynamic>{
                  "scope": "transit",
                  "factType": "sky_aspect_interval",
                  "subjectIds": <dynamic>[get($pair, "first"), get($pair, "second")],
                  "normalizedPayload": <String, dynamic>{
                    ...fields($band),
                    "angle": get($aspect, "angle"),
                    "allowedOrb": get($aspect, "allowedOrb"),
                    "exactInstants": invoke(get($band, "exact"), "map", <dynamic>[v19_fact_time_context_isoUtc]),
                  },
                },
                $source,
              ]);
            }
          }
        }
      }
    }
  }
  dynamic $warnings = <dynamic>[
    ...valuesOf((truth((get($result, "natalStatus") != "ready")) ? <dynamic>["缺少兼容西方本命盘，已保留公共天象"] : <dynamic>[])),
    ...valuesOf((!truth(get($result, "anglesReliable")) ? <dynamic>["出生时刻或本命候选未确认，个人轴线和宫位不可用"] : <dynamic>[])),
    ...valuesOf(
      (truth(relation(get(get($result, "candidates"), "length"), ">", 1))
          ? <dynamic>["个人相位周期扫描使用候选一致的本命黄经"]
          : <dynamic>[]),
    ),
    ...valuesOf(
      (truth(
            invoke(get($result, "natalContacts"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $item = arg(argv, 0);
                return invoke(get($item, "aspects"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $aspect = arg(argv, 0);
                    return invoke(get($aspect, "orbWindows"), "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $band = arg(argv, 0);
                        return (get($band, "episodeStart") == absent);
                      },
                    ]);
                  },
                ]);
              },
            ]),
          )
          ? <dynamic>["部分行运在回查范围内找不到入相边界"]
          : <dynamic>[]),
    ),
  ];
  dynamic $progression = callFn(v26_western_progressions_buildWesternProgressions, <dynamic>[
    $window,
    $referenceAt,
    $chart,
  ]);
  if (truth((get($progression, "status") == "ready"))) {
    dynamic $source = invoke($writer, "raw", <dynamic>[
      <String, dynamic>{"kind": "secondary_progression", ...fields($progression)},
    ]);
    for (final loop30 in valuesOf(get($progression, "positions"))) {
      dynamic $position = loop30;
      {
        invoke($writer, "add", <dynamic>[
          $window,
          <String, dynamic>{
            "scope": "progressed",
            "factType": "progressed_position",
            "subjectIds": <dynamic>["western:candidate:0", get($position, "body")],
            "normalizedPayload": <String, dynamic>{
              ...fields($position),
              "progressionPolicy": get(get($progression, "policy"), "version"),
              "zodiac": "tropical",
              "coordinateFrame": get(get($progression, "policy"), "coordinateFrame"),
              "referenceAt": callFn(v19_fact_time_context_isoUtc, <dynamic>[$referenceAt]),
            },
          },
          $source,
        ]);
      }
    }
    for (final loop31 in valuesOf(get($progression, "intervals"))) {
      dynamic $band = loop31;
      {
        dynamic $subjects = <dynamic>["western:candidate:0", get($band, "progressedBody"), get($band, "natalTargetId")];
        dynamic $parentSignalId = invoke(
          <dynamic>[
            "secondary",
            "clipped",
            get($band, "progressedBody"),
            get($band, "natalTargetId"),
            get($band, "aspectType"),
            get($band, "start"),
          ],
          "join",
          <dynamic>[":"],
        );
        dynamic $payload = <String, dynamic>{
          ...fields($band),
          "progressionPolicy": get(get($progression, "policy"), "version"),
          "zodiac": "tropical",
          "targetKind": "natal",
          "kind": "secondary",
          "coordinateFrame": get(get($progression, "policy"), "coordinateFrame"),
          "sameHemisphere": (truth((get($band, "aspectType") == "parallel")) ? true : absent),
        };
        invoke($writer, "add", <dynamic>[
          $band,
          <String, dynamic>{
            "scope": "progressed",
            "factType": "progressed_aspect",
            "subjectIds": $subjects,
            "parentSignalId": $parentSignalId,
            "normalizedPayload": $payload,
          },
          $source,
        ]);
        for (final loop32 in valuesOf(get($band, "exactTimes"))) {
          dynamic $at = loop32;
          {
            if ((truth(relation(get($band, "start"), "<=", $at)) && truth(relation($at, "<", get($band, "end"))))) {
              dynamic $exact = callFn(v26_western_progressions_readProgressionPosition, <dynamic>[
                get($band, "progressedBody"),
                callFn(v26_western_progressions_progressionEpoch, <dynamic>[get($progression, "birthAt"), $at]),
                get($progression, "birthAt"),
              ]);
              dynamic $difference = (truth((get($band, "natalLongitude") == absent))
                  ? absent
                  : invoke(mathClass, "abs", <dynamic>[
                      (remainder(plus((get($exact, "longitude") - get($band, "natalLongitude")), 540), 360) - 180),
                    ]));
              invoke($writer, "add", <dynamic>[
                $band,
                <String, dynamic>{
                  "scope": "progressed",
                  "factType": "progressed_aspect_exact",
                  "subjectIds": $subjects,
                  "parentSignalId": $parentSignalId,
                  "exactInstant": callFn(v19_fact_time_context_isoUtc, <dynamic>[$at]),
                  "timePrecision": "second",
                  "normalizedPayload": <String, dynamic>{
                    ...fields($payload),
                    "progressedLongitude": (truth(($difference == absent)) ? absent : get($exact, "longitude")),
                    "progressedDeclination": (truth((get($band, "natalDeclination") == absent))
                        ? absent
                        : get($exact, "declination")),
                    "separation": (truth(($difference == absent))
                        ? invoke(mathClass, "abs", <dynamic>[
                            (get($exact, "declination") - get($band, "natalDeclination")),
                          ])
                        : invoke(mathClass, "abs", <dynamic>[($difference - get($band, "exactAngle"))])),
                  },
                },
                $source,
              ]);
            }
          }
        }
      }
    }
  } else {
    if (truth((get($result, "natalStatus") == "ready"))) {
      invoke($warnings, "push", <dynamic>["次限推运所需出生时刻或本命一致性未确认，保留已有行运结果"]);
    }
  }
  dynamic $sourceHouses = callFn(v36_western_houses_buildWesternSourceHouses, <dynamic>[
    $window,
    $chart,
    get($result, "motion"),
  ]);
  if ((truth((get($sourceHouses, "status") == "ready")) || truth((get($sourceHouses, "status") == "partial")))) {
    dynamic $raw = invoke($writer, "raw", <dynamic>[$sourceHouses]);
    dynamic $sepharial = <String, dynamic>{
      "houseSystem": "placidus",
      "houseProfile": get(get($sourceHouses, "policy"), "sepharialHouseProfile"),
      "zodiac": get(get($sourceHouses, "policy"), "zodiac"),
    };
    if (truth((get(get($time, "displayWindow"), "periodType") == "month"))) {
      for (final loop33 in valuesOf(
        callFn(v64_sepharial_lunation_buildSepharialLunationContexts, <dynamic>[
          $lunations,
          $sourceHouses,
          get($writer, "facts"),
        ]),
      )) {
        dynamic $row = loop33;
        {
          final temp34 = $row;
          dynamic $sourceFactIds = get(temp34, "sourceFactIds");
          dynamic $calculation = omit(temp34, ["sourceFactIds"]);
          final temp35 = $calculation;
          dynamic $start = get(temp35, "start");
          dynamic $end = get(temp35, "end");
          dynamic $newMoonAt = get(temp35, "newMoonAt");
          dynamic $nextNewMoonAt = get(temp35, "nextNewMoonAt");
          dynamic $context = omit(temp35, ["start", "end", "newMoonAt", "nextNewMoonAt"]);
          dynamic $contacts = (dynamic self, List argv) {
            dynamic $rows = arg(argv, 0);
            return invoke($rows, "map", <dynamic>[
              (dynamic self, List argv) {
                final temp36 = arg(argv, 0);
                dynamic $at = get(temp36, "at");
                dynamic $contact = omit(temp36, ["at"]);
                return <String, dynamic>{
                  ...fields($contact),
                  "at": callFn(v19_fact_time_context_isoUtc, <dynamic>[$at]),
                };
              },
            ]);
          };
          dynamic $dated = <String, dynamic>{
            "primaryDirections": callFn($contacts, <dynamic>[get($row, "primaryDirections")]),
            "sphericalPrimaryDirections": callFn($contacts, <dynamic>[get($row, "sphericalPrimaryDirections")]),
            "solarDirections": callFn($contacts, <dynamic>[get($row, "solarDirections")]),
            "lunarDirections": callFn($contacts, <dynamic>[get($row, "lunarDirections")]),
            "annualProgressedLunarDirections": invoke(get($row, "annualProgressedLunarDirections"), "map", <dynamic>[
              (dynamic self, List argv) {
                final temp37 = arg(argv, 0);
                dynamic $at = get(temp37, "at");
                dynamic $annualEphemerisAt = get(temp37, "annualEphemerisAt");
                dynamic $direction = omit(temp37, ["at", "annualEphemerisAt"]);
                return <String, dynamic>{
                  ...fields($direction),
                  "at": callFn(v19_fact_time_context_isoUtc, <dynamic>[$at]),
                  "annualEphemerisAt": callFn(v19_fact_time_context_isoUtc, <dynamic>[$annualEphemerisAt]),
                };
              },
            ]),
            "transits": callFn($contacts, <dynamic>[get($row, "transits")]),
            "stationaryTransits": callFn($contacts, <dynamic>[get($row, "stationaryTransits")]),
          };
          invoke($writer, "add", <dynamic>[
            <String, dynamic>{"start": $start, "end": $end},
            <String, dynamic>{
              "scope": "transit",
              "factType": "sepharial_lunation_context",
              "subjectIds": <dynamic>[
                "western:candidate:0",
                ...valuesOf(
                  construct(setFn, <dynamic>[
                    <dynamic>[
                      "Sun",
                      "Moon",
                      ...valuesOf(
                        (truth(get($row, "natalTarget")) ? <dynamic>[get($row, "natalTarget")] : <dynamic>[]),
                      ),
                    ],
                  ]),
                ),
              ],
              "normalizedPayload": <String, dynamic>{
                ...fields($context),
                ...fields($dated),
                "zodiac": "tropical",
                "newMoonAt": callFn(v19_fact_time_context_isoUtc, <dynamic>[$newMoonAt]),
                "nextNewMoonAt": callFn(v19_fact_time_context_isoUtc, <dynamic>[$nextNewMoonAt]),
              },
            },
            $raw,
            invoke($writer, "raw", <dynamic>[$calculation]),
            ...valuesOf($sourceFactIds),
          ]);
        }
      }
    }
    dynamic $jupiter = invoke(get($result, "timelineTargets"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $target = arg(argv, 0);
        return (get($target, "id") == "Jupiter");
      },
    ]);
    if (((truth((get(get($time, "displayWindow"), "periodType") == "month")) &&
            truth((get(get($sourceHouses, "placidus"), "status") == "ready"))) &&
        truth($jupiter))) {
      dynamic $natalHouse = callFn(v36_western_houses_zodiacalHouse, <dynamic>[
        get($jupiter, "longitude"),
        get(get($sourceHouses, "placidus"), "cusps"),
      ]);
      dynamic $numericalTolerance = get(get($sourceHouses, "policy"), "sepharialLunationTolerance");
      for (final loop38 in valuesOf($lunations)) {
        dynamic $row = loop38;
        {
          dynamic $separation = callFn(v115_western_angleDistance, <dynamic>[
            get($row, "longitude"),
            get($jupiter, "longitude"),
          ]);
          invoke($writer, "add", <dynamic>[
            $row,
            <String, dynamic>{
              "scope": "transit",
              "factType": "sepharial_jupiter_lunation",
              "subjectIds": <dynamic>["western:candidate:0", "Jupiter", "Moon", "Sun"],
              "normalizedPayload": <String, dynamic>{
                ...fields($sepharial),
                "natalHouse": $natalHouse,
                "natalJupiterLongitude": get($jupiter, "longitude"),
                "newMoonLongitude": get($row, "longitude"),
                "separation": $separation,
                "numericalTolerance": $numericalTolerance,
                "exactConjunction": relation($separation, "<=", $numericalTolerance),
                "newMoonAt": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($row, "newMoonAt")]),
                "nextNewMoonAt": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($row, "nextNewMoonAt")]),
              },
            },
            $raw,
            invoke($writer, "raw", <dynamic>[$row]),
          ]);
        }
      }
    }
    for (final loop39 in valuesOf(<dynamic>[get($sourceHouses, "placidus"), get($sourceHouses, "regio")])) {
      dynamic $houses = loop39;
      {
        if (truth((get($houses, "status") == "ready"))) {
          invoke($writer, "add", <dynamic>[
            $window,
            <String, dynamic>{
              "scope": "natal",
              "factType": "natal_house_cusps",
              "subjectIds": <dynamic>["western:candidate:0", get($houses, "system")],
              "normalizedPayload": <String, dynamic>{
                "houseSystem": get($houses, "system"),
                "zodiac": "tropical",
                "cusps": get($houses, "cusps"),
                "geometryBasis": get(get($sourceHouses, "policy"), "natalFrame"),
                "sourceHousePolicy": get(get($sourceHouses, "policy"), "version"),
              },
            },
            $raw,
          ]);
        }
      }
    }
    for (final loop40 in valuesOf(get($sourceHouses, "ascendant"))) {
      dynamic $interval = loop40;
      {
        invoke($writer, "add", <dynamic>[
          $interval,
          <String, dynamic>{
            "scope": "progressed",
            "factType": "progressed_ascendant",
            "subjectIds": <dynamic>["western:candidate:0", "ASC"],
            "normalizedPayload": <String, dynamic>{
              ...fields($interval),
              "calculationProfile": "leo-1906-original",
              "zodiac": "tropical",
              "sourceHousePolicy": get(get($sourceHouses, "policy"), "version"),
              "anglePolicy": get(get($sourceHouses, "policy"), "progressedAngles"),
            },
          },
          $raw,
        ]);
      }
    }
    for (final loop41 in valuesOf(get($sourceHouses, "moon"))) {
      dynamic $interval = loop41;
      {
        invoke($writer, "add", <dynamic>[
          $interval,
          <String, dynamic>{
            "scope": "progressed",
            "factType": "progressed_house",
            "subjectIds": <dynamic>["western:candidate:0", "Moon"],
            "normalizedPayload": <String, dynamic>{
              ...fields($interval),
              "house": get($interval, "natalHouse"),
              "kind": "secondary",
              "targetKind": "natal",
              "houseProfile": "leo-original-natal",
              "houseSystem": "placidus",
              "zodiac": "tropical",
              "progressionPolicy": get($sourceHouses, "progressionPolicy"),
              "sourceHousePolicy": get(get($sourceHouses, "policy"), "version"),
            },
          },
          $raw,
        ]);
      }
    }
    for (final loop42 in valuesOf(get($sourceHouses, "transits"))) {
      dynamic $transit = loop42;
      {
        dynamic $sepharialIngress = (truth((get(get($time, "displayWindow"), "periodType") == "year"))
            ? get($transit, "sepharialSecondHouse")
            : <dynamic>[]);
        for (final loop43 in valuesOf($sepharialIngress)) {
          final temp44 = loop43;
          dynamic $start = get(temp44, "start");
          dynamic $end = get(temp44, "end");
          dynamic $contact = omit(temp44, ["start", "end"]);
          {
            invoke($writer, "add", <dynamic>[
              <String, dynamic>{"start": $start, "end": $end},
              <String, dynamic>{
                "scope": "transit",
                "factType": "sepharial_saturn_second_house",
                "subjectIds": <dynamic>["western:candidate:0", "Saturn", "cusp:2"],
                ...fields(
                  (truth(get($contact, "enteredThroughSecondCusp"))
                      ? <String, dynamic>{
                          "exactInstant": callFn(v19_fact_time_context_isoUtc, <dynamic>[$start]),
                          "timePrecision": "second",
                        }
                      : <String, dynamic>{}),
                ),
                "normalizedPayload": <String, dynamic>{...fields($sepharial), ...fields($contact)},
              },
              $raw,
            ]);
          }
        }
        for (final loop45 in valuesOf(get($transit, "leoMcTenth"))) {
          dynamic $contact = loop45;
          {
            final temp46 = $contact;
            dynamic $start = get(temp46, "start");
            dynamic $end = get(temp46, "end");
            dynamic $mcContacts = get(temp46, "mcContacts");
            dynamic $payload = omit(temp46, ["start", "end", "mcContacts"]);
            dynamic $entry = invoke($mcContacts, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $c = arg(argv, 0);
                return (get($c, "role") == "entering");
              },
            ]);
            dynamic $exit = invoke($mcContacts, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $c = arg(argv, 0);
                return (get($c, "role") == "leaving");
              },
            ]);
            dynamic $exact = invoke($mcContacts, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $c = arg(argv, 0);
                return both(relation($start, "<=", get($c, "at")), () => relation(get($c, "at"), "<", $end));
              },
            ]);
            invoke($writer, "add", <dynamic>[
              <String, dynamic>{"start": $start, "end": $end},
              <String, dynamic>{
                "scope": "transit",
                "factType": "leo_mc_tenth_contact",
                "subjectIds": <dynamic>["western:candidate:0", get($transit, "body"), "MC", "cusp:10"],
                "parentSignalId": invoke(
                  <dynamic>["leo-mc-tenth", "clipped", get($transit, "body"), $start, $end],
                  "join",
                  <dynamic>[":"],
                ),
                ...fields(
                  (truth($exact)
                      ? <String, dynamic>{
                          "exactInstant": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($exact, "at")]),
                          "timePrecision": "second",
                        }
                      : <String, dynamic>{}),
                ),
                "normalizedPayload": <String, dynamic>{
                  ...fields($payload),
                  "transitBody": get($transit, "body"),
                  "houseProfile": "leo-original-natal",
                  "mcContacts": invoke($mcContacts, "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $c = arg(argv, 0);
                      return <String, dynamic>{
                        ...fields($c),
                        "at": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($c, "at")]),
                      };
                    },
                  ]),
                  "ingressInstant": (truth($entry)
                      ? callFn(v19_fact_time_context_isoUtc, <dynamic>[get($entry, "at")])
                      : absent),
                  "egressInstant": (truth($exit)
                      ? callFn(v19_fact_time_context_isoUtc, <dynamic>[get($exit, "at")])
                      : absent),
                  "sourceHousePolicy": get(get($sourceHouses, "policy"), "version"),
                },
              },
              $raw,
            ]);
          }
        }
        for (final loop47 in valuesOf(get($transit, "placidusIntervals"))) {
          dynamic $interval = loop47;
          {
            invoke($writer, "add", <dynamic>[
              $interval,
              <String, dynamic>{
                "scope": "transit",
                "factType": "traditional_house_interval",
                "subjectIds": <dynamic>["western:candidate:0", get($transit, "body")],
                "normalizedPayload": <String, dynamic>{
                  "transitBody": get($transit, "body"),
                  "natalHouse": get($interval, "natalHouse"),
                  "houseSystem": "placidus",
                  "zodiac": "tropical",
                  "houseProfile": "leo-original-natal",
                  "sourceHousePolicy": get(get($sourceHouses, "policy"), "version"),
                },
              },
              $raw,
            ]);
          }
        }
        if (truth((get(get($sourceHouses, "regio"), "status") == "ready"))) {
          for (final loop48 in valuesOf(get($transit, "regioSecondCusp"))) {
            dynamic $crossing = loop48;
            {
              invoke($writer, "add", <dynamic>[
                $window,
                <String, dynamic>{
                  "scope": "transit",
                  "factType": "traditional_cusp_crossing",
                  "subjectIds": <dynamic>["western:candidate:0", get($transit, "body"), "cusp:2"],
                  "exactInstant": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($crossing, "at")]),
                  "timePrecision": "second",
                  "normalizedPayload": <String, dynamic>{
                    "transitBody": get($transit, "body"),
                    "house": 2,
                    "cuspLongitude": get(get(get($sourceHouses, "regio"), "cusps"), keyOf(1)),
                    "transitMotion": get($crossing, "direction"),
                    "houseSystem": "regiomontanus",
                    "zodiac": "tropical",
                    "houseProfile": "lilly-regiomontanus-v1",
                    "sourceHousePolicy": get(get($sourceHouses, "policy"), "version"),
                  },
                },
                $raw,
              ]);
            }
          }
        }
      }
    }
  }
  if ((truth((get($sourceHouses, "status") != "ready")) && truth((get($result, "natalStatus") == "ready")))) {
    invoke($warnings, "push", <dynamic>["部分来源宫制或角点几何依据不可用，不以整宫制代替"]);
  }
  dynamic $ptolemy = callFn(v60_ptolemy_times_buildPtolemyTimes, <dynamic>[
    $window,
    get(get($time, "displayWindow"), "periodType"),
    $chart,
    get($result, "motion"),
  ]);
  if (truth((get($ptolemy, "status") == "ready"))) {
    dynamic $source = invoke($writer, "raw", <dynamic>[
      <String, dynamic>{"policy": get($ptolemy, "policy"), "calculation": $ptolemy},
    ]);
    for (final loop49 in valuesOf(get($ptolemy, "places"))) {
      dynamic $place = loop49;
      {
        invoke($writer, "add", <dynamic>[
          $place,
          <String, dynamic>{
            "scope": "progressed",
            "factType": "ptolemy_time_place",
            "subjectIds": <dynamic>["western:candidate:0", get($place, "origin")],
            "normalizedPayload": <String, dynamic>{
              ...fields($place),
              "fullPeriodStart": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($place, "fullPeriodStart")]),
              "fullPeriodEnd": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($place, "fullPeriodEnd")]),
              "annualStart": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($place, "annualStart")]),
              "annualEnd": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($place, "annualEnd")]),
            },
          },
          $source,
        ]);
      }
    }
    for (final loop50 in valuesOf(get($ptolemy, "contacts"))) {
      dynamic $contact = loop50;
      {
        invoke($writer, "add", <dynamic>[
          $contact,
          <String, dynamic>{
            "scope": "transit",
            "factType": "ptolemy_ingress_contact",
            "subjectIds": <dynamic>["western:candidate:0", get($contact, "origin"), get($contact, "transitBody")],
            "exactInstant": (truth((get($contact, "physicalIngressAt") == absent))
                ? absent
                : callFn(v19_fact_time_context_isoUtc, <dynamic>[get($contact, "physicalIngressAt")])),
            "timePrecision": (truth((get($contact, "physicalIngressAt") == absent)) ? "range" : "second"),
            "normalizedPayload": <String, dynamic>{
              ...fields($contact),
              "physicalIngressAt": (truth((get($contact, "physicalIngressAt") == absent))
                  ? absent
                  : callFn(v19_fact_time_context_isoUtc, <dynamic>[get($contact, "physicalIngressAt")])),
              "timedPlaceIngressAt": (truth((get($contact, "timedPlaceIngressAt") == absent))
                  ? absent
                  : callFn(v19_fact_time_context_isoUtc, <dynamic>[get($contact, "timedPlaceIngressAt")])),
              "dayManuscriptIngressAt": (truth((get($contact, "dayManuscriptIngressAt") == absent))
                  ? absent
                  : callFn(v19_fact_time_context_isoUtc, <dynamic>[get($contact, "dayManuscriptIngressAt")])),
              "dayManuscriptPeriodStart": (truth((get($contact, "dayManuscriptPeriodStart") == absent))
                  ? absent
                  : callFn(v19_fact_time_context_isoUtc, <dynamic>[get($contact, "dayManuscriptPeriodStart")])),
              "dayManuscriptPeriodEnd": (truth((get($contact, "dayManuscriptPeriodEnd") == absent))
                  ? absent
                  : callFn(v19_fact_time_context_isoUtc, <dynamic>[get($contact, "dayManuscriptPeriodEnd")])),
              "fullPeriodStart": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($contact, "fullPeriodStart")]),
              "fullPeriodEnd": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($contact, "fullPeriodEnd")]),
              "annualStart": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($contact, "annualStart")]),
              "annualEnd": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($contact, "annualEnd")]),
            },
          },
          $source,
        ]);
      }
    }
    for (final loop51 in valuesOf(get($ptolemy, "authorTermContacts"))) {
      final temp52 = loop51;
      dynamic $start = get(temp52, "start");
      dynamic $end = get(temp52, "end");
      dynamic $physicalIngressAt = get(temp52, "physicalIngressAt");
      dynamic $profile = get(temp52, "profile");
      dynamic $level = get(temp52, "level");
      dynamic $contact = omit(temp52, ["start", "end", "physicalIngressAt", "profile", "level"]);
      {
        invoke($writer, "add", <dynamic>[
          <String, dynamic>{"start": $start, "end": $end},
          <String, dynamic>{
            "scope": "transit",
            "factType": "ptolemy_ingress_contact",
            "subjectIds": <dynamic>["western:candidate:0", get($contact, "origin"), get($contact, "transitBody")],
            "exactInstant": (truth(($physicalIngressAt == absent))
                ? absent
                : callFn(v19_fact_time_context_isoUtc, <dynamic>[$physicalIngressAt])),
            "timePrecision": (truth(($physicalIngressAt == absent)) ? "range" : "second"),
            "normalizedPayload": <String, dynamic>{
              ...fields($contact),
              "profile": get(get($ptolemy, "policy"), "profile"),
              "natalGovernorProfile": get(get(get($ptolemy, "policy"), "natalRulers"), "profile"),
              "level": "authorTerm",
              "authorTermProfile": $profile,
              "authorTermLevel": $level,
              "aspectType": "conjunction",
              "physicalIngressAt": (truth(($physicalIngressAt == absent))
                  ? absent
                  : callFn(v19_fact_time_context_isoUtc, <dynamic>[$physicalIngressAt])),
            },
          },
          $source,
        ]);
      }
    }
    for (final loop53 in valuesOf(get($ptolemy, "lunarPhaseContacts"))) {
      final temp54 = loop53;
      dynamic $start = get(temp54, "start");
      dynamic $end = get(temp54, "end");
      dynamic $phase = omit(temp54, ["start", "end"]);
      {
        invoke($writer, "add", <dynamic>[
          <String, dynamic>{"start": $start, "end": $end},
          <String, dynamic>{
            "scope": "transit",
            "factType": "ptolemy_lunar_phase_contact",
            "subjectIds": <dynamic>["western:candidate:0", get($phase, "origin"), get($phase, "phase")],
            "exactInstant": callFn(v19_fact_time_context_isoUtc, <dynamic>[$start]),
            "timePrecision": "second",
            "normalizedPayload": $phase,
          },
          $source,
        ]);
      }
    }
  }
  for (final loop55 in valuesOf(
    callFn(v63_western_time_links_westernProgressionTransitOverlaps, <dynamic>[get($writer, "facts")]),
  )) {
    dynamic $overlap = loop55;
    {
      invoke($writer, "add", <dynamic>[
        $overlap,
        <String, dynamic>{
          "scope": "transit",
          "factType": "progression_transit_overlap",
          "subjectIds": <dynamic>[
            "western:candidate:0",
            callFn(stringFn, <dynamic>[get($overlap, "natalTargetId")]),
          ],
          "normalizedPayload": $overlap,
        },
        invoke($writer, "raw", <dynamic>[$overlap]),
        ...valuesOf(get($overlap, "sourceFactIds")),
      ]);
    }
  }
  dynamic $leo = callFn(v67_leo_source_context_buildLeoSourceContext, <dynamic>[
    $window,
    $chart,
    $progression,
    invoke(<dynamic>["month", "year"], "includes", <dynamic>[get(get($time, "displayWindow"), "periodType")]),
  ]);
  if (truth((get($leo, "status") == "ready"))) {
    dynamic $lunarMonthly = (get(get($time, "displayWindow"), "periodType") == "month");
    dynamic $annual = (get(get($time, "displayWindow"), "periodType") == "year");
    dynamic $lunarHouses = callFn(v80_leo_lunar_houses_buildLeoLunarHouses, <dynamic>[
      $window,
      $sourceHouses,
      $leo,
      $annual,
    ]);
    if (truth($annual)) {
      dynamic $phases = callFn(v116_leo_solar_phases_buildLeoSolarPhases, <dynamic>[
        $window,
        get($leo, "birthAt"),
        get(get($leo, "natalContext"), "bodies"),
      ]);
      dynamic $policy = <String, dynamic>{
        ...fields(v116_leo_solar_phases_leoSolarPhasePolicy),
        "progressionPolicy": get(get($leo, "policy"), "timeKey"),
        "progressedBody": "Sun",
      };
      dynamic $lunarPolicy = <String, dynamic>{
        ...fields($policy),
        "solarPhaseProfile": get($policy, "profile"),
        "profile": v116_leo_solar_phases_leoSolarLunarPhasePolicy,
        "lunarProfile": get(v70_leo_lunar_conditions_leoLunarConditionPolicy, "profile"),
      };
      dynamic $lunarPhases = callFn(v116_leo_solar_phases_buildLeoSolarLunarPhases, <dynamic>[
        $phases,
        <dynamic>[...valuesOf(get($leo, "intervals")), ...valuesOf(get($leo, "progressedPairs"))],
        (truth((get($lunarHouses, "status") == "ready")) ? get($lunarHouses, "intervals") : absent),
      ]);
      dynamic $witness = invoke($writer, "raw", <dynamic>[
        <String, dynamic>{
          "policy": $policy,
          "phases": $phases,
          "lunarPolicy": $lunarPolicy,
          "lunarPhases": $lunarPhases,
        },
      ]);
      for (final loop56 in valuesOf(<dynamic>[
        <String, dynamic>{"factType": "leo_solar_phase", "factPolicy": $policy, "rows": $phases},
        <String, dynamic>{"factType": "leo_solar_lunar_phase", "factPolicy": $lunarPolicy, "rows": $lunarPhases},
      ])) {
        final temp57 = loop56;
        dynamic $factType = get(temp57, "factType");
        dynamic $factPolicy = get(temp57, "factPolicy");
        dynamic $rows = get(temp57, "rows");
        {
          for (final loop58 in valuesOf($rows)) {
            final temp59 = loop58;
            dynamic $start = get(temp59, "start");
            dynamic $end = get(temp59, "end");
            dynamic $formationAt = get(temp59, "formationAt");
            dynamic $natalFormationAt = get(temp59, "natalFormationAt");
            dynamic $phaseStart = get(temp59, "phaseStart");
            dynamic $phaseEnd = get(temp59, "phaseEnd");
            dynamic $phase = omit(temp59, [
              "start",
              "end",
              "formationAt",
              "natalFormationAt",
              "phaseStart",
              "phaseEnd",
            ]);
            {
              dynamic $jupiterConjunction = both(
                (get($phase, "natalTargetId") == "Jupiter"),
                () => (get($phase, "aspectType") == "conjunction"),
              );
              dynamic $lunarQualification = (truth(hasKey($phase, "lunarQualification"))
                  ? get($phase, "lunarQualification")
                  : absent);
              dynamic $strengthenedJupiter = both(
                both($jupiterConjunction, () => ($lunarQualification == "favourable-context")),
                () => (get(get($leo, "natalJupiterAfflictionContacts"), "length") == 0),
              );
              dynamic $neptuneConjunction = both(
                both(($factType == "leo_solar_phase"), () => (get($phase, "natalTargetId") == "Neptune")),
                () => (get($phase, "aspectType") == "conjunction"),
              );
              dynamic $solarNeptuneNatalEvidence = (truth($neptuneConjunction)
                  ? get($leo, "solarNeptuneNatalEvidence")
                  : absent);
              dynamic $neptuneTrine = both(
                both(($factType == "leo_solar_lunar_phase"), () => (get($phase, "natalTargetId") == "Neptune")),
                () => (get($phase, "aspectType") == "trine"),
              );
              dynamic $natalFinancialContext = (truth($neptuneTrine) ? get($leo, "natalFinancialContext") : absent);
              dynamic $natalNeptuneCreativeTestimonies = (truth($neptuneTrine)
                  ? get($leo, "natalNeptuneCreativeTestimonies")
                  : absent);
              dynamic $natalNeptuneDevotionalContacts = (truth($neptuneTrine)
                  ? get($leo, "natalNeptuneDevotionalContacts")
                  : absent);
              dynamic $natalMercuryVenusArtisticContacts = (truth($neptuneTrine)
                  ? get($leo, "natalMercuryVenusArtisticContacts")
                  : absent);
              dynamic $natalSunNeptuneCreativeContacts = (truth($neptuneTrine)
                  ? get($leo, "natalSunNeptuneCreativeContacts")
                  : absent);
              invoke($writer, "add", <dynamic>[
                <String, dynamic>{"start": $start, "end": $end},
                <String, dynamic>{
                  "scope": "progressed",
                  "factType": $factType,
                  "subjectIds": <dynamic>["western:candidate:0", "Sun", get($phase, "natalTargetId")],
                  "parentSignalId": invoke(
                    <dynamic>[
                      "leo-solar-phase",
                      get($phase, "targetKind"),
                      get($phase, "natalTargetId"),
                      get($phase, "aspectType"),
                      $formationAt,
                    ],
                    "join",
                    <dynamic>[":"],
                  ),
                  "normalizedPayload": <String, dynamic>{
                    ...fields($factPolicy),
                    ...fields($phase),
                    "observed": true,
                    "formationAt": callFn(v19_fact_time_context_isoUtc, <dynamic>[$formationAt]),
                    "natalFormationAt": (truth(($natalFormationAt == absent))
                        ? absent
                        : callFn(v19_fact_time_context_isoUtc, <dynamic>[$natalFormationAt])),
                    "phaseStart": callFn(v19_fact_time_context_isoUtc, <dynamic>[$phaseStart]),
                    "phaseEnd": callFn(v19_fact_time_context_isoUtc, <dynamic>[$phaseEnd]),
                    "lunarQualification": (truth($strengthenedJupiter) ? "strengthened" : $lunarQualification),
                    ...fields($solarNeptuneNatalEvidence),
                    "hasSolarNeptuneExact": (truth($neptuneConjunction)
                        ? both(
                            relation(get($window, "start"), "<=", $formationAt),
                            () => relation($formationAt, "<", get($window, "end")),
                          )
                        : absent),
                    "natalFinancialProfile": maybeGet($natalFinancialContext, "profile"),
                    "natalFinancialState": maybeGet($natalFinancialContext, "natalFinancialState"),
                    "natalFinancialContext": $natalFinancialContext,
                    "hasNatalFinancialRulerAffliction": both(
                      $natalFinancialContext,
                      () => relation(get(get($natalFinancialContext, "rulerAfflictions"), "length"), ">", 0),
                    ),
                    "hasNatalSecondRulerTwelfthHouseAffliction": both(
                      $natalFinancialContext,
                      () => relation(
                        get(get($natalFinancialContext, "secondRulerTwelfthHouseAfflictions"), "length"),
                        ">",
                        0,
                      ),
                    ),
                    "natalAspectProfile":
                        (((truth($jupiterConjunction) || truth($neptuneTrine)) || truth($neptuneConjunction))
                        ? get($leo, "natalAspectProfile")
                        : absent),
                    "natalNeptuneCreativeTestimonies": $natalNeptuneCreativeTestimonies,
                    "hasNatalNeptuneCreativeTestimony": both(
                      $natalNeptuneCreativeTestimonies,
                      () => relation(get($natalNeptuneCreativeTestimonies, "length"), ">", 0),
                    ),
                    "natalNeptuneDevotionalContacts": $natalNeptuneDevotionalContacts,
                    "hasNatalNeptuneDevotionalContact": both(
                      $natalNeptuneDevotionalContacts,
                      () => relation(get($natalNeptuneDevotionalContacts, "length"), ">", 0),
                    ),
                    "natalMercuryVenusArtisticContacts": $natalMercuryVenusArtisticContacts,
                    "hasNatalMercuryVenusArtisticContact": both(
                      $natalMercuryVenusArtisticContacts,
                      () => relation(get($natalMercuryVenusArtisticContacts, "length"), ">", 0),
                    ),
                    "natalSunNeptuneCreativeContacts": $natalSunNeptuneCreativeContacts,
                    "hasNatalSunNeptuneCreativeContact": both(
                      $natalSunNeptuneCreativeContacts,
                      () => relation(get($natalSunNeptuneCreativeContacts, "length"), ">", 0),
                    ),
                    "natalJupiterAfflictionChecked": (truth($jupiterConjunction) ? true : absent),
                    "natalJupiterAfflictionContacts": (truth($jupiterConjunction)
                        ? get($leo, "natalJupiterAfflictionContacts")
                        : absent),
                  },
                },
                $witness,
              ]);
            }
          }
          if (!truth(get($rows, "length"))) {
            invoke($writer, "add", <dynamic>[
              $window,
              <String, dynamic>{
                "scope": "progressed",
                "factType": $factType,
                "subjectIds": <dynamic>["western:candidate:0", "Sun"],
                "normalizedPayload": <String, dynamic>{...fields($factPolicy), "observed": false},
              },
              $witness,
            ]);
          }
        }
      }
    }
    dynamic $monthlyFrame =
        (((truth($lunarMonthly) && truth((maybeGet(get($sourceHouses, "placidus"), "status") == "ready"))) &&
            truth((maybeGet(get($sourceHouses, "frame"), "birthAt") == get($leo, "birthAt"))))
        ? <String, dynamic>{
            "birthAt": get($leo, "birthAt"),
            "natal": get($leo, "natalContext"),
            "natalCusps": get(get($sourceHouses, "placidus"), "cusps"),
            "annual": callFn(v80_leo_lunar_houses_leoAnnualHouseFrames, <dynamic>[
              $window,
              get($sourceHouses, "frame"),
            ]),
          }
        : absent);
    dynamic $source = invoke($writer, "raw", <dynamic>[
      <String, dynamic>{"policy": get($leo, "policy"), "calculation": $leo},
    ]);
    dynamic $lunarObservation = <String, dynamic>{
      "profile": get(get($leo, "policy"), "lunarExactObservationProfile"),
      "progressionPolicy": get(get($leo, "policy"), "timeKey"),
      "zodiac": get(get($leo, "policy"), "zodiac"),
      "progressedBody": "Moon",
      "coordinate": "ecliptic_longitude",
    };
    dynamic $mutualObservation = <String, dynamic>{
      "profile": get(get($leo, "policy"), "mutualExactObservationProfile"),
      "progressionPolicy": get(get($leo, "policy"), "timeKey"),
      "zodiac": get(get($leo, "policy"), "zodiac"),
      "coordinate": "ecliptic_longitude",
      "targetKind": "natal",
    };
    dynamic $lunarExactObserved = false;
    dynamic $mutualExactObserved = false;
    invoke($writer, "add", <dynamic>[
      $window,
      <String, dynamic>{
        "scope": "natal",
        "factType": "leo_natal_context",
        "subjectIds": <dynamic>["western:candidate:0"],
        "normalizedPayload": get($leo, "natalContext"),
      },
      $source,
    ]);
    for (final loop60 in valuesOf(
      invoke(
        <dynamic>[...valuesOf(get($leo, "intervals")), ...valuesOf(get($leo, "progressedPairs"))],
        "entries",
        <dynamic>[],
      ),
    )) {
      final temp61 = valuesOf(loop60).toList();
      dynamic $index = arg(temp61, 0);
      dynamic $band = arg(temp61, 1);
      {
        final temp62 = $band;
        dynamic $_start = get(temp62, "start");
        dynamic $_end = get(temp62, "end");
        dynamic $_times = get(temp62, "exactTimes");
        dynamic $sourceBandStart = get(temp62, "sourceBandStart");
        dynamic $payload = omit(temp62, ["start", "end", "exactTimes", "sourceBandStart"]);
        dynamic $parentSignalId = invoke(
          <dynamic>[
            "leo-source",
            get($band, "targetKind"),
            get($band, "progressedBody"),
            get($band, "natalTargetId"),
            get($band, "aspectType"),
            fallback($sourceBandStart, () => get($band, "start")),
          ],
          "join",
          <dynamic>[":"],
        );
        dynamic $subjects = <dynamic>["western:candidate:0", get($band, "progressedBody"), get($band, "natalTargetId")];
        dynamic $creativeAspectHasExact = both(
          get($band, "natalNeptuneCreativeTestimonies"),
          () => relation(get(get($band, "exactTimes"), "length"), ">", 0),
        );
        dynamic $marsNeptuneConjunction = both(
          both(
            both((get($band, "targetKind") == "natal"), () => (get($band, "progressedBody") == "Mars")),
            () => (get($band, "natalTargetId") == "Neptune"),
          ),
          () => (get($band, "aspectType") == "conjunction"),
        );
        dynamic $venusNeptuneSemisextile = both(
          both(
            both((get($band, "targetKind") == "natal"), () => (get($band, "progressedBody") == "Venus")),
            () => (get($band, "natalTargetId") == "Neptune"),
          ),
          () => (get($band, "aspectType") == "semisextile"),
        );
        dynamic $aspectFact = <String, dynamic>{
          "scope": "progressed",
          "factType": "leo_progressed_aspect",
          "subjectIds": $subjects,
          "parentSignalId": $parentSignalId,
          "normalizedPayload": <String, dynamic>{
            ...fields($payload),
            "sourceBandIndex": $index,
            "hasMarsNeptuneConjunctionExact": (truth((get($band, "progressedBody") == "Mars"))
                ? $creativeAspectHasExact
                : absent),
            "hasMercuryNeptuneSextileExact":
                ((truth((get($band, "progressedBody") == "Mercury")) && truth((get($band, "aspectType") == "sextile")))
                ? $creativeAspectHasExact
                : absent),
            "hasVenusNeptuneSemisextileExact": (truth($venusNeptuneSemisextile)
                ? relation(get(get($band, "exactTimes"), "length"), ">", 0)
                : absent),
          },
        };
        invoke($writer, "add", <dynamic>[$band, $aspectFact, $source]);
        for (final loop63 in valuesOf(get($band, "exactTimes"))) {
          dynamic $at = loop63;
          {
            dynamic $epoch = invoke(mathClass, "round", <dynamic>[
              callFn(v26_western_progressions_progressionEpoch, <dynamic>[get($leo, "birthAt"), $at]),
            ]);
            dynamic $isParallel = (get($band, "coordinate") == "equatorial_declination_of_date");
            dynamic $position = callFn(v67_leo_source_context_readLeoMovingPosition, <dynamic>[
              get($band, "progressedBody"),
              $epoch,
            ]);
            dynamic $target = (truth((get($band, "targetKind") == "progressed"))
                ? callFn(v67_leo_source_context_readLeoMovingPosition, <dynamic>[get($band, "natalTargetId"), $epoch])
                : absent);
            dynamic $angle = maybeGet(
              invoke(v26_western_progressions_progressedAspects, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $aspect = arg(argv, 0);
                  return (get($aspect, "type") == get($band, "aspectType"));
                },
              ]),
              "angle",
            );
            dynamic $targetLongitude = fallback(maybeGet($target, "longitude"), () => get($band, "natalLongitude"));
            dynamic $targetDeclination = fallback(
              maybeGet($target, "declination"),
              () => get($band, "natalDeclination"),
            );
            dynamic $separation = (truth($isParallel)
                ? callFn(v67_leo_source_context_leoParallelDifference, <dynamic>[
                    get($position, "declination"),
                    $targetDeclination,
                  ])
                : invoke(mathClass, "abs", <dynamic>[
                    (callFn(v115_western_angleDistance, <dynamic>[get($position, "longitude"), $targetLongitude]) -
                        $angle),
                  ]));
            invoke($writer, "add", <dynamic>[
              $band,
              <String, dynamic>{
                "scope": "progressed",
                "factType": "leo_progressed_aspect_exact",
                "subjectIds": $subjects,
                "parentSignalId": $parentSignalId,
                "exactInstant": callFn(v19_fact_time_context_isoUtc, <dynamic>[$at]),
                "timePrecision": "second",
                "normalizedPayload": <String, dynamic>{
                  ...fields($payload),
                  "sourceBandIndex": $index,
                  "progressedLongitude": (truth($isParallel) ? absent : get($position, "longitude")),
                  "progressedBodySign": (truth((get($band, "progressedBodySign") == absent))
                      ? absent
                      : invoke(mathClass, "floor", <dynamic>[(get($position, "longitude") / 30)])),
                  "progressedDeclination": (truth($isParallel) ? get($position, "declination") : absent),
                  "targetLongitude": (truth($isParallel) ? absent : maybeGet($target, "longitude")),
                  "targetDeclination": (truth($isParallel) ? maybeGet($target, "declination") : absent),
                  "separation": $separation,
                },
              },
              $source,
            ]);
            if (((((((truth($annual) && truth($marsNeptuneConjunction)) && truth(($targetLongitude != absent))) &&
                            truth(relation($separation, "<=", 0.00001))) &&
                        truth(
                          (invoke(mathClass, "floor", <dynamic>[(get($position, "longitude") / 30)]) ==
                              invoke(mathClass, "floor", <dynamic>[($targetLongitude / 30)])),
                        )) &&
                    truth(relation(get($band, "start"), "<=", $at))) &&
                truth(relation($at, "<", get($band, "end"))))) {
              dynamic $natalBodies = get(get($leo, "natalContext"), "bodies");
              dynamic $natalElementMajority = invoke(
                invoke(
                  <dynamic>["fire", "earth", "air", "water"],
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $element = arg(argv, 0);
                      dynamic $index = arg(argv, 1);
                      return <String, dynamic>{
                        "element": $element,
                        "totalBodies": get($natalBodies, "length"),
                        "bodies": invoke(
                          invoke($natalBodies, "filter", <dynamic>[
                            (dynamic self, List argv) {
                              final temp66 = arg(argv, 0);
                              dynamic $sign = get(temp66, "sign");
                              return (remainder($sign, 4) == $index);
                            },
                          ]),
                          "map",
                          <dynamic>[
                            (dynamic self, List argv) {
                              final temp65 = arg(argv, 0);
                              dynamic $body = get(temp65, "body");
                              return $body;
                            },
                          ],
                        ),
                      };
                    },
                  ],
                ),
                "find",
                <dynamic>[
                  (dynamic self, List argv) {
                    final temp64 = arg(argv, 0);
                    dynamic $bodies = get(temp64, "bodies");
                    dynamic $totalBodies = get(temp64, "totalBodies");
                    return relation(get($bodies, "length"), ">", ($totalBodies / 2));
                  },
                ],
              );
              invoke($writer, "add", <dynamic>[
                <String, dynamic>{
                  "start": $at,
                  "end": invoke(mathClass, "min", <dynamic>[plus($at, 1000), get($band, "end")]),
                },
                <String, dynamic>{
                  ...fields($aspectFact),
                  "exactInstant": callFn(v19_fact_time_context_isoUtc, <dynamic>[$at]),
                  "timePrecision": "second",
                  "normalizedPayload": <String, dynamic>{
                    ...fields(get($aspectFact, "normalizedPayload")),
                    "isMarsNeptuneConjunctionPoint": true,
                    "conjunctionSign": invoke(mathClass, "floor", <dynamic>[($targetLongitude / 30)]),
                    "natalMarsNeptuneElementMajority": fallback(
                      maybeGet($natalElementMajority, "element"),
                      () => "none",
                    ),
                    "natalMarsNeptuneElementMajorityWitness": $natalElementMajority,
                  },
                },
                $source,
              ]);
            }
            if (((truth($lunarMonthly) && truth((get($band, "progressedBody") == "Moon"))) && !truth($isParallel))) {
              ($lunarExactObserved = true);
              invoke($writer, "add", <dynamic>[
                <String, dynamic>{
                  "start": $at,
                  "end": invoke(mathClass, "min", <dynamic>[plus($at, 1000), get($window, "end")]),
                },
                <String, dynamic>{
                  "scope": "progressed",
                  "factType": "leo_lunar_exact_observation",
                  "subjectIds": $subjects,
                  "parentSignalId": $parentSignalId,
                  "exactInstant": callFn(v19_fact_time_context_isoUtc, <dynamic>[$at]),
                  "timePrecision": "second",
                  "normalizedPayload": <String, dynamic>{
                    ...fields($lunarObservation),
                    "observed": true,
                    "natalTargetId": get($band, "natalTargetId"),
                    "targetKind": get($band, "targetKind"),
                    "aspectType": get($band, "aspectType"),
                    "progressedLongitude": get($position, "longitude"),
                    "targetLongitude": $targetLongitude,
                    "natalAspectProfile": both(
                      get($band, "lunarNeptuneTestimonies"),
                      () => get($band, "natalAspectProfile"),
                    ),
                    "lunarNeptuneTestimonies": get($band, "lunarNeptuneTestimonies"),
                    "hasLunarNeptuneTestimony": both(
                      get($band, "lunarNeptuneTestimonies"),
                      () => relation(get(get($band, "lunarNeptuneTestimonies"), "length"), ">", 0),
                    ),
                    "lunarNeptuneDevotionalContacts": get($band, "lunarNeptuneDevotionalContacts"),
                    "hasLunarNeptuneDevotionalContact": both(
                      get($band, "lunarNeptuneDevotionalContacts"),
                      () => relation(get(get($band, "lunarNeptuneDevotionalContacts"), "length"), ">", 0),
                    ),
                    "natalSunNeptuneCreativeContacts": get($band, "natalSunNeptuneCreativeContacts"),
                    "hasNatalSunNeptuneCreativeContact": both(
                      get($band, "natalSunNeptuneCreativeContacts"),
                      () => relation(get(get($band, "natalSunNeptuneCreativeContacts"), "length"), ">", 0),
                    ),
                    "natalTargetHouse":
                        ((truth((get($band, "natalTargetId") == "Neptune")) &&
                            truth((get($band, "aspectType") == "quincunx")))
                        ? get($band, "natalTargetHouse")
                        : absent),
                    "natalNeptuneApproachingAscendant": get($band, "natalNeptuneApproachingAscendant"),
                    "natalNeptuneAscendantApproach": get($band, "natalNeptuneAscendantApproach"),
                    "natalSquareOppositionBodies":
                        ((truth(get($band, "lunarNeptuneTestimonies")) &&
                            truth((get($band, "aspectType") == "sesquiquadrate")))
                        ? get($band, "natalSquareOppositionBodies")
                        : absent),
                    "appendixDate": callFn(v67_leo_source_context_readLeoAppendixDate, <dynamic>[
                      get($leo, "birthAt"),
                      $epoch,
                    ]),
                  },
                },
                $source,
              ]);
            }
            if (((((truth($annual) && !truth($isParallel)) && truth((get($band, "targetKind") == "natal"))) &&
                    truth((get($band, "progressedBody") != "Moon"))) &&
                truth((get($band, "progressedBody") != "Sun")))) {
              dynamic $mercuryNeptuneSextile = both(
                both((get($band, "progressedBody") == "Mercury"), () => (get($band, "natalTargetId") == "Neptune")),
                () => (get($band, "aspectType") == "sextile"),
              );
              dynamic $mercuryNeptuneTrine = both(
                both((get($band, "progressedBody") == "Mercury"), () => (get($band, "natalTargetId") == "Neptune")),
                () => (get($band, "aspectType") == "trine"),
              );
              dynamic $hasMercuryNeptuneArtisticBasis = either(
                either(
                  either(
                    get($band, "hasNatalNeptuneCreativeTestimony"),
                    () => get($band, "hasNatalMercuryVenusArtisticContact"),
                  ),
                  () => (get($band, "natalTargetHouse") == 1),
                ),
                () => (get($band, "natalTargetHouse") == 3),
              );
              dynamic $marsNeptuneSemisquare = both(
                both((get($band, "progressedBody") == "Mars"), () => (get($band, "natalTargetId") == "Neptune")),
                () => (get($band, "aspectType") == "semisquare"),
              );
              dynamic $natalAfflictedBodies = (truth($mercuryNeptuneTrine)
                  ? get($band, "natalAfflictedBodies")
                  : absent);
              dynamic $natalAfflictionsChecked = (truth(invoke(arrayFn, "isArray", <dynamic>[$natalAfflictedBodies]))
                  ? true
                  : absent);
              dynamic $natalPairAspects = ((truth($marsNeptuneSemisquare) || truth($venusNeptuneSemisextile))
                  ? get($band, "natalPairAspects")
                  : absent);
              dynamic $natalPairAspectTypes = both($natalPairAspects, () => get($band, "natalPairAspectTypes"));
              dynamic $natalPairAspectsChecked = (truth(invoke(arrayFn, "isArray", <dynamic>[$natalPairAspects]))
                  ? true
                  : absent);
              dynamic $natalPairHarmonious = (truth($marsNeptuneSemisquare)
                  ? maybeInvoke($natalPairAspects, "some", <dynamic>[
                      (dynamic self, List argv) {
                        final temp67 = arg(argv, 0);
                        dynamic $aspect = get(temp67, "aspect");
                        return invoke(<dynamic>["semisextile", "sextile", "trine"], "includes", <dynamic>[$aspect]);
                      },
                    ])
                  : absent);
              ($mutualExactObserved = true);
              invoke($writer, "add", <dynamic>[
                <String, dynamic>{
                  "start": $at,
                  "end": invoke(mathClass, "min", <dynamic>[plus($at, 1000), get($window, "end")]),
                },
                <String, dynamic>{
                  "scope": "progressed",
                  "factType": "leo_mutual_exact_observation",
                  "subjectIds": $subjects,
                  "parentSignalId": $parentSignalId,
                  "exactInstant": callFn(v19_fact_time_context_isoUtc, <dynamic>[$at]),
                  "timePrecision": "second",
                  "normalizedPayload": <String, dynamic>{
                    ...fields($mutualObservation),
                    "observed": true,
                    "progressedBody": get($band, "progressedBody"),
                    "natalTargetId": get($band, "natalTargetId"),
                    "aspectType": get($band, "aspectType"),
                    "progressedLongitude": get($position, "longitude"),
                    "targetLongitude": $targetLongitude,
                    "natalAspectProfile":
                        ((((truth($mercuryNeptuneSextile) || truth(get($band, "natalMercuryNeptuneTestimonies"))) ||
                                truth($natalAfflictionsChecked)) ||
                            truth($natalPairAspectsChecked))
                        ? get($band, "natalAspectProfile")
                        : absent),
                    "natalMercuryNeptuneTestimonies": get($band, "natalMercuryNeptuneTestimonies"),
                    "hasNatalMercuryNeptuneTestimony": get($band, "hasNatalMercuryNeptuneTestimony"),
                    "natalMercuryContactBodies": get($band, "natalMercuryContactBodies"),
                    "hasSoleNatalMercuryNeptuneContact": get($band, "hasSoleNatalMercuryNeptuneContact"),
                    "natalAfflictionsChecked": $natalAfflictionsChecked,
                    "natalAfflictedBodies": $natalAfflictedBodies,
                    "natalPairAspectsChecked": $natalPairAspectsChecked,
                    "natalPairAspectTypes": $natalPairAspectTypes,
                    "natalPairHarmonious": $natalPairHarmonious,
                    "natalPairAspects": $natalPairAspects,
                    "natalVenusNeptuneAfflictionState": get($band, "natalVenusNeptuneAfflictionState"),
                    "natalVenusNeptuneVariableContact": get($band, "natalVenusNeptuneVariableContact"),
                    "natalVenusNeptuneLiteraryConjunction": get($band, "natalVenusNeptuneLiteraryConjunction"),
                    "mercuryNeptuneArtisticBasis": (truth($mercuryNeptuneSextile)
                        ? (truth($hasMercuryNeptuneArtisticBasis) ? "qualified" : "unreviewed")
                        : absent),
                    "hasMercuryNeptuneDevotionalBasis": (truth($mercuryNeptuneSextile)
                        ? callFn(booleanFn, <dynamic>[
                            maybeInvoke(get($band, "natalNeptuneArtContacts"), "some", <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $row = arg(argv, 0);
                                return (get($row, "other") == "Jupiter");
                              },
                            ]),
                          ])
                        : absent),
                    "natalTargetHouse": ((truth($venusNeptuneSemisextile) || truth($mercuryNeptuneSextile))
                        ? get($band, "natalTargetHouse")
                        : absent),
                  },
                },
                $source,
              ]);
            }
          }
        }
      }
    }
    if ((truth($lunarMonthly) && !truth($lunarExactObserved))) {
      invoke($writer, "add", <dynamic>[
        $window,
        <String, dynamic>{
          "scope": "progressed",
          "factType": "leo_lunar_exact_observation",
          "subjectIds": <dynamic>["western:candidate:0", "Moon"],
          "normalizedPayload": <String, dynamic>{...fields($lunarObservation), "observed": false},
        },
        $source,
      ]);
    }
    if ((truth($annual) && !truth($mutualExactObserved))) {
      invoke($writer, "add", <dynamic>[
        $window,
        <String, dynamic>{
          "scope": "progressed",
          "factType": "leo_mutual_exact_observation",
          "subjectIds": <dynamic>["western:candidate:0"],
          "normalizedPayload": <String, dynamic>{...fields($mutualObservation), "observed": false},
        },
        $source,
      ]);
    }
    for (final loop68 in valuesOf(get($leo, "lunarContacts"))) {
      dynamic $link = loop68;
      {
        invoke($writer, "add", <dynamic>[
          $link,
          <String, dynamic>{
            "scope": "progressed",
            "factType": "leo_lunar_contact",
            "subjectIds": <dynamic>[
              "western:candidate:0",
              get($link, "progressedBody"),
              get($link, "natalTargetId"),
              get($link, "lunarTargetId"),
            ],
            "normalizedPayload": <String, dynamic>{
              ...fields($link),
              "profile": get(get($leo, "policy"), "profile"),
              "lunarExactTimes": invoke(get($link, "lunarExactTimes"), "map", <dynamic>[v19_fact_time_context_isoUtc]),
            },
          },
          $source,
        ]);
      }
    }
    dynamic $lunarHouseRaw = (truth((get($lunarHouses, "status") == "ready"))
        ? invoke($writer, "raw", <dynamic>[
            <String, dynamic>{"policy": get($lunarHouses, "policy"), "calculation": $lunarHouses},
          ])
        : absent);
    if (truth(
      invoke(<dynamic>["month", "year"], "includes", <dynamic>[get(get($time, "displayWindow"), "periodType")]),
    )) {
      for (final loop69 in valuesOf(
        callFn(v70_leo_lunar_conditions_buildLeoLunarConditions, <dynamic>[
          <dynamic>[...valuesOf(get($leo, "intervals")), ...valuesOf(get($leo, "progressedPairs"))],
          get($leo, "progressedSolarDignities"),
          get($leo, "natalBridgeBands"),
          get($leo, "progressedPairs"),
          get($leo, "slowContraryPairs"),
          get($leo, "additionalNatalContraryPairs"),
          (truth((get($lunarHouses, "status") == "ready")) ? get($lunarHouses, "studyBands") : absent),
        ]),
      )) {
        final temp70 = loop69;
        dynamic $start = get(temp70, "start");
        dynamic $end = get(temp70, "end");
        dynamic $base = get(temp70, "base");
        dynamic $contacts = get(temp70, "contacts");
        dynamic $natalState = get(temp70, "natalState");
        dynamic $progressedState = get(temp70, "progressedState");
        dynamic $sameLayerLunarState = get(temp70, "sameLayerLunarState");
        dynamic $hasCleanLunarJupiterSupport = get(temp70, "hasCleanLunarJupiterSupport");
        dynamic $hasMarsSaturnReviewedMixedOrFavourableMoon = get(temp70, "hasMarsSaturnReviewedMixedOrFavourableMoon");
        dynamic $hasMarsSaturnTrineAtParallel = get(temp70, "hasMarsSaturnTrineAtParallel");
        dynamic $hasMarsSaturnAdverseLunarActivation = get(temp70, "hasMarsSaturnAdverseLunarActivation");
        dynamic $exactCleanMarsSaturnAdverseMoon = get(temp70, "exactCleanMarsSaturnAdverseMoon");
        dynamic $hasExactCleanMarsSaturnAdverseMoon = get(temp70, "hasExactCleanMarsSaturnAdverseMoon");
        dynamic $exactCleanMarsJupiterOtherAdverseMoon = get(temp70, "exactCleanMarsJupiterOtherAdverseMoon");
        dynamic $hasExactCleanMarsJupiterOtherAdverseMoon = get(temp70, "hasExactCleanMarsJupiterOtherAdverseMoon");
        dynamic $exactCleanNeptuneLunarSesquiquadrate = get(temp70, "exactCleanNeptuneLunarSesquiquadrate");
        dynamic $hasExactCleanNeptuneLunarSesquiquadrate = get(temp70, "hasExactCleanNeptuneLunarSesquiquadrate");
        dynamic $exactCleanNeptuneLunarSemisquare = get(temp70, "exactCleanNeptuneLunarSemisquare");
        dynamic $hasExactCleanNeptuneLunarSemisquare = get(temp70, "hasExactCleanNeptuneLunarSemisquare");
        dynamic $marsJupiterAdverseLunarParallelContacts = get(temp70, "marsJupiterAdverseLunarParallelContacts");
        dynamic $hasMarsJupiterAdverseLunarParallelActivation = get(
          temp70,
          "hasMarsJupiterAdverseLunarParallelActivation",
        );
        dynamic $hasMarsSaturnAdverseLunarParallelActivation = get(
          temp70,
          "hasMarsSaturnAdverseLunarParallelActivation",
        );
        dynamic $marsSaturnAdverseLunarParallelContacts = get(temp70, "marsSaturnAdverseLunarParallelContacts");
        dynamic $hasOtherSameLayerLunarContacts = get(temp70, "hasOtherSameLayerLunarContacts");
        dynamic $monthlyThemeEvidence = get(temp70, "monthlyThemeEvidence");
        dynamic $monthlyLunarQualification = get(temp70, "monthlyLunarQualification");
        dynamic $lunarFavourableTargets = get(temp70, "lunarFavourableTargets");
        dynamic $lunarAdverseTargets = get(temp70, "lunarAdverseTargets");
        dynamic $lunarLinkedBodies = get(temp70, "lunarLinkedBodies");
        dynamic $exactLunarLinkedBodies = get(temp70, "exactLunarLinkedBodies");
        dynamic $exactSolarLinkedBodies = get(temp70, "exactSolarLinkedBodies");
        dynamic $exactSolarEndpointContacts = get(temp70, "exactSolarEndpointContacts");
        dynamic $luminaryLinks = get(temp70, "luminaryLinks");
        dynamic $luminaryLinkedBodies = get(temp70, "luminaryLinkedBodies");
        dynamic $exactUranianSensitivityDirection = get(temp70, "exactUranianSensitivityDirection");
        dynamic $concurrentUranianSensitivityDirection = get(temp70, "concurrentUranianSensitivityDirection");
        dynamic $hasConcurrentUranianSensitivityDirection = get(temp70, "hasConcurrentUranianSensitivityDirection");
        dynamic $venusNeptuneSensitivityDirection = get(temp70, "venusNeptuneSensitivityDirection");
        dynamic $hasExactVenusNeptuneSensitivityDirection = get(temp70, "hasExactVenusNeptuneSensitivityDirection");
        dynamic $hasUranianMoonSolarActivation = get(temp70, "hasUranianMoonSolarActivation");
        dynamic $progressedVenusNeptuneSensitivityDirection = get(temp70, "progressedVenusNeptuneSensitivityDirection");
        dynamic $hasExactProgressedVenusNeptuneSensitivityDirection = get(
          temp70,
          "hasExactProgressedVenusNeptuneSensitivityDirection",
        );
        dynamic $moonNeptuneSensitivityDirection = get(temp70, "moonNeptuneSensitivityDirection");
        dynamic $hasExactMoonNeptuneSensitivityDirection = get(temp70, "hasExactMoonNeptuneSensitivityDirection");
        dynamic $hasVenusUranusParallelAtFormation = get(temp70, "hasVenusUranusParallelAtFormation");
        dynamic $uranianLunarParallelActivation = get(temp70, "uranianLunarParallelActivation");
        dynamic $hasUranianLunarParallelActivation = get(temp70, "hasUranianLunarParallelActivation");
        dynamic $venusLunarParallelActivation = get(temp70, "venusLunarParallelActivation");
        dynamic $hasVenusLunarParallelActivation = get(temp70, "hasVenusLunarParallelActivation");
        dynamic $favourableNatalNeptuneLunarContacts = get(temp70, "favourableNatalNeptuneLunarContacts");
        dynamic $hasFavourableNatalNeptuneLunarContact = get(temp70, "hasFavourableNatalNeptuneLunarContact");
        dynamic $mercuryNeptuneLunarSupportState = get(temp70, "mercuryNeptuneLunarSupportState");
        dynamic $adverseSequence = get(temp70, "adverseSequence");
        dynamic $hasSameLayerAdverseSequence = get(temp70, "hasSameLayerAdverseSequence");
        dynamic $hasFavourableLunarLink = get(temp70, "hasFavourableLunarLink");
        dynamic $directionSupportState = get(temp70, "directionSupportState");
        dynamic $supportingDirections = get(temp70, "supportingDirections");
        dynamic $mutualSupportReviewProfile = get(temp70, "mutualSupportReviewProfile");
        dynamic $unreviewedMutualMajorDirections = get(temp70, "unreviewedMutualMajorDirections");
        dynamic $hasUnreviewedMutualMajorDirection = get(temp70, "hasUnreviewedMutualMajorDirection");
        dynamic $venusJupiterLunarLinkState = get(temp70, "venusJupiterLunarLinkState");
        dynamic $venusJupiterEffectState = get(temp70, "venusJupiterEffectState");
        dynamic $venusJupiterSupportScope = get(temp70, "venusJupiterSupportScope");
        dynamic $speculationDirections = get(temp70, "speculationDirections");
        dynamic $speculationLunarState = get(temp70, "speculationLunarState");
        dynamic $speculationMajorState = get(temp70, "speculationMajorState");
        dynamic $speculationDirectionState = get(temp70, "speculationDirectionState");
        dynamic $travelDirections = get(temp70, "travelDirections");
        dynamic $travelDirectionState = get(temp70, "travelDirectionState");
        dynamic $correspondenceDirections = get(temp70, "correspondenceDirections");
        dynamic $correspondenceDirectionState = get(temp70, "correspondenceDirectionState");
        dynamic $friendshipDirections = get(temp70, "friendshipDirections");
        dynamic $friendshipDirectionState = get(temp70, "friendshipDirectionState");
        dynamic $studyDirections = get(temp70, "studyDirections");
        dynamic $studyDirectionState = get(temp70, "studyDirectionState");
        dynamic $disputeDirections = get(temp70, "disputeDirections");
        dynamic $disputeDirectionState = get(temp70, "disputeDirectionState");
        dynamic $metaphysicalDirections = get(temp70, "metaphysicalDirections");
        dynamic $metaphysicalDirectionState = get(temp70, "metaphysicalDirectionState");
        dynamic $sunUranusParallelBackgroundOnly = get(temp70, "sunUranusParallelBackgroundOnly");
        dynamic $uranianMetaphysicalMinorMoonDirection = get(temp70, "uranianMetaphysicalMinorMoonDirection");
        dynamic $hasExactUranianMetaphysicalMinorMoonDirection = get(
          temp70,
          "hasExactUranianMetaphysicalMinorMoonDirection",
        );
        dynamic $uranianMetaphysicalMutualDirections = get(temp70, "uranianMetaphysicalMutualDirections");
        dynamic $hasUranianMetaphysicalMutualDirection = get(temp70, "hasUranianMetaphysicalMutualDirection");
        dynamic $uranianMetaphysicalSolarDirection = get(temp70, "uranianMetaphysicalSolarDirection");
        dynamic $hasExactUranianMetaphysicalSolarDirection = get(temp70, "hasExactUranianMetaphysicalSolarDirection");
        dynamic $uranianMetaphysicalSolarLunarDirection = get(temp70, "uranianMetaphysicalSolarLunarDirection");
        dynamic $hasUranianMetaphysicalSolarLunarWitness = get(temp70, "hasUranianMetaphysicalSolarLunarWitness");
        dynamic $uranianMetaphysicalMercuryDirection = get(temp70, "uranianMetaphysicalMercuryDirection");
        dynamic $hasExactUranianMetaphysicalMercuryDirection = get(
          temp70,
          "hasExactUranianMetaphysicalMercuryDirection",
        );
        dynamic $uranianMetaphysicalMoonDirection = get(temp70, "uranianMetaphysicalMoonDirection");
        dynamic $hasExactUranianMetaphysicalMoonDirection = get(temp70, "hasExactUranianMetaphysicalMoonDirection");
        dynamic $hasVerifiedUranianMetaphysicalMoonHouse = get(temp70, "hasVerifiedUranianMetaphysicalMoonHouse");
        dynamic $uranianMetaphysicalMoonHouse = get(temp70, "uranianMetaphysicalMoonHouse");
        dynamic $uranianMetaphysicalMoonHouseProfile = get(temp70, "uranianMetaphysicalMoonHouseProfile");
        dynamic $uranianMetaphysicalMoonConjunction = get(temp70, "uranianMetaphysicalMoonConjunction");
        dynamic $hasExactUranianMetaphysicalMoonConjunction = get(temp70, "hasExactUranianMetaphysicalMoonConjunction");
        dynamic $uranianMetaphysicalMercuryLunarDirection = get(temp70, "uranianMetaphysicalMercuryLunarDirection");
        dynamic $hasUranianMetaphysicalMercuryLunarWitness = get(temp70, "hasUranianMetaphysicalMercuryLunarWitness");
        dynamic $uranianMetaphysicalVenusDirection = get(temp70, "uranianMetaphysicalVenusDirection");
        dynamic $hasExactUranianMetaphysicalVenusDirection = get(temp70, "hasExactUranianMetaphysicalVenusDirection");
        dynamic $exactAdverseMoonToNatalEndpoint = get(temp70, "exactAdverseMoonToNatalEndpoint");
        dynamic $hasExactAdverseMoonToNatalEndpoint = get(temp70, "hasExactAdverseMoonToNatalEndpoint");
        dynamic $exactAdverseMoonToProgressedEndpoint = get(temp70, "exactAdverseMoonToProgressedEndpoint");
        dynamic $hasExactAdverseMoonToProgressedEndpoint = get(temp70, "hasExactAdverseMoonToProgressedEndpoint");
        dynamic $hasCleanAdverseMoonNeptuneActivation = get(temp70, "hasCleanAdverseMoonNeptuneActivation");
        dynamic $exactFavourableMoonToNatalEndpoint = get(temp70, "exactFavourableMoonToNatalEndpoint");
        dynamic $hasExactFavourableMoonToNatalEndpoint = get(temp70, "hasExactFavourableMoonToNatalEndpoint");
        dynamic $exactFavourableMoonToProgressedEndpoint = get(temp70, "exactFavourableMoonToProgressedEndpoint");
        dynamic $hasExactFavourableMoonToProgressedEndpoint = get(temp70, "hasExactFavourableMoonToProgressedEndpoint");
        dynamic $relocationDirections = get(temp70, "relocationDirections");
        dynamic $relocationDirectionState = get(temp70, "relocationDirectionState");
        dynamic $crossChartSupportState = get(temp70, "crossChartSupportState");
        dynamic $crossChartDirections = get(temp70, "crossChartDirections");
        dynamic $hasOtherSameLayerDirection = get(temp70, "hasOtherSameLayerDirection");
        dynamic $otherDirection = get(temp70, "otherDirection");
        dynamic $hasAdverseSolarDirection = get(temp70, "hasAdverseSolarDirection");
        dynamic $concurrentSolarJupiterSquare = get(temp70, "concurrentSolarJupiterSquare");
        dynamic $sameLayerSolarDirectionState = get(temp70, "sameLayerSolarDirectionState");
        dynamic $lunarBridge = get(temp70, "lunarBridge");
        dynamic $hasLunarBridge = get(temp70, "hasLunarBridge");
        dynamic $progressedSolarContacts = get(temp70, "progressedSolarContacts");
        dynamic $hasProgressedSolarContact = get(temp70, "hasProgressedSolarContact");
        dynamic $progressedSolarDignity = get(temp70, "progressedSolarDignity");
        dynamic $contraryScope = get(temp70, "contraryScope");
        dynamic $contraryDirections = get(temp70, "contraryDirections");
        dynamic $unreviewedContraryDirections = get(temp70, "unreviewedContraryDirections");
        dynamic $contraryReviewState = get(temp70, "contraryReviewState");
        dynamic $contraryDecisionReady = get(temp70, "contraryDecisionReady");
        dynamic $hasReviewedContraryDirection = get(temp70, "hasReviewedContraryDirection");
        dynamic $exactNeptuneLunarContrary = get(temp70, "exactNeptuneLunarContrary");
        dynamic $natalOtherPlanetPairScope = get(temp70, "natalOtherPlanetPairScope");
        dynamic $progressedOtherPlanetPairScope = get(temp70, "progressedOtherPlanetPairScope");
        dynamic $progressedOtherPlanetContraryReviewState = get(temp70, "progressedOtherPlanetContraryReviewState");
        dynamic $progressedOtherPlanetContraryDirections = get(temp70, "progressedOtherPlanetContraryDirections");
        dynamic $progressedOtherPlanetUnreviewedDirections = get(temp70, "progressedOtherPlanetUnreviewedDirections");
        {
          final temp71 = $base;
          dynamic $progressedBody = get(temp71, "progressedBody");
          dynamic $natalTargetId = get(temp71, "natalTargetId");
          dynamic $aspectType = get(temp71, "aspectType");
          dynamic $profile = get(temp71, "profile");
          dynamic $kind = get(temp71, "kind");
          dynamic $zodiac = get(temp71, "zodiac");
          dynamic $targetKind = get(temp71, "targetKind");
          dynamic $progressionPolicy = get(temp71, "progressionPolicy");
          dynamic $coordinate = get(temp71, "coordinate");
          dynamic $parallelComparison = get(temp71, "parallelComparison");
          dynamic $allowedOrb = get(temp71, "allowedOrb");
          dynamic $pairRulershipProfile = get(temp71, "pairRulershipProfile");
          dynamic $natalAspectProfile = get(temp71, "natalAspectProfile");
          dynamic $natalPairAspects = get(temp71, "natalPairAspects");
          dynamic $natalPairAspectTypes = get(temp71, "natalPairAspectTypes");
          dynamic $natalSquareOppositionBodies = get(temp71, "natalSquareOppositionBodies");
          dynamic $natalSextileTrineBodies = get(temp71, "natalSextileTrineBodies");
          dynamic $natalMajorAspectContacts = get(temp71, "natalMajorAspectContacts");
          dynamic $mercuryNeptuneOffset = get(temp71, "mercuryNeptuneOffset");
          dynamic $mercuryBehindNeptune = get(temp71, "mercuryBehindNeptune");
          dynamic $natalNeptuneElevation = get(temp71, "natalNeptuneElevation");
          dynamic $natalNeptuneClosestToMidheaven = get(temp71, "natalNeptuneClosestToMidheaven");
          dynamic $natalNeptuneBeforeAngularCusp = get(temp71, "natalNeptuneBeforeAngularCusp");
          dynamic $natalNeptuneSoleLuminaryContacts = get(temp71, "natalNeptuneSoleLuminaryContacts");
          dynamic $hasNatalNeptuneSoleLuminaryContact = get(temp71, "hasNatalNeptuneSoleLuminaryContact");
          dynamic $natalMercuryDomicileAngular = get(temp71, "natalMercuryDomicileAngular");
          dynamic $natalMarsJupiterProminence = get(temp71, "natalMarsJupiterProminence");
          dynamic $natalMutualDomicileExchange = get(temp71, "natalMutualDomicileExchange");
          dynamic $natalMutualDomicileSigns = get(temp71, "natalMutualDomicileSigns");
          dynamic $isSolarJupiterConjunction = both(
            both(($progressedBody == "Sun"), () => ($natalTargetId == "Jupiter")),
            () => ($aspectType == "conjunction"),
          );
          dynamic $marsJupiterSquare = both(
            both(
              both(($progressedBody == "Mars"), () => ($natalTargetId == "Jupiter")),
              () => ($aspectType == "square"),
            ),
            () => ($targetKind == "natal"),
          );
          dynamic $isMarsUranusSextile = both(
            both(($progressedBody == "Mars"), () => ($natalTargetId == "Uranus")),
            () => ($aspectType == "sextile"),
          );
          dynamic $lunarJupiterParallel = both(
            both(($progressedBody == "Moon"), () => ($natalTargetId == "Jupiter")),
            () => ($aspectType == "parallel"),
          );
          dynamic $lunarSolarQuincunx = both(
            both(
              both(both($lunarMonthly, () => ($progressedBody == "Moon")), () => ($natalTargetId == "Sun")),
              () => ($aspectType == "quincunx"),
            ),
            () => ($targetKind == "natal"),
          );
          dynamic $mercuryJupiterExact = both(
            both(
              both(both($annual, () => ($progressedBody == "Mercury")), () => ($natalTargetId == "Jupiter")),
              () => either(($aspectType == "semisextile"), () => ($aspectType == "quincunx")),
            ),
            () => ($targetKind == "natal"),
          );
          dynamic $mercuryNeptuneSemisextile = both(
            both(
              both(both($annual, () => ($progressedBody == "Mercury")), () => ($natalTargetId == "Neptune")),
              () => ($aspectType == "semisextile"),
            ),
            () => ($targetKind == "natal"),
          );
          dynamic $mercuryUranusQuincunx = both(
            both(
              both(both($annual, () => ($progressedBody == "Mercury")), () => ($natalTargetId == "Uranus")),
              () => ($aspectType == "quincunx"),
            ),
            () => ($targetKind == "natal"),
          );
          dynamic $marsJupiterExact = both(
            both(both($annual, () => ($progressedBody == "Mars")), () => ($natalTargetId == "Jupiter")),
            () => either(
              ($aspectType == "quincunx"),
              () => both(($aspectType == "square"), () => ($targetKind == "natal")),
            ),
          );
          dynamic $marsSaturnSemisquare = both(
            both(
              both(both($annual, () => ($progressedBody == "Mars")), () => ($natalTargetId == "Saturn")),
              () => ($aspectType == "semisquare"),
            ),
            () => ($targetKind == "natal"),
          );
          dynamic $marsSaturnTrine = both(
            both(
              both(both($annual, () => ($progressedBody == "Mars")), () => ($natalTargetId == "Saturn")),
              () => ($aspectType == "trine"),
            ),
            () => ($targetKind == "natal"),
          );
          dynamic $venusJupiterConjunction = both(
            both(
              both(both($annual, () => ($progressedBody == "Venus")), () => ($natalTargetId == "Jupiter")),
              () => ($aspectType == "conjunction"),
            ),
            () => ($targetKind == "natal"),
          );
          dynamic $venusNeptuneExact = both(
            both(
              both(both($annual, () => ($progressedBody == "Venus")), () => ($natalTargetId == "Neptune")),
              () => either(($aspectType == "sextile"), () => ($aspectType == "trine")),
            ),
            () => ($targetKind == "natal"),
          );
          dynamic $venusUranusExact = both(
            both(both($annual, () => ($progressedBody == "Venus")), () => ($natalTargetId == "Uranus")),
            () => ($aspectType == "quincunx"),
          );
          dynamic $mutualExactChecked = either(
            either(
              either(
                either(
                  either(
                    either(
                      either(
                        either($mercuryJupiterExact, () => $mercuryNeptuneSemisextile),
                        () => $mercuryUranusQuincunx,
                      ),
                      () => $marsJupiterExact,
                    ),
                    () => $marsSaturnSemisquare,
                  ),
                  () => $marsSaturnTrine,
                ),
                () => $venusJupiterConjunction,
              ),
              () => $venusNeptuneExact,
            ),
            () => $venusUranusExact,
          );
          dynamic $exactInSlice = both(
            either($lunarSolarQuincunx, () => $mutualExactChecked),
            () => invoke(get($base, "exactTimes"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $at = arg(argv, 0);
                return both(relation($start, "<=", $at), () => relation($at, "<", $end));
              },
            ]),
          );
          dynamic $pairLuminaryLinksComplete = ((truth($marsSaturnSemisquare) && truth($luminaryLinks))
              ? both(
                  invoke($luminaryLinks, "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $link = arg(argv, 0);
                      return (get($link, "body") == "Sun");
                    },
                  ]),
                  () => invoke($luminaryLinks, "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $link = arg(argv, 0);
                      return (get($link, "body") == "Moon");
                    },
                  ]),
                )
              : absent);
          dynamic $natalFinancialContext =
              ((truth($lunarJupiterParallel) ||
                  ((truth(($progressedBody == "Sun")) && truth(($natalTargetId == "Neptune"))) &&
                      truth(invoke(<dynamic>["sextile", "trine"], "includes", <dynamic>[$aspectType]))))
              ? get($leo, "natalFinancialContext")
              : absent);
          dynamic $natalSolarContacts = both($progressedSolarContacts, () => get($leo, "natalSolarContacts"));
          dynamic $natalSolarDignity = both($progressedSolarContacts, () => get($leo, "natalSolarDignity"));
          dynamic $exactFrameEvidence = both(
            both($monthlyThemeEvidence, () => $monthlyFrame),
            () => callFn(v80_leo_lunar_houses_readLeoMonthlyLunarFrame, <dynamic>[
              $base,
              get($monthlyThemeEvidence, "lunarExactTimes"),
              $monthlyFrame,
            ]),
          );
          dynamic $moonSampleAt = invoke(mathClass, "floor", <dynamic>[plus($start, (($end - $start) / 2))]);
          dynamic $moonPosition =
              (((truth(($progressedBody == "Sun")) && truth(($natalTargetId == "Moon"))) &&
                  truth(($aspectType == "quincunx")))
              ? <String, dynamic>{
                  "targetKind": $targetKind,
                  "longitude": (truth(($targetKind == "progressed"))
                      ? get(
                          callFn(v67_leo_source_context_readLeoMovingPosition, <dynamic>[
                            "Moon",
                            invoke(mathClass, "round", <dynamic>[
                              callFn(v26_western_progressions_progressionEpoch, <dynamic>[
                                get($leo, "birthAt"),
                                $moonSampleAt,
                              ]),
                            ]),
                          ]),
                          "longitude",
                        )
                      : get($base, "natalLongitude")),
                  "sampleAt": (truth(($targetKind == "progressed"))
                      ? callFn(v19_fact_time_context_isoUtc, <dynamic>[$moonSampleAt])
                      : absent),
                }
              : absent);
          invoke($writer, "add", <dynamic>[
            <String, dynamic>{"start": $start, "end": $end},
            <String, dynamic>{
              "scope": "progressed",
              "factType": "leo_lunar_condition",
              "subjectIds": <dynamic>["western:candidate:0", $progressedBody, $natalTargetId],
              "parentSignalId": invoke(
                <dynamic>[
                  "leo-source",
                  $targetKind,
                  $progressedBody,
                  $natalTargetId,
                  $aspectType,
                  fallback(get($base, "sourceBandStart"), () => get($base, "start")),
                ],
                "join",
                <dynamic>[":"],
              ),
              "normalizedPayload": <String, dynamic>{
                "profile": $profile,
                "kind": $kind,
                "zodiac": $zodiac,
                "targetKind": $targetKind,
                "progressionPolicy": $progressionPolicy,
                "progressedBody": $progressedBody,
                "natalTargetId": $natalTargetId,
                "aspectType": $aspectType,
                "coordinate": $coordinate,
                "parallelComparison": $parallelComparison,
                "allowedOrb": $allowedOrb,
                "pairRulershipProfile": $pairRulershipProfile,
                "natalAspectProfile": $natalAspectProfile,
                "natalPairAspects": $natalPairAspects,
                "natalPairAspectTypes": $natalPairAspectTypes,
                "natalAbilityContacts": get($base, "natalAbilityContacts"),
                "natalAbilityTypes": get($base, "natalAbilityTypes"),
                "natalMercuryImpulsivenessContacts": get($base, "natalMercuryImpulsivenessContacts"),
                "hasNatalMercuryImpulsivenessTestimony": get($base, "hasNatalMercuryImpulsivenessTestimony"),
                "natalMercuryBroadStudyContacts": get($base, "natalMercuryBroadStudyContacts"),
                "hasNatalMercuryBroadStudyTestimony": get($base, "hasNatalMercuryBroadStudyTestimony"),
                "natalMoonJupiterPromise": get($base, "natalMoonJupiterPromise"),
                "hasNatalMoonJupiterPromise": get($base, "hasNatalMoonJupiterPromise"),
                "hasCleanLunarJupiterSupport": $hasCleanLunarJupiterSupport,
                "natalMarsJupiterProminence": $natalMarsJupiterProminence,
                "natalMarsJupiterProminentBody": maybeGet($natalMarsJupiterProminence, "candidate"),
                "natalMarsJupiterDominantBody": both(
                  $natalMarsJupiterProminence,
                  () => fallback(maybeGet(get($natalMarsJupiterProminence, "dominant"), "body"), () => "unselected"),
                ),
                "natalMarsJupiterSquareRepeated": (truth($marsJupiterSquare)
                    ? invoke($natalPairAspects, "some", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return (get($row, "aspect") == "square");
                        },
                      ])
                    : absent),
                "natalMutualDomicileExchange": $natalMutualDomicileExchange,
                "natalMutualDomicileSigns": $natalMutualDomicileSigns,
                "marsSaturnParallelBandObserved": get($base, "marsSaturnParallelBandObserved"),
                "marsSaturnNatalBalanceBasis": get($base, "marsSaturnNatalBalanceBasis"),
                "hasMarsSaturnReviewedMixedOrFavourableMoon": $hasMarsSaturnReviewedMixedOrFavourableMoon,
                "hasMarsSaturnTrineAtParallel": $hasMarsSaturnTrineAtParallel,
                "hasMarsSaturnAdverseLunarActivation": $hasMarsSaturnAdverseLunarActivation,
                "exactCleanMarsSaturnAdverseMoon": $exactCleanMarsSaturnAdverseMoon,
                "hasExactCleanMarsSaturnAdverseMoon": $hasExactCleanMarsSaturnAdverseMoon,
                "exactCleanMarsJupiterOtherAdverseMoon": $exactCleanMarsJupiterOtherAdverseMoon,
                "hasExactCleanMarsJupiterOtherAdverseMoon": $hasExactCleanMarsJupiterOtherAdverseMoon,
                "exactCleanNeptuneLunarSesquiquadrate": $exactCleanNeptuneLunarSesquiquadrate,
                "hasExactCleanNeptuneLunarSesquiquadrate": $hasExactCleanNeptuneLunarSesquiquadrate,
                "exactCleanNeptuneLunarSemisquare": $exactCleanNeptuneLunarSemisquare,
                "hasExactCleanNeptuneLunarSemisquare": $hasExactCleanNeptuneLunarSemisquare,
                "marsJupiterAdverseLunarParallelContacts": $marsJupiterAdverseLunarParallelContacts,
                "hasMarsJupiterAdverseLunarParallelActivation": $hasMarsJupiterAdverseLunarParallelActivation,
                "hasMarsSaturnAdverseLunarParallelActivation": $hasMarsSaturnAdverseLunarParallelActivation,
                "marsSaturnAdverseLunarParallelContacts": $marsSaturnAdverseLunarParallelContacts,
                "lunarProfile": get(v70_leo_lunar_conditions_leoLunarConditionPolicy, "profile"),
                "natalState": $natalState,
                "progressedState": $progressedState,
                "sameLayerLunarState": $sameLayerLunarState,
                "mutualExactInSlice": (truth($mutualExactChecked) ? $exactInSlice : absent),
                "pairLuminaryLinksComplete": $pairLuminaryLinksComplete,
                "monthlyLunarProfile": both(
                  $monthlyThemeEvidence,
                  () => get(v70_leo_lunar_conditions_leoLunarConditionPolicy, "monthlyTheme"),
                ),
                "monthlyLunarHasExact": (truth($lunarSolarQuincunx)
                    ? $exactInSlice
                    : maybeGet($monthlyThemeEvidence, "hasExact")),
                "monthlyLunarMajorState": maybeGet($monthlyThemeEvidence, "majorState"),
                "monthlyLunarHasUnopposedMajorSupport": maybeGet($monthlyThemeEvidence, "hasUnopposedMajorSupport"),
                "monthlyLunarQualification": (truth($lunarMonthly) ? $monthlyLunarQualification : absent),
                "monthlyLunarHasExactInOwnFrame": (truth(maybeGet($exactFrameEvidence, "length"))
                    ? true
                    : ((truth($exactFrameEvidence) && !truth(maybeGet($monthlyThemeEvidence, "hasExact")))
                          ? false
                          : absent)),
                "monthlyLunarFrameProfile": both(
                  both($monthlyFrame, () => $monthlyThemeEvidence),
                  () => get(v80_leo_lunar_houses_leoLunarHousePolicy, "monthlyAspectFrame"),
                ),
                "monthlyThemeEvidence": both(
                  $monthlyThemeEvidence,
                  () => <String, dynamic>{
                    ...fields($monthlyThemeEvidence),
                    "lunarExactTimes": invoke(get($monthlyThemeEvidence, "lunarExactTimes"), "map", <dynamic>[
                      v19_fact_time_context_isoUtc,
                    ]),
                    "exactFrames": maybeInvoke($exactFrameEvidence, "map", <dynamic>[
                      (dynamic self, List argv) {
                        final temp72 = arg(argv, 0);
                        dynamic $exactAt = get(temp72, "exactAt");
                        dynamic $annualStart = get(temp72, "annualStart");
                        dynamic $annualEnd = get(temp72, "annualEnd");
                        dynamic $frame = omit(temp72, ["exactAt", "annualStart", "annualEnd"]);
                        return <String, dynamic>{
                          ...fields($frame),
                          "exactAt": callFn(v19_fact_time_context_isoUtc, <dynamic>[$exactAt]),
                          "annualStart": (truth(($annualStart == absent))
                              ? absent
                              : callFn(v19_fact_time_context_isoUtc, <dynamic>[$annualStart])),
                          "annualEnd": (truth(($annualEnd == absent))
                              ? absent
                              : callFn(v19_fact_time_context_isoUtc, <dynamic>[$annualEnd])),
                        };
                      },
                    ]),
                  },
                ),
                "mercuryNeptuneOffset": $mercuryNeptuneOffset,
                "mercuryBehindNeptune": $mercuryBehindNeptune,
                "mercuryNeptuneNatalSensitivityState": get($base, "mercuryNeptuneNatalSensitivityState"),
                "mercuryNeptuneLunarSupportState": $mercuryNeptuneLunarSupportState,
                "natalTargetHouse": (truth(($mercuryNeptuneOffset == absent))
                    ? absent
                    : get($base, "natalTargetHouse")),
                "natalBodyHouse": (truth(($mercuryNeptuneOffset == absent)) ? absent : get($base, "natalBodyHouse")),
                "natalBodySign": (truth(($mercuryNeptuneOffset == absent)) ? absent : get($base, "natalBodySign")),
                "natalNeptuneElevation": (truth(($mercuryNeptuneOffset == absent)) ? absent : $natalNeptuneElevation),
                "natalNeptuneClosestToMidheaven": (truth(($mercuryNeptuneOffset == absent))
                    ? absent
                    : $natalNeptuneClosestToMidheaven),
                "natalNeptuneBeforeAngularCusp": (truth(($mercuryNeptuneOffset == absent))
                    ? absent
                    : $natalNeptuneBeforeAngularCusp),
                "natalNeptuneSoleLuminaryContacts": (truth(($mercuryNeptuneOffset == absent))
                    ? absent
                    : $natalNeptuneSoleLuminaryContacts),
                "hasNatalNeptuneSoleLuminaryContact": (truth(($mercuryNeptuneOffset == absent))
                    ? absent
                    : $hasNatalNeptuneSoleLuminaryContact),
                "natalNeptuneClosestComparableLuminaryContacts": (truth(($mercuryNeptuneOffset == absent))
                    ? absent
                    : get($base, "natalNeptuneClosestComparableLuminaryContacts")),
                "natalMercuryDomicileAngular": $natalMercuryDomicileAngular,
                "natalMercuryAngularDominance": get($base, "natalMercuryAngularDominance"),
                "natalMercuryDominantAngular": get($base, "natalMercuryDominantAngular"),
                "favourableNatalNeptuneLunarContacts": $favourableNatalNeptuneLunarContacts,
                "hasFavourableNatalNeptuneLunarContact": $hasFavourableNatalNeptuneLunarContact,
                "natalAfflictedBodies": (truth($isSolarJupiterConjunction)
                    ? get($base, "natalAfflictedBodies")
                    : absent),
                "natalAfflictionContacts": (truth($isSolarJupiterConjunction)
                    ? get($base, "natalAfflictionContacts")
                    : absent),
                "natalFavourableBodies": (truth($isMarsUranusSextile) ? get($base, "natalFavourableBodies") : absent),
                "natalFavourableContacts": (truth($isMarsUranusSextile)
                    ? get($base, "natalFavourableContacts")
                    : absent),
                "natalFinancialProfile": maybeGet($natalFinancialContext, "profile"),
                "natalFinancialState": maybeGet($natalFinancialContext, "natalFinancialState"),
                "natalFinancialContext": $natalFinancialContext,
                "hasNatalFinancialRulerAffliction": both(
                  $natalFinancialContext,
                  () => relation(get(get($natalFinancialContext, "rulerAfflictions"), "length"), ">", 0),
                ),
                "hasOtherSameLayerLunarContacts": $hasOtherSameLayerLunarContacts,
                "moonPosition": $moonPosition,
                "moonPositionReady": both(
                  $moonPosition,
                  () => invoke(numberFn, "isFinite", <dynamic>[get($moonPosition, "longitude")]),
                ),
                "lunarFavourableTargets": $lunarFavourableTargets,
                "lunarAdverseTargets": $lunarAdverseTargets,
                "lunarLinkedBodies": $lunarLinkedBodies,
                "exactLunarLinkedBodies": $exactLunarLinkedBodies,
                "exactSolarLinkedBodies": $exactSolarLinkedBodies,
                "exactSolarEndpointContacts": $exactSolarEndpointContacts,
                "exactUranianSensitivityDirection": $exactUranianSensitivityDirection,
                "concurrentUranianSensitivityDirection": $concurrentUranianSensitivityDirection,
                "hasConcurrentUranianSensitivityDirection": $hasConcurrentUranianSensitivityDirection,
                "venusNeptuneSensitivityDirection": $venusNeptuneSensitivityDirection,
                "hasExactVenusNeptuneSensitivityDirection": $hasExactVenusNeptuneSensitivityDirection,
                "hasUranianMoonSolarActivation": $hasUranianMoonSolarActivation,
                "progressedVenusNeptuneSensitivityDirection": $progressedVenusNeptuneSensitivityDirection,
                "hasExactProgressedVenusNeptuneSensitivityDirection":
                    $hasExactProgressedVenusNeptuneSensitivityDirection,
                "moonNeptuneSensitivityDirection": $moonNeptuneSensitivityDirection,
                "hasExactMoonNeptuneSensitivityDirection": $hasExactMoonNeptuneSensitivityDirection,
                "hasVenusUranusParallelAtFormation": $hasVenusUranusParallelAtFormation,
                "uranianLunarParallelActivation": $uranianLunarParallelActivation,
                "hasUranianLunarParallelActivation": $hasUranianLunarParallelActivation,
                "venusLunarParallelActivation": $venusLunarParallelActivation,
                "hasVenusLunarParallelActivation": $hasVenusLunarParallelActivation,
                "luminaryLinks": $luminaryLinks,
                "luminaryLinkedBodies": $luminaryLinkedBodies,
                "natalSquareOppositionBodies": $natalSquareOppositionBodies,
                "hasSameLayerFavourableContact": relation(get($lunarFavourableTargets, "length"), ">", 0),
                "hasSameLayerAdverseContact": relation(get($lunarAdverseTargets, "length"), ">", 0),
                "hasSameLayerAdverseSequence": $hasSameLayerAdverseSequence,
                "hasFavourableLunarLink": $hasFavourableLunarLink,
                "directionSupportState": $directionSupportState,
                "supportingDirections": $supportingDirections,
                "lunarBridge": $lunarBridge,
                "hasLunarBridge": $hasLunarBridge,
                "mutualSupportReviewProfile": $mutualSupportReviewProfile,
                "unreviewedMutualMajorDirections": $unreviewedMutualMajorDirections,
                "hasUnreviewedMutualMajorDirection": $hasUnreviewedMutualMajorDirection,
                "venusJupiterLunarLinkState": $venusJupiterLunarLinkState,
                "venusJupiterEffectState": $venusJupiterEffectState,
                "venusJupiterSupportScope": $venusJupiterSupportScope,
                "speculationDirections": $speculationDirections,
                "speculationLunarState": $speculationLunarState,
                "speculationMajorState": $speculationMajorState,
                "speculationDirectionState": $speculationDirectionState,
                "travelDirections": $travelDirections,
                "travelDirectionState": $travelDirectionState,
                "correspondenceDirections": $correspondenceDirections,
                "correspondenceDirectionState": $correspondenceDirectionState,
                "friendshipDirections": $friendshipDirections,
                "friendshipDirectionState": $friendshipDirectionState,
                "uranianMetaphysicalMinorMoonDirection": $uranianMetaphysicalMinorMoonDirection,
                "hasExactUranianMetaphysicalMinorMoonDirection": $hasExactUranianMetaphysicalMinorMoonDirection,
                "studyDirections": $studyDirections,
                "studyDirectionState": $studyDirectionState,
                "disputeDirections": $disputeDirections,
                "disputeDirectionState": $disputeDirectionState,
                "metaphysicalDirections": $metaphysicalDirections,
                "metaphysicalDirectionState": $metaphysicalDirectionState,
                "sunUranusParallelBackgroundOnly": $sunUranusParallelBackgroundOnly,
                "uranianMetaphysicalMutualDirections": $uranianMetaphysicalMutualDirections,
                "hasUranianMetaphysicalMutualDirection": $hasUranianMetaphysicalMutualDirection,
                "uranianMetaphysicalSolarDirection": $uranianMetaphysicalSolarDirection,
                "hasExactUranianMetaphysicalSolarDirection": $hasExactUranianMetaphysicalSolarDirection,
                "uranianMetaphysicalSolarLunarDirection": $uranianMetaphysicalSolarLunarDirection,
                "hasUranianMetaphysicalSolarLunarWitness": $hasUranianMetaphysicalSolarLunarWitness,
                "uranianMetaphysicalSolarPassage": maybeGet($uranianMetaphysicalSolarDirection, "passage"),
                "uranianMetaphysicalMercuryDirection": $uranianMetaphysicalMercuryDirection,
                "hasExactUranianMetaphysicalMercuryDirection": $hasExactUranianMetaphysicalMercuryDirection,
                "uranianMetaphysicalMoonDirection": $uranianMetaphysicalMoonDirection,
                "hasExactUranianMetaphysicalMoonDirection": $hasExactUranianMetaphysicalMoonDirection,
                "hasVerifiedUranianMetaphysicalMoonHouse": $hasVerifiedUranianMetaphysicalMoonHouse,
                "uranianMetaphysicalMoonHouse": $uranianMetaphysicalMoonHouse,
                "uranianMetaphysicalMoonHouseProfile": $uranianMetaphysicalMoonHouseProfile,
                "uranianMetaphysicalMoonConjunction": $uranianMetaphysicalMoonConjunction,
                "hasExactUranianMetaphysicalMoonConjunction": $hasExactUranianMetaphysicalMoonConjunction,
                "uranianMetaphysicalMercuryLunarDirection": $uranianMetaphysicalMercuryLunarDirection,
                "hasUranianMetaphysicalMercuryLunarWitness": $hasUranianMetaphysicalMercuryLunarWitness,
                "uranianMetaphysicalVenusDirection": $uranianMetaphysicalVenusDirection,
                "hasExactUranianMetaphysicalVenusDirection": $hasExactUranianMetaphysicalVenusDirection,
                "exactAdverseMoonToNatalEndpoint": $exactAdverseMoonToNatalEndpoint,
                "hasExactAdverseMoonToNatalEndpoint": $hasExactAdverseMoonToNatalEndpoint,
                "exactAdverseMoonToProgressedEndpoint": $exactAdverseMoonToProgressedEndpoint,
                "hasExactAdverseMoonToProgressedEndpoint": $hasExactAdverseMoonToProgressedEndpoint,
                "hasCleanAdverseMoonNeptuneActivation": $hasCleanAdverseMoonNeptuneActivation,
                "exactFavourableMoonToNatalEndpoint": $exactFavourableMoonToNatalEndpoint,
                "hasExactFavourableMoonToNatalEndpoint": $hasExactFavourableMoonToNatalEndpoint,
                "exactFavourableMoonToProgressedEndpoint": $exactFavourableMoonToProgressedEndpoint,
                "hasExactFavourableMoonToProgressedEndpoint": $hasExactFavourableMoonToProgressedEndpoint,
                "relocationDirections": $relocationDirections,
                "relocationDirectionState": $relocationDirectionState,
                "crossChartProfile": both(
                  $crossChartDirections,
                  () => get(v70_leo_lunar_conditions_leoLunarConditionPolicy, "crossChart"),
                ),
                "crossChartSupportState": $crossChartSupportState,
                "crossChartDirections": $crossChartDirections,
                "hasOtherSameLayerDirection": $hasOtherSameLayerDirection,
                "otherDirection": $otherDirection,
                "hasAdverseSolarDirection": $hasAdverseSolarDirection,
                "concurrentSolarJupiterSquare": $concurrentSolarJupiterSquare,
                "sameLayerSolarDirectionState": $sameLayerSolarDirectionState,
                "contraryScope": $contraryScope,
                "contraryDirections": $contraryDirections,
                "unreviewedContraryDirections": $unreviewedContraryDirections,
                "contraryReviewState": $contraryReviewState,
                "contraryDecisionReady": $contraryDecisionReady,
                "hasReviewedContraryDirection": $hasReviewedContraryDirection,
                "exactNeptuneLunarContrary": $exactNeptuneLunarContrary,
                "natalOtherPlanetPairScope": $natalOtherPlanetPairScope,
                "progressedOtherPlanetPairScope": $progressedOtherPlanetPairScope,
                "progressedOtherPlanetContraryReviewState": $progressedOtherPlanetContraryReviewState,
                "progressedOtherPlanetContraryDirections": $progressedOtherPlanetContraryDirections,
                "progressedOtherPlanetUnreviewedDirections": $progressedOtherPlanetUnreviewedDirections,
                "progressedSolarContacts": $progressedSolarContacts,
                "hasProgressedSolarContact": $hasProgressedSolarContact,
                "progressedSolarDignity": $progressedSolarDignity,
                "natalSolarContacts": $natalSolarContacts,
                "natalSolarDignity": $natalSolarDignity,
                "hasNatalSolarTestimony": both(
                  $natalSolarContacts,
                  () => either(
                    relation(get($natalSolarContacts, "length"), ">", 0),
                    () => callFn(booleanFn, <dynamic>[$natalSolarDignity]),
                  ),
                ),
                "hasProgressedSolarTestimony": both(
                  $progressedSolarContacts,
                  () => either(
                    callFn(booleanFn, <dynamic>[$hasProgressedSolarContact]),
                    () => callFn(booleanFn, <dynamic>[$progressedSolarDignity]),
                  ),
                ),
                "natalSextileTrineBodies": (truth($isMarsUranusSextile) ? $natalSextileTrineBodies : absent),
                "adverseSequence": both(
                  $adverseSequence,
                  () => <String, dynamic>{
                    "first": <String, dynamic>{
                      ...fields(get($adverseSequence, "first")),
                      "start": callFn(v19_fact_time_context_isoUtc, <dynamic>[
                        get(get($adverseSequence, "first"), "start"),
                      ]),
                    },
                    "second": <String, dynamic>{
                      ...fields(get($adverseSequence, "second")),
                      "start": callFn(v19_fact_time_context_isoUtc, <dynamic>[
                        get(get($adverseSequence, "second"), "start"),
                      ]),
                    },
                    "end": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($adverseSequence, "end")]),
                  },
                ),
                "natalMajorAspectContacts": ((truth($isSolarJupiterConjunction) || truth($isMarsUranusSextile))
                    ? $natalMajorAspectContacts
                    : absent),
                "contacts": invoke($contacts, "map", <dynamic>[
                  (dynamic self, List argv) {
                    final temp73 = arg(argv, 0);
                    dynamic $exactTimes = get(temp73, "exactTimes");
                    dynamic $contact = omit(temp73, ["exactTimes"]);
                    return <String, dynamic>{
                      ...fields($contact),
                      "exactTimes": invoke($exactTimes, "map", <dynamic>[v19_fact_time_context_isoUtc]),
                    };
                  },
                ]),
              },
            },
            $source,
            ...valuesOf(
              ((truth($uranianMetaphysicalMoonHouse) && truth($lunarHouseRaw))
                  ? <dynamic>[$lunarHouseRaw]
                  : <dynamic>[]),
            ),
          ]);
        }
      }
    }
    dynamic $ascendantContext = callFn(v73_leo_ascendant_buildLeoAscendantContext, <dynamic>[
      $window,
      $sourceHouses,
      $leo,
    ]);
    if (truth((get($ascendantContext, "status") == "ready"))) {
      dynamic $raw = invoke($writer, "raw", <dynamic>[
        <String, dynamic>{"policy": get($ascendantContext, "policy"), "calculation": $ascendantContext},
      ]);
      dynamic $houseSources = invoke(
        invoke(get($writer, "facts"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $fact = arg(argv, 0);
            return both(
              (get($fact, "factType") == "natal_house_cusps"),
              () => (get(get($fact, "normalizedPayload"), "houseSystem") == "placidus"),
            );
          },
        ]),
        "flatMap",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $fact = arg(argv, 0);
            return get($fact, "sourceFactIds");
          },
        ],
      );
      for (final loop74 in valuesOf(get($ascendantContext, "intervals"))) {
        final temp75 = loop74;
        dynamic $start = get(temp75, "start");
        dynamic $end = get(temp75, "end");
        dynamic $payload = omit(temp75, ["start", "end"]);
        {
          invoke($writer, "add", <dynamic>[
            <String, dynamic>{"start": $start, "end": $end},
            <String, dynamic>{
              "scope": "progressed",
              "factType": "leo_ascendant_context",
              "subjectIds": <dynamic>["western:candidate:0", "ASC"],
              "normalizedPayload": <String, dynamic>{
                ...fields($payload),
                "longitudeSampleAt": callFn(v19_fact_time_context_isoUtc, <dynamic>[
                  get($payload, "longitudeSampleAt"),
                ]),
                "directions": invoke(get($payload, "directions"), "map", <dynamic>[
                  (dynamic self, List argv) {
                    final temp76 = arg(argv, 0);
                    dynamic $exactTimes = get(temp76, "exactTimes");
                    dynamic $entry = omit(temp76, ["exactTimes"]);
                    return <String, dynamic>{
                      ...fields($entry),
                      "exactTimes": invoke($exactTimes, "map", <dynamic>[v19_fact_time_context_isoUtc]),
                    };
                  },
                ]),
              },
            },
            $raw,
            $source,
            ...valuesOf(construct(setFn, <dynamic>[$houseSources])),
          ]);
        }
      }
    }
    if ((truth((get($lunarHouses, "status") == "ready")) && truth($lunarHouseRaw))) {
      dynamic $houseSources = invoke(
        invoke(get($writer, "facts"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $fact = arg(argv, 0);
            return both(
              (get($fact, "factType") == "natal_house_cusps"),
              () => (get(get($fact, "normalizedPayload"), "houseSystem") == "placidus"),
            );
          },
        ]),
        "flatMap",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $fact = arg(argv, 0);
            return get($fact, "sourceFactIds");
          },
        ],
      );
      for (final loop77 in valuesOf(get($lunarHouses, "ascendantCrossings"))) {
        final temp78 = loop77;
        dynamic $start = get(temp78, "start");
        dynamic $end = get(temp78, "end");
        dynamic $annual = get(temp78, "annual");
        dynamic $payload = omit(temp78, ["start", "end", "annual"]);
        {
          invoke($writer, "add", <dynamic>[
            <String, dynamic>{"start": $start, "end": $end},
            <String, dynamic>{
              "scope": "progressed",
              "factType": "leo_lunar_ascendant_crossing",
              "subjectIds": <dynamic>["western:candidate:0", "Moon", "ASC", get($payload, "targetKind")],
              "exactInstant": callFn(v19_fact_time_context_isoUtc, <dynamic>[$start]),
              "timePrecision": "second",
              "normalizedPayload": <String, dynamic>{
                ...fields($payload),
                "progressionPolicy": get(v26_western_progressions_progressionPolicy, "version"),
                "annualFrameStart": both(
                  $annual,
                  () => callFn(v19_fact_time_context_isoUtc, <dynamic>[get($annual, "annualStart")]),
                ),
                "annualFrameEnd": both(
                  $annual,
                  () => callFn(v19_fact_time_context_isoUtc, <dynamic>[get($annual, "annualEnd")]),
                ),
              },
            },
            $lunarHouseRaw,
            $source,
            ...valuesOf(construct(setFn, <dynamic>[$houseSources])),
          ]);
        }
      }
      for (final loop79 in valuesOf(get($lunarHouses, "intervals"))) {
        dynamic $band = loop79;
        {
          final temp80 = $band;
          dynamic $start = get(temp80, "start");
          dynamic $end = get(temp80, "end");
          dynamic $annual = get(temp80, "annual");
          dynamic $payload = omit(temp80, ["start", "end", "annual"]);
          dynamic $contacts = (dynamic self, List argv) {
            dynamic $entries = arg(argv, 0);
            return invoke($entries, "map", <dynamic>[
              (dynamic self, List argv) {
                final temp81 = arg(argv, 0);
                dynamic $exactTimes = get(temp81, "exactTimes");
                dynamic $entry = omit(temp81, ["exactTimes"]);
                return <String, dynamic>{
                  ...fields($entry),
                  "exactTimes": invoke($exactTimes, "map", <dynamic>[v19_fact_time_context_isoUtc]),
                };
              },
            ]);
          };
          invoke($writer, "add", <dynamic>[
            <String, dynamic>{"start": $start, "end": $end},
            <String, dynamic>{
              "scope": "progressed",
              "factType": "leo_lunar_house_context",
              "subjectIds": <dynamic>[
                "western:candidate:0",
                "Moon",
                get($band, "targetKind"),
                plus("house:", get($band, "house")),
              ],
              "normalizedPayload": <String, dynamic>{
                ...fields($payload),
                "progressionPolicy": get(v26_western_progressions_progressionPolicy, "version"),
                "annualFrameStart": both(
                  $annual,
                  () => callFn(v19_fact_time_context_isoUtc, <dynamic>[get($annual, "annualStart")]),
                ),
                "annualFrameEnd": both(
                  $annual,
                  () => callFn(v19_fact_time_context_isoUtc, <dynamic>[get($annual, "annualEnd")]),
                ),
                "ninthRulers": both(
                  get($band, "ninthRulers"),
                  () => <String, dynamic>{
                    ...fields(get($band, "ninthRulers")),
                    "annualStart": callFn(v19_fact_time_context_isoUtc, <dynamic>[
                      get(get($band, "ninthRulers"), "annualStart"),
                    ]),
                    "annualEnd": callFn(v19_fact_time_context_isoUtc, <dynamic>[
                      get(get($band, "ninthRulers"), "annualEnd"),
                    ]),
                  },
                ),
                "lunarAspects": callFn($contacts, <dynamic>[get($band, "lunarAspects")]),
                "solarAspects": callFn($contacts, <dynamic>[get($band, "solarAspects")]),
                "mutualAspects": callFn($contacts, <dynamic>[get($band, "mutualAspects")]),
              },
            },
            $lunarHouseRaw,
            $source,
            ...valuesOf(construct(setFn, <dynamic>[$houseSources])),
          ]);
        }
      }
    }
    dynamic $period = get(get($time, "displayWindow"), "periodType");
    if (((truth(($period != "month")) &&
            (truth((get($sourceHouses, "status") == "ready")) || truth((get($sourceHouses, "status") == "partial")))) &&
        truth((get(get($sourceHouses, "frame"), "birthAt") == get($leo, "birthAt"))))) {
      dynamic $natal = callFn(v72_leo_transit_natal_buildLeoTransitNatal, <dynamic>[
        get($leo, "natalContext"),
        $sourceHouses,
      ]);
      if (truth($natal)) {
        dynamic $profile = get(v72_leo_transit_natal_leoNatalTransitPolicy, "profile");
        dynamic $raw = invoke($writer, "raw", <dynamic>[
          <String, dynamic>{
            "policy": v72_leo_transit_natal_leoNatalTransitPolicy,
            "natal": $natal,
            "cusps": get($sourceHouses, "placidus"),
          },
        ]);
        if ((truth(($period == "day")) || truth(($period == "week")))) {
          for (final loop82 in valuesOf(
            callFn(v72_leo_transit_natal_leoSolarNatalContacts, <dynamic>[$natal, get($writer, "facts")]),
          )) {
            dynamic $link = loop82;
            {
              invoke($writer, "add", <dynamic>[
                $link,
                <String, dynamic>{
                  "scope": "transit",
                  "factType": "leo_solar_natal_contact",
                  "subjectIds": get(get($link, "fact"), "subjectIds"),
                  "exactInstant": get($link, "at"),
                  "timePrecision": "second",
                  "parentSignalId": get(get($link, "fact"), "parentSignalId"),
                  "normalizedPayload": <String, dynamic>{
                    "profile": $profile,
                    "zodiac": "tropical",
                    ...fields(get($link, "payload")),
                  },
                },
                $raw,
                $source,
                ...valuesOf(get(get($link, "fact"), "sourceFactIds")),
              ]);
            }
          }
        }
        if (truth(($period == "year"))) {
          for (final loop83 in valuesOf(
            callFn(v72_leo_transit_natal_buildLeoSecondHouseContexts, <dynamic>[
              $natal,
              $sourceHouses,
              get($leo, "intervals"),
              get($writer, "facts"),
            ]),
          )) {
            dynamic $interval = loop83;
            {
              final temp84 = $interval;
              dynamic $start = get(temp84, "start");
              dynamic $end = get(temp84, "end");
              dynamic $repeatingDirections = get(temp84, "repeatingDirections");
              dynamic $financialDirections = get(temp84, "financialDirections");
              dynamic $targetCrossings = get(temp84, "targetCrossings");
              dynamic $fields = omit(temp84, [
                "start",
                "end",
                "repeatingDirections",
                "financialDirections",
                "targetCrossings",
              ]);
              dynamic $serializeDirections = (dynamic self, List argv) {
                dynamic $directions = arg(argv, 0);
                return invoke($directions, "map", <dynamic>[
                  (dynamic self, List argv) {
                    final temp85 = arg(argv, 0);
                    dynamic $exactTimes = get(temp85, "exactTimes");
                    dynamic $direction = omit(temp85, ["exactTimes"]);
                    return <String, dynamic>{
                      ...fields($direction),
                      "exactTimes": invoke($exactTimes, "map", <dynamic>[v19_fact_time_context_isoUtc]),
                    };
                  },
                ]);
              };
              invoke($writer, "add", <dynamic>[
                <String, dynamic>{"start": $start, "end": $end},
                <String, dynamic>{
                  "scope": "transit",
                  "factType": "leo_second_house_transit_context",
                  "subjectIds": <dynamic>["western:candidate:0", get($interval, "transitBody"), "house:2"],
                  "normalizedPayload": <String, dynamic>{
                    "profile": $profile,
                    "zodiac": "tropical",
                    "natalHouse": 2,
                    ...fields($fields),
                    "financialTestimonyProfile": get(v72_leo_transit_natal_leoNatalTransitPolicy, "financialTestimony"),
                    "financialDirectionProfile": get(
                      v72_leo_transit_natal_leoNatalTransitPolicy,
                      "financialDirectionProfile",
                    ),
                    "financeBasis": get($natal, "financeBasis"),
                    "secondRuler": get($natal, "secondRuler"),
                    "tenthRuler": get($natal, "tenthRuler"),
                    "financialAnchors": get($natal, "financialAnchors"),
                    "generalFinancialPairs": get($natal, "generalFinancialPairs"),
                    "repeatingDirections": callFn($serializeDirections, <dynamic>[$repeatingDirections]),
                    "financialDirections": callFn($serializeDirections, <dynamic>[$financialDirections]),
                    "targetCrossings": invoke($targetCrossings, "map", <dynamic>[
                      (dynamic self, List argv) {
                        final temp86 = arg(argv, 0);
                        dynamic $_ids = get(temp86, "sourceFactIds");
                        dynamic $exactAt = get(temp86, "exactAt");
                        dynamic $crossing = omit(temp86, ["sourceFactIds", "exactAt"]);
                        return <String, dynamic>{
                          ...fields($crossing),
                          "exactAt": callFn(v19_fact_time_context_isoUtc, <dynamic>[$exactAt]),
                        };
                      },
                    ]),
                  },
                },
                $raw,
                $source,
                ...valuesOf(
                  construct(setFn, <dynamic>[
                    invoke($targetCrossings, "flatMap", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return get($row, "sourceFactIds");
                      },
                    ]),
                  ]),
                ),
              ]);
            }
          }
        }
        if ((truth(($period == "year")) && truth((get($progression, "status") == "ready")))) {
          dynamic $links = callFn(v72_leo_transit_natal_buildLeoJupiterHouseContexts, <dynamic>[
            $natal,
            $sourceHouses,
            get($progression, "intervals"),
            (truth((get($lunarHouses, "status") == "ready"))
                ? <String, dynamic>{"frames": get($lunarHouses, "annual"), "directions": get($leo, "progressedPairs")}
                : absent),
          ]);
          dynamic $housePolicy = v72_leo_transit_natal_leoJupiterHousePolicy;
          for (final loop87 in valuesOf($links)) {
            dynamic $link = loop87;
            {
              final temp88 = $link;
              dynamic $start = get(temp88, "start");
              dynamic $end = get(temp88, "end");
              dynamic $activeDirections = get(temp88, "activeDirections");
              dynamic $annualRulers = get(temp88, "annualRulers");
              dynamic $fields = omit(temp88, ["start", "end", "activeDirections", "annualRulers"]);
              dynamic $basis = invoke($writer, "raw", <dynamic>[
                <String, dynamic>{"policy": $housePolicy, "link": $link},
              ]);
              invoke($writer, "add", <dynamic>[
                <String, dynamic>{"start": $start, "end": $end},
                <String, dynamic>{
                  "scope": "transit",
                  "factType": "leo_jupiter_house_ruler_context",
                  "subjectIds": <dynamic>["western:candidate:0", "Jupiter", plus("house:", get($link, "natalHouse"))],
                  "normalizedPayload": <String, dynamic>{
                    "profile": get($housePolicy, "profile"),
                    "zodiac": get($housePolicy, "zodiac"),
                    "houseSystem": get($housePolicy, "houseSystem"),
                    "houseProfile": get($housePolicy, "houseProfile"),
                    "transitBody": "Jupiter",
                    ...fields($fields),
                    "annualRulers": both(
                      $annualRulers,
                      () => <String, dynamic>{
                        ...fields($annualRulers),
                        "annualStart": callFn(v19_fact_time_context_isoUtc, <dynamic>[
                          get($annualRulers, "annualStart"),
                        ]),
                        "annualEnd": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($annualRulers, "annualEnd")]),
                        "activeDirections": maybeInvoke(get($annualRulers, "activeDirections"), "map", <dynamic>[
                          (dynamic self, List argv) {
                            final temp89 = arg(argv, 0);
                            dynamic $exactTimes = get(temp89, "exactTimes");
                            dynamic $direction = omit(temp89, ["exactTimes"]);
                            return <String, dynamic>{
                              ...fields($direction),
                              "exactTimes": invoke($exactTimes, "map", <dynamic>[v19_fact_time_context_isoUtc]),
                            };
                          },
                        ]),
                      },
                    ),
                    "activeDirections": invoke($activeDirections, "map", <dynamic>[
                      (dynamic self, List argv) {
                        final temp90 = arg(argv, 0);
                        dynamic $exactTimes = get(temp90, "exactTimes");
                        dynamic $direction = omit(temp90, ["exactTimes"]);
                        return <String, dynamic>{
                          ...fields($direction),
                          "exactTimes": invoke($exactTimes, "map", <dynamic>[v19_fact_time_context_isoUtc]),
                        };
                      },
                    ]),
                  },
                },
                $raw,
                $basis,
                $source,
              ]);
            }
          }
        }
      }
    }
  }
  dynamic $luminaryNatal = callFn(v104_leo_jupiter_luminaries_buildLeoLuminaryNatal, <dynamic>[
    $chart,
    (truth((get($leo, "status") == "ready")) ? get(get($leo, "natalContext"), "bodies") : absent),
  ]);
  if (truth((get($luminaryNatal, "status") == "ready"))) {
    dynamic $raw = invoke($writer, "raw", <dynamic>[
      <String, dynamic>{"policy": get($luminaryNatal, "policy"), "natal": $luminaryNatal},
    ]);
    for (final loop91 in valuesOf(
      callFn(v104_leo_jupiter_luminaries_linkLeoJupiterLuminaries, <dynamic>[$luminaryNatal, get($writer, "facts")]),
    )) {
      dynamic $link = loop91;
      {
        invoke($writer, "add", <dynamic>[
          $link,
          <String, dynamic>{
            "scope": "transit",
            "factType": "leo_jupiter_luminary_context",
            "subjectIds": get($link, "subjectIds"),
            "parentSignalId": get($link, "parentSignalId"),
            "normalizedPayload": get($link, "payload"),
          },
          $raw,
          ...valuesOf(get($link, "sourceFactIds")),
        ]);
        final temp92 = get($link, "payload");
        dynamic $profile = get(temp92, "profile");
        dynamic $zodiac = get(temp92, "zodiac");
        dynamic $birthVerified = get(temp92, "birthVerified");
        dynamic $birthAt = get(temp92, "birthAt");
        dynamic $natalAspectProfile = get(temp92, "natalAspectProfile");
        dynamic $luminary = get(temp92, "luminary");
        dynamic $transitBody = get(temp92, "transitBody");
        dynamic $transitConjunction = get(temp92, "transitConjunction");
        dynamic $natalLongitude = get(temp92, "natalLongitude");
        for (final loop93 in valuesOf(get($link, "verifiedPasses"))) {
          final temp94 = loop93;
          dynamic $start = get(temp94, "start");
          dynamic $end = get(temp94, "end");
          dynamic $at = get(temp94, "at");
          dynamic $transit = get(temp94, "transit");
          dynamic $hasReceivedNatalAspect = get(temp94, "hasReceivedNatalAspect");
          dynamic $hasNatalJupiterAspect = get(temp94, "hasNatalJupiterAspect");
          dynamic $hasExactNatalJupiterTrine = get(temp94, "hasExactNatalJupiterTrine");
          dynamic $natalTrineDifference = get(temp94, "natalTrineDifference");
          dynamic $hasNatalJupiterLongitudePriority = get(temp94, "hasNatalJupiterLongitudePriority");
          dynamic $natalJupiterLongitudePriority = get(temp94, "natalJupiterLongitudePriority");
          dynamic $hasNatalAngularSameSignGroup = get(temp94, "hasNatalAngularSameSignGroup");
          dynamic $natalAngularSameSignGroup = get(temp94, "natalAngularSameSignGroup");
          dynamic $repeatedMoonJupiterParallel = get(temp94, "repeatedMoonJupiterParallel");
          dynamic $repeatedMoonJupiterLongitude = get(temp94, "repeatedMoonJupiterLongitude");
          dynamic $repeatedProgressedJupiterToLuminary = get(temp94, "repeatedProgressedJupiterToLuminary");
          dynamic $directionSourceFactIds = get(temp94, "directionSourceFactIds");
          {
            invoke($writer, "add", <dynamic>[
              <String, dynamic>{"start": $start, "end": $end},
              <String, dynamic>{
                "scope": "transit",
                "factType": "leo_jupiter_luminary_context",
                "subjectIds": get($link, "subjectIds"),
                "parentSignalId": get($link, "parentSignalId"),
                "exactInstant": $at,
                "timePrecision": "second",
                "normalizedPayload": <String, dynamic>{
                  "profile": $profile,
                  "zodiac": $zodiac,
                  "birthVerified": $birthVerified,
                  "birthAt": $birthAt,
                  "natalAspectProfile": $natalAspectProfile,
                  "luminary": $luminary,
                  "transitBody": $transitBody,
                  "transitConjunction": $transitConjunction,
                  "hasReceivedNatalAspect": $hasReceivedNatalAspect,
                  "natalLongitude": $natalLongitude,
                  "linkedTransitFactId": get($transit, "factId"),
                  "transitKind": "exact_point",
                  "hasNatalJupiterAspect": $hasNatalJupiterAspect,
                  "hasExactNatalJupiterTrine": $hasExactNatalJupiterTrine,
                  "natalTrineDifference": $natalTrineDifference,
                  "hasNatalJupiterLongitudePriority": $hasNatalJupiterLongitudePriority,
                  "natalJupiterLongitudePriority": $natalJupiterLongitudePriority,
                  "hasNatalAngularSameSignGroup": $hasNatalAngularSameSignGroup,
                  "natalAngularSameSignGroup": $natalAngularSameSignGroup,
                  ...fields(
                    (truth($repeatedMoonJupiterParallel)
                        ? <String, dynamic>{
                            "hasRepeatedMoonJupiterParallelAtPass": true,
                            "repeatedMoonJupiterParallel": $repeatedMoonJupiterParallel,
                          }
                        : <String, dynamic>{}),
                  ),
                  ...fields(
                    (truth($repeatedMoonJupiterLongitude)
                        ? <String, dynamic>{
                            "hasRepeatedMoonJupiterLongitudeAtPass": true,
                            "repeatedMoonJupiterLongitude": $repeatedMoonJupiterLongitude,
                          }
                        : <String, dynamic>{}),
                  ),
                  ...fields(
                    (truth($repeatedProgressedJupiterToLuminary)
                        ? <String, dynamic>{
                            "hasRepeatedProgressedJupiterToLuminaryAtPass": true,
                            "repeatedProgressedJupiterToLuminary": $repeatedProgressedJupiterToLuminary,
                          }
                        : <String, dynamic>{}),
                  ),
                },
              },
              $raw,
              ...valuesOf(get($transit, "sourceFactIds")),
              ...valuesOf($directionSourceFactIds),
            ]);
          }
        }
        for (final loop95 in valuesOf(get($link, "verifiedStations"))) {
          final temp96 = loop95;
          dynamic $start = get(temp96, "start");
          dynamic $end = get(temp96, "end");
          dynamic $at = get(temp96, "at");
          dynamic $hasReceivedNatalAspect = get(temp96, "hasReceivedNatalAspect");
          dynamic $hasNatalJupiterAspect = get(temp96, "hasNatalJupiterAspect");
          dynamic $station = omit(temp96, ["start", "end", "at", "hasReceivedNatalAspect", "hasNatalJupiterAspect"]);
          {
            invoke($writer, "add", <dynamic>[
              <String, dynamic>{"start": $start, "end": $end},
              <String, dynamic>{
                "scope": "transit",
                "factType": "leo_jupiter_luminary_context",
                "subjectIds": get($link, "subjectIds"),
                "parentSignalId": get($link, "parentSignalId"),
                "exactInstant": $at,
                "timePrecision": "second",
                "normalizedPayload": <String, dynamic>{
                  "profile": $profile,
                  "zodiac": $zodiac,
                  "birthVerified": $birthVerified,
                  "birthAt": $birthAt,
                  "natalAspectProfile": $natalAspectProfile,
                  "luminary": $luminary,
                  "transitBody": $transitBody,
                  "transitConjunction": $transitConjunction,
                  "hasReceivedNatalAspect": $hasReceivedNatalAspect,
                  "hasNatalJupiterAspect": $hasNatalJupiterAspect,
                  "natalLongitude": $natalLongitude,
                  "linkedTransitFactId": get(get($link, "payload"), "linkedTransitFactId"),
                  "transitKind": "station_point",
                  "stationTimingProfile": get(get($luminaryNatal, "policy"), "stationTimingProfile"),
                  "natalStation": <String, dynamic>{"at": $at, ...fields($station)},
                },
              },
              $raw,
              ...valuesOf(get($link, "sourceFactIds")),
            ]);
          }
        }
      }
    }
  }
  dynamic $heindel = callFn(v96_heindel_source_context_buildHeindelSourceContext, <dynamic>[$window, $chart]);
  if (truth((get($heindel, "status") == "ready"))) {
    dynamic $scanJupiterRepeats = callFn(v105_heindel_jupiter_repeats_createJupiterRepeatScanner, <dynamic>[
      $referenceAt,
      get(get($heindel, "clock"), "birthAt"),
    ]);
    dynamic $source = invoke($writer, "raw", <dynamic>[
      <String, dynamic>{"policy": get($heindel, "policy"), "calculation": $heindel},
    ]);
    dynamic $printedMinute = get(get($heindel, "clock"), "printedMinuteComparison");
    invoke($writer, "add", <dynamic>[
      $window,
      <String, dynamic>{
        "scope": "progressed",
        "factType": "heindel_progression_context",
        "subjectIds": <dynamic>["western:candidate:0"],
        "normalizedPayload": <String, dynamic>{
          "profile": get(get($heindel, "policy"), "profile"),
          "dateBasis": get(get($heindel, "clock"), "dateBasis"),
          "sourceClockVerified": false,
          "geometryOnly": true,
          "sampleAt": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($heindel, "sampleAt")]),
          "natal": get($heindel, "natal"),
          "natalPairs": get($heindel, "natalPairs"),
          "progressed": get($heindel, "progressed"),
          "printedMinuteComparison": <String, dynamic>{
            "residualMinutes": get($printedMinute, "residualMinutes"),
            "includesPreciseDate": get($printedMinute, "includesPreciseDate"),
            "dayOffsets": invoke(get($printedMinute, "dates"), "map", <dynamic>[
              (dynamic self, List argv) {
                final temp97 = arg(argv, 0);
                dynamic $adjustedAt = get(temp97, "adjustedAt");
                return (($adjustedAt - get(get($heindel, "clock"), "adjustedAt")) / 86400000);
              },
            ]),
          },
          "solar": get($heindel, "solar"),
          "lunar": get($heindel, "lunar"),
          "lunations": get($heindel, "lunations"),
          "activations": get($heindel, "activations"),
          "lunationActivationProfile": get(get($heindel, "policy"), "lunationActivationProfile"),
          "lunationActivations": get($heindel, "lunationActivations"),
        },
      },
      $source,
    ]);
    dynamic $links = callFn(v96_heindel_source_context_linkHeindelTransits, <dynamic>[$heindel, get($writer, "facts")]);
    dynamic $includeOverlap = (get(get($time, "displayWindow"), "periodType") == "year");
    dynamic $neptuneStations = fallback(
      maybeInvoke(
        maybeGet(
          invoke(get($result, "motion"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "planet") == "Neptune");
            },
          ]),
          "stations",
        ),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get($row, "at");
          },
        ],
      ),
      () => <dynamic>[],
    );
    dynamic $jupiterStations = fallback(
      maybeInvoke(
        maybeGet(
          invoke(get($result, "motion"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "planet") == "Jupiter");
            },
          ]),
          "stations",
        ),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get($row, "at");
          },
        ],
      ),
      () => <dynamic>[],
    );
    dynamic $saturnStations = fallback(
      maybeInvoke(
        maybeGet(
          invoke(get($result, "motion"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "planet") == "Saturn");
            },
          ]),
          "stations",
        ),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get($row, "at");
          },
        ],
      ),
      () => <dynamic>[],
    );
    dynamic $uranusStations = fallback(
      maybeInvoke(
        maybeGet(
          invoke(get($result, "motion"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "planet") == "Uranus");
            },
          ]),
          "stations",
        ),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get($row, "at");
          },
        ],
      ),
      () => <dynamic>[],
    );
    for (final loop98 in valuesOf($links)) {
      dynamic $link = loop98;
      {
        final temp99 = $link;
        dynamic $start = get(temp99, "start");
        dynamic $end = get(temp99, "end");
        dynamic $exactAt = get(temp99, "exactAt");
        dynamic $sourceFactIds = get(temp99, "sourceFactIds");
        dynamic $transitFactId = get(temp99, "transitFactId");
        dynamic $directionContacts = get(temp99, "directionContacts");
        dynamic $transitLunationActivations = get(temp99, "transitLunationActivations");
        dynamic $payload = omit(temp99, [
          "start",
          "end",
          "exactAt",
          "sourceFactIds",
          "transitFactId",
          "directionContacts",
          "transitLunationActivations",
        ]);
        dynamic $jupiterRepeat =
            (((((truth((get($link, "kind") == "exact")) && truth(($exactAt != absent))) &&
                        truth((get($link, "transitBody") == "Jupiter"))) &&
                    truth(
                      invoke(
                        <dynamic>["Sun", "Moon", "Venus", "Mercury"],
                        "includes",
                        <dynamic>[get($link, "natalTargetId")],
                      ),
                    )) &&
                truth(
                  invoke(
                    <dynamic>["sextile", "trine"],
                    "includes",
                    <dynamic>[
                      callFn(stringFn, <dynamic>[get($link, "aspectType")]),
                    ],
                  ),
                ))
            ? callFn($scanJupiterRepeats, <dynamic>[
                $exactAt,
                get($link, "transitNatalLongitude"),
                callFn(stringFn, <dynamic>[get($link, "aspectType")]),
              ])
            : absent);
        dynamic $repeatRaw = (truth($jupiterRepeat)
            ? invoke($writer, "raw", <dynamic>[
                <String, dynamic>{
                  "policy": v105_heindel_jupiter_repeats_heindelJupiterRepeatPolicy,
                  "calculation": $jupiterRepeat,
                },
              ])
            : absent);
        dynamic $transitContext = <String, dynamic>{
          "scope": "transit",
          "factType": "heindel_transit_context",
          "subjectIds": <dynamic>[
            "western:candidate:0",
            callFn(stringFn, <dynamic>[get($link, "transitBody")]),
            get($link, "natalTargetId"),
          ],
          ...fields(
            (truth(($exactAt == absent))
                ? <String, dynamic>{}
                : <String, dynamic>{
                    "exactInstant": callFn(v19_fact_time_context_isoUtc, <dynamic>[$exactAt]),
                    "timePrecision": "second",
                  }),
          ),
          "normalizedPayload": <String, dynamic>{
            ...fields($payload),
            "transitFactId": $transitFactId,
            "repeatProfile": maybeGet($jupiterRepeat, "profile"),
            "jupiterRepeat": $jupiterRepeat,
          },
        };
        dynamic $transitSources = <dynamic>[
          $source,
          ...valuesOf($sourceFactIds),
          ...valuesOf((truth($repeatRaw) ? <dynamic>[$repeatRaw] : <dynamic>[])),
        ];
        invoke($writer, "add", <dynamic>[
          <String, dynamic>{"start": $start, "end": $end},
          $transitContext,
          ...valuesOf($transitSources),
        ]);
        dynamic $fellowshipBands =
            ((((((truth($includeOverlap) && truth((get($link, "kind") == "interval"))) &&
                            truth((get($link, "dateBasis") == "archive-local-birthday"))) &&
                        truth((get($link, "transitBody") == "Neptune"))) &&
                    truth(invoke(<dynamic>["Mercury", "Moon"], "includes", <dynamic>[get($link, "natalTargetId")]))) &&
                ((truth((get($link, "aspectType") == "conjunction")) ||
                        truth((get($link, "aspectType") == "sextile"))) ||
                    truth((get($link, "aspectType") == "trine"))))
            ? callFn(v96_heindel_source_context_heindelStrongTransitWindows, <dynamic>[
                <String, dynamic>{"start": $start, "end": $end},
                "Neptune",
                get($link, "natalLongitude"),
                get($link, "aspectType"),
                $neptuneStations,
              ])
            : <dynamic>[]);
        for (final loop100 in valuesOf($fellowshipBands)) {
          dynamic $band = loop100;
          {
            invoke($writer, "add", <dynamic>[
              $band,
              <String, dynamic>{
                ...fields($transitContext),
                "normalizedPayload": <String, dynamic>{
                  ...fields(get($transitContext, "normalizedPayload")),
                  "fellowshipTransitBandProfile": get(get($heindel, "policy"), "fellowshipTransitBandProfile"),
                  "transitAllowedOrb": get(get($heindel, "policy"), "fellowshipTransitOrb"),
                  "transitNature": "favourable",
                },
              },
              ...valuesOf($transitSources),
            ]);
          }
        }
        dynamic $fellowshipNeptuneAdverseBands =
            (((((((truth($includeOverlap) && truth((get($link, "kind") == "interval"))) &&
                                truth((get($link, "dateBasis") == "archive-local-birthday"))) &&
                            truth((get($link, "transitBody") == "Neptune"))) &&
                        truth(
                          invoke(<dynamic>["Mercury", "Moon"], "includes", <dynamic>[get($link, "natalTargetId")]),
                        )) &&
                    truth(get($link, "natalTargetHasAffliction"))) &&
                (truth((get($link, "aspectType") == "square")) || truth((get($link, "aspectType") == "opposition"))))
            ? callFn(v96_heindel_source_context_heindelStrongTransitWindows, <dynamic>[
                <String, dynamic>{"start": $start, "end": $end},
                "Neptune",
                get($link, "transitNatalLongitude"),
                get($link, "aspectType"),
                $neptuneStations,
              ])
            : <dynamic>[]);
        for (final loop101 in valuesOf($fellowshipNeptuneAdverseBands)) {
          dynamic $band = loop101;
          {
            invoke($writer, "add", <dynamic>[
              $band,
              <String, dynamic>{
                ...fields($transitContext),
                "normalizedPayload": <String, dynamic>{
                  ...fields(get($transitContext, "normalizedPayload")),
                  "fellowshipNeptuneAdverseTransitBandProfile": get(
                    get($heindel, "policy"),
                    "fellowshipNeptuneAdverseTransitBandProfile",
                  ),
                  "transitAllowedOrb": get(get($heindel, "policy"), "fellowshipTransitOrb"),
                  "transitNature": "adverse",
                },
              },
              ...valuesOf($transitSources),
            ]);
          }
        }
        dynamic $fellowshipJupiterBands =
            ((((((((truth($includeOverlap) && truth((get($link, "kind") == "interval"))) &&
                                    truth((get($link, "dateBasis") == "archive-local-birthday"))) &&
                                truth((get($link, "transitBody") == "Jupiter"))) &&
                            truth(
                              invoke(
                                <dynamic>["Sun", "Moon", "Venus", "Mercury"],
                                "includes",
                                <dynamic>[get($link, "natalTargetId")],
                              ),
                            )) &&
                        truth(get($link, "natalTargetHasSupport"))) &&
                    !truth(get($link, "natalTargetHasAffliction"))) &&
                (truth((get($link, "aspectType") == "sextile")) || truth((get($link, "aspectType") == "trine"))))
            ? callFn(v96_heindel_source_context_heindelStrongTransitWindows, <dynamic>[
                <String, dynamic>{"start": $start, "end": $end},
                "Jupiter",
                get($link, "transitNatalLongitude"),
                get($link, "aspectType"),
                $jupiterStations,
              ])
            : <dynamic>[]);
        dynamic $solarJupiterContrast = (dynamic self, List argv) {
          dynamic $direction = arg(argv, 0);
          return both(
            both(
              both(
                both(
                  (get($direction, "directionKind") == "solar_band"),
                  () => (get($direction, "progressedBody") == "Sun"),
                ),
                () => (get($direction, "natalTargetId") == "Jupiter"),
              ),
              () => (get($direction, "transitNature") == "mild_adverse"),
            ),
            () => (get($direction, "natureRelation") != "unclassified"),
          );
        };
        dynamic $fellowshipJupiterMildBands =
            (((((((truth($includeOverlap) && truth((get($link, "kind") == "interval"))) &&
                                truth((get($link, "dateBasis") == "archive-local-birthday"))) &&
                            truth((get($link, "transitBody") == "Jupiter"))) &&
                        truth((get($link, "natalTargetId") == "Sun"))) &&
                    (truth((get($link, "aspectType") == "square")) ||
                        truth((get($link, "aspectType") == "opposition")))) &&
                truth(invoke($directionContacts, "some", <dynamic>[$solarJupiterContrast])))
            ? callFn(v96_heindel_source_context_heindelStrongTransitWindows, <dynamic>[
                <String, dynamic>{"start": $start, "end": $end},
                "Jupiter",
                get($link, "transitNatalLongitude"),
                get($link, "aspectType"),
                $jupiterStations,
              ])
            : <dynamic>[]);
        dynamic $isSaturnMercuryContact = (dynamic self, List argv) {
          dynamic $direction = arg(argv, 0);
          return both(
            both((get($link, "natalTargetId") == "Mercury"), () => (get($direction, "directionKind") == "exact_point")),
            () => (get($direction, "natureRelation") != "unclassified"),
          );
        };
        dynamic $saturnAspect = get($link, "aspectType");
        dynamic $saturnSoftAspect = either(($saturnAspect == "sextile"), () => ($saturnAspect == "trine"));
        dynamic $saturnHardAspect = either(($saturnAspect == "square"), () => ($saturnAspect == "opposition"));
        dynamic $saturnMercuryDirection = both(
          both((get($link, "natalTargetId") == "Mercury"), () => ($saturnAspect != "conjunction")),
          () => invoke($directionContacts, "some", <dynamic>[$isSaturnMercuryContact]),
        );
        dynamic $saturnSolarDirection = both(
          both((get($link, "natalTargetId") == "Sun"), () => (!truth($saturnSoftAspect))),
          () => invoke($directionContacts, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $direction = arg(argv, 0);
              return both(
                both(
                  both(
                    (get($direction, "progressedBody") == "Sun"),
                    () => (get($direction, "natalTargetId") == "Saturn"),
                  ),
                  () => (get($direction, "natureRelation") == "akin"),
                ),
                () => either(
                  (get($direction, "aspectType") == "parallel"),
                  () => both(
                    (get($direction, "directionKind") == "solar_lunar_direction_activation"),
                    () => (get($direction, "aspectType") == "square"),
                  ),
                ),
              );
            },
          ]),
        );
        dynamic $fellowshipSaturnBands =
            ((((((truth($includeOverlap) && truth((get($link, "kind") == "interval"))) &&
                            truth((get($link, "dateBasis") == "archive-local-birthday"))) &&
                        truth((get($link, "transitBody") == "Saturn"))) &&
                    ((truth(($saturnAspect == "conjunction")) || truth($saturnSoftAspect)) ||
                        truth($saturnHardAspect))) &&
                (truth($saturnSolarDirection) || truth($saturnMercuryDirection)))
            ? callFn(v96_heindel_source_context_heindelStrongTransitWindows, <dynamic>[
                <String, dynamic>{"start": $start, "end": $end},
                "Saturn",
                get($link, "transitNatalLongitude"),
                $saturnAspect,
                $saturnStations,
              ])
            : <dynamic>[]);
        dynamic $exactVenusUranus = (dynamic self, List argv) {
          dynamic $direction = arg(argv, 0);
          return both(
            both(
              (get($direction, "directionKind") == "exact_point"),
              () => (get($direction, "progressedBody") == "Venus"),
            ),
            () => (get($direction, "natalTargetId") == "Uranus"),
          );
        };
        dynamic $fellowshipUranusBands =
            (((((((truth($includeOverlap) && truth((get($link, "kind") == "interval"))) &&
                                truth((get($link, "dateBasis") == "archive-local-birthday"))) &&
                            truth((get($link, "transitBody") == "Uranus"))) &&
                        truth((get($link, "natalTargetId") == "Venus"))) &&
                    (truth((get($link, "aspectType") == "square")) ||
                        truth((get($link, "aspectType") == "opposition")))) &&
                truth(invoke($directionContacts, "some", <dynamic>[$exactVenusUranus])))
            ? callFn(v96_heindel_source_context_heindelStrongTransitWindows, <dynamic>[
                <String, dynamic>{"start": $start, "end": $end},
                "Uranus",
                get($link, "transitNatalLongitude"),
                get($link, "aspectType"),
                $uranusStations,
              ])
            : <dynamic>[]);
        for (final loop102 in valuesOf($fellowshipJupiterBands)) {
          dynamic $band = loop102;
          {
            dynamic $repeatAnchor = invoke($links, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $other = arg(argv, 0);
                dynamic $at = get($other, "exactAt");
                if ((((((((truth((get($other, "kind") != "exact")) || truth(($at == absent))) ||
                                        truth(relation($at, "<", get($band, "start")))) ||
                                    truth(relation($at, ">=", get($band, "end")))) ||
                                truth((get($other, "transitBody") != get($link, "transitBody")))) ||
                            truth((get($other, "natalTargetId") != get($link, "natalTargetId")))) ||
                        truth((get($other, "aspectType") != get($link, "aspectType")))) ||
                    truth((get($other, "transitNatalLongitude") != get($link, "transitNatalLongitude"))))) {
                  return false;
                }
                dynamic $repeat = callFn($scanJupiterRepeats, <dynamic>[
                  $at,
                  get($other, "transitNatalLongitude"),
                  callFn(stringFn, <dynamic>[get($link, "aspectType")]),
                ]);
                return both(
                  (get($repeat, "status") == "repeated"),
                  () => (get($repeat, "allPassesAfterBirth") == true),
                );
                return absent;
              },
            ]);
            dynamic $adjacentRepeat =
                ((!truth($repeatAnchor) &&
                    (truth((get($link, "aspectType") == "sextile")) || truth((get($link, "aspectType") == "trine"))))
                ? invoke($scanJupiterRepeats, "findAdjacentBandRepeat", <dynamic>[
                    $band,
                    $window,
                    get($link, "transitNatalLongitude"),
                    get($link, "aspectType"),
                    get(get($heindel, "policy"), "fellowshipTransitOrb"),
                  ])
                : absent);
            dynamic $adjacentRaw = (truth($adjacentRepeat)
                ? invoke($writer, "raw", <dynamic>[
                    <String, dynamic>{
                      "policy": v105_heindel_jupiter_repeats_heindelJupiterRepeatPolicy,
                      "calculation": $adjacentRepeat,
                    },
                  ])
                : absent);
            invoke($writer, "add", <dynamic>[
              $band,
              <String, dynamic>{
                ...fields($transitContext),
                "normalizedPayload": <String, dynamic>{
                  ...fields(get($transitContext, "normalizedPayload")),
                  "fellowshipJupiterTransitBandProfile": get(
                    get($heindel, "policy"),
                    "fellowshipJupiterTransitBandProfile",
                  ),
                  "transitAllowedOrb": get(get($heindel, "policy"), "fellowshipTransitOrb"),
                  "hasVerifiedJupiterRepeatBand": either(($repeatAnchor != absent), () => ($adjacentRepeat != absent)),
                },
              },
              ...valuesOf($transitSources),
              ...valuesOf(fallback(maybeGet($repeatAnchor, "sourceFactIds"), () => <dynamic>[])),
              ...valuesOf((truth($adjacentRaw) ? <dynamic>[$adjacentRaw] : <dynamic>[])),
            ]);
          }
        }
        dynamic $lunationTransitBands = (truth((get($link, "transitBody") == "Jupiter"))
            ? $fellowshipJupiterBands
            : $fellowshipBands);
        for (final loop103 in valuesOf($transitLunationActivations)) {
          final temp104 = loop103;
          dynamic $at = get(temp104, "at");
          dynamic $nextNewMoonAt = get(temp104, "nextNewMoonAt");
          dynamic $witness = omit(temp104, ["at", "nextNewMoonAt"]);
          {
            dynamic $carried = relation($at, "<", get($window, "start"));
            dynamic $monthStart = invoke(mathClass, "max", <dynamic>[get($window, "start"), $at]);
            dynamic $band = invoke($lunationTransitBands, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  relation(get($row, "start"), "<=", $monthStart),
                  () => relation($monthStart, "<", get($row, "end")),
                );
              },
            ]);
            dynamic $exactInstant = callFn(v19_fact_time_context_isoUtc, <dynamic>[$at]);
            dynamic $lunationRaw = invoke($lunationRawIds, "get", <dynamic>[$exactInstant]);
            if ((!truth($band) || !truth($lunationRaw))) {
              continue;
            }
            if (truth($carried)) {
              dynamic $body = (truth((get($link, "transitBody") == "Jupiter")) ? "Jupiter" : "Neptune");
              dynamic $aspect = get($link, "aspectType");
              if (((truth(($aspect != "conjunction")) && truth(($aspect != "sextile"))) &&
                  truth(($aspect != "trine")))) {
                continue;
              }
              dynamic $earlier = <String, dynamic>{"start": $at, "end": plus(get($window, "start"), 1)};
              if (!truth(
                invoke(
                  callFn(v96_heindel_source_context_heindelStrongTransitWindows, <dynamic>[
                    $earlier,
                    $body,
                    get($link, "natalLongitude"),
                    $aspect,
                    callFn(v24_solar_transits_readTransitStationTimes, <dynamic>[$earlier, $body]),
                  ]),
                  "some",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return both(
                        (get($row, "start") == get($earlier, "start")),
                        () => (get($row, "end") == get($earlier, "end")),
                      );
                    },
                  ],
                ),
              )) {
                continue;
              }
            }
            dynamic $monthEnd = invoke(mathClass, "min", <dynamic>[$nextNewMoonAt, get($band, "end")]);
            dynamic $pointEnd = invoke(mathClass, "min", <dynamic>[plus($at, 1000), $monthEnd]);
            dynamic $lunationPayload = <String, dynamic>{
              ...fields(get($transitContext, "normalizedPayload")),
              "transitLunationActivation": $witness,
              "transitAllowedOrb": get(get($heindel, "policy"), "fellowshipTransitOrb"),
              "transitNature": "favourable",
            };
            dynamic $monthEvidence = <String, dynamic>{
              "fellowshipTransitLunationMonthProfile": get(
                get($heindel, "policy"),
                "fellowshipTransitLunationMonthProfile",
              ),
              "lunationStartsBeforeWindow": $carried,
            };
            invoke($writer, "add", <dynamic>[
              <String, dynamic>{"start": $monthStart, "end": $monthEnd},
              <String, dynamic>{
                ...fields($transitContext),
                "normalizedPayload": <String, dynamic>{...fields($lunationPayload), ...fields($monthEvidence)},
              },
              ...valuesOf($transitSources),
              $lunationRaw,
            ]);
            if (!truth($carried)) {
              invoke($writer, "add", <dynamic>[
                <String, dynamic>{"start": $at, "end": $pointEnd},
                <String, dynamic>{
                  ...fields($transitContext),
                  "exactInstant": $exactInstant,
                  "timePrecision": "second",
                  "normalizedPayload": <String, dynamic>{
                    ...fields($lunationPayload),
                    "fellowshipTransitLunationProfile": get(
                      get($heindel, "policy"),
                      "fellowshipTransitLunationProfile",
                    ),
                  },
                },
                ...valuesOf($transitSources),
                $lunationRaw,
              ]);
            }
            if ((truth((get($link, "transitBody") != "Jupiter")) || truth((get($link, "natalTargetId") != "Sun")))) {
              continue;
            }
            for (final loop105 in valuesOf($directionContacts)) {
              dynamic $direction = loop105;
              {
                if (((((((truth((get($direction, "directionKind") != "solar_band")) ||
                                        truth((get($direction, "progressedBody") != "Sun"))) ||
                                    truth((get($direction, "natalTargetId") != "Jupiter"))) ||
                                truth((get($direction, "natureRelation") != "akin"))) ||
                            (truth((get($direction, "aspectType") != "sextile")) &&
                                truth((get($direction, "aspectType") != "trine")))) ||
                        truth(relation($monthStart, "<", get($direction, "start")))) ||
                    truth(relation($monthStart, ">=", get($direction, "end"))))) {
                  continue;
                }
                if (truth($carried)) {
                  dynamic $natalJupiter = invoke(get($heindel, "natal"), "find", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get($row, "body") == "Jupiter");
                    },
                  ]);
                  dynamic $phaseDirection = callFn(v115_western_angleDistance, <dynamic>[
                    callFn(v96_heindel_source_context_readHeindelPosition, <dynamic>[
                      get($heindel, "clock"),
                      "Sun",
                      $at,
                    ]),
                    get($natalJupiter, "longitude"),
                  ]);
                  if (truth(
                    relation(
                      invoke(mathClass, "abs", <dynamic>[
                        ($phaseDirection - (truth((get($direction, "aspectType") == "trine")) ? 120 : 60)),
                      ]),
                      ">",
                      get(get($heindel, "policy"), "solarOrb"),
                    ),
                  )) {
                    continue;
                  }
                }
                dynamic $overlap = <String, dynamic>{
                  "scope": "transit",
                  "factType": "heindel_direction_transit_overlap",
                  "subjectIds": get($transitContext, "subjectIds"),
                  "normalizedPayload": <String, dynamic>{
                    "profile": get(get($heindel, "policy"), "directionProfile"),
                    "dateBasis": get($link, "dateBasis"),
                    "sourceClockVerified": false,
                    "natalAspectProfile": get(get($heindel, "policy"), "natalAspectProfile"),
                    "directionKind": "solar_fellowship_transit_lunation",
                    "transitBody": "Jupiter",
                    "natalTargetId": "Sun",
                    "aspectType": get($link, "aspectType"),
                    "transitNature": get($direction, "transitNature"),
                    "progressedBody": "Sun",
                    "directionNatalTargetId": "Jupiter",
                    "directionAspectType": get($direction, "aspectType"),
                    "directionNature": get($direction, "directionNature"),
                    "natureRelation": get($direction, "natureRelation"),
                    "allowedOrb": get($direction, "allowedOrb"),
                    "transitLunationActivation": $witness,
                  },
                };
                invoke($writer, "add", <dynamic>[
                  <String, dynamic>{
                    "start": $monthStart,
                    "end": invoke(mathClass, "min", <dynamic>[$monthEnd, get($direction, "end")]),
                  },
                  <String, dynamic>{
                    ...fields($overlap),
                    "normalizedPayload": <String, dynamic>{
                      ...fields(get($overlap, "normalizedPayload")),
                      ...fields($monthEvidence),
                      "directionKind": "solar_fellowship_transit_lunation_month",
                    },
                  },
                  ...valuesOf($transitSources),
                  $lunationRaw,
                ]);
                if (!truth($carried)) {
                  invoke($writer, "add", <dynamic>[
                    <String, dynamic>{
                      "start": $at,
                      "end": invoke(mathClass, "min", <dynamic>[$pointEnd, get($direction, "end")]),
                    },
                    <String, dynamic>{
                      ...fields($overlap),
                      "exactInstant": $exactInstant,
                      "timePrecision": "second",
                      "normalizedPayload": <String, dynamic>{
                        ...fields(get($overlap, "normalizedPayload")),
                        "fellowshipTransitLunationProfile": get(
                          get($heindel, "policy"),
                          "fellowshipTransitLunationProfile",
                        ),
                      },
                    },
                    ...valuesOf($transitSources),
                    $lunationRaw,
                  ]);
                }
              }
            }
          }
        }
        if (((((((truth($includeOverlap) && truth(($exactAt != absent))) && truth((get($link, "kind") == "exact"))) &&
                        truth((get($link, "dateBasis") == "archive-local-birthday"))) &&
                    truth((get($link, "transitBody") == "Neptune"))) &&
                truth(invoke(<dynamic>["Mercury", "Moon"], "includes", <dynamic>[get($link, "natalTargetId")]))) &&
            truth((get($link, "aspectType") == "conjunction")))) {
          invoke($writer, "add", <dynamic>[
            <String, dynamic>{
              "start": $exactAt,
              "end": invoke(mathClass, "min", <dynamic>[$end, plus($exactAt, 1000)]),
            },
            <String, dynamic>{
              ...fields($transitContext),
              "normalizedPayload": <String, dynamic>{
                ...fields(get($transitContext, "normalizedPayload")),
                "hasVerifiedNeptuneConjunctionPoint": true,
              },
            },
            ...valuesOf($transitSources),
          ]);
        }
        if ((((((truth($includeOverlap) && truth(($exactAt != absent))) &&
                        truth((maybeGet($jupiterRepeat, "status") == "repeated"))) &&
                    truth(get($jupiterRepeat, "allPassesAfterBirth"))) &&
                truth(get($link, "natalTargetHasSupport"))) &&
            !truth(get($link, "natalTargetHasAffliction")))) {
          invoke($writer, "add", <dynamic>[
            <String, dynamic>{
              "start": $exactAt,
              "end": invoke(mathClass, "min", <dynamic>[$end, plus($exactAt, 1000)]),
            },
            <String, dynamic>{
              ...fields($transitContext),
              "normalizedPayload": <String, dynamic>{
                ...fields(get($transitContext, "normalizedPayload")),
                "hasVerifiedRepeatPoint": true,
              },
            },
            ...valuesOf($transitSources),
          ]);
        }
        if ((truth((get($link, "kind") == "interval")) && truth($includeOverlap))) {
          for (final loop106 in valuesOf($directionContacts)) {
            dynamic $direction = loop106;
            {
              dynamic $point = (get($direction, "directionKind") != "solar_band");
              dynamic $lunarDirection = get($direction, "lunarDirectionActivation");
              dynamic $withinFellowshipBand = both(
                (get($direction, "directionKind") == "exact_point"),
                () => invoke($fellowshipBands, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $band = arg(argv, 0);
                    return both(
                      relation(get($band, "start"), "<=", get($direction, "start")),
                      () => relation(get($direction, "start"), "<", get($band, "end")),
                    );
                  },
                ]),
              );
              dynamic $withinFellowshipNeptuneAdverseBand = both(
                (get($direction, "directionKind") == "exact_point"),
                () => invoke($fellowshipNeptuneAdverseBands, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $band = arg(argv, 0);
                    return both(
                      relation(get($band, "start"), "<=", get($direction, "start")),
                      () => relation(get($direction, "start"), "<", get($band, "end")),
                    );
                  },
                ]),
              );
              dynamic $withinFellowshipJupiterBand = both(
                either((get($direction, "directionKind") == "exact_point"), () => ($lunarDirection != absent)),
                () => invoke($fellowshipJupiterBands, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $band = arg(argv, 0);
                    return both(
                      relation(get($band, "start"), "<=", get($direction, "start")),
                      () => relation(get($direction, "start"), "<", get($band, "end")),
                    );
                  },
                ]),
              );
              dynamic $withinFellowshipSaturnBand = both(
                either(
                  either(
                    callFn($isSaturnMercuryContact, <dynamic>[$direction]),
                    () => both(
                      (get($direction, "directionKind") == "exact_point"),
                      () => (get($direction, "aspectType") == "parallel"),
                    ),
                  ),
                  () => ($lunarDirection != absent),
                ),
                () => invoke($fellowshipSaturnBands, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $band = arg(argv, 0);
                    return both(
                      relation(get($band, "start"), "<=", get($direction, "start")),
                      () => relation(get($direction, "start"), "<", get($band, "end")),
                    );
                  },
                ]),
              );
              dynamic $fellowshipUranusBand = (truth(callFn($exactVenusUranus, <dynamic>[$direction]))
                  ? invoke($fellowshipUranusBands, "find", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $band = arg(argv, 0);
                        return both(
                          relation(get($band, "start"), "<=", get($direction, "start")),
                          () => relation(get($direction, "start"), "<", get($band, "end")),
                        );
                      },
                    ])
                  : absent);
              dynamic $overlap = (truth($fellowshipUranusBand)
                  ? <String, dynamic>{
                      "start": get($direction, "start"),
                      "end": invoke(mathClass, "min", <dynamic>[
                        get($direction, "end"),
                        get($fellowshipUranusBand, "end"),
                      ]),
                    }
                  : $direction);
              dynamic $overlapFact = <String, dynamic>{
                "scope": "transit",
                "factType": "heindel_direction_transit_overlap",
                "subjectIds": <dynamic>[
                  "western:candidate:0",
                  callFn(stringFn, <dynamic>[get($link, "transitBody")]),
                  get($link, "natalTargetId"),
                ],
                ...fields(
                  (truth($point)
                      ? <String, dynamic>{
                          "exactInstant": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($direction, "start")]),
                          "timePrecision": "second",
                        }
                      : <String, dynamic>{}),
                ),
                "normalizedPayload": <String, dynamic>{
                  "profile": get(get($heindel, "policy"), "directionProfile"),
                  "dateBasis": get($link, "dateBasis"),
                  "sourceClockVerified": false,
                  "natalAspectProfile": get(get($heindel, "policy"), "natalAspectProfile"),
                  "transitBody": get($link, "transitBody"),
                  "natalTargetId": get($link, "natalTargetId"),
                  "aspectType": get($link, "aspectType"),
                  "progressedBody": get($direction, "progressedBody"),
                  "directionNatalTargetId": get($direction, "natalTargetId"),
                  "directionAspectType": get($direction, "aspectType"),
                  "directionNature": get($direction, "directionNature"),
                  "transitNature": get($direction, "transitNature"),
                  "natureRelation": get($direction, "natureRelation"),
                  ...fields(
                    (truth($withinFellowshipBand)
                        ? <String, dynamic>{
                            "fellowshipTransitBandProfile": get(
                              get($heindel, "policy"),
                              "fellowshipTransitBandProfile",
                            ),
                          }
                        : <String, dynamic>{}),
                  ),
                  ...fields(
                    (truth($withinFellowshipNeptuneAdverseBand)
                        ? <String, dynamic>{
                            "fellowshipNeptuneAdverseTransitBandProfile": get(
                              get($heindel, "policy"),
                              "fellowshipNeptuneAdverseTransitBandProfile",
                            ),
                          }
                        : <String, dynamic>{}),
                  ),
                  ...fields(
                    (truth($withinFellowshipJupiterBand)
                        ? <String, dynamic>{
                            "fellowshipJupiterTransitBandProfile": get(
                              get($heindel, "policy"),
                              "fellowshipJupiterTransitBandProfile",
                            ),
                          }
                        : <String, dynamic>{}),
                  ),
                  ...fields(
                    (truth($withinFellowshipSaturnBand)
                        ? <String, dynamic>{
                            "fellowshipSaturnTransitBandProfile": get(
                              get($heindel, "policy"),
                              "fellowshipSaturnTransitBandProfile",
                            ),
                          }
                        : <String, dynamic>{}),
                  ),
                  ...fields(
                    (truth($fellowshipUranusBand)
                        ? <String, dynamic>{
                            "fellowshipUranusTransitBandProfile": get(
                              get($heindel, "policy"),
                              "fellowshipUranusTransitBandProfile",
                            ),
                          }
                        : <String, dynamic>{}),
                  ),
                  "directionKind": get($direction, "directionKind"),
                  "allowedOrb": get($direction, "allowedOrb"),
                  "exactTimes": invoke(get($direction, "exactTimes"), "map", <dynamic>[v19_fact_time_context_isoUtc]),
                  ...fields(
                    (truth(get($direction, "declination"))
                        ? <String, dynamic>{
                            "directionCoordinate": get($direction, "coordinate"),
                            "directionDeclination": get($direction, "declination"),
                          }
                        : <String, dynamic>{}),
                  ),
                  ...fields(
                    (truth($lunarDirection)
                        ? <String, dynamic>{
                            "lunarDirectionActivationProfile": get(
                              get($heindel, "policy"),
                              "lunarDirectionActivationProfile",
                            ),
                            "lunarDirectionActivation": <String, dynamic>{
                              ...fields($lunarDirection),
                              "at": callFn(v19_fact_time_context_isoUtc, <dynamic>[get($lunarDirection, "at")]),
                            },
                          }
                        : <String, dynamic>{}),
                  ),
                  ...fields(
                    (truth(get($direction, "lunationActivations"))
                        ? <String, dynamic>{
                            "lunationActivationProfile": get(get($heindel, "policy"), "lunationActivationProfile"),
                            "hasLunationActivation": relation(
                              get(get($direction, "lunationActivations"), "length"),
                              ">",
                              0,
                            ),
                            "lunationActivations": invoke(get($direction, "lunationActivations"), "map", <dynamic>[
                              (dynamic self, List argv) {
                                final temp107 = arg(argv, 0);
                                dynamic $at = get(temp107, "at");
                                dynamic $witness = omit(temp107, ["at"]);
                                return <String, dynamic>{
                                  ...fields($witness),
                                  "at": callFn(v19_fact_time_context_isoUtc, <dynamic>[$at]),
                                };
                              },
                            ]),
                          }
                        : <String, dynamic>{}),
                  ),
                },
              };
              invoke($writer, "add", <dynamic>[$overlap, $overlapFact, $source, ...valuesOf($sourceFactIds)]);
              if (!truth(callFn($solarJupiterContrast, <dynamic>[$direction]))) {
                continue;
              }
              for (final loop108 in valuesOf($fellowshipJupiterMildBands)) {
                dynamic $band = loop108;
                {
                  dynamic $start = invoke(mathClass, "max", <dynamic>[get($direction, "start"), get($band, "start")]);
                  dynamic $end = invoke(mathClass, "min", <dynamic>[get($direction, "end"), get($band, "end")]);
                  if (truth(relation($start, ">=", $end))) {
                    continue;
                  }
                  invoke($writer, "add", <dynamic>[
                    <String, dynamic>{"start": $start, "end": $end},
                    <String, dynamic>{
                      ...fields($overlapFact),
                      "normalizedPayload": <String, dynamic>{
                        ...fields(get($overlapFact, "normalizedPayload")),
                        "fellowshipJupiterMildTransitBandProfile": get(
                          get($heindel, "policy"),
                          "fellowshipJupiterMildTransitBandProfile",
                        ),
                        "exactTimes": invoke(
                          invoke(get($direction, "exactTimes"), "filter", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $at = arg(argv, 0);
                              return both(relation($start, "<=", $at), () => relation($at, "<", $end));
                            },
                          ]),
                          "map",
                          <dynamic>[v19_fact_time_context_isoUtc],
                        ),
                      },
                    },
                    $source,
                    ...valuesOf($sourceFactIds),
                  ]);
                }
              }
            }
          }
        }
      }
    }
    if (truth($includeOverlap)) {
      dynamic $angleLinks = callFn(v96_heindel_source_context_linkHeindelSaturnAngleTransits, <dynamic>[
        $heindel,
        get($writer, "facts"),
      ]);
      for (final loop109 in valuesOf($angleLinks)) {
        final temp110 = loop109;
        dynamic $start = get(temp110, "start");
        dynamic $end = get(temp110, "end");
        dynamic $band = get(temp110, "band");
        dynamic $sourceFactIds = get(temp110, "sourceFactIds");
        dynamic $exactPasses = get(temp110, "exactPasses");
        {
          dynamic $evidence = <String, dynamic>{
            "scope": "transit",
            "factType": "heindel_direction_transit_overlap",
            "subjectIds": <dynamic>["western:candidate:0", "Saturn", get($band, "natalTargetId"), "Sun"],
          };
          dynamic $normalizedPayload = <String, dynamic>{
            "profile": get(get($heindel, "policy"), "directionProfile"),
            "dateBasis": get(get($heindel, "clock"), "dateBasis"),
            "sourceClockVerified": false,
            "natalAspectProfile": get(get($heindel, "policy"), "natalAspectProfile"),
            "angleOverlapProfile": get(get($heindel, "policy"), "angleOverlapProfile"),
            "directionKind": "solar_angle_transit_overlap",
            "transitBody": "Saturn",
            "natalTargetId": get($band, "natalTargetId"),
            "natalLongitude": get($band, "natalLongitude"),
            "aspectType": "conjunction",
            "transitNature": "adverse",
            "progressedBody": "Sun",
            "directionNatalTargetId": get($band, "natalTargetId"),
            "directionAspectType": get($band, "aspectType"),
            "directionNature": "adverse",
            "natureRelation": "akin",
            "allowedOrb": get($band, "allowedOrb"),
            "exactTimes": invoke(
              invoke(get($band, "exactTimes"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $at = arg(argv, 0);
                  return both(relation($start, "<=", $at), () => relation($at, "<", $end));
                },
              ]),
              "map",
              <dynamic>[v19_fact_time_context_isoUtc],
            ),
          };
          invoke($writer, "add", <dynamic>[
            <String, dynamic>{"start": $start, "end": $end},
            <String, dynamic>{...fields($evidence), "normalizedPayload": $normalizedPayload},
            $source,
            ...valuesOf($sourceFactIds),
          ]);
          for (final loop111 in valuesOf($exactPasses)) {
            dynamic $at = loop111;
            {
              invoke($writer, "add", <dynamic>[
                <String, dynamic>{
                  "start": $at,
                  "end": invoke(mathClass, "min", <dynamic>[plus($at, 1000), $end]),
                },
                <String, dynamic>{
                  ...fields($evidence),
                  "exactInstant": callFn(v19_fact_time_context_isoUtc, <dynamic>[$at]),
                  "timePrecision": "second",
                  "normalizedPayload": <String, dynamic>{...fields($normalizedPayload), "exactSaturnPass": true},
                },
                $source,
                ...valuesOf($sourceFactIds),
              ]);
            }
          }
        }
      }
      dynamic $natalSaturnAfflicted = invoke(get($heindel, "natalPairs"), "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $pair = arg(argv, 0);
          return invoke(get($pair, "contacts"), "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              return both(
                (get($contact, "band") == "standard"),
                () => invoke(get($contact, "affected"), "includes", <dynamic>["Saturn"]),
              );
            },
          ]);
        },
      ]);
      for (final loop112 in valuesOf(get($heindel, "lunationActivations"))) {
        final temp113 = loop112;
        dynamic $at = get(temp113, "at");
        dynamic $witness = omit(temp113, ["at"]);
        {
          dynamic $direction = get(get($heindel, "solar"), keyOf(get($witness, "solarIndex")));
          dynamic $instant = callFn(v19_fact_time_context_isoUtc, <dynamic>[$at]);
          dynamic $lunationRaw = invoke($lunationRawIds, "get", <dynamic>[$instant]);
          if (!truth($lunationRaw)) {
            continue;
          }
          invoke($writer, "add", <dynamic>[
            <String, dynamic>{
              "start": $at,
              "end": invoke(mathClass, "min", <dynamic>[plus($at, 1000), get($direction, "end")]),
            },
            <String, dynamic>{
              "scope": "transit",
              "factType": "heindel_direction_transit_overlap",
              "subjectIds": <dynamic>[
                "western:candidate:0",
                "Moon",
                get($witness, "natalTargetId"),
                get($direction, "natalTargetId"),
              ],
              "exactInstant": $instant,
              "timePrecision": "second",
              "normalizedPayload": <String, dynamic>{
                "profile": get(get($heindel, "policy"), "directionProfile"),
                "dateBasis": get(get($heindel, "clock"), "dateBasis"),
                "sourceClockVerified": false,
                "natalAspectProfile": get(get($heindel, "policy"), "natalAspectProfile"),
                "transitBody": "Moon",
                "natalTargetId": get($witness, "natalTargetId"),
                "aspectType": get($witness, "aspectType"),
                "progressedBody": get($direction, "progressedBody"),
                "directionNatalTargetId": get($direction, "natalTargetId"),
                "directionAspectType": get($direction, "aspectType"),
                "directionKind": "solar_lunation_activation",
                "allowedOrb": get($direction, "allowedOrb"),
                "lunationActivationProfile": get(get($heindel, "policy"), "lunationActivationProfile"),
                "hasLunationActivation": true,
                ...fields(
                  ((truth((get($direction, "natalTargetId") == "Saturn")) &&
                          truth((get($witness, "natalTargetId") == "Saturn")))
                      ? <String, dynamic>{"natalSaturnAfflicted": $natalSaturnAfflicted}
                      : <String, dynamic>{}),
                ),
                "lunationActivations": <dynamic>[
                  <String, dynamic>{...fields($witness), "at": $instant},
                ],
              },
            },
            $source,
            $lunationRaw,
          ]);
        }
      }
      dynamic $intervals = invoke($links, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $link = arg(argv, 0);
          return (get($link, "kind") == "interval");
        },
      ]);
      if ((((truth((get($angleLinks, "length") == 0)) &&
                  truth((get(get($heindel, "lunationActivations"), "length") == 0))) &&
              truth(get($intervals, "length"))) &&
          truth(
            invoke($intervals, "every", <dynamic>[
              (dynamic self, List argv) {
                dynamic $link = arg(argv, 0);
                return (!truth(get(get($link, "directionContacts"), "length")));
              },
            ]),
          ))) {
        dynamic $searched = <dynamic>[
          ...valuesOf(
            construct(setFn, <dynamic>[
              invoke($intervals, "flatMap", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $link = arg(argv, 0);
                  return get($link, "sourceFactIds");
                },
              ]),
            ]),
          ),
        ];
        invoke($writer, "add", <dynamic>[
          $window,
          <String, dynamic>{
            "scope": "transit",
            "factType": "heindel_direction_transit_overlap",
            "subjectIds": <dynamic>["western:candidate:0"],
            "normalizedPayload": <String, dynamic>{
              "profile": get(get($heindel, "policy"), "directionProfile"),
              "dateBasis": get(get($heindel, "clock"), "dateBasis"),
              "sourceClockVerified": false,
              "natalAspectProfile": get(get($heindel, "policy"), "natalAspectProfile"),
              "directionKind": "no_overlap",
            },
          },
          $source,
          ...valuesOf($searched),
        ]);
      }
    }
  }
  return <String, dynamic>{
    "status": (truth(get($warnings, "length")) ? "partial" : "completed"),
    "warnings": $warnings,
    "nativeWindow": <String, dynamic>{
      ...fields(callFn(v19_fact_time_context_utcRange, <dynamic>[get($window, "start"), get($window, "end")])),
      ...fields(get(v23_context_factPolicies, "western")),
      "progression": <String, dynamic>{
        "status": get($progression, "status"),
        "policy": get($progression, "policy"),
        "positionCount": (truth((get($progression, "status") == "ready"))
            ? get(get($progression, "positions"), "length")
            : 0),
        "intervalCount": (truth((get($progression, "status") == "ready"))
            ? get(get($progression, "intervals"), "length")
            : 0),
      },
      "sourceHouses": <String, dynamic>{"status": get($sourceHouses, "status"), "policy": get($sourceHouses, "policy")},
      "sourceTimes": <String, dynamic>{"status": get($ptolemy, "status"), "policy": get($ptolemy, "policy")},
      "leoContext": <String, dynamic>{"status": get($leo, "status"), "policy": get($leo, "policy")},
      "luminaryContext": <String, dynamic>{
        "status": get($luminaryNatal, "status"),
        "policy": get($luminaryNatal, "policy"),
        "contextCount": get(
          invoke(get($writer, "facts"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $fact = arg(argv, 0);
              return (get($fact, "factType") == "leo_jupiter_luminary_context");
            },
          ]),
          "length",
        ),
      },
      "heindelContext": <String, dynamic>{"status": get($heindel, "status"), "policy": get($heindel, "policy")},
    },
  };
  return absent;
}

dynamic v115_western_angleDistance(dynamic self, List argv) {
  dynamic $first = arg(argv, 0);
  dynamic $second = arg(argv, 1);
  dynamic $distance = invoke(mathClass, "abs", <dynamic>[($first - $second)]);
  return invoke(mathClass, "min", <dynamic>[$distance, (360 - $distance)]);
  return absent;
}
