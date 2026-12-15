// GENERATED from src/features/fortune/control/heindel-jupiter-repeats.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v105_heindel_jupiter_repeats_normalize = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return remainder(plus(remainder($value, 360), 360), 360);
};
dynamic v105_heindel_jupiter_repeats_arc = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return (callFn(v105_heindel_jupiter_repeats_normalize, <dynamic>[plus($value, 180)]) - 180);
};
dynamic v105_heindel_jupiter_repeats_heindelJupiterRepeatPolicy = <String, dynamic>{
  "profile": "heindel-jupiter-station-bracketed-repeat-v1",
  "coordinate": "modern-geocentric-apparent-tropical-longitude",
  "search": "UTC-anchor-year-minus-two-through-plus-three-not-an-effect-duration",
  ...fields(v24_solar_transits_retrogradeLoopGeometry),
  "cycles": "direct-station-to-retrograde-station-to-direct-station-to-next-retrograde-station",
  "effectDurationVerified": false,
};
dynamic v105_heindel_jupiter_repeats_scanJupiterStations = v24_solar_transits_scanRetrogradeLoopStations;
dynamic v105_heindel_jupiter_repeats_jupiterPassesInCycle = v24_solar_transits_readRetrogradeLoopPasses;
dynamic v105_heindel_jupiter_repeats_jupiterCycles(dynamic self, List argv) {
  dynamic $stations = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  dynamic $read = arg(argv, 2);
  return invoke(invoke($stations, "slice", <dynamic>[0, (-3)]), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      dynamic $i = arg(argv, 1);
      return (truth((get($row, "directionAfter") == "direct"))
          ? <dynamic>[
              callFn(v105_heindel_jupiter_repeats_jupiterPassesInCycle, <dynamic>[
                invoke($stations, "slice", <dynamic>[$i, plus($i, 4)]),
                $target,
                $read,
              ]),
            ]
          : <dynamic>[]);
    },
  ]);
  return absent;
}

dynamic v105_heindel_jupiter_repeats_classifyJupiterRepeats(dynamic self, List argv) {
  dynamic $stations = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  dynamic $anchorAt = arg(argv, 2);
  dynamic $referenceAt = arg(argv, 3);
  dynamic $birthAt = arg(argv, 4);
  dynamic $read = arg(argv, 5);
  dynamic $cycles = callFn(v105_heindel_jupiter_repeats_jupiterCycles, <dynamic>[$stations, $target, $read]);
  dynamic $matches = invoke($cycles, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $cycle = arg(argv, 0);
      return invoke(
        <dynamic>[...valuesOf(get($cycle, "passes")), ...valuesOf(get($cycle, "touches"))],
        "some",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $point = arg(argv, 0);
            return relation(invoke(mathClass, "abs", <dynamic>[(get($point, "at") - $anchorAt)]), "<=", 2000);
          },
        ],
      );
    },
  ]);
  dynamic $repeats = invoke($matches, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $cycle = arg(argv, 0);
      return (get(get($cycle, "passes"), "length") == 3);
    },
  ]);
  dynamic $chosen = (truth((get($repeats, "length") == 1)) ? $repeats : $matches);
  dynamic $passes = invoke(
    invoke(
      invoke($chosen, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "passes");
        },
      ]),
      "sort",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $a = arg(argv, 0);
          dynamic $b = arg(argv, 1);
          return (get($a, "at") - get($b, "at"));
        },
      ],
    ),
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        dynamic $i = arg(argv, 1);
        dynamic $all = arg(argv, 2);
        return either(
          (!truth($i)),
          () => relation(
            invoke(mathClass, "abs", <dynamic>[(get($row, "at") - get(get($all, keyOf(($i - 1))), "at"))]),
            ">",
            2000,
          ),
        );
      },
    ],
  );
  dynamic $touches = invoke(
    invoke($chosen, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "touches");
      },
    ]),
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return relation(invoke(mathClass, "abs", <dynamic>[(get($row, "at") - $anchorAt)]), "<=", 2000);
      },
    ],
  );
  dynamic $verified = both(
    (!truth(get($touches, "length"))),
    () => either(
      (get($repeats, "length") == 1),
      () => both(
        both((!truth(get($repeats, "length"))), () => relation(get($matches, "length"), ">=", 2)),
        () => (get($passes, "length") == 1),
      ),
    ),
  );
  return <String, dynamic>{
    "status": (truth(get($touches, "length"))
        ? "stationary_touch"
        : (truth((get($repeats, "length") == 1)) ? "repeated" : (truth($verified) ? "single" : "unresolved"))),
    "verified": $verified,
    "hasRepeatGeometry": (truth($verified) ? (get($repeats, "length") == 1) : absent),
    "allPassesAfterBirth": (truth(get($passes, "length"))
        ? invoke($passes, "every", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return relation(get($row, "at"), ">=", $birthAt);
            },
          ])
        : absent),
    "returnedAsOfReference": both(
      both($verified, () => (get($repeats, "length") == 1)),
      () => invoke($passes, "every", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both(relation(get($row, "at"), ">=", $birthAt), () => relation(get($row, "at"), "<=", $referenceAt));
        },
      ]),
    ),
    "occurredPassCount": get(
      invoke($passes, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both(relation($birthAt, "<=", get($row, "at")), () => relation(get($row, "at"), "<=", $referenceAt));
        },
      ]),
      "length",
    ),
    "futurePassCount": get(
      invoke($passes, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return relation(get($row, "at"), ">", $referenceAt);
        },
      ]),
      "length",
    ),
    "passes": invoke($passes, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          "beforeBirth": relation(get($row, "at"), "<", $birthAt),
          "afterReference": relation(get($row, "at"), ">", $referenceAt),
        };
      },
    ]),
    "stationTurns": invoke(
      invoke(
        invoke($chosen, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get($row, "turns");
          },
        ]),
        "sort",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $a = arg(argv, 0);
            dynamic $b = arg(argv, 1);
            return (get($a, "at") - get($b, "at"));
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
    ),
    "touches": $touches,
    "bracketingCycleCount": get($chosen, "length"),
  };
  return absent;
}

dynamic v105_heindel_jupiter_repeats_createJupiterRepeatScanner(dynamic self, List argv) {
  dynamic $referenceAt = arg(argv, 0);
  dynamic $birthAt = arg(argv, 1);
  dynamic $read = defaultValue(
    arg(argv, 2),
    () => (dynamic self, List argv) {
      dynamic $at = arg(argv, 0);
      return callFn(v24_solar_transits_readTransitLongitude, <dynamic>["Jupiter", $at]);
    },
  );
  if ((!truth(invoke(<dynamic>[$referenceAt, $birthAt], "every", <dynamic>[get(numberFn, "isSafeInteger")])) ||
      truth(relation($referenceAt, "<=", $birthAt)))) {
    throw construct(errorFn, <dynamic>["Invalid Jupiter reference"]);
  }
  dynamic $values = construct(mapFn, <dynamic>[]);
  dynamic $stationCache = construct(mapFn, <dynamic>[]);
  dynamic $position = (dynamic self, List argv) {
    dynamic $at = arg(argv, 0);
    if (!truth(invoke($values, "has", <dynamic>[$at]))) {
      dynamic $value = callFn($read, <dynamic>[$at]);
      if (!truth(invoke(numberFn, "isFinite", <dynamic>[$value]))) {
        throw construct(errorFn, <dynamic>["Invalid Jupiter longitude"]);
      }
      invoke($values, "set", <dynamic>[$at, $value]);
    }
    return invoke($values, "get", <dynamic>[$at]);
    return absent;
  };
  dynamic $yearStart = (dynamic self, List argv) {
    dynamic $year = arg(argv, 0);
    dynamic $date = construct(dateFn, <dynamic>[0]);
    invoke($date, "setUTCFullYear", <dynamic>[$year, 0, 1]);
    invoke($date, "setUTCHours", <dynamic>[0, 0, 0, 0]);
    return invoke($date, "getTime", <dynamic>[]);
    return absent;
  };
  dynamic $stationsFor = (dynamic self, List argv) {
    dynamic $year = arg(argv, 0);
    if (!truth(invoke($stationCache, "has", <dynamic>[$year]))) {
      invoke($stationCache, "set", <dynamic>[
        $year,
        callFn(v105_heindel_jupiter_repeats_scanJupiterStations, <dynamic>[
          <String, dynamic>{
            "start": callFn($yearStart, <dynamic>[($year - 2)]),
            "end": callFn($yearStart, <dynamic>[plus($year, 3)]),
          },
          $position,
        ]),
      ]);
    }
    return invoke($stationCache, "get", <dynamic>[$year]);
    return absent;
  };
  dynamic $scan = (dynamic self, List argv) {
    dynamic $anchorAt = arg(argv, 0);
    dynamic $natalLongitude = arg(argv, 1);
    dynamic $aspectType = arg(argv, 2);
    if ((((((!truth(invoke(numberFn, "isSafeInteger", <dynamic>[$anchorAt])) ||
                        truth(relation($anchorAt, "<", $birthAt))) ||
                    !truth(invoke(numberFn, "isFinite", <dynamic>[$natalLongitude]))) ||
                truth(relation($natalLongitude, "<", 0))) ||
            truth(relation($natalLongitude, ">=", 360))) ||
        !truth(invoke(<dynamic>["sextile", "trine"], "includes", <dynamic>[$aspectType])))) {
      throw construct(errorFn, <dynamic>["Invalid Jupiter aspect anchor"]);
    }
    dynamic $angle = (truth(($aspectType == "sextile")) ? 60 : 120);
    dynamic $separation = callFn(v105_heindel_jupiter_repeats_arc, <dynamic>[
      (callFn($position, <dynamic>[$anchorAt]) - $natalLongitude),
    ]);
    dynamic $year = invoke(construct(dateFn, <dynamic>[$anchorAt]), "getUTCFullYear", <dynamic>[]);
    dynamic $start = callFn($yearStart, <dynamic>[($year - 2)]);
    dynamic $end = callFn($yearStart, <dynamic>[plus($year, 3)]);
    dynamic $offset = (truth(relation($separation, "<", 0)) ? (-$angle) : $angle);
    dynamic $targetLongitude = callFn(v105_heindel_jupiter_repeats_normalize, <dynamic>[
      plus($natalLongitude, $offset),
    ]);
    dynamic $base = <String, dynamic>{
      "profile": get(v105_heindel_jupiter_repeats_heindelJupiterRepeatPolicy, "profile"),
      "referenceAt": $referenceAt,
      "birthAt": $birthAt,
      "anchorAt": $anchorAt,
      "natalLongitude": $natalLongitude,
      "aspectType": $aspectType,
      "offset": $offset,
      "targetLongitude": $targetLongitude,
      "searchStart": $start,
      "searchEnd": $end,
      "effectDurationVerified": false,
    };
    if (truth(
      relation(
        invoke(mathClass, "abs", <dynamic>[
          (invoke(mathClass, "abs", <dynamic>[$separation]) - $angle),
        ]),
        ">",
        0.000001,
      ),
    )) {
      return <String, dynamic>{...fields($base), "status": "coordinate_mismatch", "verified": false};
    }
    return <String, dynamic>{
      ...fields($base),
      ...fields(
        callFn(v105_heindel_jupiter_repeats_classifyJupiterRepeats, <dynamic>[
          callFn($stationsFor, <dynamic>[$year]),
          $targetLongitude,
          $anchorAt,
          $referenceAt,
          $birthAt,
          $position,
        ]),
      ),
    };
    return absent;
  };
  dynamic $findAdjacentBandRepeat = (dynamic self, List argv) {
    dynamic $band = arg(argv, 0);
    dynamic $query = arg(argv, 1);
    dynamic $natalLongitude = arg(argv, 2);
    dynamic $aspectType = arg(argv, 3);
    dynamic $orb = arg(argv, 4);
    dynamic $edges = <dynamic>[
      ...valuesOf(
        (truth((get($band, "start") == get($query, "start")))
            ? <dynamic>[
                <String, dynamic>{"at": get($band, "start"), "side": (-1)},
              ]
            : <dynamic>[]),
      ),
      ...valuesOf(
        (truth((get($band, "end") == get($query, "end")))
            ? <dynamic>[
                <String, dynamic>{"at": get($band, "end"), "side": 1},
              ]
            : <dynamic>[]),
      ),
    ];
    if (!truth(get($edges, "length"))) {
      return absent;
    }
    dynamic $aspect = (truth(($aspectType == "sextile")) ? 60 : 120);
    dynamic $offset =
        (invoke(mathClass, "sign", <dynamic>[
          callFn(v105_heindel_jupiter_repeats_arc, <dynamic>[
            (callFn($position, <dynamic>[
                  invoke(mathClass, "floor", <dynamic>[(plus(get($band, "start"), get($band, "end")) / 2)]),
                ]) -
                $natalLongitude),
          ]),
        ]) *
        $aspect);
    dynamic $target = callFn(v105_heindel_jupiter_repeats_normalize, <dynamic>[plus($natalLongitude, $offset)]);
    for (final loop1 in valuesOf($edges)) {
      dynamic $edge = loop1;
      {
        if (truth(
          relation(
            invoke(mathClass, "abs", <dynamic>[
              callFn(v105_heindel_jupiter_repeats_arc, <dynamic>[
                (callFn($position, <dynamic>[get($edge, "at")]) - $target),
              ]),
            ]),
            ">",
            $orb,
          ),
        )) {
          continue;
        }
        dynamic $cycles = callFn(v105_heindel_jupiter_repeats_jupiterCycles, <dynamic>[
          callFn($stationsFor, <dynamic>[
            invoke(construct(dateFn, <dynamic>[get($edge, "at")]), "getUTCFullYear", <dynamic>[]),
          ]),
          $target,
          $position,
        ]);
        dynamic $candidates = invoke(
          invoke($cycles, "flatMap", <dynamic>[
            (dynamic self, List argv) {
              final temp2 = arg(argv, 0);
              dynamic $turns = get(temp2, "turns");
              dynamic $passes = get(temp2, "passes");
              dynamic $touches = get(temp2, "touches");
              if (((((truth(get($touches, "length")) || truth((get($passes, "length") != 3))) ||
                          truth(
                            invoke($passes, "some", <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $pass = arg(argv, 0);
                                return relation(get($pass, "at"), "<", $birthAt);
                              },
                            ]),
                          )) ||
                      truth(relation(get($edge, "at"), "<", get(get($turns, keyOf(0)), "at")))) ||
                  truth(relation(get($edge, "at"), ">", get(invoke($turns, "at", <dynamic>[(-1)]), "at"))))) {
                return <dynamic>[];
              }
              return invoke($passes, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $pass = arg(argv, 0);
                  if (truth(
                    (truth((get($edge, "side") == (-1)))
                        ? relation(get($pass, "at"), ">=", get($edge, "at"))
                        : relation(get($pass, "at"), "<", get($edge, "at"))),
                  )) {
                    return false;
                  }
                  dynamic $lo = invoke(mathClass, "min", <dynamic>[get($edge, "at"), get($pass, "at")]);
                  dynamic $hi = invoke(mathClass, "max", <dynamic>[get($edge, "at"), get($pass, "at")]);
                  return invoke($turns, "every", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $turn = arg(argv, 0);
                      return either(
                        either(relation(get($turn, "at"), "<=", $lo), () => relation(get($turn, "at"), ">=", $hi)),
                        () => relation(
                          invoke(mathClass, "abs", <dynamic>[
                            callFn(v105_heindel_jupiter_repeats_arc, <dynamic>[(get($turn, "longitude") - $target)]),
                          ]),
                          "<=",
                          $orb,
                        ),
                      );
                    },
                  ]);
                  return absent;
                },
              ]);
              return absent;
            },
          ]),
          "sort",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $a = arg(argv, 0);
              dynamic $b = arg(argv, 1);
              return (invoke(mathClass, "abs", <dynamic>[(get($a, "at") - get($edge, "at"))]) -
                  invoke(mathClass, "abs", <dynamic>[(get($b, "at") - get($edge, "at"))]));
            },
          ],
        );
        if (!truth(get($candidates, "length"))) {
          continue;
        }
        dynamic $proof = callFn($scan, <dynamic>[get(get($candidates, keyOf(0)), "at"), $natalLongitude, $aspectType]);
        if ((truth((get($proof, "status") == "repeated")) && truth(get($proof, "allPassesAfterBirth")))) {
          return $proof;
        }
      }
    }
    return absent;
  };
  return invoke(objectClass, "assign", <dynamic>[
    $scan,
    <String, dynamic>{"findAdjacentBandRepeat": $findAdjacentBandRepeat},
  ]);
  return absent;
}
