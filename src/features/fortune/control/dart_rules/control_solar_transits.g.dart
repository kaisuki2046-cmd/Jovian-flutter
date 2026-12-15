// GENERATED from src/features/fortune/control/solar-transits.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v24_solar_transits_solarTransitVersion = "fortune-solar-natal-sun-v1";
dynamic v24_solar_transits_planetaryTransitVersion = "fortune-planetary-same-body-v1";
dynamic v24_solar_transits_engineVersion = "2.1.19";
dynamic v24_solar_transits_dayMs = 86400000;
dynamic v24_solar_transits_planetLabels = <String, dynamic>{
  "Sun": "太阳",
  "Moon": "月亮",
  "Mercury": "水星",
  "Venus": "金星",
  "Mars": "火星",
  "Jupiter": "木星",
  "Saturn": "土星",
  "Uranus": "天王星",
  "Neptune": "海王星",
  "Pluto": "冥王星",
};
dynamic v24_solar_transits_planets = invoke(objectClass, "keys", <dynamic>[v24_solar_transits_planetLabels]);
dynamic v24_solar_transits_slowTransitBodies = construct(setFn, <dynamic>[
  <dynamic>["Jupiter", "Saturn", "Uranus", "Neptune", "Pluto"],
]);
dynamic v24_solar_transits_westernSearchPolicy = <String, dynamic>{
  "sampleHours": <String, dynamic>{
    "Sun": 24,
    "Moon": 3,
    "Mercury": 6,
    "Venus": 6,
    "Mars": 6,
    "Jupiter": 12,
    "Saturn": 12,
    "Uranus": 12,
    "Neptune": 12,
    "Pluto": 12,
  },
  "stationToleranceMs": 1000,
  "aspectToleranceMs": 1,
  "maxEpisodeLookbackYears": 12,
};
dynamic v24_solar_transits_stepFor = (dynamic self, List argv) {
  dynamic $planet = arg(argv, 0);
  return ((get(get(v24_solar_transits_westernSearchPolicy, "sampleHours"), keyOf($planet)) * v24_solar_transits_dayMs) /
      24);
};
dynamic v24_solar_transits_normalize(dynamic self, List argv) {
  dynamic $degrees = arg(argv, 0);
  dynamic $remainder = remainder($degrees, 360);
  return (truth(relation($remainder, "<", 0)) ? plus($remainder, 360) : $remainder);
  return absent;
}

dynamic v24_solar_transits_signedArc(dynamic self, List argv) {
  dynamic $degrees = arg(argv, 0);
  if (truth(relation($degrees, ">", 180))) {
    return ($degrees - 360);
  }
  if (truth(relation($degrees, "<", (-180)))) {
    return plus($degrees, 360);
  }
  return $degrees;
  return absent;
}

dynamic v24_solar_transits_aspects = <dynamic>[
  <String, dynamic>{"angle": 0, "label": "合相"},
  <String, dynamic>{"angle": 60, "label": "六分相"},
  <String, dynamic>{"angle": 90, "label": "四分相"},
  <String, dynamic>{"angle": 120, "label": "三分相"},
  <String, dynamic>{"angle": 180, "label": "对分相"},
];
dynamic v24_solar_transits_retrogradeLoopGeometry = <String, dynamic>{
  "sampleMs": v24_solar_transits_dayMs,
  "velocityProbeMs": 600000,
  "stationToleranceMs": 1000,
  "crossingToleranceMs": 1,
  "anchorToleranceMs": 2000,
  "angularTouchTolerance": 1e-7,
};
dynamic v24_solar_transits_natalLongitude(dynamic self, List argv) {
  dynamic $chart = arg(argv, 0);
  dynamic $planet = arg(argv, 1);
  dynamic $candidates = get($chart, "rawResult");
  dynamic $read = (dynamic self, List argv) {
    dynamic $candidate = arg(argv, 0);
    return maybeGet(
      maybeInvoke(maybeGet($candidate, "positions"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $item = arg(argv, 0);
          return (get($item, "planet") == $planet);
        },
      ]),
      "longitude",
    );
  };
  dynamic $longitude = callFn($read, <dynamic>[get($candidates, keyOf(0))]);
  if ((((truth((kindOf($longitude) != "number")) || !truth(invoke(numberFn, "isFinite", <dynamic>[$longitude]))) ||
          truth(relation($longitude, "<", 0))) ||
      truth(relation($longitude, ">=", 360)))) {
    return null;
  }
  return (truth(
        invoke($candidates, "every", <dynamic>[
          (dynamic self, List argv) {
            dynamic $candidate = arg(argv, 0);
            return (callFn($read, <dynamic>[$candidate]) == $longitude);
          },
        ]),
      )
      ? $longitude
      : null);
  return absent;
}

dynamic v24_solar_transits_checkChart(dynamic self, List argv) {
  dynamic $western = arg(argv, 0);
  if (!truth(maybeGet(maybeGet($western, "rawResult"), "length"))) {
    return "missing";
  }
  if (((truth((get($western, "engineName") != "astronomy-engine")) ||
          truth((get($western, "engineVersion") != v24_solar_transits_engineVersion))) ||
      truth((get($western, "rulesetVersion") != "tropical-whole-sign-v1")))) {
    return "unsupported";
  }
  return absent;
}

dynamic v24_solar_transits_crossing(dynamic self, List argv) {
  dynamic $start = arg(argv, 0);
  dynamic $end = arg(argv, 1);
  dynamic $from = arg(argv, 2);
  dynamic $distance = arg(argv, 3);
  dynamic $direction = arg(argv, 4);
  dynamic $read = arg(argv, 5);
  if (truth(($distance == 0))) {
    return $start;
  }
  dynamic $low = $start;
  dynamic $high = $end;
  while (truth(relation(($high - $low), ">", get(v24_solar_transits_westernSearchPolicy, "aspectToleranceMs")))) {
    dynamic $middle = invoke(mathClass, "floor", <dynamic>[(plus($low, $high) / 2)]);
    dynamic $travelled =
        (callFn(v24_solar_transits_signedArc, <dynamic>[
          (callFn($read, <dynamic>[$middle]) - $from),
        ]) *
        $direction);
    if (truth(relation($travelled, "<", $distance))) {
      ($low = $middle);
    } else {
      ($high = $middle);
    }
  }
  return $high;
  return absent;
}

dynamic v24_solar_transits_stationBetween(dynamic self, List argv) {
  dynamic $start = arg(argv, 0);
  dynamic $end = arg(argv, 1);
  dynamic $direction = arg(argv, 2);
  dynamic $read = arg(argv, 3);
  dynamic $origin = callFn($read, <dynamic>[$start]);
  dynamic $progress = (dynamic self, List argv) {
    dynamic $at = arg(argv, 0);
    return (callFn(v24_solar_transits_signedArc, <dynamic>[
          (callFn($read, <dynamic>[$at]) - $origin),
        ]) *
        $direction);
  };
  dynamic $low = $start;
  dynamic $high = $end;
  while (truth(relation(($high - $low), ">", get(v24_solar_transits_westernSearchPolicy, "stationToleranceMs")))) {
    dynamic $offset = invoke(mathClass, "floor", <dynamic>[(($high - $low) / 3)]);
    if (truth(
      relation(callFn($progress, <dynamic>[plus($low, $offset)]), "<", callFn($progress, <dynamic>[($high - $offset)])),
    )) {
      ($low = plus($low, $offset));
    } else {
      ($high = ($high - $offset));
    }
  }
  return invoke(mathClass, "round", <dynamic>[(plus($low, $high) / 2)]);
  return absent;
}

dynamic v24_solar_transits_scanRetrogradeLoopStations(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $read = arg(argv, 1);
  final temp1 = v24_solar_transits_retrogradeLoopGeometry;
  dynamic $sampleMs = get(temp1, "sampleMs");
  dynamic $velocityProbeMs = get(temp1, "velocityProbeMs");
  dynamic $stationToleranceMs = get(temp1, "stationToleranceMs");
  dynamic $anchorToleranceMs = get(temp1, "anchorToleranceMs");
  if (((!truth(
            invoke(
              <dynamic>[get($window, "start"), get($window, "end")],
              "every",
              <dynamic>[get(numberFn, "isSafeInteger")],
            ),
          ) ||
          truth(relation(get($window, "end"), "<=", get($window, "start")))) ||
      truth(relation((get($window, "end") - get($window, "start")), ">", (2000 * v24_solar_transits_dayMs))))) {
    throw construct(errorFn, <dynamic>["Invalid retrograde loop station window"]);
  }
  dynamic $velocity = (dynamic self, List argv) {
    dynamic $at = arg(argv, 0);
    return callFn(v24_solar_transits_signedArc, <dynamic>[
      (callFn($read, <dynamic>[plus($at, $velocityProbeMs)]) - callFn($read, <dynamic>[($at - $velocityProbeMs)])),
    ]);
  };
  dynamic $stations = <dynamic>[];
  {
    dynamic $left = get($window, "start");
    for (; truth(relation($left, "<", get($window, "end"))); ($left = plus($left, $sampleMs))) {
      dynamic $right = invoke(mathClass, "min", <dynamic>[plus($left, $sampleMs), get($window, "end")]);
      dynamic $first = callFn($velocity, <dynamic>[$left]);
      dynamic $last = callFn($velocity, <dynamic>[$right]);
      if (!truth(invoke(<dynamic>[$first, $last], "every", <dynamic>[get(numberFn, "isFinite")]))) {
        throw construct(errorFn, <dynamic>["Invalid retrograde loop velocity"]);
      }
      if ((truth(relation(($first * $last), ">", 0)) || (truth(($first == 0)) && truth(($last == 0))))) {
        continue;
      }
      dynamic $low = $left;
      dynamic $high = $right;
      while (truth(relation(($high - $low), ">", $stationToleranceMs))) {
        dynamic $middle = invoke(mathClass, "floor", <dynamic>[(plus($low, $high) / 2)]);
        if (truth(
          (invoke(mathClass, "sign", <dynamic>[
                callFn($velocity, <dynamic>[$middle]),
              ]) ==
              invoke(mathClass, "sign", <dynamic>[$first])),
        )) {
          ($low = $middle);
        } else {
          ($high = $middle);
        }
      }
      dynamic $at = (truth(($first == 0))
          ? $left
          : (truth(($last == 0)) ? $right : invoke(mathClass, "round", <dynamic>[(plus($low, $high) / 2)])));
      if ((truth(relation($at, "<", get($window, "end"))) &&
          !truth(
            invoke($stations, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return relation(invoke(mathClass, "abs", <dynamic>[(get($row, "at") - $at)]), "<=", $anchorToleranceMs);
              },
            ]),
          ))) {
        invoke($stations, "push", <dynamic>[
          <String, dynamic>{
            "at": $at,
            "longitude": callFn(v24_solar_transits_normalize, <dynamic>[
              callFn($read, <dynamic>[$at]),
            ]),
            "directionAfter": (truth(relation(callFn($velocity, <dynamic>[plus($at, 60000)]), "<", 0))
                ? "retrograde"
                : "direct"),
          },
        ]);
      }
    }
  }
  return $stations;
  return absent;
}

dynamic v24_solar_transits_readRetrogradeLoopPasses(dynamic self, List argv) {
  dynamic $turns = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  dynamic $read = arg(argv, 2);
  if (((((truth((get($turns, "length") != 4)) || !truth(invoke(numberFn, "isFinite", <dynamic>[$target]))) ||
              truth(relation($target, "<", 0))) ||
          truth(relation($target, ">=", 360))) ||
      truth(
        invoke($turns, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            dynamic $i = arg(argv, 1);
            return either(
              either(
                (!truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($row, "at")]))),
                () => both(
                  relation($i, ">", 0),
                  () => relation(get($row, "at"), "<=", get(get($turns, keyOf(($i - 1))), "at")),
                ),
              ),
              () => (get($row, "directionAfter") != (truth(remainder($i, 2)) ? "retrograde" : "direct")),
            );
          },
        ]),
      ))) {
    throw construct(errorFn, <dynamic>["Invalid retrograde loop"]);
  }
  dynamic $passes = <dynamic>[];
  dynamic $touches = <dynamic>[];
  dynamic $epsilon = get(v24_solar_transits_retrogradeLoopGeometry, "angularTouchTolerance");
  {
    dynamic $i = 0;
    for (; truth(relation($i, "<", 3)); ($i++)) {
      dynamic $first = callFn($read, <dynamic>[get(get($turns, keyOf($i)), "at")]);
      dynamic $travel = callFn(v24_solar_transits_signedArc, <dynamic>[
        (callFn($read, <dynamic>[get(get($turns, keyOf(plus($i, 1))), "at")]) - $first),
      ]);
      dynamic $sign = (truth(($i == 1)) ? (-1) : 1);
      if (((!truth(invoke(numberFn, "isFinite", <dynamic>[$first])) ||
              !truth(invoke(numberFn, "isFinite", <dynamic>[$travel]))) ||
          truth((invoke(mathClass, "sign", <dynamic>[$travel]) != $sign)))) {
        throw construct(errorFn, <dynamic>["Non-monotonic retrograde loop bracket"]);
      }
      dynamic $distance = callFn(v24_solar_transits_normalize, <dynamic>[(($target - $first) * $sign)]);
      for (final loop2 in valuesOf(<dynamic>[get($turns, keyOf($i)), get($turns, keyOf(plus($i, 1)))])) {
        dynamic $row = loop2;
        {
          if ((truth(
                relation(
                  invoke(mathClass, "abs", <dynamic>[
                    callFn(v24_solar_transits_signedArc, <dynamic>[
                      (callFn($read, <dynamic>[get($row, "at")]) - $target),
                    ]),
                  ]),
                  "<=",
                  $epsilon,
                ),
              ) &&
              !truth(
                invoke($touches, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $touch = arg(argv, 0);
                    return (get($touch, "at") == get($row, "at"));
                  },
                ]),
              ))) {
            invoke($touches, "push", <dynamic>[
              <String, dynamic>{"at": get($row, "at"), "direction": "stationary"},
            ]);
          }
        }
      }
      if ((truth(relation($distance, "<=", $epsilon)) ||
          truth(relation($distance, ">=", (invoke(mathClass, "abs", <dynamic>[$travel]) - $epsilon))))) {
        continue;
      }
      invoke($passes, "push", <dynamic>[
        <String, dynamic>{
          "at": callFn(v24_solar_transits_crossing, <dynamic>[
            get(get($turns, keyOf($i)), "at"),
            get(get($turns, keyOf(plus($i, 1))), "at"),
            $first,
            $distance,
            $sign,
            $read,
          ]),
          "direction": (truth(relation($sign, ">", 0)) ? "direct" : "retrograde"),
          "phase": get(<dynamic>["lead_direct", "retrograde", "return_direct"], keyOf($i)),
        },
      ]);
    }
  }
  return <String, dynamic>{"turns": $turns, "passes": $passes, "touches": $touches};
  return absent;
}

dynamic v24_solar_transits_createRetrogradeLoopLookup(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $read = arg(argv, 1);
  dynamic $birthAt = arg(argv, 2);
  dynamic $span = (550 * v24_solar_transits_dayMs);
  dynamic $turns = absent;
  dynamic $loops = construct(mapFn, <dynamic>[]);
  return (dynamic self, List argv) {
    dynamic $target = arg(argv, 0);
    dynamic $pass = arg(argv, 1);
    if (!truth($turns)) {
      dynamic $start =
          ((invoke(mathClass, "floor", <dynamic>[(get($window, "start") / v24_solar_transits_dayMs)]) *
              v24_solar_transits_dayMs) -
          $span);
      dynamic $end = plus(
        (invoke(mathClass, "ceil", <dynamic>[(get($window, "end") / v24_solar_transits_dayMs)]) *
            v24_solar_transits_dayMs),
        $span,
      );
      dynamic $stations = callFn(v24_solar_transits_scanRetrogradeLoopStations, <dynamic>[
        <String, dynamic>{"start": $start, "end": $end},
        $read,
      ]);
      ($turns = invoke(invoke($stations, "slice", <dynamic>[0, (-3)]), "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          dynamic $index = arg(argv, 1);
          dynamic $cycle = invoke($stations, "slice", <dynamic>[$index, plus($index, 4)]);
          return ((truth((get($row, "directionAfter") == "direct")) &&
                  truth(
                    invoke($cycle, "every", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $turn = arg(argv, 0);
                        dynamic $i = arg(argv, 1);
                        return (get($turn, "directionAfter") == (truth(remainder($i, 2)) ? "retrograde" : "direct"));
                      },
                    ]),
                  ))
              ? <dynamic>[$cycle]
              : <dynamic>[]);
          return absent;
        },
      ]));
    }
    dynamic $matches = invoke($loops, "get", <dynamic>[$target]);
    if (!truth($matches)) {
      ($matches = invoke(
        invoke(
          invoke($turns, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $cycle = arg(argv, 0);
              return both(
                relation(get(get($cycle, keyOf(0)), "at"), "<", get($window, "end")),
                () => relation(get($window, "start"), "<", get(get($cycle, keyOf(3)), "at")),
              );
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $cycle = arg(argv, 0);
              return callFn(v24_solar_transits_readRetrogradeLoopPasses, <dynamic>[$cycle, $target, $read]);
            },
          ],
        ),
        "filter",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $loop = arg(argv, 0);
            return both(
              both((get(get($loop, "passes"), "length") == 3), () => (!truth(get(get($loop, "touches"), "length")))),
              () => invoke(get($loop, "passes"), "every", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return relation(get($row, "at"), ">=", $birthAt);
                },
              ]),
            );
          },
        ],
      ));
      invoke($loops, "set", <dynamic>[$target, $matches]);
    }
    final temp3 = valuesOf(
      invoke($matches, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $loop = arg(argv, 0);
          dynamic $index = invoke(get($loop, "passes"), "findIndex", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                (get($row, "direction") == get($pass, "direction")),
                () => relation(
                  invoke(mathClass, "abs", <dynamic>[(get($row, "at") - get($pass, "at"))]),
                  "<=",
                  get(v24_solar_transits_retrogradeLoopGeometry, "anchorToleranceMs"),
                ),
              );
            },
          ]);
          return (truth(relation($index, "<", 0))
              ? <dynamic>[]
              : <dynamic>[
                  <String, dynamic>{
                    "retrogradeLoopPassIndex": plus($index, 1),
                    "retrogradeLoop": <String, dynamic>{"turns": get($loop, "turns"), "passes": get($loop, "passes")},
                  },
                ]);
          return absent;
        },
      ]),
    ).toList();
    dynamic $result = arg(temp3, 0);
    dynamic $competing = arg(temp3, 1);
    if (!truth($competing)) {
      return $result;
    }
    return absent;
  };
  return absent;
}

dynamic v24_solar_transits_validateWindow(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  if ((((!truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "start")])) ||
              !truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "end")]))) ||
          !truth(relation(get($window, "end"), ">", get($window, "start")))) ||
      truth(relation((get($window, "end") - get($window, "start")), ">", (368 * v24_solar_transits_dayMs))))) {
    throw construct(errorFn, <dynamic>["Invalid transit window"]);
  }
  return absent;
}

dynamic v24_solar_transits_makeEphemeris(dynamic self, List argv) {
  dynamic $planet = arg(argv, 0);
  dynamic $cache = construct(mapFn, <dynamic>[]);
  return (dynamic self, List argv) {
    dynamic $at = arg(argv, 0);
    dynamic $cached = invoke($cache, "get", <dynamic>[$at]);
    if (truth($cached)) {
      return $cached;
    }
    dynamic $date = construct(dateFn, <dynamic>[$at]);
    dynamic $vector = (truth(($planet == "Sun"))
        ? null
        : callFn(v3_astronomy_GeoVector, <dynamic>[get(v3_astronomy_Body, keyOf($planet)), $date, true]));
    dynamic $coordinates = (truth($vector)
        ? callFn(v3_astronomy_Ecliptic, <dynamic>[$vector])
        : callFn(v3_astronomy_SunPosition, <dynamic>[$date]));
    dynamic $value = <String, dynamic>{
      "longitude": get($coordinates, "elon"),
      "latitude": get($coordinates, "elat"),
      "distanceAu": (truth($vector)
          ? invoke(mathClass, "hypot", <dynamic>[get($vector, "x"), get($vector, "y"), get($vector, "z")])
          : invoke(mathClass, "hypot", <dynamic>[
              get(get($coordinates, "vec"), "x"),
              get(get($coordinates, "vec"), "y"),
              get(get($coordinates, "vec"), "z"),
            ])),
    };
    invoke($cache, "set", <dynamic>[$at, $value]);
    return $value;
    return absent;
  };
  return absent;
}

dynamic v24_solar_transits_longitudeTrace(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $step = arg(argv, 1);
  dynamic $read = arg(argv, 2);
  dynamic $detectStations = arg(argv, 3);
  dynamic $edges = construct(setFn, <dynamic>[
    <dynamic>[get($window, "start"), get($window, "end")],
  ]);
  {
    dynamic $at = plus(get($window, "start"), $step);
    for (; truth(relation($at, "<", get($window, "end"))); ($at = plus($at, $step))) {
      invoke($edges, "add", <dynamic>[$at]);
    }
  }
  dynamic $stations = <dynamic>[];
  if (truth($detectStations)) {
    {
      dynamic $at = get($window, "start");
      for (; truth(relation($at, "<", plus(get($window, "end"), $step))); ($at = plus($at, $step))) {
        dynamic $before = invoke(mathClass, "sign", <dynamic>[
          callFn(v24_solar_transits_signedArc, <dynamic>[
            (callFn($read, <dynamic>[$at]) - callFn($read, <dynamic>[($at - $step)])),
          ]),
        ]);
        dynamic $after = invoke(mathClass, "sign", <dynamic>[
          callFn(v24_solar_transits_signedArc, <dynamic>[
            (callFn($read, <dynamic>[plus($at, $step)]) - callFn($read, <dynamic>[$at])),
          ]),
        ]);
        if (((!truth($before) || !truth($after)) || truth(($before == $after)))) {
          continue;
        }
        dynamic $station = callFn(v24_solar_transits_stationBetween, <dynamic>[
          ($at - $step),
          plus($at, $step),
          $before,
          $read,
        ]);
        if ((truth(relation($station, ">=", get($window, "start"))) &&
            truth(relation($station, "<", get($window, "end"))))) {
          if ((!truth(invoke($edges, "has", <dynamic>[$station])) ||
              !truth(
                invoke($stations, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $item = arg(argv, 0);
                    return (get($item, "at") == $station);
                  },
                ]),
              ))) {
            invoke($stations, "push", <dynamic>[
              <String, dynamic>{"at": $station, "direction": $after},
            ]);
          }
          invoke($edges, "add", <dynamic>[$station]);
        }
      }
    }
  }
  dynamic $ordered = invoke(
    <dynamic>[...valuesOf($edges)],
    "sort",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $a = arg(argv, 0);
        dynamic $b = arg(argv, 1);
        return ($a - $b);
      },
    ],
  );
  dynamic $segments = invoke(invoke($ordered, "slice", <dynamic>[1]), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $end = arg(argv, 0);
      dynamic $index = arg(argv, 1);
      dynamic $start = get($ordered, keyOf($index));
      dynamic $from = callFn($read, <dynamic>[$start]);
      dynamic $arc = callFn(v24_solar_transits_signedArc, <dynamic>[
        (callFn($read, <dynamic>[$end]) - $from),
      ]);
      return <String, dynamic>{
        "start": $start,
        "end": $end,
        "from": $from,
        "arc": $arc,
        "direction": invoke(mathClass, "sign", <dynamic>[$arc]),
      };
      return absent;
    },
  ]);
  dynamic $hits(dynamic self, List argv) {
    dynamic $target = arg(argv, 0);
    dynamic $found = construct(mapFn, <dynamic>[]);
    for (final loop4 in valuesOf($segments)) {
      final temp5 = loop4;
      dynamic $start = get(temp5, "start");
      dynamic $end = get(temp5, "end");
      dynamic $from = get(temp5, "from");
      dynamic $arc = get(temp5, "arc");
      dynamic $direction = get(temp5, "direction");
      {
        dynamic $distance = callFn(v24_solar_transits_normalize, <dynamic>[(($target - $from) * $direction)]);
        if (truth(relation($distance, ">=", invoke(mathClass, "abs", <dynamic>[$arc])))) {
          continue;
        }
        dynamic $at = callFn(v24_solar_transits_crossing, <dynamic>[$start, $end, $from, $distance, $direction, $read]);
        if (truth(relation($at, "<", get($window, "end")))) {
          invoke($found, "set", <dynamic>[$at, (truth(relation($direction, ">", 0)) ? "direct" : "retrograde")]);
        }
      }
    }
    return invoke(
      <dynamic>[...valuesOf($found)],
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          final temp6 = valuesOf(arg(argv, 0)).toList();
          dynamic $at = arg(temp6, 0);
          dynamic $direction = arg(temp6, 1);
          return <String, dynamic>{"at": $at, "direction": $direction};
        },
      ],
    );
    return absent;
  }

  return <String, dynamic>{
    "read": $read,
    "step": $step,
    "detectStations": $detectStations,
    "stations": $stations,
    "hits": $hits,
  };
  return absent;
}

dynamic v24_solar_transits_aspectTargets(dynamic self, List argv) {
  dynamic $longitude = arg(argv, 0);
  return invoke(v24_solar_transits_aspects, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp7 = arg(argv, 0);
      dynamic $angle = get(temp7, "angle");
      dynamic $label = get(temp7, "label");
      dynamic $offsets = ((truth(($angle == 0)) || truth(($angle == 180)))
          ? <dynamic>[$angle]
          : <dynamic>[$angle, (-$angle)]);
      return invoke($offsets, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $offset = arg(argv, 0);
          return <String, dynamic>{
            "angle": $angle,
            "label": $label,
            "offset": $offset,
            "target": callFn(v24_solar_transits_normalize, <dynamic>[plus($longitude, $offset)]),
          };
        },
      ]);
      return absent;
    },
  ]);
  return absent;
}

dynamic v24_solar_transits_findContacts(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $planet = arg(argv, 1);
  dynamic $longitude = arg(argv, 2);
  callFn(v24_solar_transits_validateWindow, <dynamic>[$window]);
  dynamic $ephemeris = callFn(v24_solar_transits_makeEphemeris, <dynamic>[$planet]);
  dynamic $trace = callFn(v24_solar_transits_longitudeTrace, <dynamic>[
    $window,
    callFn(v24_solar_transits_stepFor, <dynamic>[$planet]),
    (dynamic self, List argv) {
      dynamic $at = arg(argv, 0);
      return get(callFn($ephemeris, <dynamic>[$at]), "longitude");
    },
    both(($planet != "Sun"), () => ($planet != "Moon")),
  ]);
  return invoke(
    invoke(callFn(v24_solar_transits_aspectTargets, <dynamic>[$longitude]), "flatMap", <dynamic>[
      (dynamic self, List argv) {
        final temp8 = arg(argv, 0);
        dynamic $angle = get(temp8, "angle");
        dynamic $label = get(temp8, "label");
        dynamic $offset = get(temp8, "offset");
        dynamic $target = get(temp8, "target");
        return invoke(invoke($trace, "hits", <dynamic>[$target]), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $hit = arg(argv, 0);
            return <String, dynamic>{
              ...fields($hit),
              "id": [
                "western:",
                textOf(invoke($planet, "toLowerCase", <dynamic>[])),
                ":",
                textOf($offset),
                ":",
                textOf(get($hit, "at")),
                "",
              ].join(),
              "planet": $planet,
              "angle": $angle,
              "label": $label,
              "natalLongitude": $longitude,
              "transitLongitude": invoke($trace, "read", <dynamic>[get($hit, "at")]),
            };
          },
        ]);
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
  );
  return absent;
}

dynamic v24_solar_transits_scanBody(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $western = arg(argv, 1);
  dynamic $planet = arg(argv, 2);
  dynamic $longitude = callFn(v24_solar_transits_natalLongitude, <dynamic>[$western, $planet]);
  if (truth(($longitude == null))) {
    return <String, dynamic>{"planet": $planet, "status": "uncertain"};
  }
  try {
    return <String, dynamic>{
      "planet": $planet,
      "status": "ready",
      "events": callFn(v24_solar_transits_findContacts, <dynamic>[$window, $planet, $longitude]),
    };
  } catch (caughtError, caughtStack) {
    traceFailure(caughtError, caughtStack);
    {
      return <String, dynamic>{"planet": $planet, "status": "failed"};
    }
  }
  return absent;
}

dynamic v24_solar_transits_buildSolarTransits(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $western = arg(argv, 1);
  dynamic $status = callFn(v24_solar_transits_checkChart, <dynamic>[$western]);
  if ((truth($status) || !truth($western))) {
    return <String, dynamic>{"status": fallback($status, () => "missing")};
  }
  dynamic $result = callFn(v24_solar_transits_scanBody, <dynamic>[$window, $western, "Sun"]);
  if (truth((get($result, "status") != "ready"))) {
    return <String, dynamic>{"status": get($result, "status")};
  }
  return <String, dynamic>{
    "status": "ready",
    "version": v24_solar_transits_solarTransitVersion,
    "engineVersion": v24_solar_transits_engineVersion,
    "events": get($result, "events"),
  };
  return absent;
}

dynamic v24_solar_transits_buildPlanetaryTransits(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $western = arg(argv, 1);
  dynamic $status = callFn(v24_solar_transits_checkChart, <dynamic>[$western]);
  if ((truth($status) || !truth($western))) {
    return <String, dynamic>{"status": fallback($status, () => "missing")};
  }
  dynamic $bodies = invoke(v24_solar_transits_planets, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $planet = arg(argv, 0);
      return callFn(v24_solar_transits_scanBody, <dynamic>[$window, $western, $planet]);
    },
  ]);
  dynamic $events = invoke(
    invoke($bodies, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $body = arg(argv, 0);
        return (truth((get($body, "status") == "ready")) ? get($body, "events") : <dynamic>[]);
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
  );
  return <String, dynamic>{
    "status": "ready",
    "version": v24_solar_transits_planetaryTransitVersion,
    "engineVersion": v24_solar_transits_engineVersion,
    "bodies": $bodies,
    "events": $events,
  };
  return absent;
}

dynamic v24_solar_transits_buildSolarReturnPositions(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $western = arg(argv, 1);
  if ((!truth($western) || truth(callFn(v24_solar_transits_checkChart, <dynamic>[$western])))) {
    return <dynamic>[];
  }
  dynamic $longitude = callFn(v24_solar_transits_natalLongitude, <dynamic>[$western, "Sun"]);
  if (truth(($longitude == null))) {
    return <dynamic>[];
  }
  dynamic $sun = callFn(v24_solar_transits_makeEphemeris, <dynamic>["Sun"]);
  dynamic $extended = <String, dynamic>{
    "start": (get($window, "start") - (367 * v24_solar_transits_dayMs)),
    "end": plus(get($window, "end"), (367 * v24_solar_transits_dayMs)),
  };
  dynamic $instants = <dynamic>[];
  {
    dynamic $start = get($extended, "start");
    for (
      ;
      truth(relation($start, "<", get($extended, "end")));
      ($start = plus($start, (300 * v24_solar_transits_dayMs)))
    ) {
      dynamic $range = <String, dynamic>{
        "start": $start,
        "end": invoke(mathClass, "min", <dynamic>[
          get($extended, "end"),
          plus($start, (300 * v24_solar_transits_dayMs)),
        ]),
      };
      dynamic $trace = callFn(v24_solar_transits_longitudeTrace, <dynamic>[
        $range,
        v24_solar_transits_dayMs,
        (dynamic self, List argv) {
          dynamic $at = arg(argv, 0);
          return get(callFn($sun, <dynamic>[$at]), "longitude");
        },
        false,
      ]);
      invoke($instants, "push", <dynamic>[
        ...valuesOf(
          invoke(invoke($trace, "hits", <dynamic>[$longitude]), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $hit = arg(argv, 0);
              return get($hit, "at");
            },
          ]),
        ),
      ]);
    }
  }
  dynamic $returns = invoke(
    <dynamic>[
      ...valuesOf(construct(setFn, <dynamic>[$instants])),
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
  return invoke(invoke($returns, "slice", <dynamic>[0, (-1)]), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $at = arg(argv, 0);
      dynamic $index = arg(argv, 1);
      dynamic $start = invoke(mathClass, "max", <dynamic>[get($window, "start"), $at]);
      dynamic $end = invoke(mathClass, "min", <dynamic>[get($window, "end"), get($returns, keyOf(plus($index, 1)))]);
      if (truth(relation($start, ">=", $end))) {
        return <dynamic>[];
      }
      return <dynamic>[
        <String, dynamic>{
          "start": $start,
          "end": $end,
          "returnAt": $at,
          "returnEnd": get($returns, keyOf(plus($index, 1))),
          "natalSunLongitude": $longitude,
          "bodies": invoke(v24_solar_transits_planets, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $planet = arg(argv, 0);
              dynamic $read = callFn(v24_solar_transits_makeEphemeris, <dynamic>[$planet]);
              dynamic $position = callFn($read, <dynamic>[$at]);
              dynamic $speed =
                  (callFn(v24_solar_transits_signedArc, <dynamic>[
                    (get(callFn($read, <dynamic>[plus($at, 600000)]), "longitude") -
                        get(callFn($read, <dynamic>[($at - 600000)]), "longitude")),
                  ]) *
                  72);
              return <String, dynamic>{
                "planet": $planet,
                "longitude": get($position, "longitude"),
                "sign": callFn(v24_solar_transits_signIndex, <dynamic>[get($position, "longitude")]),
                "speed": $speed,
                "direction": (truth(relation($speed, "<", 0)) ? "retrograde" : "direct"),
              };
              return absent;
            },
          ]),
        },
      ];
      return absent;
    },
  ]);
  return absent;
}

dynamic v24_solar_transits_readTransitLongitude(dynamic self, List argv) {
  dynamic $planet = arg(argv, 0);
  dynamic $at = arg(argv, 1);
  return get(callFn(callFn(v24_solar_transits_makeEphemeris, <dynamic>[$planet]), <dynamic>[$at]), "longitude");
  return absent;
}

dynamic v24_solar_transits_readTransitStationTimes(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $planet = arg(argv, 1);
  if ((truth(($planet == "Sun")) || truth(($planet == "Moon")))) {
    return <dynamic>[];
  }
  dynamic $read = callFn(v24_solar_transits_makeEphemeris, <dynamic>[$planet]);
  return invoke(
    get(
      callFn(v24_solar_transits_longitudeTrace, <dynamic>[
        $window,
        callFn(v24_solar_transits_stepFor, <dynamic>[$planet]),
        (dynamic self, List argv) {
          dynamic $at = arg(argv, 0);
          return get(callFn($read, <dynamic>[$at]), "longitude");
        },
        true,
      ]),
      "stations",
    ),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $station = arg(argv, 0);
        return get($station, "at");
      },
    ],
  );
  return absent;
}

dynamic v24_solar_transits_zodiac = <dynamic>["白羊", "金牛", "双子", "巨蟹", "狮子", "处女", "天秤", "天蝎", "射手", "摩羯", "水瓶", "双鱼"];
dynamic v24_solar_transits_westernOrbPolicy = <String, dynamic>{
  "version": "fortune-major-aspect-orbs-v1",
  "byAspect": <String, dynamic>{"0": 6, "60": 4, "90": 5, "120": 5, "180": 6},
  "byTransitBody": <String, dynamic>{"Moon": 4},
  "byTarget": <String, dynamic>{"ASC": 3, "MC": 3, "DSC": 3, "IC": 3},
};
dynamic v24_solar_transits_signIndex = (dynamic self, List argv) {
  dynamic $longitude = arg(argv, 0);
  return invoke(mathClass, "floor", <dynamic>[
    (callFn(v24_solar_transits_normalize, <dynamic>[$longitude]) / 30),
  ]);
};
dynamic v24_solar_transits_natalTargets(dynamic self, List argv) {
  dynamic $candidate = arg(argv, 0);
  dynamic $anglesReliable = arg(argv, 1);
  dynamic $includeOppositeAxes = arg(argv, 2);
  dynamic $valid = (dynamic self, List argv) {
    dynamic $angle = arg(argv, 0);
    return both(
      both(invoke(numberFn, "isFinite", <dynamic>[$angle]), () => relation($angle, ">=", 0)),
      () => relation($angle, "<", 360),
    );
  };
  dynamic $targets = invoke(
    invoke(fallback(get($candidate, "positions"), () => <dynamic>[]), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $item = arg(argv, 0);
        return callFn($valid, <dynamic>[get($item, "longitude")]);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp9 = arg(argv, 0);
        dynamic $planet = get(temp9, "planet");
        dynamic $longitude = get(temp9, "longitude");
        return <String, dynamic>{
          "id": callFn(stringFn, <dynamic>[$planet]),
          "longitude": $longitude,
        };
      },
    ],
  );
  if ((truth($anglesReliable) && truth(callFn($valid, <dynamic>[get($candidate, "ascendant")])))) {
    invoke($targets, "push", <dynamic>[
      <String, dynamic>{"id": "ASC", "longitude": get($candidate, "ascendant")},
    ]);
    if (truth($includeOppositeAxes)) {
      invoke($targets, "push", <dynamic>[
        <String, dynamic>{
          "id": "DSC",
          "longitude": callFn(v24_solar_transits_normalize, <dynamic>[plus(get($candidate, "ascendant"), 180)]),
        },
      ]);
    }
  }
  if ((truth($anglesReliable) && truth(callFn($valid, <dynamic>[get($candidate, "midheaven")])))) {
    invoke($targets, "push", <dynamic>[
      <String, dynamic>{"id": "MC", "longitude": get($candidate, "midheaven")},
    ]);
    if (truth($includeOppositeAxes)) {
      invoke($targets, "push", <dynamic>[
        <String, dynamic>{
          "id": "IC",
          "longitude": callFn(v24_solar_transits_normalize, <dynamic>[plus(get($candidate, "midheaven"), 180)]),
        },
      ]);
    }
  }
  return $targets;
  return absent;
}

dynamic v24_solar_transits_orbAt(dynamic self, List argv) {
  dynamic $read = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  dynamic $at = arg(argv, 2);
  return invoke(mathClass, "abs", <dynamic>[
    callFn(v24_solar_transits_signedArc, <dynamic>[
      (callFn($read, <dynamic>[$at]) - $target),
    ]),
  ]);
  return absent;
}

dynamic v24_solar_transits_readJupiterConjunctionEpisode(dynamic self, List argv) {
  dynamic $episodeStart = arg(argv, 0);
  dynamic $natalLongitude = arg(argv, 1);
  dynamic $orb = arg(argv, 2);
  dynamic $step = callFn(v24_solar_transits_stepFor, <dynamic>["Jupiter"]);
  dynamic $jupiter = callFn(v24_solar_transits_makeEphemeris, <dynamic>["Jupiter"]);
  dynamic $trace = callFn(v24_solar_transits_longitudeTrace, <dynamic>[
    <String, dynamic>{"start": ($episodeStart - $step), "end": plus($episodeStart, (366 * v24_solar_transits_dayMs))},
    $step,
    (dynamic self, List argv) {
      dynamic $at = arg(argv, 0);
      return get(callFn($jupiter, <dynamic>[$at]), "longitude");
    },
    true,
  ]);
  dynamic $edges = invoke(
    invoke(
      <dynamic>[(-1), 1],
      "flatMap",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $side = arg(argv, 0);
          return invoke(
            invoke($trace, "hits", <dynamic>[
              callFn(v24_solar_transits_normalize, <dynamic>[plus($natalLongitude, ($side * $orb))]),
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $hit = arg(argv, 0);
                return <String, dynamic>{
                  ...fields($hit),
                  "exiting": ($side == (truth((get($hit, "direction") == "direct")) ? 1 : (-1))),
                };
              },
            ],
          );
        },
      ],
    ),
    "sort",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $a = arg(argv, 0);
        dynamic $b = arg(argv, 1);
        return (get($a, "at") - get($b, "at"));
      },
    ],
  );
  dynamic $ingress = invoke($edges, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        (!truth(get($row, "exiting"))),
        () => relation(
          invoke(mathClass, "abs", <dynamic>[(get($row, "at") - $episodeStart)]),
          "<=",
          get(v24_solar_transits_westernSearchPolicy, "stationToleranceMs"),
        ),
      );
    },
  ]);
  dynamic $egress = both(
    $ingress,
    () => invoke($edges, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(relation(get($row, "at"), ">", get($ingress, "at")), () => get($row, "exiting"));
      },
    ]),
  );
  if ((!truth($ingress) || !truth($egress))) {
    return absent;
  }
  return <String, dynamic>{
    "start": get($ingress, "at"),
    "end": get($egress, "at"),
    "exact": invoke(invoke($trace, "hits", <dynamic>[$natalLongitude]), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          relation(get($ingress, "at"), "<=", get($row, "at")),
          () => relation(get($row, "at"), "<", get($egress, "at")),
        );
      },
    ]),
    "stations": invoke(
      invoke(get($trace, "stations"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both(
            relation(get($ingress, "at"), "<=", get($row, "at")),
            () => relation(get($row, "at"), "<", get($egress, "at")),
          );
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return <String, dynamic>{
            "at": get($row, "at"),
            "longitude": invoke($trace, "read", <dynamic>[get($row, "at")]),
            "directionAfter": (truth(relation(get($row, "direction"), ">", 0)) ? "direct" : "retrograde"),
          };
        },
      ],
    ),
  };
  return absent;
}

dynamic v24_solar_transits_aspectMotion(dynamic self, List argv) {
  dynamic $read = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  dynamic $at = arg(argv, 2);
  dynamic $orb = arg(argv, 3);
  dynamic $after = callFn(v24_solar_transits_orbAt, <dynamic>[$read, $target, plus($at, 600000)]);
  dynamic $before = callFn(v24_solar_transits_orbAt, <dynamic>[$read, $target, ($at - 600000)]);
  dynamic $orbSpeedDegPerDay = (($after - $before) * 72);
  dynamic $state = (truth(relation($orb, "<", 1e-7))
      ? "exact"
      : (truth(relation(invoke(mathClass, "abs", <dynamic>[$orbSpeedDegPerDay]), "<", 1e-7))
            ? "stationary"
            : (truth(relation($orbSpeedDegPerDay, "<", 0)) ? "applying" : "separating")));
  return <String, dynamic>{
    "orbSpeedDegPerDay": $orbSpeedDegPerDay,
    "state": $state,
    "applying": ($state == "applying"),
    "separating": ($state == "separating"),
  };
  return absent;
}

dynamic v24_solar_transits_findEarlierOrbEntry(dynamic self, List argv) {
  dynamic $trace = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  dynamic $orb = arg(argv, 2);
  dynamic $start = arg(argv, 3);
  final temp10 = $trace;
  dynamic $read = get(temp10, "read");
  dynamic $step = get(temp10, "step");
  dynamic $inside = $start;
  dynamic $earliest =
      ($start -
      ((get(v24_solar_transits_westernSearchPolicy, "maxEpisodeLookbackYears") * 366) * v24_solar_transits_dayMs));
  {
    dynamic $at = (invoke(mathClass, "floor", <dynamic>[(($start - 1) / $step)]) * $step);
    for (; truth(relation($at, ">=", $earliest)); ($at = ($at - $step))) {
      if (truth(relation(callFn(v24_solar_transits_orbAt, <dynamic>[$read, $target, $at]), "<=", $orb))) {
        ($inside = $at);
        continue;
      }
      dynamic $outside = $at;
      while (truth(relation(($inside - $outside), ">", 1))) {
        dynamic $middle = invoke(mathClass, "floor", <dynamic>[(plus($inside, $outside) / 2)]);
        if (truth(relation(callFn(v24_solar_transits_orbAt, <dynamic>[$read, $target, $middle]), "<=", $orb))) {
          ($inside = $middle);
        } else {
          ($outside = $middle);
        }
      }
      return $inside;
    }
  }
  return absent;
}

dynamic v24_solar_transits_contactSeries(dynamic self, List argv) {
  dynamic $trace = arg(argv, 0);
  dynamic $longitude = arg(argv, 1);
  dynamic $window = arg(argv, 2);
  dynamic $allowed = arg(argv, 3);
  dynamic $trackEpisode = defaultValue(arg(argv, 4), () => false);
  return invoke(
    invoke(callFn(v24_solar_transits_aspectTargets, <dynamic>[$longitude]), "map", <dynamic>[
      (dynamic self, List argv) {
        final temp11 = arg(argv, 0);
        dynamic $target = get(temp11, "target");
        dynamic $offset = get(temp11, "offset");
        dynamic $angle = get(temp11, "angle");
        dynamic $label = get(temp11, "label");
        dynamic $allowedOrb = callFn($allowed, <dynamic>[$angle]);
        dynamic $exact = invoke(invoke($trace, "hits", <dynamic>[$target]), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $hit = arg(argv, 0);
            return <String, dynamic>{
              ...fields($hit),
              "transitLongitude": invoke($trace, "read", <dynamic>[get($hit, "at")]),
              "orb": callFn(v24_solar_transits_orbAt, <dynamic>[get($trace, "read"), $target, get($hit, "at")]),
            };
          },
        ]);
        dynamic $edges = <dynamic>[
          ...valuesOf(
            invoke($trace, "hits", <dynamic>[
              callFn(v24_solar_transits_normalize, <dynamic>[($target - $allowedOrb)]),
            ]),
          ),
          ...valuesOf(
            invoke($trace, "hits", <dynamic>[
              callFn(v24_solar_transits_normalize, <dynamic>[plus($target, $allowedOrb)]),
            ]),
          ),
        ];
        dynamic $cuts = invoke(
          <dynamic>[
            ...valuesOf(
              construct(setFn, <dynamic>[
                <dynamic>[
                  get($window, "start"),
                  get($window, "end"),
                  ...valuesOf(
                    invoke($edges, "map", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $item = arg(argv, 0);
                        return get($item, "at");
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
        dynamic $orbWindows = invoke(invoke($cuts, "slice", <dynamic>[1]), "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $end = arg(argv, 0);
            dynamic $index = arg(argv, 1);
            dynamic $start = get($cuts, keyOf($index));
            dynamic $sampleAt = plus($start, invoke(mathClass, "floor", <dynamic>[(($end - $start) / 2)]));
            dynamic $orb = callFn(v24_solar_transits_orbAt, <dynamic>[get($trace, "read"), $target, $sampleAt]);
            if (truth(relation($orb, ">", $allowedOrb))) {
              return <dynamic>[];
            }
            dynamic $enters = invoke($edges, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $item = arg(argv, 0);
                return (get($item, "at") == $start);
              },
            ]);
            dynamic $episodeStart = (truth($enters)
                ? $start
                : (truth($trackEpisode)
                      ? callFn(v24_solar_transits_findEarlierOrbEntry, <dynamic>[$trace, $target, $allowedOrb, $start])
                      : absent));
            dynamic $earlierPasses = ((truth(($episodeStart != absent)) && truth(relation($episodeStart, "<", $start)))
                ? get(
                    invoke(
                      callFn(v24_solar_transits_longitudeTrace, <dynamic>[
                        <String, dynamic>{"start": $episodeStart, "end": $start},
                        get($trace, "step"),
                        get($trace, "read"),
                        get($trace, "detectStations"),
                      ]),
                      "hits",
                      <dynamic>[$target],
                    ),
                    "length",
                  )
                : 0);
            dynamic $sampleDirection = callFn(v24_solar_transits_signedArc, <dynamic>[
              (invoke($trace, "read", <dynamic>[plus($sampleAt, 600000)]) -
                  invoke($trace, "read", <dynamic>[($sampleAt - 600000)])),
            ]);
            return <dynamic>[
              <String, dynamic>{
                "start": $start,
                "end": $end,
                "enters": $enters,
                "episodeStart": $episodeStart,
                "earlierPasses": $earlierPasses,
                "exits": ($end != get($window, "end")),
                "sampleAt": $sampleAt,
                "orb": $orb,
                "transitLongitude": invoke($trace, "read", <dynamic>[$sampleAt]),
                "transitMotion": (truth(relation($sampleDirection, "<", 0))
                    ? "retrograde"
                    : (truth(relation($sampleDirection, ">", 0)) ? "direct" : "stationary")),
                ...fields(
                  callFn(v24_solar_transits_aspectMotion, <dynamic>[get($trace, "read"), $target, $sampleAt, $orb]),
                ),
                "exact": invoke(
                  invoke($exact, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $item = arg(argv, 0);
                      return both(
                        relation(get($item, "at"), ">=", $start),
                        () => relation(get($item, "at"), "<", $end),
                      );
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $item = arg(argv, 0);
                      return get($item, "at");
                    },
                  ],
                ),
              },
            ];
            return absent;
          },
        ]);
        return <String, dynamic>{
          "angle": $angle,
          "label": $label,
          "offset": $offset,
          "target": $target,
          "allowedOrb": $allowedOrb,
          "exact": $exact,
          "orbWindows": $orbWindows,
        };
        return absent;
      },
    ]),
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $item = arg(argv, 0);
        return either(get(get($item, "orbWindows"), "length"), () => get(get($item, "exact"), "length"));
      },
    ],
  );
  return absent;
}

dynamic v24_solar_transits_activeAspects(dynamic self, List argv) {
  dynamic $read = arg(argv, 0);
  dynamic $longitude = arg(argv, 1);
  dynamic $at = arg(argv, 2);
  dynamic $allowed = arg(argv, 3);
  dynamic $longitudeNow = callFn($read, <dynamic>[$at]);
  return invoke(callFn(v24_solar_transits_aspectTargets, <dynamic>[$longitude]), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp12 = arg(argv, 0);
      dynamic $angle = get(temp12, "angle");
      dynamic $label = get(temp12, "label");
      dynamic $offset = get(temp12, "offset");
      dynamic $target = get(temp12, "target");
      dynamic $orb = invoke(mathClass, "abs", <dynamic>[
        callFn(v24_solar_transits_signedArc, <dynamic>[($longitudeNow - $target)]),
      ]);
      dynamic $allowedOrb = callFn($allowed, <dynamic>[$angle]);
      if (truth(relation($orb, ">", $allowedOrb))) {
        return <dynamic>[];
      }
      return <dynamic>[
        <String, dynamic>{
          "angle": $angle,
          "label": $label,
          "offset": $offset,
          "orb": $orb,
          "allowedOrb": $allowedOrb,
          ...fields(callFn(v24_solar_transits_aspectMotion, <dynamic>[$read, $target, $at, $orb])),
        },
      ];
      return absent;
    },
  ]);
  return absent;
}

dynamic v24_solar_transits_buildWesternCalculation(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $at = arg(argv, 1);
  dynamic $western = arg(argv, 2);
  dynamic $candidateId = arg(argv, 3);
  dynamic $options = defaultValue(arg(argv, 4), () => <String, dynamic>{});
  callFn(v24_solar_transits_validateWindow, <dynamic>[$window]);
  if (!(truth(relation(get($window, "start"), "<=", $at)) && truth(relation($at, "<", get($window, "end"))))) {
    throw construct(errorFn, <dynamic>["Reference instant outside transit window"]);
  }
  dynamic $natalStatus = fallback(callFn(v24_solar_transits_checkChart, <dynamic>[$western]), () => "ready");
  dynamic $natal = ((truth(($natalStatus == "ready")) && truth($western)) ? get($western, "rawResult") : <dynamic>[]);
  dynamic $orbPolicy = fallback(get($options, "orbs"), () => v24_solar_transits_westernOrbPolicy);
  dynamic $allowed = (dynamic self, List argv) {
    dynamic $planet = arg(argv, 0);
    dynamic $target = arg(argv, 1);
    return (dynamic self, List argv) {
      dynamic $angle = arg(argv, 0);
      dynamic $value = invoke(mathClass, "min", <dynamic>[
        get(get($orbPolicy, "byAspect"), keyOf($angle)),
        fallback(get(get($orbPolicy, "byTransitBody"), keyOf($planet)), () => double.infinity),
        fallback(get(get($orbPolicy, "byTarget"), keyOf($target)), () => double.infinity),
      ]);
      if (((!truth(invoke(numberFn, "isFinite", <dynamic>[$value])) || truth(relation($value, "<=", 0))) ||
          truth(relation($value, ">", 15)))) {
        throw construct(errorFn, <dynamic>["Invalid aspect orb configuration"]);
      }
      return $value;
      return absent;
    };
  };
  if ((truth(($candidateId != absent)) &&
      (!truth(invoke(numberFn, "isInteger", <dynamic>[$candidateId])) || !truth(get($natal, keyOf($candidateId)))))) {
    throw construct(errorFn, <dynamic>["Invalid Western natal candidate"]);
  }
  dynamic $ephemeris = invoke(v24_solar_transits_planets, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $planet = arg(argv, 0);
      return <String, dynamic>{
        "planet": $planet,
        "read": callFn(v24_solar_transits_makeEphemeris, <dynamic>[$planet]),
      };
    },
  ]);
  dynamic $sky = invoke($ephemeris, "map", <dynamic>[
    (dynamic self, List argv) {
      final temp13 = arg(argv, 0);
      dynamic $planet = get(temp13, "planet");
      dynamic $read = get(temp13, "read");
      dynamic $position = callFn($read, <dynamic>[$at]);
      dynamic $sign = callFn(v24_solar_transits_signIndex, <dynamic>[get($position, "longitude")]);
      dynamic $speed =
          (callFn(v24_solar_transits_signedArc, <dynamic>[
            (get(callFn($read, <dynamic>[plus($at, 600000)]), "longitude") -
                get(callFn($read, <dynamic>[($at - 600000)]), "longitude")),
          ]) *
          72);
      return <String, dynamic>{
        "planet": $planet,
        ...fields($position),
        "sign": $sign,
        "signName": get(v24_solar_transits_zodiac, keyOf($sign)),
        "signDegree": remainder(get($position, "longitude"), 30),
        "longitudeSpeedDegPerDay": $speed,
        "direction": (truth(relation(invoke(mathClass, "abs", <dynamic>[$speed]), "<", 1e-7))
            ? "stationary"
            : (truth(relation($speed, "<", 0)) ? "retrograde" : "direct")),
      };
      return absent;
    },
  ]);
  dynamic $absolute = invoke($ephemeris, "map", <dynamic>[
    (dynamic self, List argv) {
      final temp14 = arg(argv, 0);
      dynamic $planet = get(temp14, "planet");
      dynamic $read = get(temp14, "read");
      dynamic $trace = callFn(v24_solar_transits_longitudeTrace, <dynamic>[
        $window,
        callFn(v24_solar_transits_stepFor, <dynamic>[$planet]),
        (dynamic self, List argv) {
          dynamic $time = arg(argv, 0);
          return get(callFn($read, <dynamic>[$time]), "longitude");
        },
        both(($planet != "Sun"), () => ($planet != "Moon")),
      ]);
      dynamic $ingresses = invoke(
        invoke(v24_solar_transits_zodiac, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $_ = arg(argv, 0);
            dynamic $sign = arg(argv, 1);
            return invoke(invoke($trace, "hits", <dynamic>[($sign * 30)]), "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $item = arg(argv, 0);
                return <String, dynamic>{
                  ...fields($item),
                  "sign": (truth((get($item, "direction") == "direct")) ? $sign : remainder(plus($sign, 11), 12)),
                };
              },
            ]);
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
      );
      dynamic $stations = invoke(get($trace, "stations"), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $item = arg(argv, 0);
          return <String, dynamic>{
            "at": get($item, "at"),
            "longitude": invoke($trace, "read", <dynamic>[get($item, "at")]),
            "directionAfter": (truth(relation(get($item, "direction"), ">", 0)) ? "direct" : "retrograde"),
          };
        },
      ]);
      return <String, dynamic>{"planet": $planet, "trace": $trace, "ingresses": $ingresses, "stations": $stations};
      return absent;
    },
  ]);
  dynamic $anglesReliable = fallback(get($options, "anglesReliable"), () => (get($natal, "length") == 1));
  dynamic $allTargets = invoke($natal, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $candidate = arg(argv, 0);
      return callFn(v24_solar_transits_natalTargets, <dynamic>[
        $candidate,
        $anglesReliable,
        fallback(get($options, "includeOppositeAxes"), () => true),
      ]);
    },
  ]);
  dynamic $selectedTargets = (truth(($candidateId == absent))
      ? fallback(
          maybeInvoke(get($allTargets, keyOf(0)), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $target = arg(argv, 0);
              return invoke($allTargets, "every", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $items = arg(argv, 0);
                  return invoke($items, "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $item = arg(argv, 0);
                      return both(
                        (get($item, "id") == get($target, "id")),
                        () => (get($item, "longitude") == get($target, "longitude")),
                      );
                    },
                  ]);
                },
              ]);
            },
          ]),
          () => <dynamic>[],
        )
      : fallback(get($allTargets, keyOf($candidateId)), () => <dynamic>[]));
  dynamic $birthDates = invoke(
    (truth(($candidateId == absent)) ? $natal : <dynamic>[get($natal, keyOf($candidateId))]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $chart = arg(argv, 0);
        return invoke(mathClass, "round", <dynamic>[
          ((get($chart, "julianDay") - 2440587.5) * v24_solar_transits_dayMs),
        ]);
      },
    ],
  );
  dynamic $birthAt =
      ((truth(get($birthDates, "length")) &&
          truth(invoke($birthDates, "every", <dynamic>[get(numberFn, "isSafeInteger")])))
      ? invoke(mathClass, "max", <dynamic>[...valuesOf($birthDates)])
      : absent);
  dynamic $natalContacts = invoke($absolute, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp15 = arg(argv, 0);
      dynamic $planet = get(temp15, "planet");
      dynamic $trace = get(temp15, "trace");
      dynamic $retrogradeLoop =
          ((truth(($birthAt != absent)) &&
              truth(invoke(v24_solar_transits_slowTransitBodies, "has", <dynamic>[$planet])))
          ? callFn(v24_solar_transits_createRetrogradeLoopLookup, <dynamic>[$window, get($trace, "read"), $birthAt])
          : absent);
      return invoke($selectedTargets, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $target = arg(argv, 0);
          dynamic $aspects = invoke(
            callFn(v24_solar_transits_contactSeries, <dynamic>[
              $trace,
              get($target, "longitude"),
              $window,
              callFn($allowed, <dynamic>[$planet, get($target, "id")]),
              true,
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $aspect = arg(argv, 0);
                return <String, dynamic>{
                  ...fields($aspect),
                  "exact": invoke(get($aspect, "exact"), "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $pass = arg(argv, 0);
                      return <String, dynamic>{
                        ...fields($pass),
                        ...fields(maybeCall($retrogradeLoop, <dynamic>[get($aspect, "target"), $pass])),
                      };
                    },
                  ]),
                };
              },
            ],
          );
          return (truth(get($aspects, "length"))
              ? <dynamic>[
                  <String, dynamic>{
                    "planet": $planet,
                    "target": get($target, "id"),
                    "natalLongitude": get($target, "longitude"),
                    "aspects": $aspects,
                  },
                ]
              : <dynamic>[]);
          return absent;
        },
      ]);
      return absent;
    },
  ]);
  dynamic $skyAspects = invoke($ephemeris, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $first = arg(argv, 0);
      dynamic $index = arg(argv, 1);
      return invoke(invoke($ephemeris, "slice", <dynamic>[plus($index, 1)]), "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $second = arg(argv, 0);
          dynamic $difference = (dynamic self, List argv) {
            dynamic $time = arg(argv, 0);
            return callFn(v24_solar_transits_normalize, <dynamic>[
              (get(invoke($first, "read", <dynamic>[$time]), "longitude") -
                  get(invoke($second, "read", <dynamic>[$time]), "longitude")),
            ]);
          };
          dynamic $trace = callFn(v24_solar_transits_longitudeTrace, <dynamic>[
            $window,
            (v24_solar_transits_dayMs / 4),
            $difference,
            true,
          ]);
          dynamic $aspects = callFn(v24_solar_transits_contactSeries, <dynamic>[
            $trace,
            0,
            $window,
            callFn($allowed, <dynamic>[get($first, "planet"), get($second, "planet")]),
          ]);
          dynamic $active = callFn(v24_solar_transits_activeAspects, <dynamic>[
            $difference,
            0,
            $at,
            callFn($allowed, <dynamic>[get($first, "planet"), get($second, "planet")]),
          ]);
          return ((truth(get($aspects, "length")) || truth(get($active, "length")))
              ? <dynamic>[
                  <String, dynamic>{
                    "first": get($first, "planet"),
                    "second": get($second, "planet"),
                    "aspects": $aspects,
                    "active": $active,
                  },
                ]
              : <dynamic>[]);
          return absent;
        },
      ]);
    },
  ]);
  dynamic $elongation = (dynamic self, List argv) {
    dynamic $time = arg(argv, 0);
    return callFn(v3_astronomy_MoonPhase, <dynamic>[
      construct(dateFn, <dynamic>[$time]),
    ]);
  };
  dynamic $phaseTrace = callFn(v24_solar_transits_longitudeTrace, <dynamic>[
    $window,
    (v24_solar_transits_dayMs / 4),
    $elongation,
    false,
  ]);
  dynamic $moonPhases = invoke(
    invoke(
      <dynamic>[0, 90, 180, 270],
      "flatMap",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $angle = arg(argv, 0);
          dynamic $index = arg(argv, 1);
          return invoke(invoke($phaseTrace, "hits", <dynamic>[$angle]), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $item = arg(argv, 0);
              return <String, dynamic>{
                "at": get($item, "at"),
                "angle": $angle,
                "name": get(<dynamic>["朔", "上弦", "望", "下弦"], keyOf($index)),
              };
            },
          ]);
        },
      ],
    ),
    "sort",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $a = arg(argv, 0);
        dynamic $b = arg(argv, 1);
        return (get($a, "at") - get($b, "at"));
      },
    ],
  );
  dynamic $candidates = invoke($natal, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $raw = arg(argv, 0);
      dynamic $index = arg(argv, 1);
      dynamic $ascendant = maybeGet(
        invoke(get($allTargets, keyOf($index)), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $target = arg(argv, 0);
            return (get($target, "id") == "ASC");
          },
        ]),
        "longitude",
      );
      dynamic $houseAt = (dynamic self, List argv) {
        dynamic $sign = arg(argv, 0);
        return (truth(($ascendant == absent))
            ? null
            : plus(remainder(plus(($sign - callFn(v24_solar_transits_signIndex, <dynamic>[$ascendant])), 12), 12), 1));
      };
      return <String, dynamic>{
        "candidateId": $index,
        "natal": $raw,
        "targets": get($allTargets, keyOf($index)),
        "transits": invoke($absolute, "map", <dynamic>[
          (dynamic self, List argv) {
            final temp16 = arg(argv, 0);
            dynamic $planet = get(temp16, "planet");
            dynamic $trace = get(temp16, "trace");
            dynamic $ingresses = get(temp16, "ingresses");
            return <String, dynamic>{
              "planet": $planet,
              "house": callFn($houseAt, <dynamic>[
                callFn(v24_solar_transits_signIndex, <dynamic>[
                  invoke($trace, "read", <dynamic>[$at]),
                ]),
              ]),
              "houseAtStart": callFn($houseAt, <dynamic>[
                callFn(v24_solar_transits_signIndex, <dynamic>[
                  invoke($trace, "read", <dynamic>[get($window, "start")]),
                ]),
              ]),
              "houseIngresses": (truth(($ascendant == absent))
                  ? <dynamic>[]
                  : invoke($ingresses, "map", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $item = arg(argv, 0);
                        return <String, dynamic>{
                          ...fields($item),
                          "house": callFn($houseAt, <dynamic>[get($item, "sign")]),
                        };
                      },
                    ])),
              "aspects": invoke(get($allTargets, keyOf($index)), "flatMap", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $target = arg(argv, 0);
                  return invoke(
                    callFn(v24_solar_transits_activeAspects, <dynamic>[
                      get($trace, "read"),
                      get($target, "longitude"),
                      $at,
                      callFn($allowed, <dynamic>[$planet, get($target, "id")]),
                    ]),
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $aspect = arg(argv, 0);
                        return <String, dynamic>{
                          ...fields($aspect),
                          "target": get($target, "id"),
                          "natalLongitude": get($target, "longitude"),
                        };
                      },
                    ],
                  );
                },
              ]),
            };
          },
        ]),
      };
      return absent;
    },
  ]);
  return <String, dynamic>{
    "version": "fortune-western-calculation-v2",
    "engineVersion": v24_solar_transits_engineVersion,
    "window": $window,
    "at": $at,
    "orbPolicy": $orbPolicy,
    "natalStatus": $natalStatus,
    "anglesReliable": $anglesReliable,
    "natalRules": (truth(get($natal, "length")) ? maybeGet($western, "rulesetVersion") : absent),
    "scenario": (truth(($candidateId == absent)) ? "stable-targets" : "selected-candidate"),
    "candidateId": $candidateId,
    "timelineTargets": $selectedTargets,
    "candidates": $candidates,
    "sky": $sky,
    "motion": invoke($absolute, "map", <dynamic>[
      (dynamic self, List argv) {
        final temp17 = arg(argv, 0);
        dynamic $planet = get(temp17, "planet");
        dynamic $ingresses = get(temp17, "ingresses");
        dynamic $stations = get(temp17, "stations");
        return <String, dynamic>{"planet": $planet, "ingresses": $ingresses, "stations": $stations};
      },
    ]),
    "natalContacts": $natalContacts,
    "skyAspects": $skyAspects,
    "moon": <String, dynamic>{
      "elongation": callFn($elongation, <dynamic>[$at]),
      "phases": $moonPhases,
    },
  };
  return absent;
}
