// GENERATED from src/features/fortune/control/ptolemy-times.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v60_ptolemy_times_day = 86400000;
dynamic v60_ptolemy_times_normalize = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return remainder(plus(remainder($value, 360), 360), 360);
};
dynamic v60_ptolemy_times_sign = (dynamic self, List argv) {
  dynamic $longitude = arg(argv, 0);
  return invoke(mathClass, "floor", <dynamic>[($longitude / 30)]);
};
dynamic v60_ptolemy_times_classicalBodies = <dynamic>["Sun", "Moon", "Mercury", "Venus", "Mars", "Jupiter", "Saturn"];
dynamic v60_ptolemy_times_ptolemyTimePolicy = <String, dynamic>{
  "profile": "ptolemy-robbins-sign-times-v1",
  "zodiac": "tropical",
  "yearUnit": "one-sign-per-completed-birth-year",
  "monthDays": 28,
  "dayDaysNumerator": 7,
  "dayDaysDenominator": 3,
  "alternateManuscriptDay": "robbins-IV.10-note82-two-and-a-half-days-v1",
  "yearAnchor": "UTC-civil-birth-anniversary-clamped-Feb29",
  "annualClockComparison": "ptolemy-almagest-III1-mean-and-egyptian-year-v1",
  "subperiodClockComparison": "ptolemy-IV10-three-year-anchors-fixed-subperiods-v1",
  "subperiodOrigin": "restart-28-day-months-at-annual-anchor-and-7/3-days-at-month-anchor",
  "partialYearTail": "retain-short-last-subperiod-no-forced-twelve-month-fit",
  "lotPolicy": "ASC-plus-Moon-minus-Sun-both-day-and-night",
  "ingressPolicy": "actual-presence-in-a-zodiac-sign-not-exact-degree-conjunction",
  "lunarPhasePolicy": "robbins-iv10-lunar-quarter-moon-sign-v1",
  "natalAuthorTerm": "robbins-I.21-author-half-open-bounds",
  "termIngress": "same-origin-active-egyptian-term-cogovernor-and-actual-sign-ingress",
  "authorTermIngress": "same-origin-robbins-I.21-author-term-cogovernor-and-actual-sign-ingress",
  "authorTermComparison": "independent-contemporary-term-tables-v1",
  "natalRulers": v61_ptolemy_natal_rulers_ptolemyNatalRulerPolicy,
  "primaryDirection": v62_ptolemy_primary_directions_ptolemyPrimaryDirectionProfile,
  "sourceTimingStatus": "boundary-and-restart-interpretation-unresolved",
  "rootToleranceMs": 1000,
};
dynamic v60_ptolemy_times_ptolemyMonthLength =
    (get(v60_ptolemy_times_ptolemyTimePolicy, "monthDays") * v60_ptolemy_times_day);
dynamic v60_ptolemy_times_egyptianYearLength = (365 * v60_ptolemy_times_day);
dynamic v60_ptolemy_times_meanTropicalYearLength = plus(v60_ptolemy_times_egyptianYearLength, 21312000);
dynamic v60_ptolemy_times_ptolemyTimeIngressBodies = <String, dynamic>{
  "year": <dynamic>["Jupiter"],
  "month": <dynamic>["Sun", "Mars", "Venus", "Mercury"],
  "day": <dynamic>["Moon"],
};
dynamic v60_ptolemy_times_isPtolemyTimeIngressBody(dynamic self, List argv) {
  dynamic $level = arg(argv, 0);
  dynamic $body = arg(argv, 1);
  return both(
    ($level != "primary"),
    () => invoke(get(v60_ptolemy_times_ptolemyTimeIngressBodies, keyOf($level)), "includes", <dynamic>[$body]),
  );
  return absent;
}

dynamic v60_ptolemy_times_birthAnniversary(dynamic self, List argv) {
  dynamic $birthAt = arg(argv, 0);
  dynamic $age = arg(argv, 1);
  if (((!truth(
            invoke(numberFn, "isFinite", <dynamic>[
              invoke(construct(dateFn, <dynamic>[$birthAt]), "getTime", <dynamic>[]),
            ]),
          ) ||
          !truth(invoke(numberFn, "isInteger", <dynamic>[$age]))) ||
      truth(relation($age, "<", 0)))) {
    throw construct(errorFn, <dynamic>["Invalid annual clock"]);
  }
  dynamic $birth = construct(dateFn, <dynamic>[$birthAt]);
  dynamic $year = plus(invoke($birth, "getUTCFullYear", <dynamic>[]), $age);
  dynamic $month = invoke($birth, "getUTCMonth", <dynamic>[]);
  return invoke(dateFn, "UTC", <dynamic>[
    $year,
    $month,
    invoke(mathClass, "min", <dynamic>[
      invoke($birth, "getUTCDate", <dynamic>[]),
      invoke(
        construct(dateFn, <dynamic>[
          invoke(dateFn, "UTC", <dynamic>[$year, plus($month, 1), 0]),
        ]),
        "getUTCDate",
        <dynamic>[],
      ),
    ]),
    invoke($birth, "getUTCHours", <dynamic>[]),
    invoke($birth, "getUTCMinutes", <dynamic>[]),
    invoke($birth, "getUTCSeconds", <dynamic>[]),
    invoke($birth, "getUTCMilliseconds", <dynamic>[]),
  ]);
  return absent;
}

dynamic v60_ptolemy_times_annualClockWindows(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $birthAt = arg(argv, 1);
  dynamic $completedYears = arg(argv, 2);
  dynamic $sameAgeStart = invoke(mathClass, "max", <dynamic>[
    get($window, "start"),
    plus($birthAt, ($completedYears * v60_ptolemy_times_meanTropicalYearLength)),
  ]);
  dynamic $sameAgeEnd = invoke(mathClass, "min", <dynamic>[
    get($window, "end"),
    plus($birthAt, (plus($completedYears, 1) * v60_ptolemy_times_egyptianYearLength)),
  ]);
  dynamic $row = (dynamic self, List argv) {
    dynamic $start = arg(argv, 0);
    dynamic $end = arg(argv, 1);
    dynamic $annualClockAgreement = arg(argv, 2);
    return <String, dynamic>{
      "start": $start,
      "end": $end,
      "annualClockAgreement": $annualClockAgreement,
      "annualClockComparisonProfile": get(v60_ptolemy_times_ptolemyTimePolicy, "annualClockComparison"),
    };
  };
  if (truth(relation($sameAgeStart, ">=", $sameAgeEnd))) {
    return <dynamic>[
      callFn($row, <dynamic>[get($window, "start"), get($window, "end"), "year-counts-differ"]),
    ];
  }
  return <dynamic>[
    ...valuesOf(
      (truth(relation(get($window, "start"), "<", $sameAgeStart))
          ? <dynamic>[
              callFn($row, <dynamic>[get($window, "start"), $sameAgeStart, "year-counts-differ"]),
            ]
          : <dynamic>[]),
    ),
    callFn($row, <dynamic>[$sameAgeStart, $sameAgeEnd, "three-year-counts-agree"]),
    ...valuesOf(
      (truth(relation($sameAgeEnd, "<", get($window, "end")))
          ? <dynamic>[
              callFn($row, <dynamic>[$sameAgeEnd, get($window, "end"), "year-counts-differ"]),
            ]
          : <dynamic>[]),
    ),
  ];
  return absent;
}

dynamic v60_ptolemy_times_subperiodClockWindows(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $birthAt = arg(argv, 1);
  dynamic $completedYears = arg(argv, 2);
  dynamic $monthIndex = arg(argv, 3);
  dynamic $dayIndex = arg(argv, 4);
  dynamic $dayLength = ((7 * v60_ptolemy_times_day) / 3);
  dynamic $offset = plus(
    ($monthIndex * v60_ptolemy_times_ptolemyMonthLength),
    (fallback($dayIndex, () => 0) * $dayLength),
  );
  dynamic $duration = (truth(($dayIndex == absent)) ? v60_ptolemy_times_ptolemyMonthLength : $dayLength);
  dynamic $from = (dynamic self, List argv) {
    dynamic $yearLength = arg(argv, 0);
    dynamic $yearStart = plus($birthAt, ($completedYears * $yearLength));
    return <String, dynamic>{
      "start": plus($yearStart, $offset),
      "end": invoke(mathClass, "min", <dynamic>[
        plus(plus($yearStart, $offset), $duration),
        plus($yearStart, $yearLength),
      ]),
    };
    return absent;
  };
  dynamic $egyptian = callFn($from, <dynamic>[v60_ptolemy_times_egyptianYearLength]);
  dynamic $mean = callFn($from, <dynamic>[v60_ptolemy_times_meanTropicalYearLength]);
  dynamic $sameStart = invoke(mathClass, "max", <dynamic>[
    get($window, "start"),
    get($egyptian, "start"),
    get($mean, "start"),
  ]);
  dynamic $sameEnd = invoke(mathClass, "min", <dynamic>[get($window, "end"), get($egyptian, "end"), get($mean, "end")]);
  dynamic $slice = (dynamic self, List argv) {
    dynamic $start = arg(argv, 0);
    dynamic $end = arg(argv, 1);
    dynamic $subperiodClockAgreement = arg(argv, 2);
    return <String, dynamic>{
      ...fields($window),
      "start": $start,
      "end": $end,
      "subperiodClockAgreement": $subperiodClockAgreement,
      "subperiodClockComparisonProfile": get(v60_ptolemy_times_ptolemyTimePolicy, "subperiodClockComparison"),
    };
  };
  if (truth(relation($sameStart, ">=", $sameEnd))) {
    return <dynamic>[
      callFn($slice, <dynamic>[get($window, "start"), get($window, "end"), "different-index"]),
    ];
  }
  return <dynamic>[
    ...valuesOf(
      (truth(relation(get($window, "start"), "<", $sameStart))
          ? <dynamic>[
              callFn($slice, <dynamic>[get($window, "start"), $sameStart, "different-index"]),
            ]
          : <dynamic>[]),
    ),
    callFn($slice, <dynamic>[$sameStart, $sameEnd, "same-index"]),
    ...valuesOf(
      (truth(relation($sameEnd, "<", get($window, "end")))
          ? <dynamic>[
              callFn($slice, <dynamic>[$sameEnd, get($window, "end"), "different-index"]),
            ]
          : <dynamic>[]),
    ),
  ];
  return absent;
}

dynamic v60_ptolemy_times_instantAtArc(dynamic self, List argv) {
  dynamic $birthAt = arg(argv, 0);
  dynamic $arc = arg(argv, 1);
  dynamic $year = invoke(mathClass, "floor", <dynamic>[$arc]);
  dynamic $start = callFn(v60_ptolemy_times_birthAnniversary, <dynamic>[$birthAt, $year]);
  dynamic $end = callFn(v60_ptolemy_times_birthAnniversary, <dynamic>[$birthAt, plus($year, 1)]);
  return invoke(mathClass, "round", <dynamic>[plus($start, (($end - $start) * ($arc - $year)))]);
  return absent;
}

dynamic v60_ptolemy_times_ptolemyLot(dynamic self, List argv) {
  dynamic $ascendant = arg(argv, 0);
  dynamic $sun = arg(argv, 1);
  dynamic $moon = arg(argv, 2);
  if (!truth(
    invoke(
      <dynamic>[$ascendant, $sun, $moon],
      "every",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $value = arg(argv, 0);
          return both(
            both(invoke(numberFn, "isFinite", <dynamic>[$value]), () => relation($value, ">=", 0)),
            () => relation($value, "<", 360),
          );
        },
      ],
    ),
  )) {
    throw construct(errorFn, <dynamic>["Invalid lot longitudes"]);
  }
  return callFn(v60_ptolemy_times_normalize, <dynamic>[(plus($ascendant, $moon) - $sun)]);
  return absent;
}

dynamic v60_ptolemy_times_ptolemyMonthPlace(dynamic self, List argv) {
  dynamic $annualStart = arg(argv, 0);
  dynamic $annualEnd = arg(argv, 1);
  dynamic $annualSign = arg(argv, 2);
  dynamic $monthIndex = arg(argv, 3);
  dynamic $start = plus($annualStart, ($monthIndex * v60_ptolemy_times_ptolemyMonthLength));
  return <String, dynamic>{
    "start": $start,
    "end": invoke(mathClass, "min", <dynamic>[plus($start, v60_ptolemy_times_ptolemyMonthLength), $annualEnd]),
    "sign": remainder(plus($annualSign, $monthIndex), 12),
  };
  return absent;
}

dynamic v60_ptolemy_times_dayManuscriptWindows(dynamic self, List argv) {
  dynamic $place = arg(argv, 0);
  dynamic $monthIndex = arg(argv, 1);
  dynamic $start = arg(argv, 2);
  dynamic $end = arg(argv, 3);
  dynamic $month = callFn(v60_ptolemy_times_ptolemyMonthPlace, <dynamic>[
    get($place, "annualStart"),
    get($place, "annualEnd"),
    get($place, "annualSign"),
    $monthIndex,
  ]);
  dynamic $alternateLength = ((5 * v60_ptolemy_times_day) / 2);
  dynamic $windows = <dynamic>[];
  {
    dynamic $cursor = $start;
    for (; truth(relation($cursor, "<", $end));) {
      dynamic $alternateDayIndex = invoke(mathClass, "floor", <dynamic>[
        (($cursor - get($month, "start")) / $alternateLength),
      ]);
      dynamic $alternateManuscriptDaySign = remainder(plus(get($month, "sign"), $alternateDayIndex), 12);
      dynamic $dayManuscriptPeriodStart = plus(get($month, "start"), ($alternateDayIndex * $alternateLength));
      dynamic $dayManuscriptPeriodEnd = invoke(mathClass, "min", <dynamic>[
        plus($dayManuscriptPeriodStart, $alternateLength),
        get($month, "end"),
      ]);
      dynamic $sliceEnd = invoke(mathClass, "min", <dynamic>[$end, $dayManuscriptPeriodEnd]);
      invoke($windows, "push", <dynamic>[
        <String, dynamic>{
          "start": $cursor,
          "end": $sliceEnd,
          "dayManuscriptProfile": get(v60_ptolemy_times_ptolemyTimePolicy, "alternateManuscriptDay"),
          "dayManuscriptAgreement": (truth(($alternateManuscriptDaySign == get($place, "sign")))
              ? "same-place"
              : "different-place"),
          "dayManuscriptPeriodStart": $dayManuscriptPeriodStart,
          "dayManuscriptPeriodEnd": $dayManuscriptPeriodEnd,
          "alternateManuscriptDaySign": $alternateManuscriptDaySign,
        },
      ]);
      ($cursor = $sliceEnd);
    }
  }
  return $windows;
  return absent;
}

dynamic v60_ptolemy_times_buildPtolemyPlaces(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $birthAt = arg(argv, 1);
  dynamic $origins = arg(argv, 2);
  dynamic $period = arg(argv, 3);
  final temp1 = defaultValue(arg(argv, 4), () => <String, dynamic>{});
  dynamic $annualSubperiodEvidence = defaultValue(get(temp1, "annualSubperiodEvidence"), () => false);
  if ((((((((!truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "start")])) ||
                              !truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "end")]))) ||
                          truth(relation(get($window, "start"), "<", $birthAt))) ||
                      truth(relation(get($window, "end"), "<=", get($window, "start")))) ||
                  truth(relation((get($window, "end") - get($window, "start")), ">", (368 * v60_ptolemy_times_day)))) ||
              !truth(get($origins, "length"))) ||
          truth(
            (get(
                  construct(setFn, <dynamic>[
                    invoke($origins, "map", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $p = arg(argv, 0);
                        return get($p, "origin");
                      },
                    ]),
                  ]),
                  "size",
                ) !=
                get($origins, "length")),
          )) ||
      truth(
        invoke($origins, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $p = arg(argv, 0);
            return either(
              either(
                either(
                  (!truth(
                    invoke(<dynamic>["ASC", "MC", "Sun", "Moon", "Fortune"], "includes", <dynamic>[get($p, "origin")]),
                  )),
                  () => (!truth(invoke(numberFn, "isFinite", <dynamic>[get($p, "longitude")]))),
                ),
                () => relation(get($p, "longitude"), "<", 0),
              ),
              () => relation(get($p, "longitude"), ">=", 360),
            );
          },
        ]),
      ))) {
    throw construct(errorFn, <dynamic>["Invalid Ptolemy place window"]);
  }
  dynamic $age =
      (invoke(construct(dateFn, <dynamic>[get($window, "start")]), "getUTCFullYear", <dynamic>[]) -
      invoke(construct(dateFn, <dynamic>[$birthAt]), "getUTCFullYear", <dynamic>[]));
  if (truth(
    relation(callFn(v60_ptolemy_times_birthAnniversary, <dynamic>[$birthAt, $age]), ">", get($window, "start")),
  )) {
    ($age--);
  }
  dynamic $output = <dynamic>[];
  {
    for (
      ;
      truth(relation(callFn(v60_ptolemy_times_birthAnniversary, <dynamic>[$birthAt, $age]), "<", get($window, "end")));
      ($age++)
    ) {
      dynamic $annualStart = callFn(v60_ptolemy_times_birthAnniversary, <dynamic>[$birthAt, $age]);
      dynamic $annualEnd = callFn(v60_ptolemy_times_birthAnniversary, <dynamic>[$birthAt, plus($age, 1)]);
      for (final loop2 in valuesOf($origins)) {
        dynamic $point = loop2;
        {
          dynamic $annualSign = remainder(
            plus(callFn(v60_ptolemy_times_sign, <dynamic>[get($point, "longitude")]), $age),
            12,
          );
          dynamic $common = <String, dynamic>{
            "profile": get(v60_ptolemy_times_ptolemyTimePolicy, "profile"),
            "origin": get($point, "origin"),
            "natalLongitude": get($point, "longitude"),
            "annualSign": $annualSign,
            "annualRuler": callFn(v61_ptolemy_natal_rulers_ptolemySignRuler, <dynamic>[$annualSign]),
            "completedYears": $age,
            "annualStart": $annualStart,
            "annualEnd": $annualEnd,
          };
          dynamic $append = (dynamic self, List argv) {
            dynamic $level = arg(argv, 0);
            dynamic $index = arg(argv, 1);
            dynamic $fullPeriodStart = arg(argv, 2);
            dynamic $fullPeriodEnd = arg(argv, 3);
            dynamic $more = defaultValue(arg(argv, 4), () => <String, dynamic>{});
            dynamic $start = invoke(mathClass, "max", <dynamic>[get($window, "start"), $fullPeriodStart]);
            dynamic $end = invoke(mathClass, "min", <dynamic>[get($window, "end"), $fullPeriodEnd]);
            if (truth(relation($start, "<", $end))) {
              invoke($output, "push", <dynamic>[
                <String, dynamic>{
                  ...fields($common),
                  "level": $level,
                  "sign": $index,
                  "ruler": callFn(v61_ptolemy_natal_rulers_ptolemySignRuler, <dynamic>[$index]),
                  "start": $start,
                  "end": $end,
                  "fullPeriodStart": $fullPeriodStart,
                  "fullPeriodEnd": $fullPeriodEnd,
                  ...fields($more),
                },
              ]);
            }
            return absent;
          };
          callFn($append, <dynamic>["year", $annualSign, $annualStart, $annualEnd]);
          if ((truth(($period == "year")) && !truth($annualSubperiodEvidence))) {
            continue;
          }
          {
            dynamic $monthIndex = invoke(mathClass, "max", <dynamic>[
              0,
              invoke(mathClass, "floor", <dynamic>[
                ((get($window, "start") - $annualStart) / v60_ptolemy_times_ptolemyMonthLength),
              ]),
            ]);
            for (
              ;
              truth(
                relation(
                  plus($annualStart, ($monthIndex * v60_ptolemy_times_ptolemyMonthLength)),
                  "<",
                  invoke(mathClass, "min", <dynamic>[get($window, "end"), $annualEnd]),
                ),
              );
              ($monthIndex++)
            ) {
              final temp3 = callFn(v60_ptolemy_times_ptolemyMonthPlace, <dynamic>[
                $annualStart,
                $annualEnd,
                $annualSign,
                $monthIndex,
              ]);
              dynamic $monthStart = get(temp3, "start");
              dynamic $monthEnd = get(temp3, "end");
              dynamic $monthSign = get(temp3, "sign");
              dynamic $month = <String, dynamic>{
                "monthIndex": $monthIndex,
                "monthSign": $monthSign,
                "monthlyRuler": callFn(v61_ptolemy_natal_rulers_ptolemySignRuler, <dynamic>[$monthSign]),
              };
              callFn($append, <dynamic>["month", $monthSign, $monthStart, $monthEnd, $month]);
              if (truth(($period == "month"))) {
                continue;
              }
              {
                dynamic $dayIndex = invoke(mathClass, "max", <dynamic>[
                  0,
                  invoke(mathClass, "floor", <dynamic>[
                    ((get($window, "start") - $monthStart) / ((7 * v60_ptolemy_times_day) / 3)),
                  ]),
                ]);
                for (
                  ;
                  truth(
                    relation(
                      plus($monthStart, ($dayIndex * ((7 * v60_ptolemy_times_day) / 3))),
                      "<",
                      invoke(mathClass, "min", <dynamic>[get($window, "end"), $monthEnd]),
                    ),
                  );
                  ($dayIndex++)
                ) {
                  dynamic $dayStart = plus($monthStart, ($dayIndex * ((7 * v60_ptolemy_times_day) / 3)));
                  dynamic $dayEnd = invoke(mathClass, "min", <dynamic>[
                    $monthEnd,
                    plus($dayStart, ((7 * v60_ptolemy_times_day) / 3)),
                  ]);
                  dynamic $daySign = remainder(plus($monthSign, $dayIndex), 12);
                  if ((truth(($period == "year")) &&
                      truth((callFn(v61_ptolemy_natal_rulers_ptolemySignRuler, <dynamic>[$daySign]) != "Moon")))) {
                    continue;
                  }
                  callFn($append, <dynamic>[
                    "day",
                    $daySign,
                    $dayStart,
                    $dayEnd,
                    <String, dynamic>{...fields($month), "dayIndex": $dayIndex},
                  ]);
                }
              }
            }
          }
        }
      }
    }
  }
  return $output;
  return absent;
}

dynamic v60_ptolemy_times_aspectBySigns = <String, dynamic>{
  "0": "conjunction",
  "2": "sextile",
  "3": "square",
  "4": "trine",
  "6": "opposition",
};
dynamic v60_ptolemy_times_ptolemySignAspect(dynamic self, List argv) {
  dynamic $first = arg(argv, 0);
  dynamic $second = arg(argv, 1);
  if (!truth(
    invoke(
      <dynamic>[$first, $second],
      "every",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $value = arg(argv, 0);
          return both(
            both(invoke(numberFn, "isInteger", <dynamic>[$value]), () => relation($value, ">=", 0)),
            () => relation($value, "<", 12),
          );
        },
      ],
    ),
  )) {
    throw construct(errorFn, <dynamic>["Invalid sign aspect"]);
  }
  dynamic $distance = remainder(plus(($second - $first), 12), 12);
  return get(v60_ptolemy_times_aspectBySigns, keyOf(invoke(mathClass, "min", <dynamic>[$distance, (12 - $distance)])));
  return absent;
}

dynamic v60_ptolemy_times_firstNatalMoonApplication(dynamic self, List argv) {
  dynamic $birthAt = arg(argv, 0);
  dynamic $maximumGap = 15;
  dynamic $aspectOffsets = <dynamic>[0, 60, 90, 120, 180, 240, 270, 300];
  dynamic $window = <String, dynamic>{"start": $birthAt, "end": plus($birthAt, (2 * v60_ptolemy_times_day))};
  dynamic $latitudeSide = (dynamic self, List argv) {
    dynamic $body = arg(argv, 0);
    dynamic $at = arg(argv, 1);
    return invoke(mathClass, "sign", <dynamic>[
      get(
        callFn(v3_astronomy_Ecliptic, <dynamic>[
          callFn(v3_astronomy_GeoVector, <dynamic>[
            get(v3_astronomy_Body, keyOf($body)),
            construct(dateFn, <dynamic>[$at]),
            true,
          ]),
        ]),
        "elat",
      ),
    ]);
  };
  dynamic $moonLongitude = callFn(v24_solar_transits_readTransitLongitude, <dynamic>["Moon", $birthAt]);
  dynamic $applications = invoke(
    invoke(v60_ptolemy_times_classicalBodies, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $body = arg(argv, 0);
        if (truth(($body == "Moon"))) {
          return <dynamic>[];
        }
        dynamic $phase = (dynamic self, List argv) {
          dynamic $at = arg(argv, 0);
          return callFn(v60_ptolemy_times_normalize, <dynamic>[
            (callFn(v24_solar_transits_readTransitLongitude, <dynamic>["Moon", $at]) -
                callFn(v24_solar_transits_readTransitLongitude, <dynamic>[$body, $at])),
          ]);
        };
        dynamic $initialPhase = callFn(v60_ptolemy_times_normalize, <dynamic>[
          ($moonLongitude - callFn(v24_solar_transits_readTransitLongitude, <dynamic>[$body, $birthAt])),
        ]);
        dynamic $candidate = invoke(
          invoke($aspectOffsets, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $offset = arg(argv, 0);
              return <String, dynamic>{
                "offset": $offset,
                "gap": callFn(v60_ptolemy_times_normalize, <dynamic>[($offset - $initialPhase)]),
              };
            },
          ]),
          "find",
          <dynamic>[
            (dynamic self, List argv) {
              final temp4 = arg(argv, 0);
              dynamic $gap = get(temp4, "gap");
              return both(relation($gap, ">", 1e-7), () => relation($gap, "<=", $maximumGap));
            },
          ],
        );
        if (!truth($candidate)) {
          return <dynamic>[];
        }
        dynamic $hit = invoke(
          get(
            callFn(v36_western_houses_scanCircularRegions, <dynamic>[
              $window,
              $phase,
              <dynamic>[get($candidate, "offset")],
              ((3 * v60_ptolemy_times_day) / 24),
            ]),
            "crossings",
          ),
          "find",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both((get($row, "direction") == "direct"), () => relation(get($row, "at"), ">", $birthAt));
            },
          ],
        );
        if (!truth($hit)) {
          return <dynamic>[];
        }
        if ((truth((get($candidate, "offset") == 0)) &&
            truth(
              invoke(
                <dynamic>[$birthAt, get($hit, "at")],
                "some",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $at = arg(argv, 0);
                    dynamic $lunarSide = callFn($latitudeSide, <dynamic>["Moon", $at]);
                    return either(
                      ($lunarSide == 0),
                      () => ($lunarSide != callFn($latitudeSide, <dynamic>[$body, $at])),
                    );
                    return absent;
                  },
                ],
              ),
            ))) {
          return <dynamic>[];
        }
        return <dynamic>[
          <String, dynamic>{
            "body": $body,
            "aspect": callFn(v60_ptolemy_times_ptolemySignAspect, <dynamic>[0, (get($candidate, "offset") / 30)]),
            "gap": get($candidate, "gap"),
            "at": get($hit, "at"),
          },
        ];
        return absent;
      },
    ]),
    "sort",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $first = arg(argv, 0);
        dynamic $second = arg(argv, 1);
        return (get($first, "at") - get($second, "at"));
      },
    ],
  );
  final temp5 = valuesOf($applications).toList();
  dynamic $first = arg(temp5, 0);
  dynamic $second = arg(temp5, 1);
  if ((truth($first) &&
      (!truth($second) ||
          truth(
            relation(
              (get($second, "at") - get($first, "at")),
              ">",
              get(v60_ptolemy_times_ptolemyTimePolicy, "rootToleranceMs"),
            ),
          )))) {
    return $first;
  }
  return absent;
}

dynamic v60_ptolemy_times_ptolemyLunarPhaseContacts(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $places = arg(argv, 1);
  dynamic $period = arg(argv, 2);
  dynamic $ingressContacts = arg(argv, 3);
  dynamic $level = (truth(($period == "year")) ? "year" : "month");
  dynamic $candidates = invoke($places, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $place = arg(argv, 0);
      return (get($place, "level") == $level);
    },
  ]);
  dynamic $passages = invoke($ingressContacts, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $contact = arg(argv, 0);
      return both(
        callFn(v60_ptolemy_times_isPtolemyTimeIngressBody, <dynamic>[
          get($contact, "level"),
          get($contact, "transitBody"),
        ]),
        () => either(
          either((get($contact, "level") == "year"), () => (get($contact, "level") == "month")),
          () => both(($period != "year"), () => (get($contact, "timedPlaceIngressAt") != absent)),
        ),
      );
    },
  ]);
  dynamic $labels = <dynamic>["new_moon", "first_quarter", "full_moon", "last_quarter"];
  dynamic $contacts = <dynamic>[];
  {
    dynamic $event = callFn(v3_astronomy_SearchMoonQuarter, <dynamic>[
      construct(dateFn, <dynamic>[get($window, "start")]),
    ]);
    for (
      ;
      truth(relation(invoke(get(get($event, "time"), "date"), "getTime", <dynamic>[]), "<", get($window, "end")));
      ($event = callFn(v3_astronomy_NextMoonQuarter, <dynamic>[$event]))
    ) {
      dynamic $at = invoke(get(get($event, "time"), "date"), "getTime", <dynamic>[]);
      if (truth(relation($at, "<", get($window, "start")))) {
        continue;
      }
      dynamic $moonSign = callFn(v60_ptolemy_times_sign, <dynamic>[
        callFn(v24_solar_transits_readTransitLongitude, <dynamic>["Moon", $at]),
      ]);
      dynamic $solarSign = callFn(v60_ptolemy_times_sign, <dynamic>[
        callFn(v24_solar_transits_readTransitLongitude, <dynamic>["Sun", $at]),
      ]);
      for (final loop6 in valuesOf($candidates)) {
        dynamic $place = loop6;
        {
          if ((truth(relation($at, "<", get($place, "start"))) || truth(relation($at, ">=", get($place, "end"))))) {
            continue;
          }
          dynamic $monthIndex = invoke(mathClass, "floor", <dynamic>[
            (($at - get($place, "annualStart")) / v60_ptolemy_times_ptolemyMonthLength),
          ]);
          dynamic $month = callFn(v60_ptolemy_times_ptolemyMonthPlace, <dynamic>[
            get($place, "annualStart"),
            get($place, "annualEnd"),
            get($place, "annualSign"),
            $monthIndex,
          ]);
          dynamic $natalOriginSign = get(get($place, "natalGovernors"), "sign");
          dynamic $samePhasePassages = invoke($passages, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              return both(
                both(
                  both(
                    both(
                      both(
                        (get($contact, "origin") == get($place, "origin")),
                        () => (get($contact, "natalLongitude") == get($place, "natalLongitude")),
                      ),
                      () => (get($contact, "annualStart") == get($place, "annualStart")),
                    ),
                    () => relation(get($contact, "start"), "<=", $at),
                  ),
                  () => relation($at, "<", get($contact, "end")),
                ),
                () => either(
                  (get($contact, "timedPlaceIngressAt") == absent),
                  () => relation(get($contact, "timedPlaceIngressAt"), "<=", $at),
                ),
              );
            },
          ]);
          dynamic $phaseIngressContacts = invoke($samePhasePassages, "flatMap", <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              return (truth((get($contact, "timedPlaceIngressAt") == absent))
                  ? <dynamic>[]
                  : <dynamic>[
                      <String, dynamic>{
                        "level": get($contact, "level"),
                        "body": get($contact, "transitBody"),
                        "sign": get($contact, "sign"),
                        "timeRuler": get($contact, "ruler"),
                        "ingressAt": invoke(
                          construct(dateFn, <dynamic>[get($contact, "timedPlaceIngressAt")]),
                          "toISOString",
                          <dynamic>[],
                        ),
                      },
                    ]);
            },
          ]);
          dynamic $phaseCarryContacts = invoke($samePhasePassages, "flatMap", <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              return (truth((get($contact, "enteredDuringTimedPlace") == false))
                  ? <dynamic>[
                      <String, dynamic>{
                        "level": get($contact, "level"),
                        "body": get($contact, "transitBody"),
                        "sign": get($contact, "sign"),
                        "timeRuler": get($contact, "ruler"),
                      },
                    ]
                  : <dynamic>[]);
            },
          ]);
          dynamic $phaseTransitAspectContacts = invoke($samePhasePassages, "flatMap", <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              return (((truth((get($contact, "level") != "year")) && truth((get($contact, "level") != "month"))) ||
                      truth(
                        invoke(<dynamic>["conjunction", "none"], "includes", <dynamic>[get($contact, "aspectType")]),
                      ))
                  ? <dynamic>[]
                  : <dynamic>[
                      <String, dynamic>{
                        "level": get($contact, "level"),
                        "body": get($contact, "transitBody"),
                        "sign": get($contact, "transitSign"),
                        "timeSign": get($contact, "sign"),
                        "timeRuler": get($contact, "ruler"),
                        "aspect": get($contact, "aspectType"),
                        "annualAspect": fallback(
                          callFn(v60_ptolemy_times_ptolemySignAspect, <dynamic>[
                            get($contact, "transitSign"),
                            get($place, "annualSign"),
                          ]),
                          () => "none",
                        ),
                        "monthlyAspect": fallback(
                          callFn(v60_ptolemy_times_ptolemySignAspect, <dynamic>[
                            get($contact, "transitSign"),
                            get($month, "sign"),
                          ]),
                          () => "none",
                        ),
                        "ingressAt": get($contact, "aspectPassageIngressAt"),
                      },
                    ]);
            },
          ]);
          invoke($contacts, "push", <dynamic>[
            <String, dynamic>{
              "profile": get(v60_ptolemy_times_ptolemyTimePolicy, "lunarPhasePolicy"),
              "start": $at,
              "end": invoke(mathClass, "min", <dynamic>[
                plus($at, 1000),
                get($place, "end"),
                get($month, "end"),
                ...valuesOf(
                  invoke($samePhasePassages, "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $contact = arg(argv, 0);
                      return get($contact, "end");
                    },
                  ]),
                ),
              ]),
              "origin": get($place, "origin"),
              "phase": get($labels, keyOf(get($event, "quarter"))),
              "moonSign": $moonSign,
              "natalOriginSign": $natalOriginSign,
              "annualSign": get($place, "annualSign"),
              "annualRuler": get($place, "annualRuler"),
              "annualOriginAspect": get($place, "annualOriginAspect"),
              "annualAspect": fallback(
                callFn(v60_ptolemy_times_ptolemySignAspect, <dynamic>[$moonSign, get($place, "annualSign")]),
                () => "none",
              ),
              "monthSign": get($month, "sign"),
              "monthlyRuler": callFn(v61_ptolemy_natal_rulers_ptolemySignRuler, <dynamic>[get($month, "sign")]),
              "monthlyOriginAspect": fallback(
                callFn(v60_ptolemy_times_ptolemySignAspect, <dynamic>[get($month, "sign"), $natalOriginSign]),
                () => "none",
              ),
              "monthlyAspect": fallback(
                callFn(v60_ptolemy_times_ptolemySignAspect, <dynamic>[$moonSign, get($month, "sign")]),
                () => "none",
              ),
              "solarSign": $solarSign,
              "solarAnnualAspect": fallback(
                callFn(v60_ptolemy_times_ptolemySignAspect, <dynamic>[$solarSign, get($place, "annualSign")]),
                () => "none",
              ),
              "solarMonthlyAspect": fallback(
                callFn(v60_ptolemy_times_ptolemySignAspect, <dynamic>[$solarSign, get($month, "sign")]),
                () => "none",
              ),
              "phaseIngressContacts": $phaseIngressContacts,
              "phaseCarryContacts": $phaseCarryContacts,
              "phaseTransitAspectContacts": $phaseTransitAspectContacts,
            },
          ]);
        }
      }
    }
  }
  return $contacts;
  return absent;
}

dynamic v60_ptolemy_times_buildPtolemyTimes(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $period = arg(argv, 1);
  dynamic $chart = arg(argv, 2);
  dynamic $motion = arg(argv, 3);
  dynamic $birth = callFn(v26_western_progressions_readProgressionBirth, <dynamic>[$chart]);
  if (truth((get($birth, "status") != "ready"))) {
    return <String, dynamic>{"status": get($birth, "status"), "policy": v60_ptolemy_times_ptolemyTimePolicy};
  }
  if (truth(relation(get($window, "start"), "<", get($birth, "birthAt")))) {
    return <String, dynamic>{"status": "before_birth", "policy": v60_ptolemy_times_ptolemyTimePolicy};
  }
  dynamic $natal = get(get(get($chart, "western"), "rawResult"), keyOf(0));
  dynamic $natalLongitudeOf = (dynamic self, List argv) {
    dynamic $body = arg(argv, 0);
    dynamic $candidates = invoke(get($natal, "positions"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $p = arg(argv, 0);
        return (get($p, "planet") == $body);
      },
    ]);
    if (truth((get($candidates, "length") != 1))) {
      return absent;
    }
    dynamic $longitude = get(get($candidates, keyOf(0)), "longitude");
    return ((truth(relation($longitude, ">=", 0)) && truth(relation($longitude, "<", 360)))
        ? $longitude
        : callFn(v60_ptolemy_times_normalize, <dynamic>[$longitude]));
    return absent;
  };
  dynamic $sun = callFn($natalLongitudeOf, <dynamic>["Sun"]);
  dynamic $moon = callFn($natalLongitudeOf, <dynamic>["Moon"]);
  if ((truth(($sun == absent)) || truth(($moon == absent)))) {
    return <String, dynamic>{"status": "missing_luminaries", "policy": v60_ptolemy_times_ptolemyTimePolicy};
  }
  dynamic $anglesReady = invoke(
    <dynamic>[get($natal, "ascendant"), get($natal, "midheaven")],
    "every",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $value = arg(argv, 0);
        return both(
          both(invoke(numberFn, "isFinite", <dynamic>[$value]), () => relation($value, ">=", 0)),
          () => relation($value, "<", 360),
        );
      },
    ],
  );
  dynamic $origins = <dynamic>[
    <String, dynamic>{"origin": "Sun", "longitude": $sun},
    <String, dynamic>{"origin": "Moon", "longitude": $moon},
    ...valuesOf(
      (truth($anglesReady)
          ? <dynamic>[
              <String, dynamic>{"origin": "ASC", "longitude": get($natal, "ascendant")},
              <String, dynamic>{"origin": "MC", "longitude": get($natal, "midheaven")},
              <String, dynamic>{
                "origin": "Fortune",
                "longitude": callFn(v60_ptolemy_times_ptolemyLot, <dynamic>[get($natal, "ascendant"), $sun, $moon]),
              },
            ]
          : <dynamic>[]),
    ),
  ];
  dynamic $frame = callFn(v36_western_houses_readWesternHouseFrame, <dynamic>[$chart]);
  dynamic $sect = (truth((get($frame, "status") == "ready"))
      ? callFn(v61_ptolemy_natal_rulers_ptolemyNatalSect, <dynamic>[$frame])
      : absent);
  dynamic $mercuryHorizon =
      ((truth((get($frame, "status") == "ready")) && truth((callFn($natalLongitudeOf, <dynamic>["Mercury"]) != absent)))
      ? callFn(v61_ptolemy_natal_rulers_ptolemyNatalMercuryHorizon, <dynamic>[$frame])
      : absent);
  dynamic $governors = construct(mapFn, <dynamic>[
    invoke($origins, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $point = arg(argv, 0);
        return <dynamic>[
          get($point, "origin"),
          callFn(v61_ptolemy_natal_rulers_ptolemyNatalGovernors, <dynamic>[get($point, "longitude"), $sect]),
        ];
      },
    ]),
  ]);
  dynamic $fortuneRuler = maybeGet(invoke($governors, "get", <dynamic>["Fortune"]), "domicileRuler");
  dynamic $fortuneRulerLongitude = both($fortuneRuler, () => callFn($natalLongitudeOf, <dynamic>[$fortuneRuler]));
  dynamic $natalFortuneRulerConditions = callFn((dynamic self, List argv) {
    if ((!truth($fortuneRuler) || truth(($fortuneRulerLongitude == absent)))) {
      return absent;
    }
    dynamic $natalSectOf = (dynamic self, List argv) {
      dynamic $body = arg(argv, 0);
      dynamic $longitude = arg(argv, 1);
      return (truth(($body == "Mercury"))
          ? maybeGet($mercuryHorizon, "sect")
          : callFn(v61_ptolemy_natal_rulers_ptolemyPlanetSect, <dynamic>[$body, $longitude, $sun]));
    };
    dynamic $rulerSect = callFn($natalSectOf, <dynamic>[$fortuneRuler, $fortuneRulerLongitude]);
    dynamic $ownPosition = callFn(v61_ptolemy_natal_rulers_ptolemyNatalGovernors, <dynamic>[
      $fortuneRulerLongitude,
      $sect,
    ]);
    dynamic $positions = invoke(v60_ptolemy_times_classicalBodies, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $body = arg(argv, 0);
        if (truth(($body == $fortuneRuler))) {
          return <dynamic>[];
        }
        dynamic $longitude = callFn($natalLongitudeOf, <dynamic>[$body]);
        return (truth(($longitude == absent))
            ? <dynamic>[]
            : <dynamic>[
                <String, dynamic>{"body": $body, "longitude": $longitude},
              ]);
        return absent;
      },
    ]);
    dynamic $witnesses = invoke($positions, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        final temp7 = arg(argv, 0);
        dynamic $body = get(temp7, "body");
        dynamic $longitude = get(temp7, "longitude");
        dynamic $bodySign = callFn(v60_ptolemy_times_sign, <dynamic>[$longitude]);
        dynamic $aspect = callFn(v60_ptolemy_times_ptolemySignAspect, <dynamic>[$bodySign, get($ownPosition, "sign")]);
        if (!truth($aspect)) {
          return <dynamic>[];
        }
        dynamic $witnessSect = callFn($natalSectOf, <dynamic>[$body, $longitude]);
        dynamic $relation = ((!truth($rulerSect) || !truth($witnessSect))
            ? "unknown"
            : (truth(($rulerSect == $witnessSect)) ? "same" : "opposite"));
        return <dynamic>[
          <String, dynamic>{"body": $body, "sign": $bodySign, "aspect": $aspect, "relation": $relation},
        ];
        return absent;
      },
    ]);
    return <String, dynamic>{
      "rulerSign": get($ownPosition, "sign"),
      "rulerSect": $rulerSect,
      "ownPositionRulership": callFn(v61_ptolemy_natal_rulers_ptolemyNatalRulership, <dynamic>[
        $ownPosition,
        $fortuneRuler,
      ]),
      "ownPositionFamiliarities": callFn(v61_ptolemy_natal_rulers_ptolemyNatalPlacementFamiliarities, <dynamic>[
        $ownPosition,
        $fortuneRuler,
      ]),
      "witnessesComplete": (get($positions, "length") == (get(v60_ptolemy_times_classicalBodies, "length") - 1)),
      "witnesses": $witnesses,
      "mercuryHorizon":
          ((truth(($fortuneRuler == "Mercury")) ||
              truth(
                invoke($witnesses, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $witness = arg(argv, 0);
                    return (get($witness, "body") == "Mercury");
                  },
                ]),
              ))
          ? $mercuryHorizon
          : absent),
    };
    return absent;
  }, <dynamic>[]);
  dynamic $fortuneHarmoniousWitnesses =
      maybeInvoke(maybeGet($natalFortuneRulerConditions, "witnesses"), "filter", <dynamic>[
        (dynamic self, List argv) {
          final temp8 = arg(argv, 0);
          dynamic $aspect = get(temp8, "aspect");
          return either(($aspect == "sextile"), () => ($aspect == "trine"));
        },
      ]);
  dynamic $hasNatalFortuneSameSectHarmoniousWitness =
      (truth(
        maybeInvoke($fortuneHarmoniousWitnesses, "some", <dynamic>[
          (dynamic self, List argv) {
            final temp9 = arg(argv, 0);
            dynamic $relation = get(temp9, "relation");
            return ($relation == "same");
          },
        ]),
      )
      ? true
      : (((truth(maybeGet($natalFortuneRulerConditions, "rulerSect")) &&
                    truth(get($natalFortuneRulerConditions, "witnessesComplete"))) &&
                truth(
                  maybeInvoke($fortuneHarmoniousWitnesses, "every", <dynamic>[
                    (dynamic self, List argv) {
                      final temp10 = arg(argv, 0);
                      dynamic $relation = get(temp10, "relation");
                      return ($relation != "unknown");
                    },
                  ]),
                ))
            ? false
            : absent));
  dynamic $fortuneLuminaryContacts = (truth(($fortuneRulerLongitude == absent))
      ? absent
      : invoke(
          <dynamic>[
            <String, dynamic>{"body": "Sun", "longitude": $sun},
            <String, dynamic>{"body": "Moon", "longitude": $moon},
          ],
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              final temp11 = arg(argv, 0);
              dynamic $body = get(temp11, "body");
              dynamic $longitude = get(temp11, "longitude");
              dynamic $aspect = callFn(v60_ptolemy_times_ptolemySignAspect, <dynamic>[
                callFn(v60_ptolemy_times_sign, <dynamic>[$fortuneRulerLongitude]),
                callFn(v60_ptolemy_times_sign, <dynamic>[$longitude]),
              ]);
              return ((truth(($body != $fortuneRuler)) && truth($aspect))
                  ? <dynamic>[
                      <String, dynamic>{
                        "body": $body,
                        "aspect": $aspect,
                        "sign": callFn(v60_ptolemy_times_sign, <dynamic>[$longitude]),
                      },
                    ]
                  : <dynamic>[]);
              return absent;
            },
          ],
        ));
  dynamic $natalFortuneSaturnJupiterWitness = callFn((dynamic self, List argv) {
    if ((truth(($fortuneRuler != "Saturn")) || truth(($fortuneRulerLongitude == absent)))) {
      return absent;
    }
    dynamic $jupiterLongitude = callFn($natalLongitudeOf, <dynamic>["Jupiter"]);
    if (truth(($jupiterLongitude == absent))) {
      return absent;
    }
    dynamic $saturnSign = callFn(v60_ptolemy_times_sign, <dynamic>[$fortuneRulerLongitude]);
    dynamic $jupiterSign = callFn(v60_ptolemy_times_sign, <dynamic>[$jupiterLongitude]);
    dynamic $aspect = callFn(v60_ptolemy_times_ptolemySignAspect, <dynamic>[$saturnSign, $jupiterSign]);
    if ((!truth($aspect) || truth(($aspect == "conjunction")))) {
      return absent;
    }
    dynamic $application = callFn(v60_ptolemy_times_firstNatalMoonApplication, <dynamic>[get($birth, "birthAt")]);
    return <String, dynamic>{
      "saturnSign": $saturnSign,
      "jupiterSign": $jupiterSign,
      "aspect": $aspect,
      "jupiterBicorporeal": (remainder($jupiterSign, 3) == 2),
      ...fields(
        both(
          (maybeGet($application, "body") == "Jupiter"),
          () => <String, dynamic>{
            "lunarApplication": <String, dynamic>{
              "aspect": get($application, "aspect"),
              "gap": get($application, "gap"),
              "exactAt": invoke(construct(dateFn, <dynamic>[get($application, "at")]), "toISOString", <dynamic>[]),
            },
          },
        ),
      ),
    };
    return absent;
  }, <dynamic>[]);
  dynamic $projectedPrimary = (dynamic self, List argv) {
    dynamic $table = arg(argv, 0);
    return ((truth((get($frame, "status") == "ready")) &&
            truth(
              relation(
                get($window, "end"),
                "<=",
                callFn(v60_ptolemy_times_birthAnniversary, <dynamic>[get($birth, "birthAt"), 360]),
              ),
            ))
        ? invoke(
            invoke(
              callFn(v62_ptolemy_primary_directions_ptolemyPrimaryDirections, <dynamic>[
                $frame,
                get($natal, "positions"),
                $origins,
                $table,
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $direction = arg(argv, 0);
                  return <String, dynamic>{
                    ...fields($direction),
                    "start": callFn(v60_ptolemy_times_instantAtArc, <dynamic>[
                      get($birth, "birthAt"),
                      get($direction, "startArc"),
                    ]),
                    "end": callFn(v60_ptolemy_times_instantAtArc, <dynamic>[
                      get($birth, "birthAt"),
                      get($direction, "endArc"),
                    ]),
                  };
                },
              ],
            ),
            "filter",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  relation(get($row, "start"), "<", get($window, "end")),
                  () => relation(get($window, "start"), "<", get($row, "end")),
                );
              },
            ],
          )
        : <dynamic>[]);
  };
  dynamic $primary = callFn($projectedPrimary, <dynamic>["egyptian"]);
  dynamic $authorPrimary = callFn($projectedPrimary, <dynamic>["author"]);
  dynamic $places = invoke(
    callFn(v60_ptolemy_times_buildPtolemyPlaces, <dynamic>[
      $window,
      get($birth, "birthAt"),
      $origins,
      $period,
      <String, dynamic>{"annualSubperiodEvidence": true},
    ]),
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $place = arg(argv, 0);
        dynamic $natalGovernors = invoke($governors, "get", <dynamic>[get($place, "origin")]);
        dynamic $source = <String, dynamic>{
          ...fields($place),
          "natalGovernorProfile": get(v61_ptolemy_natal_rulers_ptolemyNatalRulerPolicy, "profile"),
          "natalGovernors": $natalGovernors,
          "annualOriginAspect": fallback(
            callFn(v60_ptolemy_times_ptolemySignAspect, <dynamic>[
              get($place, "annualSign"),
              get($natalGovernors, "sign"),
            ]),
            () => "none",
          ),
          "monthlyOriginAspect": (truth((get($place, "monthSign") == absent))
              ? absent
              : fallback(
                  callFn(v60_ptolemy_times_ptolemySignAspect, <dynamic>[
                    get($place, "monthSign"),
                    get($natalGovernors, "sign"),
                  ]),
                  () => "none",
                )),
        };
        dynamic $slices = invoke($primary, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both(
                (get($row, "origin") == get($place, "origin")),
                () => relation(get($row, "start"), "<", get($place, "end")),
              ),
              () => relation(get($place, "start"), "<", get($row, "end")),
            );
          },
        ]);
        if (!truth(get($slices, "length"))) {
          return <dynamic>[
            <String, dynamic>{...fields($source), "primaryDirectionProfile": absent, "primaryDirection": absent},
          ];
        }
        return invoke($slices, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $primaryDirection = arg(argv, 0);
            return <String, dynamic>{
              ...fields($source),
              "start": invoke(mathClass, "max", <dynamic>[get($place, "start"), get($primaryDirection, "start")]),
              "end": invoke(mathClass, "min", <dynamic>[get($place, "end"), get($primaryDirection, "end")]),
              "primaryDirectionProfile": v62_ptolemy_primary_directions_ptolemyPrimaryDirectionProfile,
              "primaryDirection": $primaryDirection,
            };
          },
        ]);
        return absent;
      },
    ],
  );
  dynamic $transitPlaces = <dynamic>[...valuesOf($places)];
  for (final loop12 in valuesOf($places)) {
    dynamic $place = loop12;
    {
      dynamic $direction = get($place, "primaryDirection");
      if ((truth((get($place, "level") != "year")) || !truth($direction))) {
        continue;
      }
      invoke($transitPlaces, "push", <dynamic>[
        <String, dynamic>{
          ...fields($place),
          "level": "primary",
          "sign": get($direction, "sign"),
          "ruler": get($direction, "ruler"),
          "primaryDirection": $direction,
          "fullPeriodStart": get($direction, "start"),
          "fullPeriodEnd": get($direction, "end"),
        },
      ]);
    }
  }
  dynamic $transitBodies(dynamic self, List argv) {
    dynamic $place = arg(argv, 0);
    if (truth((get($place, "level") == "primary"))) {
      dynamic $bodies = construct(setFn, <dynamic>[
        <dynamic>["Saturn", get(get(get($place, "primaryDirection"), "term"), "ruler")],
      ]);
      if (truth(get($place, "ruler"))) {
        invoke($bodies, "add", <dynamic>[get($place, "ruler")]);
      }
      return invoke(
        <dynamic>[...valuesOf($bodies)],
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $body = arg(argv, 0);
            return <String, dynamic>{"body": $body, "conjunctionOnly": true};
          },
        ],
      );
    }
    if (truth((get($place, "level") != "year"))) {
      return invoke(get(v60_ptolemy_times_ptolemyTimeIngressBodies, keyOf(get($place, "level"))), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $body = arg(argv, 0);
          return <String, dynamic>{"body": $body};
        },
      ]);
    }
    dynamic $regular = construct(setFn, <dynamic>[
      <dynamic>[...valuesOf(get(v60_ptolemy_times_ptolemyTimeIngressBodies, "year")), get($place, "ruler")],
    ]);
    dynamic $main = maybeGet(get($place, "primaryDirection"), "ruler");
    dynamic $term = maybeGet(maybeGet(get($place, "primaryDirection"), "term"), "ruler");
    if (truth($main)) {
      invoke($regular, "add", <dynamic>[$main]);
    }
    dynamic $entries = invoke(
      <dynamic>[...valuesOf($regular)],
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $body = arg(argv, 0);
          return <String, dynamic>{"body": $body};
        },
      ],
    );
    return ((truth($term) && !truth(invoke($regular, "has", <dynamic>[$term])))
        ? <dynamic>[
            ...valuesOf($entries),
            <String, dynamic>{"body": $term, "conjunctionOnly": true},
          ]
        : $entries);
    return absent;
  }

  dynamic $wanted = construct(setFn, <dynamic>[
    <dynamic>[
      ...valuesOf(
        invoke($transitPlaces, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $place = arg(argv, 0);
            return invoke(callFn($transitBodies, <dynamic>[$place]), "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "body");
              },
            ]);
          },
        ]),
      ),
      ...valuesOf(
        invoke($authorPrimary, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $direction = arg(argv, 0);
            return get(get($direction, "term"), "ruler");
          },
        ]),
      ),
    ],
  ]);
  dynamic $signBoundaries = invoke(arrayFn, "from", <dynamic>[
    <String, dynamic>{"length": 12},
    (dynamic self, List argv) {
      dynamic $_ = arg(argv, 0);
      dynamic $i = arg(argv, 1);
      return ($i * 30);
    },
  ]);
  dynamic $traces = construct(mapFn, <dynamic>[
    invoke(
      <dynamic>[...valuesOf($wanted)],
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $body = arg(argv, 0);
          dynamic $scan = callFn(v36_western_houses_scanCircularRegions, <dynamic>[
            $window,
            (dynamic self, List argv) {
              dynamic $at = arg(argv, 0);
              return callFn(v24_solar_transits_readTransitLongitude, <dynamic>[$body, $at]);
            },
            $signBoundaries,
            ((get(get(v24_solar_transits_westernSearchPolicy, "sampleHours"), keyOf($body)) * v60_ptolemy_times_day) /
                24),
            fallback(
              maybeInvoke(
                maybeGet(
                  invoke($motion, "find", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get($row, "planet") == $body);
                    },
                  ]),
                  "stations",
                ),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $p = arg(argv, 0);
                    return get($p, "at");
                  },
                ],
              ),
              () => <dynamic>[],
            ),
          ]);
          return <dynamic>[$body, $scan];
          return absent;
        },
      ],
    ),
  ]);
  dynamic $carryIngresses = construct(mapFn, <dynamic>[]);
  dynamic $priorIngress = (dynamic self, List argv) {
    dynamic $body = arg(argv, 0);
    dynamic $timedPlaceStart = arg(argv, 1);
    dynamic $key = plus(plus($body, ":"), $timedPlaceStart);
    if (!truth(invoke($carryIngresses, "has", <dynamic>[$key]))) {
      dynamic $beforeWindow = <String, dynamic>{"start": $timedPlaceStart, "end": get($window, "start")};
      dynamic $scan = callFn(v36_western_houses_scanCircularRegions, <dynamic>[
        $beforeWindow,
        (dynamic self, List argv) {
          dynamic $at = arg(argv, 0);
          return callFn(v24_solar_transits_readTransitLongitude, <dynamic>[$body, $at]);
        },
        $signBoundaries,
        ((get(get(v24_solar_transits_westernSearchPolicy, "sampleHours"), keyOf($body)) * v60_ptolemy_times_day) / 24),
        callFn(v24_solar_transits_readTransitStationTimes, <dynamic>[$beforeWindow, $body]),
      ]);
      dynamic $last = invoke(get($scan, "crossings"), "at", <dynamic>[(-1)]);
      invoke($carryIngresses, "set", <dynamic>[
        $key,
        both(
          $last,
          () => <String, dynamic>{
            "at": get($last, "at"),
            "sign": remainder(
              plus(get($last, "boundaryIndex"), (truth((get($last, "direction") == "retrograde")) ? 11 : 0)),
              12,
            ),
          },
        ),
      ]);
    }
    return invoke($carryIngresses, "get", <dynamic>[$key]);
    return absent;
  };
  dynamic $contacts = invoke($transitPlaces, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $place = arg(argv, 0);
      dynamic $annualDailyEvidence = both(($period == "year"), () => (get($place, "level") == "day"));
      return invoke(callFn($transitBodies, <dynamic>[$place]), "flatMap", <dynamic>[
        (dynamic self, List argv) {
          final temp13 = arg(argv, 0);
          dynamic $body = get(temp13, "body");
          dynamic $conjunctionOnly = get(temp13, "conjunctionOnly");
          dynamic $trace = invoke($traces, "get", <dynamic>[$body]);
          dynamic $natalLongitude = callFn($natalLongitudeOf, <dynamic>[$body]);
          dynamic $natalSign = (truth(($natalLongitude == absent))
              ? absent
              : callFn(v60_ptolemy_times_sign, <dynamic>[$natalLongitude]));
          dynamic $natalOriginAspect = (truth(($natalSign == absent))
              ? absent
              : fallback(
                  callFn(v60_ptolemy_times_ptolemySignAspect, <dynamic>[
                    $natalSign,
                    get(get($place, "natalGovernors"), "sign"),
                  ]),
                  () => "none",
                ));
          dynamic $natalOriginSignFamiliarity = (truth(($natalOriginAspect == "none")) ? "alien" : absent);
          dynamic $natalRulership = callFn(v61_ptolemy_natal_rulers_ptolemyNatalRulership, <dynamic>[
            get($place, "natalGovernors"),
            $body,
          ]);
          dynamic $planetSect = callFn(v61_ptolemy_natal_rulers_ptolemyPlanetSect, <dynamic>[
            $body,
            $natalLongitude,
            $sun,
          ]);
          dynamic $natalMercuryHorizon = ((truth(($body == "Mercury")) && truth((get($place, "level") == "month")))
              ? $mercuryHorizon
              : absent);
          return invoke(get($trace, "intervals"), "flatMap", <dynamic>[
            (dynamic self, List argv) {
              dynamic $interval = arg(argv, 0);
              dynamic $start = invoke(mathClass, "max", <dynamic>[get($place, "start"), get($interval, "start")]);
              dynamic $end = invoke(mathClass, "min", <dynamic>[get($place, "end"), get($interval, "end")]);
              dynamic $transitSign = callFn(v60_ptolemy_times_sign, <dynamic>[get($interval, "longitude")]);
              dynamic $aspect = callFn(v60_ptolemy_times_ptolemySignAspect, <dynamic>[
                get($place, "sign"),
                $transitSign,
              ]);
              dynamic $manuscriptMonth =
                  ((truth((get($place, "level") == "day")) && (!truth($aspect) || truth(($aspect == "conjunction"))))
                  ? get($place, "monthIndex")
                  : absent);
              if (((truth(relation($start, ">=", $end)) || (!truth($aspect) && truth(($manuscriptMonth == absent)))) ||
                  ((truth($conjunctionOnly) || truth($annualDailyEvidence)) && truth(($aspect != "conjunction"))))) {
                return <dynamic>[];
              }
              dynamic $canAttachAspectPassage = both(
                both(
                  ($aspect != "conjunction"),
                  () => either((get($place, "level") == "year"), () => (get($place, "level") == "month")),
                ),
                () => callFn(v60_ptolemy_times_isPtolemyTimeIngressBody, <dynamic>[get($place, "level"), $body]),
              );
              dynamic $ingressAt = maybeGet(
                invoke(get($trace, "crossings"), "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $hit = arg(argv, 0);
                    return (get($hit, "at") == get($interval, "start"));
                  },
                ]),
                "at",
              );
              dynamic $baseWindows = (truth(($manuscriptMonth != absent))
                  ? callFn(v60_ptolemy_times_dayManuscriptWindows, <dynamic>[$place, $manuscriptMonth, $start, $end])
                  : (((truth((get($place, "level") == "year")) && truth(($body == "Jupiter"))) &&
                            truth(($aspect == "conjunction")))
                        ? callFn(v60_ptolemy_times_annualClockWindows, <dynamic>[
                            <String, dynamic>{"start": $start, "end": $end},
                            get($birth, "birthAt"),
                            get($place, "completedYears"),
                          ])
                        : <dynamic>[
                            <String, dynamic>{"start": $start, "end": $end},
                          ]));
              dynamic $monthIndex = get($place, "monthIndex");
              dynamic $windows =
                  ((((truth(($monthIndex != absent)) &&
                              (truth((get($place, "level") == "month")) || truth((get($place, "level") == "day")))) &&
                          truth(($aspect == "conjunction"))) &&
                      truth(callFn(v60_ptolemy_times_isPtolemyTimeIngressBody, <dynamic>[get($place, "level"), $body])))
                  ? invoke($baseWindows, "flatMap", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $slice = arg(argv, 0);
                        return callFn(v60_ptolemy_times_subperiodClockWindows, <dynamic>[
                          $slice,
                          get($birth, "birthAt"),
                          get($place, "completedYears"),
                          $monthIndex,
                          get($place, "dayIndex"),
                        ]);
                      },
                    ])
                  : $baseWindows);
              dynamic $sameAsPrimaryTermRuler = (truth(get($place, "primaryDirection"))
                  ? ($body == get(get(get($place, "primaryDirection"), "term"), "ruler"))
                  : absent);
              dynamic $sameAsNatalMaterialSignRuler = (truth((get($place, "origin") == "Fortune"))
                  ? ($body == $fortuneRuler)
                  : absent);
              return invoke($windows, "flatMap", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $slice = arg(argv, 0);
                  dynamic $dayManuscriptMoonContact = (truth(get($slice, "dayManuscriptProfile"))
                      ? ($transitSign == get($slice, "alternateManuscriptDaySign"))
                      : absent);
                  if ((!truth($aspect) && truth(($dayManuscriptMoonContact != true)))) {
                    return <dynamic>[];
                  }
                  if ((truth($annualDailyEvidence) && !truth($dayManuscriptMoonContact))) {
                    return <dynamic>[];
                  }
                  dynamic $manuscriptStart = (truth($dayManuscriptMoonContact)
                      ? get($slice, "dayManuscriptPeriodStart")
                      : absent);
                  dynamic $earliestStart = invoke(mathClass, "min", <dynamic>[
                    get($place, "fullPeriodStart"),
                    fallback($manuscriptStart, () => get($place, "fullPeriodStart")),
                  ]);
                  dynamic $carried =
                      (((((truth(($ingressAt == absent)) &&
                                      truth((get($interval, "start") == get($window, "start")))) &&
                                  ((truth(($aspect == "conjunction")) || truth($dayManuscriptMoonContact)) ||
                                      truth($canAttachAspectPassage))) &&
                              truth(relation($earliestStart, "<", get($window, "start")))) &&
                          truth(
                            callFn(v60_ptolemy_times_isPtolemyTimeIngressBody, <dynamic>[get($place, "level"), $body]),
                          ))
                      ? callFn($priorIngress, <dynamic>[$body, $earliestStart])
                      : absent);
                  dynamic $uncroppedIngressAt = fallback(
                    $ingressAt,
                    () => (truth((maybeGet($carried, "sign") == $transitSign)) ? get($carried, "at") : absent),
                  );
                  dynamic $enteredDuringTimedPlace = both(
                    both(
                      both(($aspect == "conjunction"), () => ($uncroppedIngressAt != absent)),
                      () => relation(get($place, "fullPeriodStart"), "<=", $uncroppedIngressAt),
                    ),
                    () => relation($uncroppedIngressAt, "<", get($place, "fullPeriodEnd")),
                  );
                  dynamic $manuscriptEnd = get($slice, "dayManuscriptPeriodEnd");
                  dynamic $dayManuscriptEnteredDuringTimedPlace = (truth(get($slice, "dayManuscriptProfile"))
                      ? both(
                          both(
                            both(
                              both(($manuscriptStart != absent), () => ($manuscriptEnd != absent)),
                              () => ($uncroppedIngressAt != absent),
                            ),
                            () => relation($manuscriptStart, "<=", $uncroppedIngressAt),
                          ),
                          () => relation($uncroppedIngressAt, "<", $manuscriptEnd),
                        )
                      : absent);
                  return <dynamic>[
                    <String, dynamic>{
                      ...fields($place),
                      ...fields($slice),
                      "transitBody": $body,
                      "transitSign": $transitSign,
                      "aspectType": fallback($aspect, () => "none"),
                      "dayManuscriptMoonContact": $dayManuscriptMoonContact,
                      "dayManuscriptEnteredDuringTimedPlace": $dayManuscriptEnteredDuringTimedPlace,
                      "dayManuscriptIngressAt": (truth($dayManuscriptEnteredDuringTimedPlace)
                          ? $uncroppedIngressAt
                          : absent),
                      "transitAnnualAspect": fallback(
                        callFn(v60_ptolemy_times_ptolemySignAspect, <dynamic>[$transitSign, get($place, "annualSign")]),
                        () => "none",
                      ),
                      "transitMonthlyAspect": (truth((get($place, "monthSign") == absent))
                          ? absent
                          : fallback(
                              callFn(v60_ptolemy_times_ptolemySignAspect, <dynamic>[
                                $transitSign,
                                get($place, "monthSign"),
                              ]),
                              () => "none",
                            )),
                      "transitNatalOriginAspect": (truth((get($place, "level") == "month"))
                          ? fallback(
                              callFn(v60_ptolemy_times_ptolemySignAspect, <dynamic>[
                                $transitSign,
                                get(get($place, "natalGovernors"), "sign"),
                              ]),
                              () => "none",
                            )
                          : absent),
                      "annualTransitNatalOriginAspect":
                          ((truth((get($place, "level") == "year")) && truth(($body == "Jupiter")))
                          ? fallback(
                              callFn(v60_ptolemy_times_ptolemySignAspect, <dynamic>[
                                $transitSign,
                                get(get($place, "natalGovernors"), "sign"),
                              ]),
                              () => "none",
                            )
                          : absent),
                      "sameAsAnnualLord": ($body == get($place, "annualRuler")),
                      "sameAsMonthlyLord": (truth((get($place, "level") == "month"))
                          ? ($body == get($place, "ruler"))
                          : absent),
                      "sameAsDailyLord": (truth((get($place, "level") == "day"))
                          ? ($body == get($place, "ruler"))
                          : absent),
                      "sameAsPrimaryDirectionRuler":
                          (truth((maybeGet(get($place, "primaryDirection"), "ruler") == absent))
                          ? absent
                          : ($body == get(get($place, "primaryDirection"), "ruler"))),
                      "sameAsPrimaryTermRuler": $sameAsPrimaryTermRuler,
                      "termCoRulerIngress":
                          ((truth(get($place, "primaryDirection")) &&
                              (truth((get($place, "level") == "year")) || truth((get($place, "level") == "primary"))))
                          ? both($sameAsPrimaryTermRuler, () => ($aspect == "conjunction"))
                          : absent),
                      "natalSignAspect": (truth(($natalSign == absent))
                          ? absent
                          : callFn(v60_ptolemy_times_ptolemySignAspect, <dynamic>[$natalSign, get($place, "sign")])),
                      "sameAsNatalMaterialSignRuler": $sameAsNatalMaterialSignRuler,
                      "hasNatalFortuneSameSectHarmoniousWitness": (truth($sameAsNatalMaterialSignRuler)
                          ? $hasNatalFortuneSameSectHarmoniousWitness
                          : absent),
                      "natalFortuneLordLuminaryContacts": (truth($sameAsNatalMaterialSignRuler)
                          ? $fortuneLuminaryContacts
                          : absent),
                      "natalFortuneRulerConditions": (truth($sameAsNatalMaterialSignRuler)
                          ? $natalFortuneRulerConditions
                          : absent),
                      "natalFortuneSaturnJupiterWitness": (truth($sameAsNatalMaterialSignRuler)
                          ? $natalFortuneSaturnJupiterWitness
                          : absent),
                      "natalOriginAspect": $natalOriginAspect,
                      "natalOriginSignFamiliarity": $natalOriginSignFamiliarity,
                      "natalTransitBodySign": $natalSign,
                      "natalRulership": $natalRulership,
                      "planetSect": $planetSect,
                      "natalAuthorTermProfile": get(v60_ptolemy_times_ptolemyTimePolicy, "natalAuthorTerm"),
                      "sameAsNatalAuthorTermRuler":
                          ($body == get(get(get($place, "natalGovernors"), "authorTerm"), "ruler")),
                      "governsNatalOrigin": (truth(relation(get($natalRulership, "length"), ">", 0))
                          ? true
                          : (truth(($sect == absent)) ? absent : false)),
                      "oppositeNatalSect": ((truth($sect) && truth($planetSect)) ? ($sect != $planetSect) : absent),
                      "natalMercuryHorizon": $natalMercuryHorizon,
                      "sameNatalMercuryHorizonSect": ((truth($sect) && truth(maybeGet($natalMercuryHorizon, "sect")))
                          ? ($sect == get($natalMercuryHorizon, "sect"))
                          : absent),
                      "enteredDuringTimedPlace": (truth(($aspect == "conjunction"))
                          ? $enteredDuringTimedPlace
                          : absent),
                      "timedPlaceIngressAt": (truth($enteredDuringTimedPlace) ? $uncroppedIngressAt : absent),
                      "aspectPassageIngressAt":
                          ((((truth($canAttachAspectPassage) && truth(($uncroppedIngressAt != absent))) &&
                                  truth(relation(get($place, "fullPeriodStart"), "<=", $uncroppedIngressAt))) &&
                              truth(relation($uncroppedIngressAt, "<", get($place, "fullPeriodEnd"))))
                          ? invoke(construct(dateFn, <dynamic>[$uncroppedIngressAt]), "toISOString", <dynamic>[])
                          : absent),
                      "physicalIngressAt":
                          (((truth(($ingressAt != absent)) &&
                                  truth(relation(get($slice, "start"), "<=", $ingressAt))) &&
                              truth(relation($ingressAt, "<", get($slice, "end"))))
                          ? $ingressAt
                          : absent),
                      "physicalIngressSign": $transitSign,
                    },
                  ];
                  return absent;
                },
              ]);
              return absent;
            },
          ]);
          return absent;
        },
      ]);
      return absent;
    },
  ]);
  dynamic $lunarPhaseContacts = callFn(v60_ptolemy_times_ptolemyLunarPhaseContacts, <dynamic>[
    $window,
    $places,
    $period,
    $contacts,
  ]);
  dynamic $annualPlaces = invoke($places, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $place = arg(argv, 0);
      return (get($place, "level") == "year");
    },
  ]);
  dynamic $authorTermContacts = invoke($authorPrimary, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $direction = arg(argv, 0);
      dynamic $body = get(get($direction, "term"), "ruler");
      dynamic $trace = invoke($traces, "get", <dynamic>[$body]);
      return invoke(
        invoke($annualPlaces, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $place = arg(argv, 0);
            return both(
              both(
                (get($place, "origin") == get($direction, "origin")),
                () => relation(get($place, "start"), "<", get($direction, "end")),
              ),
              () => relation(get($direction, "start"), "<", get($place, "end")),
            );
          },
        ]),
        "flatMap",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $place = arg(argv, 0);
            return invoke(get($trace, "intervals"), "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $interval = arg(argv, 0);
                dynamic $transitSign = callFn(v60_ptolemy_times_sign, <dynamic>[get($interval, "longitude")]);
                dynamic $start = invoke(mathClass, "max", <dynamic>[
                  get($place, "start"),
                  get($direction, "start"),
                  get($interval, "start"),
                ]);
                dynamic $end = invoke(mathClass, "min", <dynamic>[
                  get($place, "end"),
                  get($direction, "end"),
                  get($interval, "end"),
                ]);
                if (truth(relation($start, ">=", $end))) {
                  return <dynamic>[];
                }
                dynamic $crossing = invoke(get($trace, "crossings"), "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $hit = arg(argv, 0);
                    return (get($hit, "at") == get($interval, "start"));
                  },
                ]);
                dynamic $physicalIngressAt =
                    (((truth($crossing) && truth(relation($start, "<=", get($crossing, "at")))) &&
                        truth(relation(get($crossing, "at"), "<", $end)))
                    ? get($crossing, "at")
                    : absent);
                dynamic $egyptianTermRuler = maybeGet(maybeGet(get($place, "primaryDirection"), "term"), "ruler");
                dynamic $termTableAgreement = (truth(($egyptianTermRuler == absent))
                    ? "egyptian-unavailable"
                    : (truth(($egyptianTermRuler == $body)) ? "same-ruler" : "different-ruler"));
                dynamic $authorNatalTermRuler = get(get(get($place, "natalGovernors"), "authorTerm"), "ruler");
                return invoke(
                  <dynamic>[
                    <dynamic>["primary", get($direction, "sign")],
                    <dynamic>["year", get($place, "annualSign")],
                  ],
                  "flatMap",
                  <dynamic>[
                    (dynamic self, List argv) {
                      final temp14 = valuesOf(arg(argv, 0)).toList();
                      dynamic $level = arg(temp14, 0);
                      dynamic $timedSign = arg(temp14, 1);
                      return (truth(($timedSign != $transitSign))
                          ? <dynamic>[]
                          : <dynamic>[
                              <String, dynamic>{
                                "start": $start,
                                "end": $end,
                                "profile": get(v60_ptolemy_times_ptolemyTimePolicy, "authorTermIngress"),
                                "origin": get($direction, "origin"),
                                "level": $level,
                                "sign": $timedSign,
                                "transitSign": $transitSign,
                                "transitBody": $body,
                                "term": get($direction, "term"),
                                "primarySign": get($direction, "sign"),
                                "primaryRuler": get($direction, "ruler"),
                                "egyptianTermRuler": $egyptianTermRuler,
                                "termTableAgreement": $termTableAgreement,
                                "termTableComparisonProfile": get(
                                  v60_ptolemy_times_ptolemyTimePolicy,
                                  "authorTermComparison",
                                ),
                                "authorNatalTermRuler": $authorNatalTermRuler,
                                "sameAsNatalAuthorTermRuler": ($body == $authorNatalTermRuler),
                                "natalFortuneRulerConditions":
                                    ((truth((get($direction, "origin") == "Fortune")) &&
                                        truth(($body == $fortuneRuler)))
                                    ? $natalFortuneRulerConditions
                                    : absent),
                                "natalFortuneSaturnJupiterWitness":
                                    ((truth((get($direction, "origin") == "Fortune")) && truth(($body == "Saturn")))
                                    ? $natalFortuneSaturnJupiterWitness
                                    : absent),
                                "physicalIngressAt": $physicalIngressAt,
                              },
                            ]);
                    },
                  ],
                );
                return absent;
              },
            ]);
          },
        ],
      );
      return absent;
    },
  ]);
  return <String, dynamic>{
    "status": "ready",
    "policy": v60_ptolemy_times_ptolemyTimePolicy,
    "originCount": get($origins, "length"),
    "places": (truth(($period == "year")) ? $annualPlaces : $places),
    "contacts": (truth(($period == "year"))
        ? invoke($contacts, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              return either(
                (get($contact, "level") != "month"),
                () => both(get($contact, "sameAsMonthlyLord"), () => (get($contact, "aspectType") == "conjunction")),
              );
            },
          ])
        : $contacts),
    "authorTermContacts": $authorTermContacts,
    "lunarPhaseContacts": $lunarPhaseContacts,
  };
  return absent;
}
