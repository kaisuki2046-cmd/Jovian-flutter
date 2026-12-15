// GENERATED from src/features/fortune/control/heindel-source-context.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v96_heindel_source_context_day = 86400000;
dynamic v96_heindel_source_context_normalize = (dynamic self, List argv) {
  dynamic $n = arg(argv, 0);
  return remainder(plus(remainder($n, 360), 360), 360);
};
dynamic v96_heindel_source_context_arc = (dynamic self, List argv) {
  dynamic $n = arg(argv, 0);
  return (callFn(v96_heindel_source_context_normalize, <dynamic>[plus($n, 180)]) - 180);
};
dynamic v96_heindel_source_context_principal = <dynamic>["Sun", "Moon", "Mercury", "Venus", "Mars"];
dynamic v96_heindel_source_context_targets = <dynamic>[
  ...valuesOf(v96_heindel_source_context_principal),
  "Jupiter",
  "Saturn",
  "Uranus",
  "Neptune",
];
dynamic v96_heindel_source_context_benefics = construct(setFn, <dynamic>[
  <dynamic>["Sun", "Venus", "Jupiter"],
]);
dynamic v96_heindel_source_context_malefics = construct(setFn, <dynamic>[
  <dynamic>["Mars", "Saturn", "Uranus", "Neptune"],
]);
dynamic v96_heindel_source_context_aspects = <dynamic>[
  <String, dynamic>{"type": "conjunction", "angle": 0},
  <String, dynamic>{"type": "sextile", "angle": 60},
  <String, dynamic>{"type": "square", "angle": 90},
  <String, dynamic>{"type": "trine", "angle": 120},
  <String, dynamic>{"type": "opposition", "angle": 180},
];
dynamic v96_heindel_source_context_planetaryPowers = <String, dynamic>{
  "Sun": <dynamic>[
    <dynamic>[4],
    0,
  ],
  "Moon": <dynamic>[
    <dynamic>[3],
    1,
  ],
  "Mercury": <dynamic>[
    <dynamic>[2, 5],
    5,
  ],
  "Venus": <dynamic>[
    <dynamic>[1, 6],
    11,
  ],
  "Mars": <dynamic>[
    <dynamic>[0, 7],
    9,
  ],
  "Jupiter": <dynamic>[
    <dynamic>[8, 11],
    3,
  ],
  "Saturn": <dynamic>[
    <dynamic>[9, 10],
    6,
  ],
  "Uranus": <dynamic>[
    <dynamic>[10],
    7,
  ],
  "Neptune": <dynamic>[
    <dynamic>[11],
    3,
  ],
};
dynamic v96_heindel_source_context_heindelSourcePolicy = <String, dynamic>{
  "version": "heindel-acd-source-context-v9",
  "profile": "heindel-acd-geometry-candidate-v1",
  "clock": "directed-daily-noon-sidereal-ACD; archive-local-birthday-with-UTC-fallback",
  "dateBases": <dynamic>["archive-local-birthday", "UTC-birth-date-candidate"],
  "annualAnchor": "ACD-calendar-anniversary-at-UTC-noon; clamp-Feb-29",
  "interpolation": "linear-between-noon-longitudes; one-twelfth-per-calendar-month",
  "solarOrb": 1.5,
  "lunarOrb": "not-established; exact-crossings-only",
  "planetaryOrb": "not-established; exact-crossings-only",
  "natalWitnessProfile": "heindel-chapter-18-planetary-powers-v1",
  "natalAspectProfile": "heindel-simplified-scientific-natal-aspects-v1",
  "natalLongitudeOrb": 6,
  "natalParallelOrb": 1,
  "natalParallelExtendedOrb": 1.5,
  "directionProfile": "heindel-acd-same-pair-direction-v1",
  "lunationActivationProfile": "heindel-natal-lunation-3-degree-v1",
  "lunationOrb": 3,
  "lunarDirectionActivationProfile": "heindel-solar-lunar-direction-transit-v1",
  "angleOverlapProfile": "heindel-solar-saturn-radical-angle-v1",
  "transitObservationProfile": "heindel-chapter-27-exact-transit-observation-v1",
  "fellowshipTransitBandProfile": "rosicrucian-lesson-13-neptune-transit-1.5-v1",
  "fellowshipTransitOrb": 1.5,
  "fellowshipNeptuneAdverseTransitBandProfile": "rosicrucian-lesson-13-neptune-adverse-transit-1.5-v1",
  "fellowshipJupiterTransitBandProfile": "rosicrucian-lesson-13-jupiter-transit-1.5-v1",
  "fellowshipJupiterMildTransitBandProfile": "rosicrucian-lesson-13-jupiter-mild-transit-1.5-v1",
  "fellowshipSaturnTransitBandProfile": "rosicrucian-lesson-13-saturn-transit-1.5-v1",
  "fellowshipUranusTransitBandProfile": "rosicrucian-lesson-13-uranus-adverse-transit-1.5-v1",
  "fellowshipTransitLunationProfile": "rosicrucian-lesson-13-actual-transit-lunation-v1",
  "fellowshipTransitLunationMonthProfile": "rosicrucian-lesson-13-continuous-transit-in-lunation-v1",
  "coordinate": "modern-apparent-geocentric-ecliptic-of-date; tropical-candidate",
  "sourceClockVerified": false,
  "natureInference": "named-source-activations-and-transit-pairs; no-event-or-weight-inference",
};
dynamic v96_heindel_source_context_heindelStrongTransitWindows(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $body = arg(argv, 1);
  dynamic $natalLongitude = arg(argv, 2);
  dynamic $aspect = arg(argv, 3);
  dynamic $stations = arg(argv, 4);
  dynamic $read = (dynamic self, List argv) {
    dynamic $at = arg(argv, 0);
    return callFn(v24_solar_transits_readTransitLongitude, <dynamic>[$body, $at]);
  };
  dynamic $angle = get(<String, dynamic>{
    "conjunction": 0,
    "sextile": 60,
    "square": 90,
    "trine": 120,
    "opposition": 180,
  }, keyOf($aspect));
  dynamic $direction = invoke(mathClass, "sign", <dynamic>[
    callFn(v96_heindel_source_context_arc, <dynamic>[
      (callFn($read, <dynamic>[plus(get($window, "start"), ((get($window, "end") - get($window, "start")) / 2))]) -
          $natalLongitude),
    ]),
  ]);
  dynamic $centre = callFn(v96_heindel_source_context_normalize, <dynamic>[
    plus($natalLongitude, ($direction * $angle)),
  ]);
  dynamic $orb = get(v96_heindel_source_context_heindelSourcePolicy, "fellowshipTransitOrb");
  dynamic $scan = callFn(v36_western_houses_scanCircularRegions, <dynamic>[
    $window,
    $read,
    <dynamic>[
      callFn(v96_heindel_source_context_normalize, <dynamic>[($centre - $orb)]),
      callFn(v96_heindel_source_context_normalize, <dynamic>[plus($centre, $orb)]),
    ],
    ((get(get(v24_solar_transits_westernSearchPolicy, "sampleHours"), keyOf($body)) * v96_heindel_source_context_day) /
        24),
    $stations,
  ]);
  return invoke(
    invoke(get($scan, "intervals"), "filter", <dynamic>[
      (dynamic self, List argv) {
        final temp2 = arg(argv, 0);
        dynamic $longitude = get(temp2, "longitude");
        return relation(
          invoke(mathClass, "abs", <dynamic>[
            callFn(v96_heindel_source_context_arc, <dynamic>[($longitude - $centre)]),
          ]),
          "<=",
          $orb,
        );
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp1 = arg(argv, 0);
        dynamic $start = get(temp1, "start");
        dynamic $end = get(temp1, "end");
        return <String, dynamic>{"start": $start, "end": $end};
      },
    ],
  );
  return absent;
}

dynamic v96_heindel_source_context_readHeindelNatalPower(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $longitude = arg(argv, 1);
  if (!truth(invoke(numberFn, "isFinite", <dynamic>[$longitude]))) {
    throw construct(errorFn, <dynamic>["Invalid Heindel natal longitude"]);
  }
  final temp3 = valuesOf(get(v96_heindel_source_context_planetaryPowers, keyOf($body))).toList();
  dynamic $domiciles = arg(temp3, 0);
  dynamic $exaltation = arg(temp3, 1);
  dynamic $sign = invoke(mathClass, "floor", <dynamic>[
    (callFn(v96_heindel_source_context_normalize, <dynamic>[$longitude]) / 30),
  ]);
  dynamic $opposite = remainder(plus($sign, 6), 12);
  return <String, dynamic>{
    "body": $body,
    "longitude": $longitude,
    "sign": $sign,
    "domicile": invoke($domiciles, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $value = arg(argv, 0);
        return ($value == $sign);
      },
    ]),
    "detriment": invoke($domiciles, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $value = arg(argv, 0);
        return ($value == $opposite);
      },
    ]),
    "exaltationSign": ($exaltation == $sign),
    "fallSign": ($exaltation == $opposite),
  };
  return absent;
}

dynamic v96_heindel_source_context_readHeindelNatalPair(dynamic self, List argv) {
  dynamic $first = arg(argv, 0);
  dynamic $second = arg(argv, 1);
  if ((((truth((get($first, "body") == get($second, "body"))) ||
              !truth(
                invoke(
                  <dynamic>[
                    get($first, "longitude"),
                    get($second, "longitude"),
                    get($first, "declination"),
                    get($second, "declination"),
                  ],
                  "every",
                  <dynamic>[get(numberFn, "isFinite")],
                ),
              )) ||
          truth(relation(invoke(mathClass, "abs", <dynamic>[get($first, "declination")]), ">", 90))) ||
      truth(relation(invoke(mathClass, "abs", <dynamic>[get($second, "declination")]), ">", 90)))) {
    throw construct(errorFn, <dynamic>["Invalid Heindel natal pair"]);
  }
  dynamic $separation = invoke(mathClass, "abs", <dynamic>[
    callFn(v96_heindel_source_context_arc, <dynamic>[(get($first, "longitude") - get($second, "longitude"))]),
  ]);
  dynamic $declinationDifference = invoke(mathClass, "abs", <dynamic>[
    (invoke(mathClass, "abs", <dynamic>[get($first, "declination")]) -
        invoke(mathClass, "abs", <dynamic>[get($second, "declination")])),
  ]);
  dynamic $classify = (dynamic self, List argv) {
    dynamic $aspectType = arg(argv, 0);
    dynamic $deviation = arg(argv, 1);
    dynamic $band = arg(argv, 2);
    dynamic $hard = invoke(<dynamic>["square", "opposition"], "includes", <dynamic>[$aspectType]);
    dynamic $soft = invoke(<dynamic>["sextile", "trine"], "includes", <dynamic>[$aspectType]);
    dynamic $affected = (truth($hard)
        ? <dynamic>[get($first, "body"), get($second, "body")]
        : (truth($soft)
              ? <dynamic>[]
              : <dynamic>[
                  ...valuesOf(
                    (truth(invoke(v96_heindel_source_context_malefics, "has", <dynamic>[get($second, "body")]))
                        ? <dynamic>[get($first, "body")]
                        : <dynamic>[]),
                  ),
                  ...valuesOf(
                    (truth(invoke(v96_heindel_source_context_malefics, "has", <dynamic>[get($first, "body")]))
                        ? <dynamic>[get($second, "body")]
                        : <dynamic>[]),
                  ),
                ]));
    dynamic $assessment = (truth(get($affected, "length"))
        ? "affliction"
        : (((truth($soft) ||
                      truth(invoke(v96_heindel_source_context_benefics, "has", <dynamic>[get($first, "body")]))) ||
                  truth(invoke(v96_heindel_source_context_benefics, "has", <dynamic>[get($second, "body")])))
              ? "support"
              : "undetermined"));
    return <String, dynamic>{
      "aspectType": $aspectType,
      "deviation": $deviation,
      "band": $band,
      "assessment": $assessment,
      "affected": $affected,
    };
    return absent;
  };
  dynamic $longitude = invoke(v96_heindel_source_context_aspects, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return relation(
        invoke(mathClass, "abs", <dynamic>[($separation - get($row, "angle"))]),
        "<=",
        get(v96_heindel_source_context_heindelSourcePolicy, "natalLongitudeOrb"),
      );
    },
  ]);
  return <String, dynamic>{
    "first": get($first, "body"),
    "second": get($second, "body"),
    "separation": $separation,
    "declinationDifference": $declinationDifference,
    "contacts": <dynamic>[
      ...valuesOf(
        (truth($longitude)
            ? <dynamic>[
                callFn($classify, <dynamic>[
                  get($longitude, "type"),
                  invoke(mathClass, "abs", <dynamic>[($separation - get($longitude, "angle"))]),
                  "standard",
                ]),
              ]
            : <dynamic>[]),
      ),
      ...valuesOf(
        (truth(
              relation(
                $declinationDifference,
                "<=",
                get(v96_heindel_source_context_heindelSourcePolicy, "natalParallelExtendedOrb"),
              ),
            )
            ? <dynamic>[
                callFn($classify, <dynamic>[
                  "parallel",
                  $declinationDifference,
                  (truth(
                        relation(
                          $declinationDifference,
                          "<=",
                          get(v96_heindel_source_context_heindelSourcePolicy, "natalParallelOrb"),
                        ),
                      )
                      ? "standard"
                      : "extended"),
                ]),
              ]
            : <dynamic>[]),
      ),
    ],
  };
  return absent;
}

dynamic v96_heindel_source_context_archiveBirthdayNoon(dynamic self, List argv) {
  dynamic $birthAt = arg(argv, 0);
  dynamic $clock = arg(argv, 1);
  if (((truth((maybeGet($clock, "precision") != "minute")) ||
          truth((get($clock, "clockVersion") != "gregory-iana-intl-v1"))) ||
      truth((invoke(dateFn, "parse", <dynamic>[get($clock, "birthInstant")]) != $birthAt)))) {
    return absent;
  }
  try {
    dynamic $localNoon = plus(
      (invoke(mathClass, "floor", <dynamic>[
            (callFn(v20_period_window_civilClockEpoch, <dynamic>[$birthAt, get($clock, "timeZone")]) /
                v96_heindel_source_context_day),
          ]) *
          v96_heindel_source_context_day),
      (v96_heindel_source_context_day / 2),
    );
    if (truth(
      relation(invoke(mathClass, "abs", <dynamic>[($localNoon - $birthAt)]), "<", v96_heindel_source_context_day),
    )) {
      return $localNoon;
    }
  } catch (caughtError, caughtStack) {
    traceFailure(caughtError, caughtStack);
    {}
  }
  return absent;
}

dynamic v96_heindel_source_context_heindelCalculationDate(dynamic self, List argv) {
  dynamic $birthAt = arg(argv, 0);
  dynamic $archiveClock = arg(argv, 1);
  if (!truth(
    invoke(numberFn, "isFinite", <dynamic>[
      invoke(construct(dateFn, <dynamic>[$birthAt]), "getTime", <dynamic>[]),
    ]),
  )) {
    throw construct(errorFn, <dynamic>["Invalid Heindel birth time"]);
  }
  dynamic $localNoon = callFn(v96_heindel_source_context_archiveBirthdayNoon, <dynamic>[$birthAt, $archiveClock]);
  dynamic $baseNoon = fallback(
    $localNoon,
    () => plus(
      (invoke(mathClass, "floor", <dynamic>[($birthAt / v96_heindel_source_context_day)]) *
          v96_heindel_source_context_day),
      (v96_heindel_source_context_day / 2),
    ),
  );
  dynamic $direction = (truth(relation($birthAt, "<", $baseNoon)) ? 1 : (-1));
  dynamic $required =
      ((invoke(mathClass, "abs", <dynamic>[($baseNoon - $birthAt)]) / v96_heindel_source_context_day) * 360);
  dynamic $adjustedAt = $baseNoon;
  dynamic $residual = $required;
  dynamic $advance = 0;
  dynamic $previous =
      (callFn(v3_astronomy_SiderealTime, <dynamic>[
        construct(dateFn, <dynamic>[$baseNoon]),
      ]) *
      15);
  dynamic $minutesPerDay = (v96_heindel_source_context_day / 60000);
  dynamic $requiredMinutes = invoke(mathClass, "round", <dynamic>[
    (invoke(mathClass, "abs", <dynamic>[($baseNoon - $birthAt)]) / 60000),
  ]);
  dynamic $baseMinute = remainder(invoke(mathClass, "round", <dynamic>[($previous * 4)]), $minutesPerDay);
  dynamic $targetSiderealMinute = remainder(
    plus(plus($baseMinute, ($direction * $requiredMinutes)), $minutesPerDay),
    $minutesPerDay,
  );
  dynamic $dates = <dynamic>[
    <String, dynamic>{"adjustedAt": $baseNoon, "siderealMinute": $baseMinute},
  ];
  dynamic $previousMinute = $baseMinute;
  dynamic $minuteAdvance = 0;
  dynamic $residualMinutes = $requiredMinutes;
  {
    dynamic $i = 1;
    for (
      ;
      (truth(relation($i, "<=", 366)) &&
          (truth(relation($advance, "<", $required)) || truth(relation($minuteAdvance, "<", $requiredMinutes))));
      ($i++)
    ) {
      dynamic $at = plus($baseNoon, (($direction * $i) * v96_heindel_source_context_day));
      dynamic $sidereal =
          (callFn(v3_astronomy_SiderealTime, <dynamic>[
            construct(dateFn, <dynamic>[$at]),
          ]) *
          15);
      ($advance = plus(
        $advance,
        callFn(v96_heindel_source_context_normalize, <dynamic>[($direction * ($sidereal - $previous))]),
      ));
      ($previous = $sidereal);
      dynamic $error = invoke(mathClass, "abs", <dynamic>[($advance - $required)]);
      if (truth(relation($error, "<", $residual))) {
        ($adjustedAt = $at);
        ($residual = $error);
      }
      dynamic $siderealMinute = remainder(invoke(mathClass, "round", <dynamic>[($sidereal * 4)]), $minutesPerDay);
      ($minuteAdvance = plus(
        $minuteAdvance,
        remainder(plus(($direction * ($siderealMinute - $previousMinute)), $minutesPerDay), $minutesPerDay),
      ));
      ($previousMinute = $siderealMinute);
      dynamic $minuteError = invoke(mathClass, "abs", <dynamic>[($minuteAdvance - $requiredMinutes)]);
      if (truth(relation($minuteError, "<=", $residualMinutes))) {
        if (truth(relation($minuteError, "<", $residualMinutes))) {
          put($dates, "length", 0);
        }
        invoke($dates, "push", <dynamic>[
          <String, dynamic>{"adjustedAt": $at, "siderealMinute": $siderealMinute},
        ]);
        ($residualMinutes = $minuteError);
      }
    }
  }
  dynamic $printedMinuteComparison = <String, dynamic>{
    "targetSiderealMinute": $targetSiderealMinute,
    "residualMinutes": $residualMinutes,
    "dates": invoke($dates, "sort", <dynamic>[
      (dynamic self, List argv) {
        dynamic $first = arg(argv, 0);
        dynamic $last = arg(argv, 1);
        return (get($first, "adjustedAt") - get($last, "adjustedAt"));
      },
    ]),
    "includesPreciseDate": invoke($dates, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "adjustedAt") == $adjustedAt);
      },
    ]),
  };
  return <String, dynamic>{
    "birthAt": $birthAt,
    "baseNoon": $baseNoon,
    "adjustedAt": $adjustedAt,
    "siderealResidualDegrees": $residual,
    "printedMinuteComparison": $printedMinuteComparison,
    "dateBasis": (truth(($localNoon == absent)) ? "UTC-birth-date-candidate" : "archive-local-birthday"),
    "sourceClockVerified": false,
  };
  return absent;
}

dynamic v96_heindel_source_context_monthAnchor(dynamic self, List argv) {
  dynamic $clock = arg(argv, 0);
  dynamic $months = arg(argv, 1);
  dynamic $base = construct(dateFn, <dynamic>[get($clock, "adjustedAt")]);
  dynamic $index = plus(
    plus((invoke($base, "getUTCFullYear", <dynamic>[]) * 12), invoke($base, "getUTCMonth", <dynamic>[])),
    $months,
  );
  dynamic $year = invoke(mathClass, "floor", <dynamic>[($index / 12)]);
  dynamic $month = remainder(plus(remainder($index, 12), 12), 12);
  return invoke(dateFn, "UTC", <dynamic>[
    $year,
    $month,
    invoke(mathClass, "min", <dynamic>[
      invoke($base, "getUTCDate", <dynamic>[]),
      invoke(
        construct(dateFn, <dynamic>[
          invoke(dateFn, "UTC", <dynamic>[$year, plus($month, 1), 0]),
        ]),
        "getUTCDate",
        <dynamic>[],
      ),
    ]),
    12,
  ]);
  return absent;
}

dynamic v96_heindel_source_context_heindelProgressionSegment(dynamic self, List argv) {
  dynamic $clock = arg(argv, 0);
  dynamic $at = arg(argv, 1);
  if ((!truth(
        invoke(numberFn, "isFinite", <dynamic>[
          invoke(construct(dateFn, <dynamic>[$at]), "getTime", <dynamic>[]),
        ]),
      ) ||
      truth(relation($at, "<", get($clock, "birthAt"))))) {
    throw construct(errorFn, <dynamic>["Invalid Heindel real time"]);
  }
  dynamic $base = construct(dateFn, <dynamic>[get($clock, "adjustedAt")]);
  dynamic $date = construct(dateFn, <dynamic>[$at]);
  dynamic $months =
      (plus(
        ((invoke($date, "getUTCFullYear", <dynamic>[]) - invoke($base, "getUTCFullYear", <dynamic>[])) * 12),
        invoke($date, "getUTCMonth", <dynamic>[]),
      ) -
      invoke($base, "getUTCMonth", <dynamic>[]));
  if (truth(relation(callFn(v96_heindel_source_context_monthAnchor, <dynamic>[$clock, $months]), ">", $at))) {
    ($months--);
  }
  dynamic $yearIndex = invoke(mathClass, "floor", <dynamic>[($months / 12)]);
  dynamic $monthIndex = remainder(plus(remainder($months, 12), 12), 12);
  dynamic $start = callFn(v96_heindel_source_context_monthAnchor, <dynamic>[$clock, $months]);
  dynamic $end = callFn(v96_heindel_source_context_monthAnchor, <dynamic>[$clock, plus($months, 1)]);
  return <String, dynamic>{
    "start": $start,
    "end": $end,
    "ephemerisStart": plus(get($clock, "baseNoon"), ($yearIndex * v96_heindel_source_context_day)),
    "ephemerisEnd": plus(get($clock, "baseNoon"), (plus($yearIndex, 1) * v96_heindel_source_context_day)),
    "fraction": (plus($monthIndex, (($at - $start) / ($end - $start))) / 12),
    "monthIndex": $monthIndex,
  };
  return absent;
}

dynamic v96_heindel_source_context_readHeindelCoordinates(dynamic self, List argv) {
  dynamic $clock = arg(argv, 0);
  dynamic $body = arg(argv, 1);
  dynamic $at = arg(argv, 2);
  dynamic $segment = callFn(v96_heindel_source_context_heindelProgressionSegment, <dynamic>[$clock, $at]);
  dynamic $first = callFn(v26_western_progressions_readProgressionPosition, <dynamic>[
    $body,
    get($segment, "ephemerisStart"),
    get($segment, "ephemerisStart"),
  ]);
  dynamic $last = callFn(v26_western_progressions_readProgressionPosition, <dynamic>[
    $body,
    get($segment, "ephemerisEnd"),
    get($segment, "ephemerisEnd"),
  ]);
  return <String, dynamic>{
    "longitude": callFn(v96_heindel_source_context_normalize, <dynamic>[
      plus(
        get($first, "longitude"),
        (callFn(v96_heindel_source_context_arc, <dynamic>[(get($last, "longitude") - get($first, "longitude"))]) *
            get($segment, "fraction")),
      ),
    ]),
    "declination": plus(
      get($first, "declination"),
      ((get($last, "declination") - get($first, "declination")) * get($segment, "fraction")),
    ),
  };
  return absent;
}

dynamic v96_heindel_source_context_readHeindelPosition(dynamic self, List argv) {
  dynamic $clock = arg(argv, 0);
  dynamic $body = arg(argv, 1);
  dynamic $at = arg(argv, 2);
  return get(callFn(v96_heindel_source_context_readHeindelCoordinates, <dynamic>[$clock, $body, $at]), "longitude");
  return absent;
}

dynamic v96_heindel_source_context_heindelLinearContacts(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $first = arg(argv, 1);
  dynamic $last = arg(argv, 2);
  dynamic $target = arg(argv, 3);
  dynamic $orb = arg(argv, 4);
  if ((((!truth(relation(get($window, "end"), ">", get($window, "start"))) ||
              !truth(invoke(<dynamic>[$first, $last, $target, $orb], "every", <dynamic>[get(numberFn, "isFinite")]))) ||
          truth(relation($orb, "<", 0))) ||
      truth(relation($orb, ">=", 30)))) {
    throw construct(errorFn, <dynamic>["Invalid Heindel linear contact"]);
  }
  dynamic $delta = callFn(v96_heindel_source_context_arc, <dynamic>[($last - $first)]);
  dynamic $end = plus($first, $delta);
  dynamic $contacts = <dynamic>[];
  for (final loop4 in valuesOf(v96_heindel_source_context_aspects)) {
    dynamic $aspect = loop4;
    {
      for (final loop5 in valuesOf(
        (truth(invoke(<dynamic>[0, 180], "includes", <dynamic>[get($aspect, "angle")]))
            ? <dynamic>[get($aspect, "angle")]
            : <dynamic>[get($aspect, "angle"), (-get($aspect, "angle"))]),
      )) {
        dynamic $offset = loop5;
        {
          dynamic $center = plus(
            $first,
            callFn(v96_heindel_source_context_arc, <dynamic>[(plus($target, $offset) - $first)]),
          );
          dynamic $x = ($first - $center);
          dynamic $y = ($end - $center);
          if (truth(($orb == 0))) {
            if (!truth($delta)) {
              continue;
            }
            dynamic $fraction = ((-$x) / $delta);
            dynamic $at = invoke(mathClass, "round", <dynamic>[
              plus(get($window, "start"), ($fraction * (get($window, "end") - get($window, "start")))),
            ]);
            if ((((truth(relation($fraction, ">=", 0)) && truth(relation($fraction, "<", 1))) &&
                    truth(relation(get($window, "start"), "<=", $at))) &&
                truth(relation($at, "<", get($window, "end"))))) {
              invoke($contacts, "push", <dynamic>[
                <String, dynamic>{
                  "start": $at,
                  "end": $at,
                  "aspectType": get($aspect, "type"),
                  "exactAngle": get($aspect, "angle"),
                  "exactTimes": <dynamic>[$at],
                  "allowedOrb": 0,
                },
              ]);
            }
          } else {
            dynamic $edges = (truth($delta)
                ? invoke(
                    <dynamic>[(((-$orb) - $x) / $delta), (($orb - $x) / $delta)],
                    "sort",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $a = arg(argv, 0);
                        dynamic $b = arg(argv, 1);
                        return ($a - $b);
                      },
                    ],
                  )
                : <dynamic>[(-double.infinity), double.infinity]);
            if ((!truth($delta) && truth(relation(invoke(mathClass, "abs", <dynamic>[$x]), ">", $orb)))) {
              continue;
            }
            dynamic $a = invoke(mathClass, "max", <dynamic>[0, get($edges, keyOf(0))]);
            dynamic $b = invoke(mathClass, "min", <dynamic>[1, get($edges, keyOf(1))]);
            if (!truth(relation($a, "<", $b))) {
              continue;
            }
            dynamic $start = invoke(mathClass, "round", <dynamic>[
              plus(get($window, "start"), ($a * (get($window, "end") - get($window, "start")))),
            ]);
            dynamic $finish = invoke(mathClass, "round", <dynamic>[
              plus(get($window, "start"), ($b * (get($window, "end") - get($window, "start")))),
            ]);
            dynamic $exact = (truth($delta)
                ? invoke(mathClass, "round", <dynamic>[
                    (get($window, "start") - (($x / $delta) * (get($window, "end") - get($window, "start")))),
                  ])
                : absent);
            if (truth(relation($start, "<", $finish))) {
              invoke($contacts, "push", <dynamic>[
                <String, dynamic>{
                  "start": $start,
                  "end": $finish,
                  "aspectType": get($aspect, "type"),
                  "exactAngle": get($aspect, "angle"),
                  "exactTimes":
                      (((truth(($exact != absent)) && truth(relation($start, "<=", $exact))) &&
                          truth(relation($exact, "<", $finish)))
                      ? <dynamic>[$exact]
                      : <dynamic>[]),
                  "allowedOrb": $orb,
                },
              ]);
            }
          }
        }
      }
    }
  }
  return $contacts;
  return absent;
}

dynamic v96_heindel_source_context_appendSolarBand(dynamic self, List argv) {
  dynamic $bands = arg(argv, 0);
  dynamic $band = arg(argv, 1);
  dynamic $segmentStart = arg(argv, 2);
  dynamic $previous = invoke($bands, "findLast", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        both(
          (get($row, "natalTargetId") == get($band, "natalTargetId")),
          () => (get($row, "aspectType") == get($band, "aspectType")),
        ),
        () => (get($row, "end") == $segmentStart),
      );
    },
  ]);
  if ((!truth($previous) || truth((get($band, "start") != $segmentStart)))) {
    invoke($bands, "push", <dynamic>[$band]);
  } else {
    put($previous, "end", get($band, "end"));
    invoke(get($previous, "exactTimes"), "push", <dynamic>[...valuesOf(get($band, "exactTimes"))]);
  }
  return absent;
}

dynamic v96_heindel_source_context_heindelInstantParallels(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $first = arg(argv, 1);
  dynamic $last = arg(argv, 2);
  dynamic $natal = arg(argv, 3);
  dynamic $progressedBody = arg(argv, 4);
  dynamic $natalTargetId = arg(argv, 5);
  dynamic $change = ($last - $first);
  if (!truth($change)) {
    return <dynamic>[];
  }
  dynamic $points = construct(mapFn, <dynamic>[]);
  for (final loop6 in valuesOf(
    construct(setFn, <dynamic>[
      <dynamic>[$natal, (-$natal)],
    ]),
  )) {
    dynamic $target = loop6;
    {
      dynamic $fraction = (($target - $first) / $change);
      if ((truth(relation($fraction, "<", 0)) || truth(relation($fraction, ">=", 1)))) {
        continue;
      }
      dynamic $at = invoke(mathClass, "round", <dynamic>[
        plus(get($window, "start"), ($fraction * (get($window, "end") - get($window, "start")))),
      ]);
      if ((truth(relation($at, ">=", get($window, "end"))) || truth(invoke($points, "has", <dynamic>[$at])))) {
        continue;
      }
      invoke($points, "set", <dynamic>[
        $at,
        <String, dynamic>{
          "start": $at,
          "end": $at,
          "aspectType": "parallel",
          "exactAngle": 0,
          "exactTimes": <dynamic>[$at],
          "allowedOrb": 0,
          "progressedBody": $progressedBody,
          "natalTargetId": $natalTargetId,
          "coordinate": "equatorial_declination_of_date",
          "declination": <String, dynamic>{"progressed": $target, "natal": $natal},
        },
      ]);
    }
  }
  return <dynamic>[...valuesOf(invoke($points, "values", <dynamic>[]))];
  return absent;
}

dynamic v96_heindel_source_context_readHeindelTransitObservation(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  dynamic $aspect = arg(argv, 2);
  dynamic $motion = arg(argv, 3);
  dynamic $soft = either(($aspect == "sextile"), () => ($aspect == "trine"));
  dynamic $hard = either(($aspect == "square"), () => ($aspect == "opposition"));
  if (truth(($body == "Saturn"))) {
    if (truth(($target == "Mercury"))) {
      if ((truth($soft) && truth(($motion == "direct")))) {
        return "favourable";
      }
      if ((truth($hard) && truth(($motion == "retrograde")))) {
        return "adverse";
      }
    } else {
      if ((truth($soft) &&
          truth(invoke(<dynamic>["Sun", "Moon", "Venus", "Jupiter"], "includes", <dynamic>[$target])))) {
        return "no_observed_gain";
      }
    }
  }
  if (((truth(($body == "Jupiter")) &&
          truth(invoke(<dynamic>["Sun", "Moon", "Venus", "Mercury"], "includes", <dynamic>[$target]))) &&
      truth($hard))) {
    return "mild_adverse";
  }
  if (((truth(($body == "Uranus")) &&
          truth(invoke(<dynamic>["Mars", "Moon", "Mercury"], "includes", <dynamic>[$target]))) &&
      truth(($aspect == "conjunction")))) {
    return "hasty_reaction";
  }
  return absent;
  return absent;
}

dynamic v96_heindel_source_context_heindelTransitNature(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  dynamic $aspect = arg(argv, 2);
  dynamic $motion = arg(argv, 3);
  dynamic $natal = arg(argv, 4);
  dynamic $soft = either(($aspect == "sextile"), () => ($aspect == "trine"));
  if ((truth(($body == "Jupiter")) &&
      truth(invoke(<dynamic>["Sun", "Moon", "Venus", "Mercury"], "includes", <dynamic>[$target])))) {
    if ((truth($soft) && truth(get($natal, "support")))) {
      return "favourable";
    }
  }
  if (((truth(($body == "Saturn")) && truth(($target == "Sun"))) &&
      truth(
        invoke(
          <dynamic>["conjunction", "square", "opposition"],
          "includes",
          <dynamic>[
            callFn(stringFn, <dynamic>[$aspect]),
          ],
        ),
      ))) {
    return "adverse";
  }
  if (((truth(($body == "Uranus")) && truth(($target == "Venus"))) &&
      (truth(($aspect == "square")) || truth(($aspect == "opposition"))))) {
    return "adverse";
  }
  if ((truth(($body == "Neptune")) && (truth(($target == "Mercury")) || truth(($target == "Moon"))))) {
    if ((truth($soft) || truth(($aspect == "conjunction")))) {
      return "favourable";
    }
    if ((truth(get($natal, "affliction")) && (truth(($aspect == "square")) || truth(($aspect == "opposition"))))) {
      return "adverse";
    }
  }
  return fallback(
    callFn(v96_heindel_source_context_readHeindelTransitObservation, <dynamic>[$body, $target, $aspect, $motion]),
    () => "unclassified",
  );
  return absent;
}

dynamic v96_heindel_source_context_motionAt(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $at = arg(argv, 1);
  dynamic $step = 600000;
  dynamic $longitude = callFn(v24_solar_transits_readTransitLongitude, <dynamic>[$body, $at]);
  dynamic $before = callFn(v96_heindel_source_context_arc, <dynamic>[
    ($longitude - callFn(v24_solar_transits_readTransitLongitude, <dynamic>[$body, ($at - $step)])),
  ]);
  dynamic $after = callFn(v96_heindel_source_context_arc, <dynamic>[
    (callFn(v24_solar_transits_readTransitLongitude, <dynamic>[$body, plus($at, $step)]) - $longitude),
  ]);
  return ((truth(relation($before, ">", 0)) && truth(relation($after, ">", 0)))
      ? "direct"
      : ((truth(relation($before, "<", 0)) && truth(relation($after, "<", 0))) ? "retrograde" : "stationary"));
  return absent;
}

dynamic v96_heindel_source_context_heindelSamePairNature(dynamic self, List argv) {
  dynamic $direction = arg(argv, 0);
  dynamic $transitingBody = arg(argv, 1);
  dynamic $target = arg(argv, 2);
  dynamic $aspect = arg(argv, 3);
  dynamic $targetNatal = arg(argv, 4);
  dynamic $outerNatal = arg(argv, 5);
  dynamic $soft = either(
    (get($direction, "aspectType") == "sextile"),
    () => (get($direction, "aspectType") == "trine"),
  );
  dynamic $hard = either(
    (get($direction, "aspectType") == "square"),
    () => (get($direction, "aspectType") == "opposition"),
  );
  if ((truth((get($direction, "progressedBody") == "Sun")) && truth(($target == "Sun")))) {
    dynamic $reachesConjunction = (get($direction, "aspectType") == "conjunction");
    dynamic $parallel = both(
      both(
        (get($direction, "aspectType") == "parallel"),
        () => (get($direction, "coordinate") == "equatorial_declination_of_date"),
      ),
      () => (get($direction, "allowedOrb") == 0),
    );
    dynamic $jupiter = ($transitingBody == "Jupiter");
    dynamic $saturn = ($transitingBody == "Saturn");
    dynamic $directionNature = absent;
    if ((truth(get($outerNatal, "affliction")) &&
        (((truth($jupiter) || truth($saturn)) && truth($hard)) ||
            (truth($saturn) && (truth($reachesConjunction) || truth($parallel)))))) {
      ($directionNature = "adverse");
    }
    if (((!truth(get($outerNatal, "affliction")) && truth(get($outerNatal, "support"))) &&
        (((truth($jupiter) || truth($saturn)) && truth($soft)) ||
            (truth($jupiter) && (truth($reachesConjunction) || truth($parallel)))))) {
      ($directionNature = "favourable");
    }
    dynamic $transitNature = callFn(v96_heindel_source_context_heindelTransitNature, <dynamic>[
      $transitingBody,
      $target,
      $aspect,
      absent,
      $targetNatal,
    ]);
    dynamic $transitPolarity = ((truth($jupiter) && truth(($transitNature == "mild_adverse")))
        ? "adverse"
        : $transitNature);
    return <String, dynamic>{
      "transitNature": $transitNature,
      "directionNature": $directionNature,
      "natureRelation":
          ((truth($directionNature) &&
              (truth(($transitPolarity == "favourable")) || truth(($transitPolarity == "adverse"))))
          ? callFn(v96_heindel_source_context_specificRelation, <dynamic>[$directionNature, $transitPolarity])
          : "unclassified"),
    };
  }
  if ((truth(($transitingBody == "Neptune")) && (truth(($target == "Mercury")) || truth(($target == "Moon"))))) {
    dynamic $transitNature = callFn(v96_heindel_source_context_heindelTransitNature, <dynamic>[
      $transitingBody,
      $target,
      $aspect,
      absent,
      $targetNatal,
    ]);
    dynamic $directionNature = absent;
    if (truth(($target == "Mercury"))) {
      ($directionNature = (truth($soft) ? "favourable" : (truth($hard) ? "adverse" : absent)));
    }
    if ((truth((get($direction, "progressedBody") == "Moon")) &&
        truth((get($direction, "natalTargetId") == "Neptune")))) {
      dynamic $parallel = both(
        (get($direction, "aspectType") == "parallel"),
        () => (get($direction, "coordinate") == "equatorial_declination_of_date"),
      );
      if (((truth($soft) && truth(get($outerNatal, "support"))) && !truth(get($outerNatal, "affliction")))) {
        ($directionNature = "favourable");
      }
      if ((((truth($hard) || truth((get($direction, "aspectType") == "conjunction"))) || truth($parallel)) &&
          truth(get($outerNatal, "affliction")))) {
        ($directionNature = "adverse");
      }
    }
    return <String, dynamic>{
      "transitNature": $transitNature,
      "directionNature": $directionNature,
      "natureRelation":
          ((truth($directionNature) &&
              (truth(($transitNature == "favourable")) || truth(($transitNature == "adverse"))))
          ? callFn(v96_heindel_source_context_specificRelation, <dynamic>[$directionNature, $transitNature])
          : "unclassified"),
    };
  }
  if ((((truth(($transitingBody == "Jupiter")) && truth(($target == "Moon"))) &&
          truth((get($direction, "progressedBody") == "Moon"))) &&
      truth((get($direction, "natalTargetId") == "Jupiter")))) {
    dynamic $transitNature = callFn(v96_heindel_source_context_heindelTransitNature, <dynamic>[
      $transitingBody,
      $target,
      $aspect,
      absent,
      $targetNatal,
    ]);
    dynamic $directionNature =
        ((((truth($soft) || truth((get($direction, "aspectType") == "conjunction"))) &&
                truth(get($outerNatal, "support"))) &&
            !truth(get($outerNatal, "affliction")))
        ? "favourable"
        : absent);
    return <String, dynamic>{
      "transitNature": $transitNature,
      "directionNature": $directionNature,
      "natureRelation":
          (((truth($directionNature) && truth(($transitNature == "favourable"))) &&
              !truth(get($targetNatal, "affliction")))
          ? "akin"
          : "unclassified"),
    };
  }
  if (!(((truth(($transitingBody == "Saturn")) && truth(($target == "Mercury"))) ||
          (truth(($transitingBody == "Jupiter")) && (truth(($target == "Mercury")) || truth(($target == "Venus"))))) ||
      (truth(($transitingBody == "Uranus")) && truth(($target == "Venus"))))) {
    return <String, dynamic>{"natureRelation": "unclassified", "transitNature": "unclassified"};
  }
  dynamic $transitNature = callFn(v96_heindel_source_context_heindelTransitNature, <dynamic>[
    $transitingBody,
    $target,
    $aspect,
    (truth(($transitingBody == "Saturn"))
        ? callFn(v96_heindel_source_context_motionAt, <dynamic>[$transitingBody, get($direction, "start")])
        : absent),
    $targetNatal,
  ]);
  dynamic $directionNature = (truth($soft) ? "favourable" : (truth($hard) ? "adverse" : absent));
  return <String, dynamic>{
    "transitNature": $transitNature,
    "directionNature": $directionNature,
    "natureRelation":
        ((truth($directionNature) && (truth(($transitNature == "favourable")) || truth(($transitNature == "adverse"))))
        ? callFn(v96_heindel_source_context_specificRelation, <dynamic>[$directionNature, $transitNature])
        : "unclassified"),
  };
  return absent;
}

dynamic v96_heindel_source_context_specificRelation = (dynamic self, List argv) {
  dynamic $direction = arg(argv, 0);
  dynamic $transit = arg(argv, 1);
  return (truth(($direction == $transit)) ? "akin" : "different");
};
dynamic v96_heindel_source_context_heindelExampleLunarAspects(dynamic self, List argv) {
  dynamic $band = arg(argv, 0);
  if (truth((get($band, "progressedBody") != "Sun"))) {
    return <dynamic>[];
  }
  if ((truth((get($band, "natalTargetId") == "Saturn")) && truth((get($band, "aspectType") == "square")))) {
    return invoke(v96_heindel_source_context_aspects, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $aspect = arg(argv, 0);
        return invoke(<dynamic>["conjunction", "square", "opposition"], "includes", <dynamic>[get($aspect, "type")]);
      },
    ]);
  }
  if ((truth((get($band, "natalTargetId") == "Jupiter")) && truth((get($band, "aspectType") == "trine")))) {
    return invoke(v96_heindel_source_context_aspects, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $aspect = arg(argv, 0);
        return invoke(<dynamic>["sextile", "trine"], "includes", <dynamic>[get($aspect, "type")]);
      },
    ]);
  }
  return <dynamic>[];
  return absent;
}

dynamic v96_heindel_source_context_heindelExampleActivations(dynamic self, List argv) {
  dynamic $solar = arg(argv, 0);
  dynamic $lunar = arg(argv, 1);
  return invoke($solar, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $band = arg(argv, 0);
      dynamic $solarIndex = arg(argv, 1);
      dynamic $permitted =
          invoke(callFn(v96_heindel_source_context_heindelExampleLunarAspects, <dynamic>[$band]), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $aspect = arg(argv, 0);
              return get($aspect, "type");
            },
          ]);
      return invoke($lunar, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $point = arg(argv, 0);
          dynamic $lunarIndex = arg(argv, 1);
          return (((((truth((get($point, "progressedBody") == "Moon")) &&
                              truth(invoke($permitted, "includes", <dynamic>[get($point, "aspectType")]))) &&
                          truth(
                            invoke(
                              <dynamic>["Sun", get($band, "natalTargetId")],
                              "includes",
                              <dynamic>[get($point, "natalTargetId")],
                            ),
                          )) &&
                      truth(relation(get($band, "start"), "<=", get($point, "start")))) &&
                  truth(relation(get($point, "start"), "<", get($band, "end"))))
              ? <dynamic>[
                  <String, dynamic>{
                    "at": get($point, "start"),
                    "solarIndex": $solarIndex,
                    "lunarIndex": $lunarIndex,
                    "solarTarget": get($band, "natalTargetId"),
                    "solarAspect": get($band, "aspectType"),
                    "lunarTarget": get($point, "natalTargetId"),
                    "lunarAspect": get($point, "aspectType"),
                    "exampleGeometryOnly": true,
                  },
                ]
              : <dynamic>[]);
        },
      ]);
      return absent;
    },
  ]);
  return absent;
}

dynamic v96_heindel_source_context_heindelExampleLunationActivations(dynamic self, List argv) {
  dynamic $solar = arg(argv, 0);
  dynamic $lunations = arg(argv, 1);
  dynamic $natal = arg(argv, 2);
  dynamic $allowedOrb = get(v96_heindel_source_context_heindelSourcePolicy, "lunationOrb");
  return invoke($solar, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $band = arg(argv, 0);
      dynamic $solarIndex = arg(argv, 1);
      dynamic $permitted = callFn(v96_heindel_source_context_heindelExampleLunarAspects, <dynamic>[$band]);
      if (!truth(get($permitted, "length"))) {
        return <dynamic>[];
      }
      dynamic $targets = invoke($natal, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $target = arg(argv, 0);
          return either((get($target, "body") == "Sun"), () => (get($target, "body") == get($band, "natalTargetId")));
        },
      ]);
      return invoke(
        invoke($lunations, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $point = arg(argv, 0);
            return both(
              relation(get($band, "start"), "<=", get($point, "at")),
              () => relation(get($point, "at"), "<", get($band, "end")),
            );
          },
        ]),
        "flatMap",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $point = arg(argv, 0);
            return invoke($targets, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $target = arg(argv, 0);
                dynamic $separation = invoke(mathClass, "abs", <dynamic>[
                  callFn(v96_heindel_source_context_arc, <dynamic>[
                    (get($point, "longitude") - get($target, "longitude")),
                  ]),
                ]);
                return invoke($permitted, "flatMap", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $aspect = arg(argv, 0);
                    dynamic $deviation = invoke(mathClass, "abs", <dynamic>[($separation - get($aspect, "angle"))]);
                    return (truth(relation($deviation, "<=", $allowedOrb))
                        ? <dynamic>[
                            <String, dynamic>{
                              "at": get($point, "at"),
                              "solarIndex": $solarIndex,
                              "natalTargetId": get($target, "body"),
                              "aspectType": get($aspect, "type"),
                              "deviation": $deviation,
                              "allowedOrb": $allowedOrb,
                            },
                          ]
                        : <dynamic>[]);
                    return absent;
                  },
                ]);
                return absent;
              },
            ]);
          },
        ],
      );
      return absent;
    },
  ]);
  return absent;
}

dynamic v96_heindel_source_context_buildHeindelSourceContext(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $chart = arg(argv, 1);
  if ((((!truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "start")])) ||
              !truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "end")]))) ||
          truth(relation(get($window, "end"), "<=", get($window, "start")))) ||
      truth(relation((get($window, "end") - get($window, "start")), ">", (368 * v96_heindel_source_context_day))))) {
    throw construct(errorFn, <dynamic>["Invalid Heindel window"]);
  }
  dynamic $birth = callFn(v26_western_progressions_readProgressionBirth, <dynamic>[$chart]);
  if (truth((get($birth, "status") != "ready"))) {
    return <String, dynamic>{...fields($birth), "policy": v96_heindel_source_context_heindelSourcePolicy};
  }
  if (truth(relation(get($window, "start"), "<=", plus(get($birth, "birthAt"), 60000)))) {
    return <String, dynamic>{"status": "before_birth", "policy": v96_heindel_source_context_heindelSourcePolicy};
  }
  dynamic $clock = callFn(v96_heindel_source_context_heindelCalculationDate, <dynamic>[
    get($birth, "birthAt"),
    maybeGet($chart, "birthContext"),
  ]);
  dynamic $natal = invoke(v96_heindel_source_context_targets, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $body = arg(argv, 0);
      final temp7 = callFn(v26_western_progressions_readProgressionPosition, <dynamic>[
        $body,
        get($birth, "birthAt"),
        get($birth, "birthAt"),
      ]);
      dynamic $longitude = get(temp7, "longitude");
      dynamic $declination = get(temp7, "declination");
      return <String, dynamic>{
        ...fields(callFn(v96_heindel_source_context_readHeindelNatalPower, <dynamic>[$body, $longitude])),
        "declination": $declination,
      };
      return absent;
    },
  ]);
  dynamic $cache = construct(mapFn, <dynamic>[]);
  dynamic $coordinates = (dynamic self, List argv) {
    dynamic $body = arg(argv, 0);
    dynamic $at = arg(argv, 1);
    dynamic $key = plus(plus($body, ":"), $at);
    if (!truth(invoke($cache, "has", <dynamic>[$key]))) {
      invoke($cache, "set", <dynamic>[
        $key,
        callFn(v96_heindel_source_context_readHeindelCoordinates, <dynamic>[$clock, $body, $at]),
      ]);
    }
    return invoke($cache, "get", <dynamic>[$key]);
    return absent;
  };
  dynamic $position = (dynamic self, List argv) {
    dynamic $body = arg(argv, 0);
    dynamic $at = arg(argv, 1);
    return get(callFn($coordinates, <dynamic>[$body, $at]), "longitude");
  };
  dynamic $natalNeptune = invoke($natal, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "body") == "Neptune");
    },
  ]);
  dynamic $solarParallelTargets = invoke($natal, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return either((get($row, "body") == "Jupiter"), () => (get($row, "body") == "Saturn"));
    },
  ]);
  dynamic $solar = <dynamic>[];
  dynamic $lunar = <dynamic>[];
  dynamic $planetary = <dynamic>[];
  dynamic $outer = <dynamic>[];
  dynamic $solarParallels = <dynamic>[];
  dynamic $angles = <dynamic>[];
  if (truth((get(callFn(v36_western_houses_readWesternHouseFrame, <dynamic>[$chart]), "status") == "ready"))) {
    final temp8 = get(get(get($chart, "western"), "rawResult"), keyOf(0));
    dynamic $ascendant = get(temp8, "ascendant");
    dynamic $midheaven = get(temp8, "midheaven");
    invoke($angles, "push", <dynamic>[
      <String, dynamic>{"id": "ASC", "longitude": $ascendant},
      <String, dynamic>{"id": "MC", "longitude": $midheaven},
    ]);
  }
  dynamic $solarAngles = <dynamic>[];
  {
    dynamic $start = get($window, "start");
    for (; truth(relation($start, "<", get($window, "end")));) {
      dynamic $end = invoke(mathClass, "min", <dynamic>[
        get($window, "end"),
        get(callFn(v96_heindel_source_context_heindelProgressionSegment, <dynamic>[$clock, $start]), "end"),
      ]);
      for (final loop9 in valuesOf($angles)) {
        final temp10 = loop9;
        dynamic $id = get(temp10, "id");
        dynamic $longitude = get(temp10, "longitude");
        {
          dynamic $bands = callFn(v96_heindel_source_context_heindelLinearContacts, <dynamic>[
            <String, dynamic>{"start": $start, "end": $end},
            callFn($position, <dynamic>["Sun", $start]),
            callFn($position, <dynamic>["Sun", $end]),
            $longitude,
            get(v96_heindel_source_context_heindelSourcePolicy, "solarOrb"),
          ]);
          for (final loop11 in valuesOf($bands)) {
            dynamic $band = loop11;
            {
              if ((truth((get($band, "aspectType") == "square")) ||
                  truth((get($band, "aspectType") == "opposition")))) {
                callFn(v96_heindel_source_context_appendSolarBand, <dynamic>[
                  $solarAngles,
                  <String, dynamic>{...fields($band), "natalTargetId": $id, "natalLongitude": $longitude},
                  $start,
                ]);
              }
            }
          }
        }
      }
      invoke($lunar, "push", <dynamic>[
        ...valuesOf(
          callFn(v96_heindel_source_context_heindelInstantParallels, <dynamic>[
            <String, dynamic>{"start": $start, "end": $end},
            get(callFn($coordinates, <dynamic>["Moon", $start]), "declination"),
            get(callFn($coordinates, <dynamic>["Moon", $end]), "declination"),
            get($natalNeptune, "declination"),
            "Moon",
            "Neptune",
          ]),
        ),
      ]);
      for (final loop12 in valuesOf($solarParallelTargets)) {
        dynamic $target = loop12;
        {
          invoke($solarParallels, "push", <dynamic>[
            ...valuesOf(
              callFn(v96_heindel_source_context_heindelInstantParallels, <dynamic>[
                <String, dynamic>{"start": $start, "end": $end},
                get(callFn($coordinates, <dynamic>["Sun", $start]), "declination"),
                get(callFn($coordinates, <dynamic>["Sun", $end]), "declination"),
                get($target, "declination"),
                "Sun",
                get($target, "body"),
              ]),
            ),
          ]);
        }
      }
      for (final loop13 in valuesOf(v96_heindel_source_context_targets)) {
        dynamic $body = loop13;
        {
          for (final loop14 in valuesOf($natal)) {
            dynamic $target = loop14;
            {
              if (truth(($body == get($target, "body")))) {
                continue;
              }
              dynamic $rows = callFn(v96_heindel_source_context_heindelLinearContacts, <dynamic>[
                <String, dynamic>{"start": $start, "end": $end},
                callFn($position, <dynamic>[$body, $start]),
                callFn($position, <dynamic>[$body, $end]),
                get($target, "longitude"),
                (truth(($body == "Sun")) ? get(v96_heindel_source_context_heindelSourcePolicy, "solarOrb") : 0),
              ]);
              for (final loop15 in valuesOf($rows)) {
                dynamic $row = loop15;
                {
                  dynamic $contact = <String, dynamic>{
                    ...fields($row),
                    "progressedBody": $body,
                    "natalTargetId": get($target, "body"),
                  };
                  if (truth(($body == "Sun"))) {
                    callFn(v96_heindel_source_context_appendSolarBand, <dynamic>[$solar, $contact, $start]);
                  } else {
                    if (truth(($body == "Moon"))) {
                      invoke($lunar, "push", <dynamic>[$contact]);
                    } else {
                      if (((truth(($body == "Mercury")) || truth(($body == "Venus"))) || truth(($body == "Mars")))) {
                        invoke($planetary, "push", <dynamic>[$contact]);
                      } else {
                        invoke($outer, "push", <dynamic>[$contact]);
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
      ($start = $end);
    }
  }
  invoke($solar, "sort", <dynamic>[
    (dynamic self, List argv) {
      dynamic $a = arg(argv, 0);
      dynamic $b = arg(argv, 1);
      return either(
        (get($a, "start") - get($b, "start")),
        () => invoke(get($a, "natalTargetId"), "localeCompare", <dynamic>[get($b, "natalTargetId")]),
      );
    },
  ]);
  invoke($lunar, "sort", <dynamic>[
    (dynamic self, List argv) {
      dynamic $a = arg(argv, 0);
      dynamic $b = arg(argv, 1);
      return either(
        (get($a, "start") - get($b, "start")),
        () => invoke(get($a, "natalTargetId"), "localeCompare", <dynamic>[get($b, "natalTargetId")]),
      );
    },
  ]);
  invoke($planetary, "sort", <dynamic>[
    (dynamic self, List argv) {
      dynamic $a = arg(argv, 0);
      dynamic $b = arg(argv, 1);
      return either(
        (get($a, "start") - get($b, "start")),
        () => invoke(get($a, "natalTargetId"), "localeCompare", <dynamic>[get($b, "natalTargetId")]),
      );
    },
  ]);
  dynamic $sampleAt = invoke(mathClass, "floor", <dynamic>[(plus(get($window, "start"), get($window, "end")) / 2)]);
  dynamic $natalPairs = invoke($natal, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $first = arg(argv, 0);
      dynamic $i = arg(argv, 1);
      return invoke(invoke($natal, "slice", <dynamic>[plus($i, 1)]), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $second = arg(argv, 0);
          return callFn(v96_heindel_source_context_readHeindelNatalPair, <dynamic>[$first, $second]);
        },
      ]);
    },
  ]);
  dynamic $lunationWindows = callFn(v63_western_time_links_buildLunationWindows, <dynamic>[$window]);
  dynamic $lunations = invoke(
    invoke($lunationWindows, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          relation(get($window, "start"), "<=", get($row, "newMoonAt")),
          () => relation(get($row, "newMoonAt"), "<", get($window, "end")),
        );
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          "at": get($row, "newMoonAt"),
          "longitude": get($row, "longitude"),
          "natalSeparations": invoke($natal, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $target = arg(argv, 0);
              return <String, dynamic>{
                "body": get($target, "body"),
                "separation": invoke(mathClass, "abs", <dynamic>[
                  callFn(v96_heindel_source_context_arc, <dynamic>[
                    (get($row, "longitude") - get($target, "longitude")),
                  ]),
                ]),
              };
            },
          ]),
        };
      },
    ],
  );
  return <String, dynamic>{
    "status": "ready",
    "policy": v96_heindel_source_context_heindelSourcePolicy,
    "window": $window,
    "clock": $clock,
    "natal": $natal,
    "natalPairs": $natalPairs,
    "sampleAt": $sampleAt,
    "progressed": invoke(v96_heindel_source_context_principal, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $body = arg(argv, 0);
        return <String, dynamic>{
          "body": $body,
          "longitude": callFn($position, <dynamic>[$body, $sampleAt]),
        };
      },
    ]),
    "solar": $solar,
    "solarAngles": $solarAngles,
    "solarParallels": $solarParallels,
    "lunar": $lunar,
    "planetary": $planetary,
    "outer": $outer,
    "lunations": $lunations,
    "lunationWindows": $lunationWindows,
    "activations": callFn(v96_heindel_source_context_heindelExampleActivations, <dynamic>[$solar, $lunar]),
    "lunationActivations": callFn(v96_heindel_source_context_heindelExampleLunationActivations, <dynamic>[
      $solar,
      $lunations,
      $natal,
    ]),
  };
  return absent;
}

dynamic v96_heindel_source_context_matchingTransitLunations(dynamic self, List argv) {
  dynamic $source = arg(argv, 0);
  dynamic $window = arg(argv, 1);
  dynamic $transitBody = arg(argv, 2);
  dynamic $natalLongitude = arg(argv, 3);
  dynamic $aspectType = arg(argv, 4);
  dynamic $aspect = invoke(v96_heindel_source_context_aspects, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "type") == $aspectType);
    },
  ]);
  if (!truth($aspect)) {
    return <dynamic>[];
  }
  final temp16 = v96_heindel_source_context_heindelSourcePolicy;
  dynamic $fellowshipTransitOrb = get(temp16, "fellowshipTransitOrb");
  dynamic $lunationOrb = get(temp16, "lunationOrb");
  return invoke(get($source, "lunationWindows"), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp17 = arg(argv, 0);
      dynamic $at = get(temp17, "newMoonAt");
      dynamic $nextNewMoonAt = get(temp17, "nextNewMoonAt");
      dynamic $longitude = get(temp17, "longitude");
      if ((((truth(relation($at, "<", get(get($source, "clock"), "birthAt"))) ||
                  truth(relation($at, ">=", get($window, "end")))) ||
              truth(relation(get($window, "start"), ">=", $nextNewMoonAt))) ||
          (truth(relation($at, "<", get($window, "start"))) &&
              truth((get($window, "start") != get(get($source, "window"), "start")))))) {
        return <dynamic>[];
      }
      dynamic $transitLongitude = callFn(v24_solar_transits_readTransitLongitude, <dynamic>[$transitBody, $at]);
      dynamic $direction = invoke(mathClass, "sign", <dynamic>[
        callFn(v96_heindel_source_context_arc, <dynamic>[($transitLongitude - $natalLongitude)]),
      ]);
      dynamic $centre = plus($natalLongitude, ($direction * get($aspect, "angle")));
      dynamic $natalDeviation = invoke(mathClass, "abs", <dynamic>[
        callFn(v96_heindel_source_context_arc, <dynamic>[($longitude - $centre)]),
      ]);
      dynamic $transitDeviation = invoke(mathClass, "abs", <dynamic>[
        callFn(v96_heindel_source_context_arc, <dynamic>[($transitLongitude - $centre)]),
      ]);
      dynamic $phaseTransitDeviation = invoke(mathClass, "abs", <dynamic>[
        callFn(v96_heindel_source_context_arc, <dynamic>[($longitude - $transitLongitude)]),
      ]);
      return (((truth(relation($natalDeviation, "<=", $lunationOrb)) &&
                  truth(relation($transitDeviation, "<=", $fellowshipTransitOrb))) &&
              truth(relation($phaseTransitDeviation, "<=", $fellowshipTransitOrb)))
          ? <dynamic>[
              <String, dynamic>{
                "at": $at,
                "nextNewMoonAt": $nextNewMoonAt,
                "natalDeviation": $natalDeviation,
                "transitDeviation": $transitDeviation,
                "phaseTransitDeviation": $phaseTransitDeviation,
              },
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  return absent;
}

dynamic v96_heindel_source_context_heindelTransitFacts(dynamic self, List argv) {
  dynamic $facts = arg(argv, 0);
  dynamic $all = invoke($facts, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $f = arg(argv, 0);
      return both(
        both(
          both((get($f, "method") == "western"), () => (get($f, "completeness") == "complete")),
          () => (get($f, "scope") == "transit"),
        ),
        () => invoke(<dynamic>["aspect_interval", "aspect_exact"], "includes", <dynamic>[get($f, "factType")]),
      );
    },
  ]);
  if (!truth(get($all, "length"))) {
    return <dynamic>[];
  }
  dynamic $identity = (dynamic self, List argv) {
    dynamic $f = arg(argv, 0);
    return invoke(jsonClass, "stringify", <dynamic>[
      <dynamic>[
        get($f, "calculationRunId"),
        get($f, "natalChartSnapshotId"),
        get($f, "profileId"),
        get($f, "periodType"),
      ],
    ]);
  };
  dynamic $scope = callFn($identity, <dynamic>[get($all, keyOf(0))]);
  return (((!truth(get(get($all, keyOf(0)), "calculationRunId")) ||
              !truth(get(get($all, keyOf(0)), "natalChartSnapshotId"))) ||
          truth(
            invoke($all, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $f = arg(argv, 0);
                return (callFn($identity, <dynamic>[$f]) != $scope);
              },
            ]),
          ))
      ? <dynamic>[]
      : $all);
  return absent;
}

dynamic v96_heindel_source_context_linkHeindelSaturnAngleTransits(dynamic self, List argv) {
  dynamic $source = arg(argv, 0);
  dynamic $facts = arg(argv, 1);
  if (!truth(get(get($source, "solarAngles"), "length"))) {
    return <dynamic>[];
  }
  dynamic $transits = callFn(v96_heindel_source_context_heindelTransitFacts, <dynamic>[$facts]);
  return invoke($transits, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $fact = arg(argv, 0);
      dynamic $p = get($fact, "normalizedPayload");
      dynamic $start = invoke(dateFn, "parse", <dynamic>[get($fact, "activeFrom")]);
      dynamic $end = invoke(dateFn, "parse", <dynamic>[get($fact, "activeTo")]);
      if ((((((((truth((get($fact, "factType") != "aspect_interval")) || truth((get($p, "transitBody") != "Saturn"))) ||
                              truth((get($p, "aspectType") != "conjunction"))) ||
                          truth((get($p, "natalTargetType") != "angle"))) ||
                      truth((get($p, "zodiac") != "tropical"))) ||
                  truth((kindOf(get($p, "natalLongitude")) != "number"))) ||
              !truth(invoke(numberFn, "isFinite", <dynamic>[get($p, "natalLongitude")]))) ||
          !((truth(relation(get(get($source, "window"), "start"), "<=", $start)) &&
                  truth(relation($start, "<", $end))) &&
              truth(relation($end, "<=", get(get($source, "window"), "end")))))) {
        return <dynamic>[];
      }
      dynamic $longitude = get($p, "natalLongitude");
      return invoke(get($source, "solarAngles"), "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $band = arg(argv, 0);
          if ((truth((get($band, "natalTargetId") != get($p, "natalTargetId"))) ||
              truth(
                relation(
                  invoke(mathClass, "abs", <dynamic>[
                    callFn(v96_heindel_source_context_arc, <dynamic>[(get($band, "natalLongitude") - $longitude)]),
                  ]),
                  ">",
                  0.02,
                ),
              ))) {
            return <dynamic>[];
          }
          dynamic $from = invoke(mathClass, "max", <dynamic>[$start, get($band, "start")]);
          dynamic $to = invoke(mathClass, "min", <dynamic>[$end, get($band, "end")]);
          if (truth(relation($from, ">=", $to))) {
            return <dynamic>[];
          }
          dynamic $exactPasses = invoke($transits, "flatMap", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pass = arg(argv, 0);
              if ((((((truth((get($pass, "factType") != "aspect_exact")) || !truth(get($fact, "parentSignalId"))) ||
                              truth((get($pass, "parentSignalId") != get($fact, "parentSignalId")))) ||
                          truth((get($pass, "activeFrom") != get($fact, "activeFrom")))) ||
                      truth((get($pass, "activeTo") != get($fact, "activeTo")))) ||
                  !truth(
                    invoke(get($pass, "sourceFactIds"), "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $id = arg(argv, 0);
                        return invoke(get($fact, "sourceFactIds"), "includes", <dynamic>[$id]);
                      },
                    ]),
                  ))) {
                return <dynamic>[];
              }
              dynamic $at = invoke(dateFn, "parse", <dynamic>[fallback(get($pass, "exactInstant"), () => "")]);
              return ((truth(relation($from, "<=", $at)) && truth(relation($at, "<", $to)))
                  ? <dynamic>[$at]
                  : <dynamic>[]);
              return absent;
            },
          ]);
          return <dynamic>[
            <String, dynamic>{
              "start": $from,
              "end": $to,
              "band": $band,
              "sourceFactIds": get($fact, "sourceFactIds"),
              "exactPasses": $exactPasses,
            },
          ];
          return absent;
        },
      ]);
      return absent;
    },
  ]);
  return absent;
}

dynamic v96_heindel_source_context_linkHeindelTransits(dynamic self, List argv) {
  dynamic $source = arg(argv, 0);
  dynamic $facts = arg(argv, 1);
  dynamic $all = callFn(v96_heindel_source_context_heindelTransitFacts, <dynamic>[$facts]);
  dynamic $directions = <dynamic>[
    ...valuesOf(get($source, "solar")),
    ...valuesOf(get($source, "solarParallels")),
    ...valuesOf(get($source, "lunar")),
    ...valuesOf(get($source, "planetary")),
    ...valuesOf(get($source, "outer")),
  ];
  dynamic $sun = invoke(get($source, "natal"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "body") == "Sun");
    },
  ]);
  dynamic $financeContact = maybeInvoke(
    maybeGet(
      invoke(get($source, "natalPairs"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both((get($row, "first") == "Sun"), () => (get($row, "second") == "Jupiter"));
        },
      ]),
      "contacts",
    ),
    "find",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $contact = arg(argv, 0);
        return both(
          (get($contact, "band") == "standard"),
          () => invoke(<dynamic>["sextile", "trine"], "includes", <dynamic>[get($contact, "aspectType")]),
        );
      },
    ],
  );
  dynamic $financeAfflicted = both(
    $financeContact,
    () => invoke(get($source, "natalPairs"), "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return invoke(get($pair, "contacts"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $contact = arg(argv, 0);
            return both(
              (get($contact, "band") == "standard"),
              () => invoke(get($contact, "affected"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $body = arg(argv, 0);
                  return either(($body == "Sun"), () => ($body == "Jupiter"));
                },
              ]),
            );
          },
        ]);
      },
    ]),
  );
  dynamic $financialSupport = (truth($financeContact) ? (truth($financeAfflicted) ? "mixed" : "supported") : "absent");
  return invoke($all, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $fact = arg(argv, 0);
      dynamic $p = get($fact, "normalizedPayload");
      dynamic $target = invoke(get($source, "natal"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "body") == get($p, "natalTargetId"));
        },
      ]);
      dynamic $start = invoke(dateFn, "parse", <dynamic>[get($fact, "activeFrom")]);
      dynamic $end = invoke(dateFn, "parse", <dynamic>[get($fact, "activeTo")]);
      if ((((((((!truth(
                                    invoke(
                                      <dynamic>["Jupiter", "Saturn", "Uranus", "Neptune"],
                                      "includes",
                                      <dynamic>[
                                        callFn(stringFn, <dynamic>[get($p, "transitBody")]),
                                      ],
                                    ),
                                  ) ||
                                  !truth($target)) ||
                              truth((get($p, "natalTargetType") != "planet"))) ||
                          truth((get($p, "zodiac") != "tropical"))) ||
                      truth((kindOf(get($p, "natalLongitude")) != "number"))) ||
                  !truth(invoke(numberFn, "isFinite", <dynamic>[get($p, "natalLongitude")]))) ||
              truth(
                relation(
                  invoke(mathClass, "abs", <dynamic>[
                    callFn(v96_heindel_source_context_arc, <dynamic>[
                      (get($p, "natalLongitude") - get($target, "longitude")),
                    ]),
                  ]),
                  ">",
                  0.02,
                ),
              )) ||
          !((truth(relation(get(get($source, "window"), "start"), "<=", $start)) &&
                  truth(relation($start, "<", $end))) &&
              truth(relation($end, "<=", get(get($source, "window"), "end")))))) {
        return <dynamic>[];
      }
      dynamic $exactAt = (truth((get($fact, "exactInstant") == absent))
          ? absent
          : invoke(dateFn, "parse", <dynamic>[get($fact, "exactInstant")]));
      if ((truth((get($fact, "factType") == "aspect_exact")) &&
          (truth(($exactAt == absent)) ||
              !(truth(relation($start, "<=", $exactAt)) && truth(relation($exactAt, "<", $end)))))) {
        return <dynamic>[];
      }
      dynamic $transitingNatal = invoke(get($source, "natal"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "body") == get($p, "transitBody"));
        },
      ]);
      dynamic $natalAspectEvidence = invoke(get($source, "natalPairs"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both(
            get(get($row, "contacts"), "length"),
            () => invoke(
              <dynamic>[get($row, "first"), get($row, "second")],
              "some",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $body = arg(argv, 0);
                  return either(($body == get($target, "body")), () => ($body == get($transitingNatal, "body")));
                },
              ],
            ),
          );
        },
      ]);
      dynamic $targetContacts = invoke(
        invoke($natalAspectEvidence, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return either(
              (get($row, "first") == get($target, "body")),
              () => (get($row, "second") == get($target, "body")),
            );
          },
        ]),
        "flatMap",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return invoke(get($row, "contacts"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $aspect = arg(argv, 0);
                return (get($aspect, "band") == "standard");
              },
            ]);
          },
        ],
      );
      dynamic $natalTargetHasSupport = invoke($targetContacts, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $aspect = arg(argv, 0);
          return (get($aspect, "assessment") == "support");
        },
      ]);
      dynamic $natalTargetHasAffliction = invoke($targetContacts, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $aspect = arg(argv, 0);
          return invoke(get($aspect, "affected"), "includes", <dynamic>[get($target, "body")]);
        },
      ]);
      dynamic $checksFinancialSupport = both(
        both(
          both(($exactAt != absent), () => (get($transitingNatal, "body") == "Jupiter")),
          () => invoke(<dynamic>["Sun", "Moon", "Venus", "Mercury"], "includes", <dynamic>[get($target, "body")]),
        ),
        () => invoke(
          <dynamic>["sextile", "trine"],
          "includes",
          <dynamic>[
            callFn(stringFn, <dynamic>[get($p, "aspectType")]),
          ],
        ),
      );
      dynamic $outerContacts = invoke(
        invoke($natalAspectEvidence, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return either(
              (get($row, "first") == get($transitingNatal, "body")),
              () => (get($row, "second") == get($transitingNatal, "body")),
            );
          },
        ]),
        "flatMap",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return invoke(get($row, "contacts"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $aspect = arg(argv, 0);
                return (get($aspect, "band") == "standard");
              },
            ]);
          },
        ],
      );
      dynamic $natalOuterSupport = invoke($outerContacts, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $aspect = arg(argv, 0);
          return (get($aspect, "assessment") == "support");
        },
      ]);
      dynamic $natalOuterAffliction = invoke($outerContacts, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $aspect = arg(argv, 0);
          return invoke(get($aspect, "affected"), "includes", <dynamic>[get($transitingNatal, "body")]);
        },
      ]);
      dynamic $targetNatal = <String, dynamic>{
        "support": $natalTargetHasSupport,
        "affliction": $natalTargetHasAffliction,
      };
      dynamic $outerNatal = <String, dynamic>{"support": $natalOuterSupport, "affliction": $natalOuterAffliction};
      dynamic $mercuryOffset = (truth((get($target, "body") == "Mercury"))
          ? callFn(v96_heindel_source_context_arc, <dynamic>[(get($target, "longitude") - get($sun, "longitude"))])
          : absent);
      dynamic $directionContacts = invoke(
        invoke($directions, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $direction = arg(argv, 0);
            return either(
              both(
                (get($direction, "progressedBody") == get($target, "body")),
                () => (get($direction, "natalTargetId") == get($transitingNatal, "body")),
              ),
              () => both(
                (get($direction, "progressedBody") == get($transitingNatal, "body")),
                () => (get($direction, "natalTargetId") == get($target, "body")),
              ),
            );
          },
        ]),
        "flatMap",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $direction = arg(argv, 0);
            final temp18 = $direction;
            dynamic $allowedOrb = get(temp18, "allowedOrb");
            dynamic $details = omit(temp18, ["allowedOrb"]);
            dynamic $point = ($allowedOrb == 0);
            dynamic $from = invoke(mathClass, "max", <dynamic>[$start, get($direction, "start")]);
            dynamic $to = invoke(mathClass, "min", <dynamic>[
              $end,
              (truth($point) ? plus(get($direction, "start"), 1) : get($direction, "end")),
            ]);
            if (truth(relation($from, ">=", $to))) {
              return <dynamic>[];
            }
            dynamic $nature = callFn(v96_heindel_source_context_heindelSamePairNature, <dynamic>[
              $direction,
              get($transitingNatal, "body"),
              get($target, "body"),
              get($p, "aspectType"),
              $targetNatal,
              $outerNatal,
            ]);
            if ((truth((get($direction, "aspectType") != get($p, "aspectType"))) &&
                truth((get($nature, "natureRelation") == "unclassified")))) {
              return <dynamic>[];
            }
            dynamic $lunationActivations =
                ((!truth($point) &&
                    truth(
                      get(
                        callFn(v96_heindel_source_context_heindelExampleLunarAspects, <dynamic>[$direction]),
                        "length",
                      ),
                    ))
                ? invoke(get($source, "lunationActivations"), "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $activation = arg(argv, 0);
                      return both(
                        both(
                          (get(get($source, "solar"), keyOf(get($activation, "solarIndex"))) == $direction),
                          () => relation($from, "<=", get($activation, "at")),
                        ),
                        () => relation(get($activation, "at"), "<", $to),
                      );
                    },
                  ])
                : absent);
            return <dynamic>[
              <String, dynamic>{
                ...fields($details),
                ...fields($nature),
                "start": $from,
                "end": $to,
                "directionKind": (truth($point) ? "exact_point" : "solar_band"),
                "allowedOrb": $allowedOrb,
                "exactTimes": invoke(get($direction, "exactTimes"), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $at = arg(argv, 0);
                    return both(relation($from, "<=", $at), () => relation($at, "<", $to));
                  },
                ]),
                "lunationActivations": $lunationActivations,
              },
            ];
            return absent;
          },
        ],
      );
      if ((truth((get($fact, "factType") == "aspect_interval")) && truth((get($target, "body") == "Sun")))) {
        for (final loop19 in valuesOf(get($source, "activations"))) {
          dynamic $activation = loop19;
          {
            final temp20 = $activation;
            dynamic $at = get(temp20, "at");
            dynamic $solarTarget = get(temp20, "solarTarget");
            dynamic $lunarTarget = get(temp20, "lunarTarget");
            dynamic $lunarAspect = get(temp20, "lunarAspect");
            if ((truth(($solarTarget != get($transitingNatal, "body"))) ||
                !(truth(relation($start, "<=", $at)) && truth(relation($at, "<", $end))))) {
              continue;
            }
            if (((truth(($solarTarget == "Saturn")) && truth(($lunarTarget == "Sun"))) &&
                truth(($lunarAspect == "conjunction")))) {
              continue;
            }
            dynamic $solar = get(get($source, "solar"), keyOf(get($activation, "solarIndex")));
            dynamic $nature = callFn(v96_heindel_source_context_heindelSamePairNature, <dynamic>[
              $solar,
              get($transitingNatal, "body"),
              get($target, "body"),
              get($p, "aspectType"),
              $targetNatal,
              $outerNatal,
            ]);
            if (truth((get($nature, "natureRelation") != "akin"))) {
              continue;
            }
            invoke($directionContacts, "push", <dynamic>[
              <String, dynamic>{
                ...fields($solar),
                ...fields($nature),
                "start": $at,
                "end": plus($at, 1),
                "exactTimes": <dynamic>[],
                "directionKind": "solar_lunar_direction_activation",
                "lunarDirectionActivation": <String, dynamic>{
                  "at": $at,
                  "natalTargetId": $lunarTarget,
                  "aspectType": $lunarAspect,
                },
              },
            ]);
          }
        }
      }
      dynamic $transitLunationActivations = (truth((get($fact, "factType") == "aspect_interval"))
          ? callFn(v96_heindel_source_context_matchingTransitLunations, <dynamic>[
              $source,
              <String, dynamic>{"start": $start, "end": $end},
              get($transitingNatal, "body"),
              get($target, "longitude"),
              get($p, "aspectType"),
            ])
          : <dynamic>[]);
      return <dynamic>[
        <String, dynamic>{
          "start": $start,
          "end": $end,
          "exactAt": $exactAt,
          "kind": (truth((get($fact, "factType") == "aspect_exact")) ? "exact" : "interval"),
          "profile": get(v96_heindel_source_context_heindelSourcePolicy, "profile"),
          "dateBasis": get(get($source, "clock"), "dateBasis"),
          "sourceClockVerified": false,
          "geometryOnly": true,
          "transitBody": get($p, "transitBody"),
          "natalTargetId": get($target, "body"),
          "natalLongitude": get($target, "longitude"),
          "transitNatalLongitude": get($p, "natalLongitude"),
          "aspectType": get($p, "aspectType"),
          "transitMotion": get($p, "transitMotion"),
          "transitAllowedOrb": get($p, "allowedOrb"),
          "transitNature": (truth(($exactAt == absent))
              ? absent
              : callFn(v96_heindel_source_context_heindelTransitNature, <dynamic>[
                  get($transitingNatal, "body"),
                  get($target, "body"),
                  get($p, "aspectType"),
                  get($p, "transitMotion"),
                  $targetNatal,
                ])),
          "passIndex": get($p, "passIndex"),
          "transitFactId": get($fact, "factId"),
          "sourceFactIds": get($fact, "sourceFactIds"),
          "natalWitnessProfile": get(v96_heindel_source_context_heindelSourcePolicy, "natalWitnessProfile"),
          "natalPowers": <dynamic>[$target, $transitingNatal],
          "natalAspectProfile": get(v96_heindel_source_context_heindelSourcePolicy, "natalAspectProfile"),
          "natalAspectEvidence": $natalAspectEvidence,
          "natalTargetHasSupport": $natalTargetHasSupport,
          "natalTargetHasAffliction": $natalTargetHasAffliction,
          "natalSunJupiterFinancialSupport": (truth($checksFinancialSupport) ? $financialSupport : absent),
          "natalSunJupiterFinanceContact": ((truth($checksFinancialSupport) && truth($financeContact))
              ? <String, dynamic>{
                  "first": "Sun",
                  "second": "Jupiter",
                  "aspectType": get($financeContact, "aspectType"),
                  "deviation": get($financeContact, "deviation"),
                }
              : absent),
          "mercuryToSun": (truth(($mercuryOffset == absent))
              ? absent
              : <String, dynamic>{
                  "offset": $mercuryOffset,
                  "withinThreeDegrees": relation(invoke(mathClass, "abs", <dynamic>[$mercuryOffset]), "<", 3),
                }),
          "directionContacts": $directionContacts,
          "transitLunationActivations": $transitLunationActivations,
          "solar": invoke(get($source, "solar"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $band = arg(argv, 0);
              return both(relation(get($band, "start"), "<", $end), () => relation($start, "<", get($band, "end")));
            },
          ]),
          "lunar": invoke(get($source, "lunar"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $point = arg(argv, 0);
              return both(
                relation($start, "<=", get($point, "start")),
                () => relation(get($point, "start"), "<", $end),
              );
            },
          ]),
          "lunations": invoke(get($source, "lunations"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $point = arg(argv, 0);
              return both(relation($start, "<=", get($point, "at")), () => relation(get($point, "at"), "<", $end));
            },
          ]),
          "activations": invoke(get($source, "activations"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $point = arg(argv, 0);
              return both(relation($start, "<=", get($point, "at")), () => relation(get($point, "at"), "<", $end));
            },
          ]),
          "solarActiveAtExact": (truth(($exactAt == absent))
              ? absent
              : invoke(
                  invoke(get($source, "solar"), "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $b = arg(argv, 0);
                      return both(
                        relation(get($b, "start"), "<=", $exactAt),
                        () => relation($exactAt, "<", get($b, "end")),
                      );
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $b = arg(argv, 0);
                      return <String, dynamic>{
                        "natalTargetId": get($b, "natalTargetId"),
                        "aspectType": get($b, "aspectType"),
                      };
                    },
                  ],
                )),
        },
      ];
      return absent;
    },
  ]);
  return absent;
}
