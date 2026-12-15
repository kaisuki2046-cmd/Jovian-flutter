// GENERATED from src/features/fortune/control/western-progressions.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v26_western_progressions_day = 86400000;
dynamic v26_western_progressions_bodies = invoke(objectClass, "keys", <dynamic>[v24_solar_transits_planetLabels]);
dynamic v26_western_progressions_progressionPolicy = <String, dynamic>{
  "version": "secondary-utc-calendar-month-v1",
  "kind": "secondary",
  "zodiac": "tropical",
  "timeKey": "one-ephemeris-day-per-year; calendar-month=two-hours; interpolate-within-UTC-month",
  "coordinateFrame": "geocentric apparent ecliptic of date; declination in fixed natal true equator",
  "longitudeOrb": 1,
  "parallelOrb": 0.25,
  "sampleDays": 2,
  "rootToleranceMs": 1000,
  "natalLongitudeTolerance": 0.02,
  "natalClockToleranceMs": 1000,
  "leapDayPolicy": "clamp-original-birth-day-to-last-day-of-target-month",
};
dynamic v26_western_progressions_progressedAspects = <dynamic>[
  <String, dynamic>{"type": "conjunction", "angle": 0},
  <String, dynamic>{"type": "semisextile", "angle": 30},
  <String, dynamic>{"type": "semisquare", "angle": 45},
  <String, dynamic>{"type": "sextile", "angle": 60},
  <String, dynamic>{"type": "square", "angle": 90},
  <String, dynamic>{"type": "trine", "angle": 120},
  <String, dynamic>{"type": "sesquiquadrate", "angle": 135},
  <String, dynamic>{"type": "quincunx", "angle": 150},
  <String, dynamic>{"type": "opposition", "angle": 180},
];
dynamic v26_western_progressions_normalize = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return remainder(plus(remainder($value, 360), 360), 360);
};
dynamic v26_western_progressions_arc = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return (callFn(v26_western_progressions_normalize, <dynamic>[plus($value, 180)]) - 180);
};
dynamic v26_western_progressions_monthAnchor(dynamic self, List argv) {
  dynamic $birth = arg(argv, 0);
  dynamic $months = arg(argv, 1);
  dynamic $index = plus(
    plus((invoke($birth, "getUTCFullYear", <dynamic>[]) * 12), invoke($birth, "getUTCMonth", <dynamic>[])),
    $months,
  );
  dynamic $year = invoke(mathClass, "floor", <dynamic>[($index / 12)]);
  dynamic $month = remainder($index, 12);
  dynamic $lastDay = invoke(
    construct(dateFn, <dynamic>[
      invoke(dateFn, "UTC", <dynamic>[$year, plus($month, 1), 0]),
    ]),
    "getUTCDate",
    <dynamic>[],
  );
  return invoke(dateFn, "UTC", <dynamic>[
    $year,
    $month,
    invoke(mathClass, "min", <dynamic>[invoke($birth, "getUTCDate", <dynamic>[]), $lastDay]),
    invoke($birth, "getUTCHours", <dynamic>[]),
    invoke($birth, "getUTCMinutes", <dynamic>[]),
    invoke($birth, "getUTCSeconds", <dynamic>[]),
    invoke($birth, "getUTCMilliseconds", <dynamic>[]),
  ]);
  return absent;
}

dynamic v26_western_progressions_progressionEpoch(dynamic self, List argv) {
  dynamic $birthAt = arg(argv, 0);
  dynamic $realAt = arg(argv, 1);
  if (((!truth(
            invoke(numberFn, "isFinite", <dynamic>[
              invoke(construct(dateFn, <dynamic>[$birthAt]), "getTime", <dynamic>[]),
            ]),
          ) ||
          !truth(
            invoke(numberFn, "isFinite", <dynamic>[
              invoke(construct(dateFn, <dynamic>[$realAt]), "getTime", <dynamic>[]),
            ]),
          )) ||
      truth(relation($realAt, "<", $birthAt)))) {
    throw construct(errorFn, <dynamic>["Invalid progression time"]);
  }
  dynamic $birth = construct(dateFn, <dynamic>[$birthAt]);
  dynamic $date = construct(dateFn, <dynamic>[$realAt]);
  dynamic $months =
      (plus(
        ((invoke($date, "getUTCFullYear", <dynamic>[]) - invoke($birth, "getUTCFullYear", <dynamic>[])) * 12),
        invoke($date, "getUTCMonth", <dynamic>[]),
      ) -
      invoke($birth, "getUTCMonth", <dynamic>[]));
  if (truth(relation(callFn(v26_western_progressions_monthAnchor, <dynamic>[$birth, $months]), ">", $realAt))) {
    ($months--);
  }
  dynamic $start = callFn(v26_western_progressions_monthAnchor, <dynamic>[$birth, $months]);
  dynamic $end = callFn(v26_western_progressions_monthAnchor, <dynamic>[$birth, plus($months, 1)]);
  return plus($birthAt, ((plus($months, (($realAt - $start) / ($end - $start))) * v26_western_progressions_day) / 12));
  return absent;
}

dynamic v26_western_progressions_progressionRealTime(dynamic self, List argv) {
  dynamic $birthAt = arg(argv, 0);
  dynamic $ephemerisAt = arg(argv, 1);
  if (((!truth(invoke(numberFn, "isFinite", <dynamic>[$birthAt])) ||
          !truth(invoke(numberFn, "isFinite", <dynamic>[$ephemerisAt]))) ||
      truth(relation($ephemerisAt, "<", $birthAt)))) {
    throw construct(errorFn, <dynamic>["Invalid progression epoch"]);
  }
  dynamic $months = ((($ephemerisAt - $birthAt) * 12) / v26_western_progressions_day);
  dynamic $whole = invoke(mathClass, "floor", <dynamic>[$months]);
  dynamic $birth = construct(dateFn, <dynamic>[$birthAt]);
  dynamic $start = callFn(v26_western_progressions_monthAnchor, <dynamic>[$birth, $whole]);
  dynamic $end = callFn(v26_western_progressions_monthAnchor, <dynamic>[$birth, plus($whole, 1)]);
  return plus($start, (($months - $whole) * ($end - $start)));
  return absent;
}

dynamic v26_western_progressions_readProgressionPosition(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $ephemerisAt = arg(argv, 1);
  dynamic $birthAt = arg(argv, 2);
  dynamic $date = construct(dateFn, <dynamic>[$ephemerisAt]);
  dynamic $vector = callFn(v3_astronomy_GeoVector, <dynamic>[get(v3_astronomy_Body, keyOf($body)), $date, true]);
  dynamic $longitude = (truth(($body == "Sun"))
      ? get(callFn(v3_astronomy_SunPosition, <dynamic>[$date]), "elon")
      : get(callFn(v3_astronomy_Ecliptic, <dynamic>[$vector]), "elon"));
  dynamic $declination = get(
    callFn(v3_astronomy_EquatorFromVector, <dynamic>[
      callFn(v3_astronomy_RotateVector, <dynamic>[
        callFn(v3_astronomy_Rotation_EQJ_EQD, <dynamic>[
          construct(dateFn, <dynamic>[$birthAt]),
        ]),
        $vector,
      ]),
    ]),
    "dec",
  );
  return <String, dynamic>{"longitude": $longitude, "declination": $declination};
  return absent;
}

dynamic v26_western_progressions_readProgressionBirth(dynamic self, List argv) {
  dynamic $chart = arg(argv, 0);
  dynamic $western = maybeGet($chart, "western");
  if (!truth(maybeGet(maybeGet($western, "rawResult"), "length"))) {
    return <String, dynamic>{"status": "missing"};
  }
  if (((truth((get($western, "engineName") != "astronomy-engine")) ||
          truth((get($western, "engineVersion") != "2.1.19"))) ||
      truth((get($western, "rulesetVersion") != "tropical-whole-sign-v1")))) {
    return <String, dynamic>{"status": "unsupported"};
  }
  if ((!truth(maybeGet($chart, "timeKnown")) || truth((get(get($western, "rawResult"), "length") != 1)))) {
    return <String, dynamic>{"status": "uncertain"};
  }
  dynamic $natal = get(get($western, "rawResult"), keyOf(0));
  dynamic $jdAt = (truth(invoke(numberFn, "isFinite", <dynamic>[get($natal, "julianDay")]))
      ? invoke(mathClass, "round", <dynamic>[((get($natal, "julianDay") - 2440587.5) * v26_western_progressions_day)])
      : absent);
  dynamic $bazi = get($chart, "bazi");
  dynamic $compatibleClock = both(
    both((maybeGet($bazi, "engineName") == "lunar-javascript"), () => (get($bazi, "engineVersion") == "1.7.8")),
    () => (get($bazi, "rulesetVersion") == "utc8-jie-local-civil-late-zi-next-v1"),
  );
  dynamic $clocks = invoke(
    invoke((truth($compatibleClock) ? get($bazi, "rawResult") : <dynamic>[]), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "utc");
      },
    ]),
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $value = arg(argv, 0);
        return (kindOf($value) == "string");
      },
    ],
  );
  dynamic $utcTimes = invoke($clocks, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $value = arg(argv, 0);
      return invoke(dateFn, "parse", <dynamic>[$value]);
    },
  ]);
  if ((truth(
        invoke($utcTimes, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $value = arg(argv, 0);
            return (!truth(invoke(numberFn, "isFinite", <dynamic>[$value])));
          },
        ]),
      ) ||
      truth(
        invoke($utcTimes, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $value = arg(argv, 0);
            return relation(
              invoke(mathClass, "abs", <dynamic>[($value - get($utcTimes, keyOf(0)))]),
              ">",
              get(v26_western_progressions_progressionPolicy, "natalClockToleranceMs"),
            );
          },
        ]),
      ))) {
    return <String, dynamic>{"status": "inconsistent_clock"};
  }
  dynamic $birthAt = fallback($jdAt, () => get($utcTimes, keyOf(0)));
  if (!truth(invoke(numberFn, "isFinite", <dynamic>[$birthAt]))) {
    return <String, dynamic>{"status": "missing_clock"};
  }
  if ((truth(($jdAt != absent)) &&
      truth(
        invoke($utcTimes, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $value = arg(argv, 0);
            return relation(
              invoke(mathClass, "abs", <dynamic>[($value - $jdAt)]),
              ">",
              get(v26_western_progressions_progressionPolicy, "natalClockToleranceMs"),
            );
          },
        ]),
      ))) {
    return <String, dynamic>{"status": "inconsistent_clock"};
  }
  try {
    if ((!truth(get(get($natal, "positions"), "length")) ||
        truth(
          invoke(get($natal, "positions"), "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $position = arg(argv, 0);
              return either(
                either(
                  (!truth(invoke(v26_western_progressions_bodies, "includes", <dynamic>[get($position, "planet")]))),
                  () => (!truth(invoke(numberFn, "isFinite", <dynamic>[get($position, "longitude")]))),
                ),
                () => relation(
                  invoke(mathClass, "abs", <dynamic>[
                    callFn(v26_western_progressions_arc, <dynamic>[
                      (get(
                            callFn(v26_western_progressions_readProgressionPosition, <dynamic>[
                              get($position, "planet"),
                              $birthAt,
                              $birthAt,
                            ]),
                            "longitude",
                          ) -
                          get($position, "longitude")),
                    ]),
                  ]),
                  ">",
                  get(v26_western_progressions_progressionPolicy, "natalLongitudeTolerance"),
                ),
              );
            },
          ]),
        ))) {
      return <String, dynamic>{"status": "inconsistent_natal"};
    }
  } catch (caughtError, caughtStack) {
    traceFailure(caughtError, caughtStack);
    {
      return <String, dynamic>{"status": "inconsistent_natal"};
    }
  }
  return <String, dynamic>{
    "status": "ready",
    "birthAt": $birthAt,
    "clockSource": (truth(($jdAt == absent)) ? "archived_bazi_utc" : "western_julian_day"),
  };
  return absent;
}

dynamic v26_western_progressions_root(dynamic self, List argv) {
  dynamic $start = arg(argv, 0);
  dynamic $end = arg(argv, 1);
  dynamic $fn = arg(argv, 2);
  dynamic $low = $start;
  dynamic $high = $end;
  dynamic $left = callFn($fn, <dynamic>[$low]);
  while (truth(relation(($high - $low), ">", get(v26_western_progressions_progressionPolicy, "rootToleranceMs")))) {
    dynamic $mid = (plus($low, $high) / 2);
    dynamic $value = callFn($fn, <dynamic>[$mid]);
    if (truth(relation(invoke(mathClass, "abs", <dynamic>[$value]), "<", 1e-10))) {
      return $mid;
    }
    if (truth((relation($left, "<", 0) == relation($value, "<", 0)))) {
      ($low = $mid);
      ($left = $value);
    } else {
      ($high = $mid);
    }
  }
  return (plus($low, $high) / 2);
  return absent;
}

dynamic v26_western_progressions_scanProgressionBand(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $fn = arg(argv, 1);
  dynamic $orb = arg(argv, 2);
  dynamic $extraThresholds = defaultValue(arg(argv, 3), () => <dynamic>[]);
  dynamic $accepts = defaultValue(
    arg(argv, 4),
    () => (dynamic self, List argv) {
      return true;
    },
  );
  if (((!truth(relation(get($window, "end"), ">", get($window, "start"))) ||
          !truth(invoke(numberFn, "isFinite", <dynamic>[$orb]))) ||
      truth(relation($orb, "<=", 0)))) {
    throw construct(errorFn, <dynamic>["Invalid progression band"]);
  }
  dynamic $step = (get(v26_western_progressions_progressionPolicy, "sampleDays") * v26_western_progressions_day);
  dynamic $knots = <dynamic>[get($window, "start")];
  {
    dynamic $at = plus(get($window, "start"), $step);
    for (; truth(relation($at, "<", get($window, "end"))); ($at = plus($at, $step))) {
      invoke($knots, "push", <dynamic>[$at]);
    }
  }
  invoke($knots, "push", <dynamic>[get($window, "end")]);
  dynamic $slope = (dynamic self, List argv) {
    dynamic $at = arg(argv, 0);
    return (callFn($fn, <dynamic>[plus($at, 60000)]) - callFn($fn, <dynamic>[($at - 60000)]));
  };
  for (final loop1 in valuesOf(
    invoke(invoke(<dynamic>[...valuesOf($knots)], "slice", <dynamic>[0, (-1)]), "entries", <dynamic>[]),
  )) {
    final temp2 = valuesOf(loop1).toList();
    dynamic $index = arg(temp2, 0);
    dynamic $start = arg(temp2, 1);
    {
      dynamic $end = get($knots, keyOf(plus($index, 1)));
      dynamic $a = callFn($slope, <dynamic>[$start]);
      dynamic $b = callFn($slope, <dynamic>[$end]);
      if (truth(relation(($a * $b), "<", 0))) {
        invoke($knots, "push", <dynamic>[
          callFn(v26_western_progressions_root, <dynamic>[$start, $end, $slope]),
        ]);
      }
    }
  }
  invoke($knots, "sort", <dynamic>[
    (dynamic self, List argv) {
      dynamic $a = arg(argv, 0);
      dynamic $b = arg(argv, 1);
      return ($a - $b);
    },
  ]);
  dynamic $cuts = construct(setFn, <dynamic>[$knots]);
  dynamic $exact = construct(setFn, <dynamic>[]);
  {
    dynamic $index = 1;
    for (; truth(relation($index, "<", get($knots, "length"))); ($index++)) {
      dynamic $start = get($knots, keyOf(($index - 1)));
      dynamic $end = get($knots, keyOf($index));
      dynamic $a = callFn($fn, <dynamic>[$start]);
      dynamic $b = callFn($fn, <dynamic>[$end]);
      for (final loop3 in valuesOf(<dynamic>[(-$orb), 0, $orb, ...valuesOf($extraThresholds)])) {
        dynamic $threshold = loop3;
        {
          dynamic $x = ($a - $threshold);
          dynamic $y = ($b - $threshold);
          if (truth(relation(invoke(mathClass, "abs", <dynamic>[$x]), "<", 1e-9))) {
            invoke($cuts, "add", <dynamic>[$start]);
            if (!truth($threshold)) {
              invoke($exact, "add", <dynamic>[$start]);
            }
          }
          if (truth(relation(($x * $y), "<", 0))) {
            dynamic $at = callFn(v26_western_progressions_root, <dynamic>[
              $start,
              $end,
              (dynamic self, List argv) {
                dynamic $value = arg(argv, 0);
                return (callFn($fn, <dynamic>[$value]) - $threshold);
              },
            ]);
            invoke($cuts, "add", <dynamic>[$at]);
            if (!truth($threshold)) {
              invoke($exact, "add", <dynamic>[$at]);
            }
          }
          if (truth(relation(invoke(mathClass, "abs", <dynamic>[$y]), "<", 1e-9))) {
            invoke($cuts, "add", <dynamic>[$end]);
            if (!truth($threshold)) {
              invoke($exact, "add", <dynamic>[$end]);
            }
          }
        }
      }
    }
  }
  dynamic $edges = invoke(
    <dynamic>[...valuesOf($cuts)],
    "sort",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $a = arg(argv, 0);
        dynamic $b = arg(argv, 1);
        return ($a - $b);
      },
    ],
  );
  dynamic $ranges = <dynamic>[];
  {
    dynamic $index = 1;
    for (; truth(relation($index, "<", get($edges, "length"))); ($index++)) {
      dynamic $start = get($edges, keyOf(($index - 1)));
      dynamic $end = get($edges, keyOf($index));
      dynamic $middle = callFn($fn, <dynamic>[(plus($start, $end) / 2)]);
      if (((truth(relation($end, "<=", $start)) ||
              truth(relation(invoke(mathClass, "abs", <dynamic>[$middle]), ">", $orb))) ||
          !truth(callFn($accepts, <dynamic>[$middle])))) {
        continue;
      }
      dynamic $last = invoke($ranges, "at", <dynamic>[(-1)]);
      if (truth((maybeGet($last, "end") == $start))) {
        put($last, "end", $end);
      } else {
        invoke($ranges, "push", <dynamic>[
          <String, dynamic>{"start": $start, "end": $end},
        ]);
      }
    }
  }
  return invoke(
    invoke($ranges, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $range = arg(argv, 0);
        return <String, dynamic>{
          "start": invoke(mathClass, "round", <dynamic>[get($range, "start")]),
          "end": invoke(mathClass, "round", <dynamic>[get($range, "end")]),
          "exactTimes": <dynamic>[
            ...valuesOf(
              construct(setFn, <dynamic>[
                invoke(
                  invoke(
                    invoke(
                      <dynamic>[...valuesOf($exact)],
                      "filter",
                      <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $at = arg(argv, 0);
                          return both(
                            both(
                              relation(get($range, "start"), "<=", $at),
                              () => relation($at, "<", get($range, "end")),
                            ),
                            () => callFn($accepts, <dynamic>[
                              callFn($fn, <dynamic>[$at]),
                            ]),
                          );
                        },
                      ],
                    ),
                    "map",
                    <dynamic>[get(mathClass, "round")],
                  ),
                  "filter",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $at = arg(argv, 0);
                      return both(
                        relation(invoke(mathClass, "round", <dynamic>[get($range, "start")]), "<=", $at),
                        () => relation($at, "<", invoke(mathClass, "round", <dynamic>[get($range, "end")])),
                      );
                    },
                  ],
                ),
              ]),
            ),
          ],
          "clippedStart": (get($range, "start") == get($window, "start")),
          "clippedEnd": (get($range, "end") == get($window, "end")),
        };
      },
    ]),
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $range = arg(argv, 0);
        return relation(get($range, "end"), ">", get($range, "start"));
      },
    ],
  );
  return absent;
}

dynamic v26_western_progressions_scanProgressionLongitudePair(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $longitudeAt = arg(argv, 1);
  dynamic $natalLongitude = arg(argv, 2);
  dynamic $initial = callFn($longitudeAt, <dynamic>[get($window, "start")]);
  return invoke(v26_western_progressions_progressedAspects, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $aspect = arg(argv, 0);
      dynamic $offsets = (truth(invoke(<dynamic>[0, 180], "includes", <dynamic>[get($aspect, "angle")]))
          ? <dynamic>[get($aspect, "angle")]
          : <dynamic>[get($aspect, "angle"), (-get($aspect, "angle"))]);
      return invoke($offsets, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $offset = arg(argv, 0);
          dynamic $targetLongitude = plus(
            $initial,
            callFn(v26_western_progressions_arc, <dynamic>[(plus($natalLongitude, $offset) - $initial)]),
          );
          dynamic $error = (dynamic self, List argv) {
            dynamic $at = arg(argv, 0);
            return (plus(
                  $initial,
                  callFn(v26_western_progressions_arc, <dynamic>[
                    (callFn($longitudeAt, <dynamic>[$at]) - $initial),
                  ]),
                ) -
                $targetLongitude);
          };
          return invoke(
            callFn(v26_western_progressions_scanProgressionBand, <dynamic>[
              $window,
              $error,
              get(v26_western_progressions_progressionPolicy, "longitudeOrb"),
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                dynamic $middle = (plus(get($band, "start"), get($band, "end")) / 2);
                return <String, dynamic>{
                  ...fields($band),
                  "aspectType": get($aspect, "type"),
                  "exactAngle": get($aspect, "angle"),
                  "allowedOrb": get(v26_western_progressions_progressionPolicy, "longitudeOrb"),
                  "coordinate": "ecliptic_longitude",
                  "progressedLongitude": callFn($longitudeAt, <dynamic>[$middle]),
                  "natalLongitude": $natalLongitude,
                  "separation": invoke(mathClass, "abs", <dynamic>[
                    callFn($error, <dynamic>[$middle]),
                  ]),
                };
                return absent;
              },
            ],
          );
          return absent;
        },
      ]);
      return absent;
    },
  ]);
  return absent;
}

dynamic v26_western_progressions_buildWesternProgressions(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $referenceAt = arg(argv, 1);
  dynamic $chart = arg(argv, 2);
  if ((((((!truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "start")])) ||
                      !truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "end")]))) ||
                  truth(relation(get($window, "end"), "<=", get($window, "start")))) ||
              truth(
                relation((get($window, "end") - get($window, "start")), ">", (368 * v26_western_progressions_day)),
              )) ||
          truth(relation($referenceAt, "<", get($window, "start")))) ||
      truth(relation($referenceAt, ">=", get($window, "end"))))) {
    throw construct(errorFn, <dynamic>["Invalid progression window"]);
  }
  dynamic $birth = callFn(v26_western_progressions_readProgressionBirth, <dynamic>[$chart]);
  if (truth((get($birth, "status") != "ready"))) {
    return <String, dynamic>{...fields($birth), "policy": v26_western_progressions_progressionPolicy};
  }
  if (truth(relation(get($window, "start"), "<=", plus(get($birth, "birthAt"), 60000)))) {
    return <String, dynamic>{"status": "before_birth", "policy": v26_western_progressions_progressionPolicy};
  }
  dynamic $birthAt = get($birth, "birthAt");
  dynamic $cache = construct(mapFn, <dynamic>[]);
  dynamic $position = (dynamic self, List argv) {
    dynamic $body = arg(argv, 0);
    dynamic $at = arg(argv, 1);
    dynamic $epoch = invoke(mathClass, "round", <dynamic>[
      callFn(v26_western_progressions_progressionEpoch, <dynamic>[$birthAt, $at]),
    ]);
    dynamic $key = plus(plus($body, ":"), $epoch);
    if (!truth(invoke($cache, "has", <dynamic>[$key]))) {
      invoke($cache, "set", <dynamic>[
        $key,
        callFn(v26_western_progressions_readProgressionPosition, <dynamic>[$body, $epoch, $birthAt]),
      ]);
    }
    return invoke($cache, "get", <dynamic>[$key]);
    return absent;
  };
  dynamic $natal = invoke(objectClass, "fromEntries", <dynamic>[
    invoke(v26_western_progressions_bodies, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $body = arg(argv, 0);
        return <dynamic>[
          $body,
          callFn(v26_western_progressions_readProgressionPosition, <dynamic>[$body, $birthAt, $birthAt]),
        ];
      },
    ]),
  ]);
  dynamic $positions = invoke(v26_western_progressions_bodies, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $body = arg(argv, 0);
      return <String, dynamic>{
        "body": $body,
        ...fields(callFn($position, <dynamic>[$body, $referenceAt])),
        "natalLongitude": get(get($natal, keyOf($body)), "longitude"),
        "natalDeclination": get(get($natal, keyOf($body)), "declination"),
      };
    },
  ]);
  dynamic $intervals = <dynamic>[];
  for (final loop4 in valuesOf(v26_western_progressions_bodies)) {
    dynamic $body = loop4;
    {
      dynamic $longitudeAt = (dynamic self, List argv) {
        dynamic $at = arg(argv, 0);
        return get(callFn($position, <dynamic>[$body, $at]), "longitude");
      };
      for (final loop5 in valuesOf(v26_western_progressions_bodies)) {
        dynamic $target = loop5;
        {
          if (truth(($body == $target))) {
            continue;
          }
          invoke($intervals, "push", <dynamic>[
            ...valuesOf(
              invoke(
                callFn(v26_western_progressions_scanProgressionLongitudePair, <dynamic>[
                  $window,
                  $longitudeAt,
                  get(get($natal, keyOf($target)), "longitude"),
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $band = arg(argv, 0);
                    return <String, dynamic>{
                      ...fields($band),
                      "progressedBody": $body,
                      "natalTargetId": $target,
                      "progressedDeclination": absent,
                      "natalDeclination": absent,
                    };
                  },
                ],
              ),
            ),
          ]);
          dynamic $natalDec = get(get($natal, keyOf($target)), "declination");
          if (truth(relation(invoke(mathClass, "abs", <dynamic>[$natalDec]), "<", 1e-7))) {
            continue;
          }
          dynamic $difference = (dynamic self, List argv) {
            dynamic $at = arg(argv, 0);
            return (get(callFn($position, <dynamic>[$body, $at]), "declination") - $natalDec);
          };
          for (final loop6 in valuesOf(
            callFn(v26_western_progressions_scanProgressionBand, <dynamic>[
              $window,
              $difference,
              get(v26_western_progressions_progressionPolicy, "parallelOrb"),
              <dynamic>[(-$natalDec)],
              (dynamic self, List argv) {
                dynamic $value = arg(argv, 0);
                return (invoke(mathClass, "sign", <dynamic>[plus($value, $natalDec)]) ==
                    invoke(mathClass, "sign", <dynamic>[$natalDec]));
              },
            ]),
          )) {
            dynamic $band = loop6;
            {
              invoke($intervals, "push", <dynamic>[
                <String, dynamic>{
                  ...fields($band),
                  "progressedBody": $body,
                  "natalTargetId": $target,
                  "aspectType": "parallel",
                  "exactAngle": absent,
                  "allowedOrb": get(v26_western_progressions_progressionPolicy, "parallelOrb"),
                  "coordinate": "natal_equatorial_declination",
                  "progressedDeclination": get(
                    callFn($position, <dynamic>[$body, (plus(get($band, "start"), get($band, "end")) / 2)]),
                    "declination",
                  ),
                  "natalDeclination": $natalDec,
                  "separation": invoke(mathClass, "abs", <dynamic>[
                    callFn($difference, <dynamic>[(plus(get($band, "start"), get($band, "end")) / 2)]),
                  ]),
                  "progressedLongitude": absent,
                  "natalLongitude": absent,
                },
              ]);
            }
          }
        }
      }
    }
  }
  return <String, dynamic>{
    "status": "ready",
    "policy": v26_western_progressions_progressionPolicy,
    "birthAt": $birthAt,
    "clockSource": get($birth, "clockSource"),
    "ephemerisAt": callFn(v26_western_progressions_progressionEpoch, <dynamic>[$birthAt, $referenceAt]),
    "positions": $positions,
    "intervals": invoke($intervals, "sort", <dynamic>[
      (dynamic self, List argv) {
        dynamic $a = arg(argv, 0);
        dynamic $b = arg(argv, 1);
        return either(
          (get($a, "start") - get($b, "start")),
          () => invoke(get($a, "progressedBody"), "localeCompare", <dynamic>[get($b, "progressedBody")]),
        );
      },
    ]),
  };
  return absent;
}
