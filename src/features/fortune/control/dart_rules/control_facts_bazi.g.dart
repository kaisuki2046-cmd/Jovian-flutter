// GENERATED from src/features/fortune/control/facts/bazi.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v111_bazi_baziLayers = <String, dynamic>{
  "year": <dynamic>["year"],
  "month": <dynamic>["year", "month"],
  "week": <dynamic>["year", "month", "day"],
  "day": <dynamic>["year", "month", "day"],
};
dynamic v111_bazi_baziScope = <String, dynamic>{"year": "yearly", "month": "monthly", "day": "daily"};
dynamic v111_bazi_baziRelation = <String, dynamic>{
  "天干五合": "stem_combine",
  "天干四冲": "stem_clash",
  "六合": "branch_combine",
  "六冲": "branch_clash",
  "相刑": "branch_punishment",
  "三刑": "branch_punishment",
  "六害": "branch_harm",
  "六破": "branch_break",
  "三合": "three_combinations",
  "三会": "three_meetings",
  "同柱": "same_pillar",
};
dynamic v111_bazi_baziFacts(dynamic self, List argv) {
  dynamic $writer = arg(argv, 0);
  dynamic $time = arg(argv, 1);
  dynamic $reference = arg(argv, 2);
  final temp1 = $time;
  dynamic $window = get(temp1, "window");
  dynamic $referenceAt = get(temp1, "referenceAt");
  dynamic $displayWindow = get(temp1, "displayWindow");
  dynamic $chart = maybeGet($reference, "chart");
  dynamic $result = callFn(v33_bazi_calculation_buildBaZiCalculation, <dynamic>[$window, $referenceAt, $chart]);
  dynamic $layers = get(v111_bazi_baziLayers, keyOf(get($displayWindow, "periodType")));
  dynamic $effectiveLayer = invoke($layers, "at", <dynamic>[(-1)]);
  dynamic $nativeClock = maybeGet($chart, "birthContext");
  dynamic $fateClearClock =
      (((((truth($nativeClock) && truth(get($chart, "timeKnown"))) && truth(($effectiveLayer != "year"))) &&
              truth(invoke(numberFn, "isFinite", <dynamic>[get($nativeClock, "longitude")]))) &&
          truth(relation(invoke(mathClass, "abs", <dynamic>[get($nativeClock, "longitude")]), "<=", 180)))
      ? $nativeClock
      : absent);
  dynamic $solarDays = ((truth(($effectiveLayer == "day")) && truth($fateClearClock))
      ? callFn(v84_bazi_apparent_solar_time_fateClearSolarDays, <dynamic>[$window, get($fateClearClock, "longitude")])
      : <dynamic>[]);
  dynamic $jieMonths = (truth(($effectiveLayer == "month"))
      ? construct(mapFn, <dynamic>[
          invoke(get(get($result, "timelines"), "month"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $interval = arg(argv, 0);
              return <dynamic>[
                get($interval, "pillar"),
                callFn(v83_bazi_fateclear_fateClearJieMonth, <dynamic>[get($interval, "start")]),
              ];
            },
          ]),
        ])
      : absent);
  dynamic $cuts = construct(setFn, <dynamic>[
    <dynamic>[get($window, "start"), get($window, "end")],
  ]);
  for (final loop2 in valuesOf($layers)) {
    dynamic $layer = loop2;
    {
      for (final loop3 in valuesOf(get(get($result, "timelines"), keyOf($layer)))) {
        dynamic $item = loop3;
        {
          invoke($cuts, "add", <dynamic>[get($item, "start")]);
        }
      }
    }
  }
  for (final loop4 in valuesOf(get($result, "candidates"))) {
    final temp5 = loop4;
    dynamic $directions = get(temp5, "directions");
    {
      for (final loop6 in valuesOf($directions)) {
        dynamic $direction = loop6;
        {
          for (final loop7 in valuesOf(get($direction, "stages"))) {
            dynamic $stage = loop7;
            {
              if ((truth(relation(get($stage, "start"), ">", get($window, "start"))) &&
                  truth(relation(get($stage, "start"), "<", get($window, "end"))))) {
                invoke($cuts, "add", <dynamic>[get($stage, "start")]);
              }
            }
          }
        }
      }
    }
  }
  dynamic $native = invoke(get($result, "candidates"), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $candidate = arg(argv, 0);
      dynamic $id = invoke($writer, "raw", <dynamic>[
        <String, dynamic>{"rawChart": get($candidate, "natal"), "startDirections": get($candidate, "directions")},
      ]);
      dynamic $verifiedClock = callFn(v91_bazi_annual_relations_annualRelationNatalClockReady, <dynamic>[
        get($candidate, "natal"),
        (maybeGet($chart, "timeKnown") == true),
      ]);
      dynamic $sourceClockReady = (truth($nativeClock)
          ? callFn(v91_bazi_annual_relations_annualRelationNatalClockReady, <dynamic>[
              get($candidate, "natal"),
              (maybeGet($chart, "timeKnown") == true),
              $nativeClock,
            ])
          : $verifiedClock);
      dynamic $solarNatal = ((truth($fateClearClock) && truth($sourceClockReady))
          ? callFn(v83_bazi_fateclear_fateClearSolarBirth, <dynamic>[
              get(get($candidate, "natal"), "utc"),
              get($fateClearClock, "longitude"),
            ])
          : absent);
      dynamic $solarBirthRef = ((truth($solarNatal) && truth($fateClearClock))
          ? <dynamic>[
              invoke($writer, "raw", <dynamic>[
                <String, dynamic>{"solarNatal": $solarNatal, "longitude": get($fateClearClock, "longitude")},
              ]),
            ]
          : <dynamic>[]);
      return <String, dynamic>{
        "candidate": $candidate,
        "id": $id,
        "solarNatal": $solarNatal,
        "solarBirthRef": $solarBirthRef,
        "verifiedClock": $verifiedClock,
        "sourceClockReady": $sourceClockReady,
      };
      return absent;
    },
  ]);
  for (final loop8 in valuesOf($native)) {
    final temp9 = loop8;
    dynamic $candidate = get(temp9, "candidate");
    dynamic $id = get(temp9, "id");
    dynamic $solarNatal = get(temp9, "solarNatal");
    dynamic $solarBirthRef = get(temp9, "solarBirthRef");
    {
      dynamic $basis = plus("bazi:candidate:", get($candidate, "candidateId"));
      for (final loop10 in valuesOf(
        callFn(v37_bazi_source_context_baziLuckTransitions, <dynamic>[$window, get($candidate, "directions")]),
      )) {
        dynamic $transition = loop10;
        {
          invoke($writer, "add", <dynamic>[
            <String, dynamic>{
              "start": get($transition, "at"),
              "end": invoke(mathClass, "min", <dynamic>[get($window, "end"), plus(get($transition, "at"), 1000)]),
            },
            <String, dynamic>{
              "scope": "decadal",
              "factType": "luck_transition",
              "subjectIds": <dynamic>[$basis, "decadal"],
              "exactInstant": invoke(construct(dateFn, <dynamic>[get($transition, "at")]), "toISOString", <dynamic>[]),
              "timePrecision": "second",
              "completeness": (truth(get($transition, "confirmed")) ? "complete" : "partial"),
              "warnings": (truth(get($transition, "confirmed")) ? <dynamic>[] : <dynamic>["正式起运方案未核验，交运仅为候选"]),
              "normalizedPayload": $transition,
            },
            $id,
          ]);
        }
      }
      dynamic $pillars = invoke(get($candidate, "natalPillars"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $item = arg(argv, 0);
          return either((get($item, "layer") != "hour"), () => maybeGet($chart, "timeKnown"));
        },
      ]);
      final temp11 = callFn(v93_bazi_conditions_baziNatalConditions, <dynamic>[
        get($candidate, "natal"),
        (maybeGet($chart, "timeKnown") == true),
      ]);
      dynamic $stemConditions = get(temp11, "stemConditions");
      dynamic $structure = omit(temp11, ["stemConditions"]);
      invoke($writer, "add", <dynamic>[
        $window,
        <String, dynamic>{
          "scope": "natal",
          "factType": "natal_conditions",
          "subjectIds": <dynamic>[plus("bazi:candidate:", get($candidate, "candidateId"))],
          "normalizedPayload": $structure,
        },
        $id,
      ]);
      for (final loop12 in valuesOf($stemConditions)) {
        dynamic $stem = loop12;
        {
          invoke($writer, "add", <dynamic>[
            $window,
            <String, dynamic>{
              "scope": "natal",
              "factType": "stem_condition",
              "subjectIds": <dynamic>[
                plus("bazi:candidate:", get($candidate, "candidateId")),
                plus("stem:", get($stem, "stem")),
              ],
              "normalizedPayload": <String, dynamic>{...fields($stem), "rootPolicy": get($structure, "rootPolicy")},
            },
            $id,
          ]);
        }
      }
      invoke($writer, "add", <dynamic>[
        $window,
        <String, dynamic>{
          "scope": "natal",
          "factType": "natal_structure",
          "subjectIds": <dynamic>[plus("bazi:candidate:", get($candidate, "candidateId"))],
          "normalizedPayload": <String, dynamic>{
            "pillars": $pillars,
            "dayMaster": get(get(get($candidate, "natal"), "day"), keyOf(0)),
            "roots": invoke(
              invoke($pillars, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $item = arg(argv, 0);
                  return invoke(get($item, "hiddenStems"), "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $hidden = arg(argv, 0);
                      return (get($hidden, "element") ==
                          maybeGet(
                            invoke($pillars, "find", <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $p = arg(argv, 0);
                                return (get($p, "layer") == "day");
                              },
                            ]),
                            "stemElement",
                          ));
                    },
                  ]);
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $item = arg(argv, 0);
                  return get($item, "layer");
                },
              ],
            ),
            "timeKnown": (maybeGet($chart, "timeKnown") == true),
            "strength": "undetermined",
            "usefulElements": "undetermined",
          },
        },
        $id,
      ]);
      if (((truth(get($solarDays, "length")) && truth($fateClearClock)) && truth($solarNatal))) {
        dynamic $natal = $solarNatal;
        dynamic $direction =
            ((truth((get($natal, "year") == get(get($candidate, "natal"), "year"))) &&
                truth((get($natal, "month") == get(get($candidate, "natal"), "month"))))
            ? invoke(get($candidate, "directions"), "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return get($row, "confirmed");
                },
              ])
            : absent);
        dynamic $calendarCuts = invoke(
          <dynamic>[
            ...valuesOf(get(get($result, "timelines"), "year")),
            ...valuesOf(get(get($result, "timelines"), "month")),
            ...valuesOf(fallback(maybeGet($direction, "stages"), () => <dynamic>[])),
          ],
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "start");
            },
          ],
        );
        for (final loop13 in valuesOf($solarDays)) {
          dynamic $solarDay = loop13;
          {
            dynamic $start = invoke(mathClass, "max", <dynamic>[
              get($solarDay, "start"),
              invoke(dateFn, "parse", <dynamic>[get($natal, "utc")]),
            ]);
            if (truth(relation($start, ">=", get($solarDay, "end")))) {
              continue;
            }
            dynamic $cuts = invoke(
              <dynamic>[
                ...valuesOf(
                  construct(setFn, <dynamic>[
                    <dynamic>[
                      $start,
                      ...valuesOf(
                        invoke($calendarCuts, "filter", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $at = arg(argv, 0);
                            return both(relation($start, "<", $at), () => relation($at, "<", get($solarDay, "end")));
                          },
                        ]),
                      ),
                      get($solarDay, "end"),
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
            dynamic $apparentDay = callFn(v19_fact_time_context_utcRange, <dynamic>[
              get($solarDay, "solarStart"),
              get($solarDay, "solarEnd"),
            ]);
            dynamic $solarRaw = invoke($writer, "raw", <dynamic>[
              <String, dynamic>{
                "apparentDay": $apparentDay,
                "solarDate": get($solarDay, "solarDate"),
                "pillar": get($solarDay, "pillar"),
              },
            ]);
            {
              dynamic $index = 1;
              for (; truth(relation($index, "<", get($cuts, "length"))); ($index = plus($index, 1))) {
                dynamic $range = <String, dynamic>{
                  "start": get($cuts, keyOf(($index - 1))),
                  "end": get($cuts, keyOf($index)),
                };
                dynamic $year = invoke(get(get($result, "timelines"), "year"), "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return both(
                      relation(get($row, "start"), "<=", get($range, "start")),
                      () => relation(get($range, "start"), "<", get($row, "end")),
                    );
                  },
                ]);
                dynamic $month = invoke(get(get($result, "timelines"), "month"), "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return both(
                      relation(get($row, "start"), "<=", get($range, "start")),
                      () => relation(get($range, "start"), "<", get($row, "end")),
                    );
                  },
                ]);
                dynamic $stage = maybeInvoke(maybeGet($direction, "stages"), "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return both(
                      relation(get($row, "start"), "<=", get($range, "start")),
                      () => relation(get($range, "start"), "<", get($row, "end")),
                    );
                  },
                ]);
                dynamic $luck = ((truth(maybeGet($stage, "pillar")) && truth($direction))
                    ? <String, dynamic>{
                        "pillar": get(get($stage, "pillar"), "pillar"),
                        "genderBasis": get($direction, "genderBasis"),
                      }
                    : absent);
                dynamic $reading = callFn(v83_bazi_fateclear_fateClearPeriodReading, <dynamic>[
                  $natal,
                  get($year, "pillar"),
                  get($month, "pillar"),
                  $luck,
                  $solarDay,
                ]);
                invoke($writer, "add", <dynamic>[
                  $range,
                  <String, dynamic>{
                    "scope": "daily",
                    "factType": "fateclear_bazi_context",
                    "subjectIds": <dynamic>[$basis, "flow:day"],
                    "normalizedPayload": <String, dynamic>{
                      ...fields(
                        callFn(v83_bazi_fateclear_fateClearBranchContext, <dynamic>[
                          $natal,
                          true,
                          "day",
                          get($solarDay, "pillar"),
                          $reading,
                        ]),
                      ),
                      ...fields($reading),
                      "apparentDay": $apparentDay,
                      "solarDate": get($solarDay, "solarDate"),
                    },
                  },
                  $solarRaw,
                  $id,
                  ...valuesOf($solarBirthRef),
                ]);
              }
            }
          }
        }
      }
    }
  }
  dynamic $boundaries = invoke(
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
  dynamic $segments = <dynamic>[];
  dynamic $continuous = construct(mapFn, <dynamic>[]);
  dynamic $scope = get(v111_bazi_baziScope, keyOf($effectiveLayer));
  {
    dynamic $index = 1;
    for (; truth(relation($index, "<", get($boundaries, "length"))); ($index = plus($index, 1))) {
      dynamic $range = <String, dynamic>{
        "start": get($boundaries, keyOf(($index - 1))),
        "end": get($boundaries, keyOf($index)),
      };
      dynamic $flows = invoke($layers, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $layer = arg(argv, 0);
          dynamic $interval = invoke(get(get($result, "timelines"), keyOf($layer)), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $item = arg(argv, 0);
              return both(
                relation(get($item, "start"), "<=", get($range, "start")),
                () => relation(get($range, "start"), "<", get($item, "end")),
              );
            },
          ]);
          return <String, dynamic>{
            "layer": $layer,
            "pillar": get($interval, "pillar"),
            "boundary": (truth((get($interval, "start") == get($range, "start")))
                ? get($interval, "boundary")
                : absent),
          };
          return absent;
        },
      ]);
      dynamic $segment = <String, dynamic>{
        ...fields(callFn(v19_fact_time_context_utcRange, <dynamic>[get($range, "start"), get($range, "end")])),
        "flows": $flows,
        "baziTimezone": get(get(v23_context_factPolicies, "bazi"), "timeZone"),
        "displayTimezone": get($time, "displayTimezone"),
        "boundary": invoke(
          invoke($flows, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $flow = arg(argv, 0);
              return get($flow, "boundary");
            },
          ]),
          "filter",
          <dynamic>[booleanFn],
        ),
        "policyVersion": get(get(v23_context_factPolicies, "bazi"), "rules"),
      };
      invoke($segments, "push", <dynamic>[$segment]);
      dynamic $raw = invoke($writer, "raw", <dynamic>[$segment]);
      invoke($writer, "add", <dynamic>[
        $range,
        <String, dynamic>{
          "scope": $scope,
          "factType": "time_segment",
          "subjectIds": invoke($flows, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $item = arg(argv, 0);
              return get($item, "layer");
            },
          ]),
          "normalizedPayload": $segment,
        },
        $raw,
      ]);
      dynamic $year = maybeGet(
        invoke($flows, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $flow = arg(argv, 0);
            return (get($flow, "layer") == "year");
          },
        ]),
        "pillar",
      );
      dynamic $civilYear = (truth(($scope == "yearly"))
          ? callFn(numberFn, <dynamic>[
              invoke(
                get(callFn(v17_fortune_calendar_fortuneReferenceFields, <dynamic>[get($range, "start")]), "date"),
                "slice",
                <dynamic>[0, 4],
              ),
            ])
          : absent);
      dynamic $annualYear = (truth(($civilYear == absent))
          ? absent
          : (truth(
                  (invoke(
                        callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[
                          invoke(dateFn, "UTC", <dynamic>[$civilYear, 6, 1]),
                        ]),
                        "getYearInGanZhiExact",
                        <dynamic>[],
                      ) ==
                      $year),
                )
                ? $civilYear
                : ($civilYear - 1)));
      dynamic $month = maybeGet(
        invoke($flows, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $flow = arg(argv, 0);
            return (get($flow, "layer") == "month");
          },
        ]),
        "pillar",
      );
      dynamic $jieMonth = (truth($month) ? maybeInvoke($jieMonths, "get", <dynamic>[$month]) : absent);
      dynamic $day = maybeGet(
        invoke($flows, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $flow = arg(argv, 0);
            return (get($flow, "layer") == "day");
          },
        ]),
        "pillar",
      );
      dynamic $annualTwistCaseRange = (truth($day)
          ? callFn(v37_bazi_source_context_luAnnualTwistDayRange, <dynamic>[$range])
          : absent);
      dynamic $rootlessCaseRange = (truth($day)
          ? callFn(v92_bazi_lu_rootless_luRootlessDayRange, <dynamic>[$range])
          : absent);
      if ((truth($month) && truth($day))) {
        invoke($writer, "add", <dynamic>[
          $range,
          <String, dynamic>{
            "scope": "daily",
            "factType": "calendar_pattern",
            "subjectIds": <dynamic>["flow:month", "flow:day"],
            "normalizedPayload": callFn(v37_bazi_source_context_luMonthDayTwist, <dynamic>[$month, $day]),
          },
          $raw,
        ]);
      }
      for (final loop14 in valuesOf($native)) {
        final temp15 = loop14;
        dynamic $candidate = get(temp15, "candidate");
        dynamic $id = get(temp15, "id");
        dynamic $solarNatal = get(temp15, "solarNatal");
        dynamic $solarBirthRef = get(temp15, "solarBirthRef");
        dynamic $verifiedClock = get(temp15, "verifiedClock");
        dynamic $sourceClockReady = get(temp15, "sourceClockReady");
        {
          dynamic $basis = plus("bazi:candidate:", get($candidate, "candidateId"));
          dynamic $current = invoke($flows, "at", <dynamic>[(-1)]);
          dynamic $moving = plus("flow:", get($current, "layer"));
          dynamic $facts = callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
            get($current, "pillar"),
            get(get(get($candidate, "natal"), "day"), keyOf(0)),
          ]);
          dynamic $nativePillars = invoke(
            invoke(
              <dynamic>["year", "month", "day", "hour"],
              "filter",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $layer = arg(argv, 0);
                  return either(($layer != "hour"), () => maybeGet($chart, "timeKnown"));
                },
              ],
            ),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $layer = arg(argv, 0);
                return <String, dynamic>{
                  "id": plus("natal:", $layer),
                  "pillar": get(get($candidate, "natal"), keyOf($layer)),
                };
              },
            ],
          );
          dynamic $shared = <dynamic>[
            ...valuesOf($nativePillars),
            ...valuesOf(
              invoke($flows, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $item = arg(argv, 0);
                  return <String, dynamic>{"id": plus("flow:", get($item, "layer")), "pillar": get($item, "pillar")};
                },
              ]),
            ),
          ];
          dynamic $interactions = callFn(v33_bazi_calculation_baziInteractions, <dynamic>[$shared]);
          for (final loop16 in valuesOf($flows)) {
            dynamic $flow = loop16;
            {
              invoke($writer, "add", <dynamic>[
                $range,
                <String, dynamic>{
                  "scope": get(v111_bazi_baziScope, keyOf(get($flow, "layer"))),
                  "factType": "layer_pillar",
                  "subjectIds": <dynamic>[$basis, plus("flow:", get($flow, "layer"))],
                  "normalizedPayload": <String, dynamic>{
                    "layer": get($flow, "layer"),
                    ...fields(
                      callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
                        get($flow, "pillar"),
                        get(get(get($candidate, "natal"), "day"), keyOf(0)),
                      ]),
                    ),
                    "natalPillars": $nativePillars,
                    "calendarPolicy": get(get(v23_context_factPolicies, "bazi"), "rules"),
                  },
                },
                $raw,
                $id,
              ]);
            }
          }
          invoke($writer, "add", <dynamic>[
            $range,
            <String, dynamic>{
              "scope": $scope,
              "factType": "source_layer_context",
              "subjectIds": <dynamic>[$basis],
              "normalizedPayload": callFn(v37_bazi_source_context_baziSourceContext, <dynamic>[
                get($candidate, "natal"),
                (maybeGet($chart, "timeKnown") == true),
                $flows,
              ]),
            },
            $raw,
            $id,
          ]);
          dynamic $start = invoke(mathClass, "max", <dynamic>[
            get($range, "start"),
            invoke(dateFn, "parse", <dynamic>[get(get($candidate, "natal"), "utc")]),
          ]);
          if (((((((truth($sourceClockReady) && truth($jieMonth)) &&
                              truth((get($jieMonth, "monthPillar") == $month))) &&
                          truth((get($jieMonth, "annualPillar") == $year))) &&
                      truth(relation(get($jieMonth, "start"), "<=", $start))) &&
                  truth(relation($start, "<", get($range, "end")))) &&
              truth(relation(get($range, "end"), "<=", get($jieMonth, "end"))))) {
            final temp17 = $candidate;
            dynamic $natal = get(temp17, "natal");
            dynamic $clashedNatalPositions = invoke(
              invoke(get($interactions, "pairs"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both(
                    (get($row, "kind") == "六冲"),
                    () => invoke(get($row, "members"), "includes", <dynamic>["flow:month"]),
                  );
                },
              ]),
              "flatMap",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return invoke(get($row, "members"), "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $position = arg(argv, 0);
                      return either(($position == "natal:day"), () => ($position == "natal:year"));
                    },
                  ]);
                },
              ],
            );
            invoke($writer, "add", <dynamic>[
              <String, dynamic>{"start": $start, "end": get($range, "end")},
              <String, dynamic>{
                "scope": "monthly",
                "factType": "bazi_jie_month_context",
                "subjectIds": <dynamic>[$basis, "flow:year", "flow:month", "natal:year", "natal:day"],
                "normalizedPayload": <String, dynamic>{
                  "monthPillar": $month,
                  "annualPillar": $year,
                  "jieStartDate": get(
                    callFn(v17_fortune_calendar_fortuneReferenceFields, <dynamic>[get($jieMonth, "start")]),
                    "date",
                  ),
                  "dayMaster": get(get($natal, "day"), keyOf(0)),
                  "monthTenGod": get($facts, "tenGod"),
                  "natalDayBranch": get(get($natal, "day"), keyOf(1)),
                  "natalYearBranch": get(get($natal, "year"), keyOf(1)),
                  "clashedNatalPositions": $clashedNatalPositions,
                },
              },
              $raw,
              $id,
            ]);
          }
          dynamic $confirmed = invoke(get($candidate, "directions"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $direction = arg(argv, 0);
              return get($direction, "confirmed");
            },
          ]);
          dynamic $verifiedFourPillars = both((maybeGet($chart, "timeKnown") == true), () => $sourceClockReady);
          dynamic $selected = (truth((get($confirmed, "length") == 1)) ? get($confirmed, keyOf(0)) : absent);
          dynamic $timingStage = maybeInvoke(maybeGet($selected, "stages"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $item = arg(argv, 0);
              return both(
                relation(get($item, "start"), "<=", get($range, "start")),
                () => relation(get($range, "start"), "<", get($item, "end")),
              );
            },
          ]);
          dynamic $timing = (((truth(maybeGet($timingStage, "pillar")) && truth($year)) && truth($month))
              ? callFn(v37_bazi_source_context_baziWorkTimingContext, <dynamic>[
                  get($candidate, "natal"),
                  (maybeGet($chart, "timeKnown") == true),
                  get(get($timingStage, "pillar"), "pillar"),
                  $year,
                  $month,
                  $day,
                ])
              : absent);
          dynamic $reviewDay = both(
            both(both(both(($scope == "daily"), () => $day), () => $month), () => $sourceClockReady),
            () => relation($start, "<", get($range, "end")),
          );
          dynamic $dayStage = ((truth($reviewDay) && truth($verifiedFourPillars))
              ? maybeInvoke(maybeGet($selected, "stages"), "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $item = arg(argv, 0);
                    return both(
                      relation(get($item, "start"), "<=", $start),
                      () => relation($start, "<", get($item, "end")),
                    );
                  },
                ])
              : absent);
          dynamic $dayLuck = maybeGet(maybeGet($dayStage, "pillar"), "pillar");
          dynamic $dayLuckInputs = (truth($dayLuck)
              ? <dynamic>[
                  ...valuesOf($shared),
                  <String, dynamic>{"id": "decadal", "pillar": $dayLuck},
                ]
              : absent);
          dynamic $dayLuckInteractions = both(
            $dayLuckInputs,
            () => callFn(v33_bazi_calculation_baziInteractions, <dynamic>[$dayLuckInputs]),
          );
          if (truth($reviewDay)) {
            dynamic $contact = callFn(v37_bazi_source_context_baziDailyBranchContext, <dynamic>[
              get($candidate, "natal"),
              (maybeGet($chart, "timeKnown") == true),
              $day,
              $month,
              fallback($dayLuckInteractions, () => $interactions),
              $year,
              $dayLuck,
              (truth(($timingStage == $dayStage)) ? $timing : absent),
            ]);
            dynamic $positions = construct(setFn, <dynamic>[
              <dynamic>[
                "flow:day",
                ...valuesOf(
                  invoke(get($contact, "contacts"), "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return get($row, "target");
                    },
                  ]),
                ),
                ...valuesOf(
                  invoke(get($contact, "completedGroups"), "flatMap", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return invoke(get($row, "positions"), "flat", <dynamic>[]);
                    },
                  ]),
                ),
              ],
            ]);
            dynamic $workContact = either(
              get($contact, "workMonthBranchConfirmed"),
              () => get($contact, "workRepeatedBranchConfirmed"),
            );
            if (truth($workContact)) {
              invoke($positions, "add", <dynamic>["flow:year"]);
            }
            if (truth(get($contact, "workRepeatedBranchConfirmed"))) {
              invoke($positions, "add", <dynamic>["flow:month"]);
            }
            if ((truth($workContact) ||
                truth(
                  invoke(get($contact, "repeatedContacts"), "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return invoke(get($row, "background"), "some", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $item = arg(argv, 0);
                          return (get($item, "layer") == "decadal");
                        },
                      ]);
                    },
                  ]),
                ))) {
              invoke($positions, "add", <dynamic>["decadal"]);
            }
            invoke($writer, "add", <dynamic>[
              <String, dynamic>{"start": $start, "end": get($range, "end")},
              <String, dynamic>{
                "scope": $scope,
                "factType": "daily_branch_context",
                "subjectIds": <dynamic>[$basis, ...valuesOf($positions)],
                "normalizedPayload": $contact,
              },
              $raw,
              $id,
            ]);
          }
          for (final loop18 in valuesOf(get($interactions, "pairs"))) {
            dynamic $relation = loop18;
            {
              invoke($writer, "add", <dynamic>[
                $range,
                <String, dynamic>{
                  "scope": $scope,
                  "factType": "pillar_relation",
                  "subjectIds": <dynamic>[$basis, ...valuesOf(get($relation, "members"))],
                  "normalizedPayload": <String, dynamic>{
                    ...fields($relation),
                    "pillars": invoke($shared, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $item = arg(argv, 0);
                        return invoke(get($relation, "members"), "includes", <dynamic>[get($item, "id")]);
                      },
                    ]),
                  },
                },
                $raw,
                $id,
              ]);
            }
          }
          invoke($writer, "add", <dynamic>[
            $range,
            <String, dynamic>{
              "scope": $scope,
              "factType": "ten_god",
              "subjectIds": <dynamic>[$basis, "natal:day", $moving],
              "normalizedPayload": <String, dynamic>{
                "dayMaster": get(get(get($candidate, "natal"), "day"), keyOf(0)),
                "stem": get($facts, "stem"),
                "tenGod": get($facts, "tenGod"),
              },
            },
            $raw,
            $id,
          ]);
          for (final loop19 in valuesOf(get($facts, "hiddenStems"))) {
            dynamic $item = loop19;
            {
              invoke($writer, "add", <dynamic>[
                $range,
                <String, dynamic>{
                  "scope": $scope,
                  "factType": "hidden_stem_ten_god",
                  "subjectIds": <dynamic>[$basis, "natal:day", $moving],
                  "normalizedPayload": <String, dynamic>{
                    "dayMaster": get(get(get($candidate, "natal"), "day"), keyOf(0)),
                    "branch": get($facts, "branch"),
                    ...fields($item),
                  },
                },
                $raw,
                $id,
              ]);
            }
          }
          dynamic $relations(dynamic self, List argv) {
            dynamic $inputs = arg(argv, 0);
            dynamic $compared = arg(argv, 1);
            dynamic $luck = arg(argv, 2);
            dynamic $hasLuck = (dynamic self, List argv) {
              dynamic $ids = arg(argv, 0);
              return (truth($luck) ? invoke($ids, "includes", <dynamic>["decadal"]) : true);
            };
            dynamic $emit = (dynamic self, List argv) {
              dynamic $kind = arg(argv, 0);
              dynamic $ids = arg(argv, 1);
              dynamic $payload = arg(argv, 2);
              dynamic $pillars = invoke($inputs, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $item = arg(argv, 0);
                  return invoke($ids, "includes", <dynamic>[get($item, "id")]);
                },
              ]);
              dynamic $identity = invoke(jsonClass, "stringify", <dynamic>[
                <dynamic>[$basis, $kind, $pillars, maybeGet($luck, "genderBasis")],
              ]);
              dynamic $previous = invoke($continuous, "get", <dynamic>[$identity]);
              dynamic $signalStart = (truth((maybeGet($previous, "end") == get($range, "start")))
                  ? get($previous, "start")
                  : get($range, "start"));
              invoke($continuous, "set", <dynamic>[
                $identity,
                <String, dynamic>{"start": $signalStart, "end": get($range, "end")},
              ]);
              invoke($writer, "add", <dynamic>[
                $range,
                <String, dynamic>{
                  "scope": $scope,
                  "factType": $kind,
                  "subjectIds": <dynamic>[$basis, ...valuesOf($ids)],
                  "parentSignalId": plus(plus(plus("bazi:", $identity), ":"), $signalStart),
                  "completeness": ((truth($luck) && !truth(get($luck, "confirmed"))) ? "partial" : "complete"),
                  "warnings": ((truth($luck) && !truth(get($luck, "confirmed")))
                      ? <dynamic>["大运为条件推算，尚未确认正式起运口径"]
                      : <dynamic>[]),
                  "normalizedPayload": <String, dynamic>{
                    ...fields($payload),
                    "pillars": $pillars,
                    "ruleId": plus(plus("fortune-bazi-", $kind), "-v1"),
                    "conditionsMet": <dynamic>["干支模式匹配"],
                    "unresolvedConditions": <dynamic>["合化条件未计算"],
                    "luck": $luck,
                  },
                },
                $raw,
                $id,
              ]);
              return absent;
            };
            for (final loop20 in valuesOf(get($compared, "pairs"))) {
              dynamic $item = loop20;
              {
                if ((truth(invoke(get($item, "members"), "includes", <dynamic>[$moving])) &&
                    truth(callFn($hasLuck, <dynamic>[get($item, "members")])))) {
                  callFn($emit, <dynamic>[
                    get(v111_bazi_baziRelation, keyOf(get($item, "kind"))),
                    get($item, "members"),
                    $item,
                  ]);
                }
              }
            }
            for (final loop21 in valuesOf(get($compared, "groups"))) {
              dynamic $item = loop21;
              {
                dynamic $ids = invoke(get($item, "byBranch"), "flat", <dynamic>[]);
                if ((truth(invoke($ids, "includes", <dynamic>[$moving])) && truth(callFn($hasLuck, <dynamic>[$ids])))) {
                  callFn($emit, <dynamic>[get(v111_bazi_baziRelation, keyOf(get($item, "kind"))), $ids, $item]);
                }
              }
            }
            for (final loop22 in valuesOf(get($compared, "elemental"))) {
              dynamic $item = loop22;
              {
                dynamic $ids = <dynamic>[get($item, "from"), get($item, "to")];
                if (((!truth(invoke($ids, "includes", <dynamic>[$moving])) ||
                        !truth(callFn($hasLuck, <dynamic>[$ids]))) ||
                    truth((get($item, "kind") == "同五行")))) {
                  continue;
                }
                callFn($emit, <dynamic>[
                  (truth(invoke(get($item, "kind"), "includes", <dynamic>["克"])) ? "controlling" : "generating"),
                  $ids,
                  $item,
                ]);
              }
            }
            return absent;
          }

          callFn($relations, <dynamic>[$shared, $interactions]);
          if (((((truth($verifiedFourPillars) && truth($year)) && truth($month)) && truth($day)) &&
              truth(relation($start, "<", get($range, "end"))))) {
            dynamic $stage = $dayStage;
            dynamic $luck = (truth(maybeGet($stage, "pillar"))
                ? <String, dynamic>{
                    "pillar": get(get($stage, "pillar"), "pillar"),
                    "start": get($stage, "start"),
                    "end": get($stage, "end"),
                  }
                : absent);
            dynamic $birthTimeZone = fallback(
              maybeGet($nativeClock, "timeZone"),
              () => get(get(v23_context_factPolicies, "bazi"), "timeZone"),
            );
            dynamic $twistRange =
                ((truth($annualTwistCaseRange) && truth(relation($start, "<", get($annualTwistCaseRange, "end"))))
                ? <String, dynamic>{
                    "start": invoke(mathClass, "max", <dynamic>[$start, get($annualTwistCaseRange, "start")]),
                    "end": get($annualTwistCaseRange, "end"),
                  }
                : absent);
            invoke($writer, "add", <dynamic>[
              fallback($twistRange, () => <String, dynamic>{"start": $start, "end": get($range, "end")}),
              <String, dynamic>{
                "scope": "daily",
                "factType": "lu_annual_daily_twist",
                "subjectIds": <dynamic>[$basis, "natal:day", "natal:hour", "flow:year", "flow:month", "flow:day"],
                "normalizedPayload": callFn(v37_bazi_source_context_luAnnualDailyTwistCase, <dynamic>[
                  get($candidate, "natal"),
                  $birthTimeZone,
                  $year,
                  $month,
                  $day,
                  maybeGet($luck, "pillar"),
                  ($twistRange != absent),
                ]),
              },
              $raw,
              $id,
            ]);
            if ((truth($rootlessCaseRange) && truth(relation($start, "<", get($rootlessCaseRange, "end"))))) {
              invoke($writer, "add", <dynamic>[
                <String, dynamic>{
                  ...fields($rootlessCaseRange),
                  "start": invoke(mathClass, "max", <dynamic>[$start, get($rootlessCaseRange, "start")]),
                },
                <String, dynamic>{
                  "scope": "daily",
                  "factType": "lu_rootless_day_case",
                  "subjectIds": <dynamic>[$basis, "natal:day", "decadal", "flow:year", "flow:month", "flow:day"],
                  "normalizedPayload": callFn(v92_bazi_lu_rootless_luRootlessDayCase, <dynamic>[
                    get($candidate, "natal"),
                    $birthTimeZone,
                    $year,
                    $month,
                    $day,
                    $luck,
                  ]),
                },
                $raw,
                $id,
              ]);
            }
          }
          if ((((truth(($scope == "monthly")) && truth($year)) && truth($month)) &&
              (truth($verifiedClock) || truth($solarNatal)))) {
            dynamic $natal = fallback($solarNatal, () => get($candidate, "natal"));
            dynamic $stage = maybeInvoke(maybeGet($selected, "stages"), "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $item = arg(argv, 0);
                return both(
                  both(
                    relation(get($item, "start"), "<=", get($range, "start")),
                    () => relation(get($range, "start"), "<", get($item, "end")),
                  ),
                  () => get($item, "pillar"),
                );
              },
            ]);
            dynamic $luck =
                ((((truth(maybeGet($stage, "pillar")) && truth($selected)) &&
                        truth((get($natal, "year") == get(get($candidate, "natal"), "year")))) &&
                    truth((get($natal, "month") == get(get($candidate, "natal"), "month"))))
                ? <String, dynamic>{
                    "pillar": get(get($stage, "pillar"), "pillar"),
                    "genderBasis": get($selected, "genderBasis"),
                  }
                : absent);
            dynamic $reading = callFn(v83_bazi_fateclear_fateClearPeriodReading, <dynamic>[
              $natal,
              $year,
              $month,
              $luck,
            ]);
            dynamic $monthlyLayerOrderVerified =
                ((((((((truth($jieMonth) && truth((get($jieMonth, "annualPillar") == $year))) &&
                                        truth((get($jieMonth, "monthPillar") == $month))) &&
                                    truth(relation(get($jieMonth, "start"), "<=", get($range, "start")))) &&
                                truth(relation(get($range, "end"), "<=", get($jieMonth, "end")))) &&
                            truth($luck)) &&
                        truth($stage)) &&
                    truth(relation(get($range, "end"), "<=", get($stage, "end"))))
                ? true
                : absent);
            dynamic $repeatedTheme = (((truth($monthlyLayerOrderVerified) && truth($jieMonth)) && truth($stage))
                ? callFn(v83_bazi_fateclear_repeatedMonthStemTheme, <dynamic>[
                    get(get($natal, "day"), keyOf(0)),
                    $jieMonth,
                    get($stage, "start"),
                  ])
                : absent);
            invoke($writer, "add", <dynamic>[
              $range,
              <String, dynamic>{
                "scope": $scope,
                "factType": "fateclear_bazi_context",
                "subjectIds": <dynamic>[$basis, $moving],
                "normalizedPayload": <String, dynamic>{
                  ...fields(
                    callFn(v83_bazi_fateclear_fateClearBranchContext, <dynamic>[
                      $natal,
                      (maybeGet($chart, "timeKnown") == true),
                      "month",
                      $month,
                      $reading,
                    ]),
                  ),
                  ...fields(
                    callFn(v83_bazi_fateclear_fateClearMonthlyExample, <dynamic>[
                      $natal,
                      (maybeGet($chart, "timeKnown") == true),
                      $year,
                      $month,
                      $luck,
                    ]),
                  ),
                  "jieMonth": $jieMonth,
                  "monthlyLayerOrderVerified": $monthlyLayerOrderVerified,
                  "flowAnnualStem": get($year, keyOf(0)),
                  "repeatedMonthStemTheme": maybeGet($repeatedTheme, "theme"),
                  "previousJieMonthPillar": maybeGet($repeatedTheme, "previousMonthPillar"),
                  ...fields($reading),
                },
              },
              $raw,
              $id,
              ...valuesOf($solarBirthRef),
            ]);
          }
          if (((((truth(($scope == "monthly")) && truth($verifiedFourPillars)) && truth($year)) && truth($month)) &&
              truth(relation($start, "<", get($range, "end"))))) {
            dynamic $stage = maybeInvoke(maybeGet($selected, "stages"), "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(relation(get($row, "start"), "<=", $start), () => relation($start, "<", get($row, "end")));
              },
            ]);
            dynamic $luck = (truth(maybeGet($stage, "pillar"))
                ? <String, dynamic>{
                    "pillar": get(get($stage, "pillar"), "pillar"),
                    "start": get($stage, "start"),
                    "end": get($stage, "end"),
                  }
                : absent);
            invoke($writer, "add", <dynamic>[
              <String, dynamic>{"start": $start, "end": get($range, "end")},
              <String, dynamic>{
                "scope": $scope,
                "factType": "smth_tai_sui_clash_month",
                "subjectIds": <dynamic>[$basis, "natal:day", "natal:hour", "decadal", "flow:year", "flow:month"],
                "normalizedPayload": callFn(v94_bazi_smth_month_cases_smthTaiSuiClashMonth, <dynamic>[
                  get($candidate, "natal"),
                  $year,
                  $month,
                  $luck,
                ]),
              },
              $raw,
              $id,
            ]);
            invoke($writer, "add", <dynamic>[
              <String, dynamic>{"start": $start, "end": get($range, "end")},
              <String, dynamic>{
                "scope": $scope,
                "factType": "smth_fire_assembly_month",
                "subjectIds": <dynamic>[$basis, "natal:month", "decadal", "flow:year", "flow:month"],
                "normalizedPayload": callFn(v94_bazi_smth_month_cases_smthFireAssemblyMonth, <dynamic>[
                  get($candidate, "natal"),
                  $year,
                  $month,
                  $luck,
                ]),
              },
              $raw,
              $id,
            ]);
            invoke($writer, "add", <dynamic>[
              <String, dynamic>{"start": $start, "end": get($range, "end")},
              <String, dynamic>{
                "scope": $scope,
                "factType": "smth_dragon_back_month",
                "subjectIds": <dynamic>[$basis, "natal:day", "flow:year", "flow:month"],
                "normalizedPayload": callFn(v94_bazi_smth_month_cases_smthDragonBackMonth, <dynamic>[
                  get($candidate, "natal"),
                  $year,
                  $month,
                ]),
              },
              $raw,
              $id,
            ]);
            dynamic $dayVirtueMonths = callFn(v94_bazi_smth_month_cases_smthDayVirtueMonth, <dynamic>[
              get($candidate, "natal"),
              $year,
              $month,
              <String, dynamic>{"start": $start, "end": get($range, "end")},
              $luck,
              maybeGet($nativeClock, "timeZone"),
            ]);
            for (final loop23 in valuesOf($dayVirtueMonths)) {
              final temp24 = loop23;
              dynamic $monthStart = get(temp24, "start");
              dynamic $monthEnd = get(temp24, "end");
              dynamic $payload = get(temp24, "payload");
              {
                invoke($writer, "add", <dynamic>[
                  <String, dynamic>{"start": $monthStart, "end": $monthEnd},
                  <String, dynamic>{
                    "scope": $scope,
                    "factType": "smth_day_virtue_month",
                    "subjectIds": <dynamic>[$basis, "natal:day", "natal:hour", "decadal", "flow:year", "flow:month"],
                    "normalizedPayload": $payload,
                  },
                  $raw,
                  $id,
                ]);
              }
            }
          }
          if ((truth($year) && (truth($sourceClockReady) || truth(($scope == "yearly"))))) {
            dynamic $stage = maybeInvoke(maybeGet($selected, "stages"), "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $item = arg(argv, 0);
                return both(
                  relation(get($item, "start"), "<=", $start),
                  () => relation($start, "<", get($item, "end")),
                );
              },
            ]);
            dynamic $luck = (truth(maybeGet($stage, "pillar"))
                ? <String, dynamic>{"status": "confirmed", "pillar": get(get($stage, "pillar"), "pillar")}
                : (truth($stage)
                      ? <String, dynamic>{"status": "before_luck"}
                      : <String, dynamic>{"status": "unavailable"}));
            if (truth(relation($start, "<", get($range, "end")))) {
              dynamic $stageRange = (truth($stage)
                  ? <String, dynamic>{
                      "stageStart": invoke(
                        construct(dateFn, <dynamic>[get($stage, "start")]),
                        "toISOString",
                        <dynamic>[],
                      ),
                      "stageEnd": invoke(construct(dateFn, <dynamic>[get($stage, "end")]), "toISOString", <dynamic>[]),
                    }
                  : <String, dynamic>{});
              if (truth($sourceClockReady)) {
                invoke($writer, "add", <dynamic>[
                  <String, dynamic>{"start": $start, "end": get($range, "end")},
                  <String, dynamic>{
                    "scope": "yearly",
                    "factType": "annual_column_relations",
                    "subjectIds": <dynamic>[$basis, "flow:year"],
                    "normalizedPayload": <String, dynamic>{
                      ...fields(
                        callFn(v91_bazi_annual_relations_baziAnnualColumnRelations, <dynamic>[
                          get($candidate, "natal"),
                          (maybeGet($chart, "timeKnown") == true),
                          $year,
                          $luck,
                        ]),
                      ),
                      "annualYear": $annualYear,
                      ...fields($stageRange),
                    },
                  },
                  $raw,
                  $id,
                ]);
              }
              if ((truth(($scope == "yearly")) && truth($sourceClockReady))) {
                invoke($writer, "add", <dynamic>[
                  <String, dynamic>{"start": $start, "end": get($range, "end")},
                  <String, dynamic>{
                    "scope": "yearly",
                    "factType": "school_exam_context",
                    "subjectIds": <dynamic>[$basis, "flow:year"],
                    "normalizedPayload": <String, dynamic>{
                      ...fields(
                        callFn(v75_bazi_school_exam_baziSchoolExamContext, <dynamic>[
                          get($candidate, "natal"),
                          (maybeGet($chart, "timeKnown") == true),
                          $year,
                          (truth((get($luck, "status") == "confirmed")) ? get($luck, "pillar") : absent),
                        ]),
                      ),
                      ...fields($stageRange),
                    },
                  },
                  $raw,
                  $id,
                ]);
              }
              if ((truth(($scope == "yearly")) && truth($verifiedClock))) {
                invoke($writer, "add", <dynamic>[
                  <String, dynamic>{"start": $start, "end": get($range, "end")},
                  <String, dynamic>{
                    "scope": "yearly",
                    "factType": "smth_seal_hurting_context",
                    "subjectIds": <dynamic>[$basis, "flow:year"],
                    "normalizedPayload": <String, dynamic>{
                      ...fields(
                        callFn(v78_bazi_smth_seal_hurting_baziSmthSealHurting, <dynamic>[
                          get($candidate, "natal"),
                          (maybeGet($chart, "timeKnown") == true),
                          $year,
                          $luck,
                          $verifiedFourPillars,
                          (maybeGet($selected, "genderBasis") == "女"),
                        ]),
                      ),
                      ...fields($stageRange),
                    },
                  },
                  $raw,
                  $id,
                ]);
              }
              if ((truth(($scope == "yearly")) && truth($verifiedFourPillars))) {
                invoke($writer, "add", <dynamic>[
                  <String, dynamic>{"start": $start, "end": get($range, "end")},
                  <String, dynamic>{
                    "scope": "yearly",
                    "factType": "smth_hour_blade",
                    "subjectIds": <dynamic>[$basis, "natal:hour", "flow:year"],
                    "normalizedPayload": <String, dynamic>{
                      ...fields(
                        callFn(v95_bazi_smth_hour_blade_smthHourBlade, <dynamic>[
                          get($candidate, "natal"),
                          $year,
                          $luck,
                        ]),
                      ),
                      ...fields($stageRange),
                    },
                  },
                  $raw,
                  $id,
                ]);
              }
              if (truth(($scope == "yearly"))) {
                dynamic $gender = ((truth($sourceClockReady) && truth($selected))
                    ? maybeGet(get(get($candidate, "natal"), "luckContext"), "gender")
                    : absent);
                dynamic $priorLuckPillar = (truth(maybeGet($stage, "pillar"))
                    ? maybeGet(
                        maybeGet(
                          maybeInvoke(maybeGet($selected, "stages"), "find", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $item = arg(argv, 0);
                              return (get($item, "end") == get($stage, "start"));
                            },
                          ]),
                          "pillar",
                        ),
                        "pillar",
                      )
                    : absent);
                invoke($writer, "add", <dynamic>[
                  <String, dynamic>{"start": $start, "end": get($range, "end")},
                  <String, dynamic>{
                    "scope": "yearly",
                    "factType": "smth_officer_mix_context",
                    "subjectIds": <dynamic>[$basis, "flow:year"],
                    "normalizedPayload": callFn(v79_bazi_smth_officer_mix_baziSmthOfficerMix, <dynamic>[
                      get($candidate, "natal"),
                      $year,
                      $luck,
                      $gender,
                      $priorLuckPillar,
                    ]),
                  },
                  $raw,
                  $id,
                ]);
              }
            }
          }
          for (final loop25 in valuesOf(
            (truth(get($confirmed, "length")) ? $confirmed : get($candidate, "directions")),
          )) {
            dynamic $direction = loop25;
            {
              dynamic $stage = (truth(($direction == $selected))
                  ? $timingStage
                  : invoke(get($direction, "stages"), "find", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $item = arg(argv, 0);
                        return both(
                          relation(get($item, "start"), "<=", get($range, "start")),
                          () => relation(get($range, "start"), "<", get($item, "end")),
                        );
                      },
                    ]));
              if (((truth(($direction == $selected)) && truth($timing)) && truth($timingStage))) {
                invoke($writer, "add", <dynamic>[
                  $range,
                  <String, dynamic>{
                    "scope": $scope,
                    "factType": "work_timing_context",
                    "subjectIds": <dynamic>[$basis, "decadal", $moving],
                    "normalizedPayload": <String, dynamic>{
                      ...fields($timing),
                      "stageStart": invoke(
                        construct(dateFn, <dynamic>[get($timingStage, "start")]),
                        "toISOString",
                        <dynamic>[],
                      ),
                      "stageEnd": invoke(
                        construct(dateFn, <dynamic>[get($timingStage, "end")]),
                        "toISOString",
                        <dynamic>[],
                      ),
                    },
                  },
                  $raw,
                  $id,
                ]);
              }
              dynamic $minorAge = callFn(v82_bazi_minor_luck_minorLuckOrdinal, <dynamic>[
                invoke(dateFn, "parse", <dynamic>[get(get($candidate, "natal"), "utc")]),
                get($range, "start"),
              ]);
              if (((truth($stage) && truth($year)) && truth((maybeGet($minorAge, "yearPillar") == $year)))) {
                dynamic $verifiedMinorContext = both($verifiedFourPillars, () => ($direction == $selected));
                dynamic $majorLuckHistory = ((truth($verifiedMinorContext) && truth(get($stage, "pillar")))
                    ? callFn(v82_bazi_minor_luck_smthMinorMajorLuckHistory, <dynamic>[
                        get($candidate, "natal"),
                        $year,
                        get(get($stage, "pillar"), "pillar"),
                        invoke(get($direction, "stages"), "flatMap", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $item = arg(argv, 0);
                            return ((truth(relation(get($item, "index"), "<", get($stage, "index"))) &&
                                    truth(get($item, "pillar")))
                                ? <dynamic>[
                                    <String, dynamic>{
                                      "pillar": get(get($item, "pillar"), "pillar"),
                                      "start": get($item, "start"),
                                    },
                                  ]
                                : <dynamic>[]);
                          },
                        ]),
                      ])
                    : absent);
                dynamic $minors = invoke(
                  callFn(v82_bazi_minor_luck_smthMinorLuckVariants, <dynamic>[
                    get(get($candidate, "natal"), "year"),
                    (truth(maybeGet($chart, "timeKnown")) ? get(get($candidate, "natal"), "hour") : absent),
                    get($direction, "genderBasis"),
                    get($minorAge, "ordinal"),
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $variant = arg(argv, 0);
                      return <String, dynamic>{
                        ...fields(
                          callFn(v82_bazi_minor_luck_baziMinorLuckContext, <dynamic>[
                            get($candidate, "natal"),
                            (maybeGet($chart, "timeKnown") == true),
                            $year,
                            fallback(maybeGet(get($stage, "pillar"), "pillar"), () => absent),
                            $variant,
                          ]),
                        ),
                        "p245MatchProfile": (truth($verifiedMinorContext)
                            ? get(v82_bazi_minor_luck_baziMinorLuckPolicy, "p245")
                            : absent),
                        "majorLuckHistory": $majorLuckHistory,
                        "majorLuckHistoryProfile": maybeGet($majorLuckHistory, "profile"),
                        "majorLuckWeakBases": maybeGet($majorLuckHistory, "weakBases"),
                        "majorLuckAdverseCases": maybeGet($majorLuckHistory, "adverseCases"),
                        "majorLuckFavorableBases": maybeGet($majorLuckHistory, "favorableBases"),
                        "majorLuckNaYinRelation": maybeGet(maybeGet($majorLuckHistory, "majorLuckNaYin"), "relation"),
                        "majorLuckPolarityCondition": maybeGet(
                          maybeGet($majorLuckHistory, "majorLuckPolarity"),
                          "condition",
                        ),
                        ...fields($minorAge),
                        "confirmed": get($direction, "confirmed"),
                        "stageStart": invoke(
                          construct(dateFn, <dynamic>[get($stage, "start")]),
                          "toISOString",
                          <dynamic>[],
                        ),
                        "stageEnd": invoke(
                          construct(dateFn, <dynamic>[get($stage, "end")]),
                          "toISOString",
                          <dynamic>[],
                        ),
                      };
                    },
                  ],
                );
                for (final loop26 in valuesOf($minors)) {
                  dynamic $minor = loop26;
                  {
                    invoke($writer, "add", <dynamic>[
                      $range,
                      <String, dynamic>{
                        "scope": "minor",
                        "factType": "minor_luck_context",
                        "subjectIds": <dynamic>[$basis, get($minor, "variant")],
                        "completeness": (truth(get($direction, "confirmed")) ? "complete" : "partial"),
                        "warnings": <dynamic>[
                          "小运计龄日界与来源方法选择尚未核定，仅按明示候选政策计算",
                          ...valuesOf(
                            (truth(get($direction, "confirmed")) ? <dynamic>[] : <dynamic>["起运表未唯一核验，小运方向及身份依据仅为候选"]),
                          ),
                        ],
                        "normalizedPayload": $minor,
                      },
                      $raw,
                      $id,
                    ]);
                  }
                }
                if ((truth(($scope == "yearly")) && truth($majorLuckHistory))) {
                  dynamic $agreement = callFn(v82_bazi_minor_luck_smthMinorLuckAgreement, <dynamic>[
                    $minors,
                    $majorLuckHistory,
                  ]);
                  dynamic $agreedWindow =
                      ((((((truth(get(get($agreement, "harm"), "length")) ||
                                          truth(get(get($agreement, "lu"), "length"))) ||
                                      truth(get($agreement, "namedHarm"))) ||
                                  truth(get($agreement, "minorOnlyHarm"))) ||
                              truth(get($agreement, "stemGrowth"))) ||
                          truth(get($agreement, "directNoble")))
                      ? callFn(v82_bazi_minor_luck_minorLuckCalendarAgreement, <dynamic>[
                          invoke(dateFn, "parse", <dynamic>[get(get($candidate, "natal"), "utc")]),
                          get($minorAge, "ordinal"),
                          $range,
                        ])
                      : absent);
                  if (truth($agreedWindow)) {
                    invoke($writer, "add", <dynamic>[
                      $agreedWindow,
                      <String, dynamic>{
                        "scope": "minor",
                        "factType": "minor_luck_context",
                        "subjectIds": <dynamic>[$basis, get(get($minors, keyOf(0)), "variant")],
                        "normalizedPayload": <String, dynamic>{
                          ...fields(get($minors, keyOf(0))),
                          "allMinorMethodsSameNatalHarm": relation(get(get($agreement, "harm"), "length"), ">", 0),
                          "allMinorMethodsSameNatalMinorOnlyHarm": callFn(booleanFn, <dynamic>[
                            maybeGet(get($agreement, "minorOnlyHarm"), "length"),
                          ]),
                          "allMinorMethodsSameLu": relation(get(get($agreement, "lu"), "length"), ">", 0),
                          "allMinorMethodsSameDirectNoble": callFn(booleanFn, <dynamic>[
                            maybeGet(get($agreement, "directNoble"), "length"),
                          ]),
                          "allMinorMethodsNamedFavorableHarm": maybeGet(get($agreement, "namedHarm"), "sourceCase"),
                          "allMinorMethodsStemGrowthPhases": <dynamic>[
                            ...valuesOf(
                              construct(setFn, <dynamic>[
                                maybeInvoke(get($agreement, "stemGrowth"), "map", <dynamic>[
                                  (dynamic self, List argv) {
                                    dynamic $row = arg(argv, 0);
                                    return get($row, "kind");
                                  },
                                ]),
                              ]),
                            ),
                          ],
                          "p245Agreement": $agreement,
                        },
                      },
                      $raw,
                      $id,
                    ]);
                  }
                }
              }
              if (truth(maybeGet($stage, "pillar"))) {
                invoke($writer, "add", <dynamic>[
                  $range,
                  <String, dynamic>{
                    "scope": "decadal",
                    "factType": "zpqz_officer_context",
                    "subjectIds": <dynamic>[$basis, "decadal"],
                    "completeness": (truth(get($direction, "confirmed")) ? "complete" : "partial"),
                    "warnings": (truth(get($direction, "confirmed"))
                        ? <dynamic>[]
                        : <dynamic>["大运尚未唯一核验，正官财印及制护对象仅作候选"]),
                    "normalizedPayload": <String, dynamic>{
                      ...fields(
                        callFn(v110_bazi_zpqz_officer_baziZpqzOfficer, <dynamic>[
                          get($candidate, "natal"),
                          (maybeGet($chart, "timeKnown") == true),
                          get(get($stage, "pillar"), "pillar"),
                        ]),
                      ),
                      "confirmed": get($direction, "confirmed"),
                      "stageStart": invoke(
                        construct(dateFn, <dynamic>[get($stage, "start")]),
                        "toISOString",
                        <dynamic>[],
                      ),
                      "stageEnd": invoke(construct(dateFn, <dynamic>[get($stage, "end")]), "toISOString", <dynamic>[]),
                    },
                  },
                  $raw,
                  $id,
                ]);
              }
              if (truth(maybeGet($stage, "pillar"))) {
                invoke($writer, "add", <dynamic>[
                  $range,
                  <String, dynamic>{
                    "scope": "decadal",
                    "factType": "zpqz_wealth_context",
                    "subjectIds": <dynamic>[$basis, "decadal"],
                    "completeness": (truth(get($direction, "confirmed")) ? "complete" : "partial"),
                    "warnings": (truth(get($direction, "confirmed"))
                        ? <dynamic>[]
                        : <dynamic>["大运尚未唯一核验，财格透藏及作用对象仅作候选"]),
                    "normalizedPayload": <String, dynamic>{
                      ...fields(
                        callFn(v109_bazi_zpqz_wealth_baziZpqzWealth, <dynamic>[
                          get($candidate, "natal"),
                          (maybeGet($chart, "timeKnown") == true),
                          get(get($stage, "pillar"), "pillar"),
                        ]),
                      ),
                      "confirmed": get($direction, "confirmed"),
                      "stageStart": invoke(
                        construct(dateFn, <dynamic>[get($stage, "start")]),
                        "toISOString",
                        <dynamic>[],
                      ),
                      "stageEnd": invoke(construct(dateFn, <dynamic>[get($stage, "end")]), "toISOString", <dynamic>[]),
                    },
                  },
                  $raw,
                  $id,
                ]);
              }
              if (truth(maybeGet($stage, "pillar"))) {
                invoke($writer, "add", <dynamic>[
                  $range,
                  <String, dynamic>{
                    "scope": "decadal",
                    "factType": "zpqz_killer_order_context",
                    "subjectIds": <dynamic>[$basis, "decadal"],
                    "completeness": (truth(get($direction, "confirmed")) ? "complete" : "partial"),
                    "warnings": (truth(get($direction, "confirmed")) ? <dynamic>[] : <dynamic>["大运尚未唯一核验，偏官伤官取运仅作候选"]),
                    "normalizedPayload": <String, dynamic>{
                      ...fields(
                        callFn(v108_bazi_zpqz_killer_order_baziZpqzKillerOrder, <dynamic>[
                          get($candidate, "natal"),
                          (maybeGet($chart, "timeKnown") == true),
                          get(get($stage, "pillar"), "pillar"),
                        ]),
                      ),
                      "confirmed": get($direction, "confirmed"),
                      "stageStart": invoke(
                        construct(dateFn, <dynamic>[get($stage, "start")]),
                        "toISOString",
                        <dynamic>[],
                      ),
                      "stageEnd": invoke(construct(dateFn, <dynamic>[get($stage, "end")]), "toISOString", <dynamic>[]),
                    },
                  },
                  $raw,
                  $id,
                ]);
              }
              if (truth(maybeGet($stage, "pillar"))) {
                invoke($writer, "add", <dynamic>[
                  $range,
                  <String, dynamic>{
                    "scope": "decadal",
                    "factType": "zpqz_food_killer_context",
                    "subjectIds": <dynamic>[$basis, "decadal"],
                    "completeness": (truth(get($direction, "confirmed")) ? "complete" : "partial"),
                    "warnings": (truth(get($direction, "confirmed")) ? <dynamic>[] : <dynamic>["大运尚未唯一核验，食神带杀条件仅作候选"]),
                    "normalizedPayload": <String, dynamic>{
                      ...fields(
                        callFn(v106_bazi_zpqz_food_killer_baziZpqzFoodKiller, <dynamic>[
                          get($candidate, "natal"),
                          (maybeGet($chart, "timeKnown") == true),
                          get(get($stage, "pillar"), "pillar"),
                        ]),
                      ),
                      "confirmed": get($direction, "confirmed"),
                      "stageStart": invoke(
                        construct(dateFn, <dynamic>[get($stage, "start")]),
                        "toISOString",
                        <dynamic>[],
                      ),
                      "stageEnd": invoke(construct(dateFn, <dynamic>[get($stage, "end")]), "toISOString", <dynamic>[]),
                    },
                  },
                  $raw,
                  $id,
                ]);
              }
              if (truth(maybeGet($stage, "pillar"))) {
                invoke($writer, "add", <dynamic>[
                  $range,
                  <String, dynamic>{
                    "scope": "decadal",
                    "factType": "zpqz_seal_food_context",
                    "subjectIds": <dynamic>[$basis, "decadal"],
                    "completeness": (truth(get($direction, "confirmed")) ? "complete" : "partial"),
                    "warnings": (truth(get($direction, "confirmed"))
                        ? <dynamic>[]
                        : <dynamic>["大运尚未唯一核验，印食透藏不能作为正式运条件"]),
                    "normalizedPayload": <String, dynamic>{
                      ...fields(
                        callFn(v101_bazi_zpqz_seal_food_baziZpqzSealFood, <dynamic>[
                          get($candidate, "natal"),
                          (maybeGet($chart, "timeKnown") == true),
                          get(get($stage, "pillar"), "pillar"),
                        ]),
                      ),
                      "confirmed": get($direction, "confirmed"),
                      "stageStart": invoke(
                        construct(dateFn, <dynamic>[get($stage, "start")]),
                        "toISOString",
                        <dynamic>[],
                      ),
                      "stageEnd": invoke(construct(dateFn, <dynamic>[get($stage, "end")]), "toISOString", <dynamic>[]),
                    },
                  },
                  $raw,
                  $id,
                ]);
              }
              if (truth(maybeGet($stage, "pillar"))) {
                invoke($writer, "add", <dynamic>[
                  $range,
                  <String, dynamic>{
                    "scope": "decadal",
                    "factType": "zpqz_month_command",
                    "subjectIds": <dynamic>[$basis, "decadal"],
                    "completeness": (truth(get($direction, "confirmed")) ? "complete" : "partial"),
                    "warnings": (truth(get($direction, "confirmed"))
                        ? <dynamic>[]
                        : <dynamic>["大运尚未唯一核验，月令与透藏不能作为正式运条件"]),
                    "normalizedPayload": <String, dynamic>{
                      ...fields(
                        callFn(v99_bazi_zpqz_month_baziZpqzMonthCommand, <dynamic>[
                          get($candidate, "natal"),
                          (maybeGet($chart, "timeKnown") == true),
                          get(get($stage, "pillar"), "pillar"),
                        ]),
                      ),
                      "confirmed": get($direction, "confirmed"),
                      "stageStart": invoke(
                        construct(dateFn, <dynamic>[get($stage, "start")]),
                        "toISOString",
                        <dynamic>[],
                      ),
                      "stageEnd": invoke(construct(dateFn, <dynamic>[get($stage, "end")]), "toISOString", <dynamic>[]),
                    },
                  },
                  $raw,
                  $id,
                ]);
              }
              if (truth(maybeGet($stage, "pillar"))) {
                invoke($writer, "add", <dynamic>[
                  $range,
                  <String, dynamic>{
                    "scope": "decadal",
                    "factType": "zpqz_stem_order",
                    "subjectIds": <dynamic>[$basis, "decadal"],
                    "completeness": (truth(get($direction, "confirmed")) ? "complete" : "partial"),
                    "warnings": (truth(get($direction, "confirmed"))
                        ? <dynamic>[]
                        : <dynamic>["大运尚未唯一核验，不能将合的柱序和对象作为正式运条件"]),
                    "normalizedPayload": <String, dynamic>{
                      ...fields(
                        callFn(v100_bazi_zpqz_stems_baziZpqzStemOrder, <dynamic>[
                          get($candidate, "natal"),
                          (maybeGet($chart, "timeKnown") == true),
                          get(get($stage, "pillar"), "pillar"),
                          $year,
                        ]),
                      ),
                      "confirmed": get($direction, "confirmed"),
                      "stageStart": invoke(
                        construct(dateFn, <dynamic>[get($stage, "start")]),
                        "toISOString",
                        <dynamic>[],
                      ),
                      "stageEnd": invoke(construct(dateFn, <dynamic>[get($stage, "end")]), "toISOString", <dynamic>[]),
                    },
                  },
                  $raw,
                  $id,
                ]);
              }
              if ((truth(maybeGet($stage, "pillar")) && truth($year))) {
                invoke($writer, "add", <dynamic>[
                  $range,
                  <String, dynamic>{
                    "scope": "decadal",
                    "factType": "zpqz_moving_relations",
                    "subjectIds": <dynamic>[$basis, "decadal", "flow:year"],
                    "completeness": (truth(get($direction, "confirmed")) ? "complete" : "partial"),
                    "warnings": (truth(get($direction, "confirmed"))
                        ? <dynamic>[]
                        : <dynamic>["起运表未唯一核验，不能把来源冲合背景当正式大运"]),
                    "normalizedPayload": <String, dynamic>{
                      ...fields(
                        callFn(v97_bazi_zpqz_relations_baziZpqzMovingRelations, <dynamic>[
                          get($candidate, "natal"),
                          (maybeGet($chart, "timeKnown") == true),
                          get(get($stage, "pillar"), "pillar"),
                          $year,
                        ]),
                      ),
                      "sourceNatalAndLuckVerified": ((truth($verifiedFourPillars) && truth(($direction == $selected)))
                          ? true
                          : absent),
                      "confirmed": get($direction, "confirmed"),
                      "stageStart": invoke(
                        construct(dateFn, <dynamic>[get($stage, "start")]),
                        "toISOString",
                        <dynamic>[],
                      ),
                      "stageEnd": invoke(construct(dateFn, <dynamic>[get($stage, "end")]), "toISOString", <dynamic>[]),
                    },
                  },
                  $raw,
                  $id,
                ]);
              }
              if (truth(maybeGet($stage, "pillar"))) {
                dynamic $luckContext = callFn(v90_bazi_zpqz_baziZpqzLuckContext, <dynamic>[
                  get($candidate, "natal"),
                  (maybeGet($chart, "timeKnown") == true),
                  get(get($stage, "pillar"), "pillar"),
                ]);
                dynamic $luckPayload = <String, dynamic>{
                  ...fields($luckContext),
                  "rootPairingProfile": ((truth($verifiedFourPillars) && truth(($direction == $selected)))
                      ? v90_bazi_zpqz_zpqzRootPairingPolicy
                      : absent),
                  "confirmed": get($direction, "confirmed"),
                  "stageStart": invoke(construct(dateFn, <dynamic>[get($stage, "start")]), "toISOString", <dynamic>[]),
                  "stageEnd": invoke(construct(dateFn, <dynamic>[get($stage, "end")]), "toISOString", <dynamic>[]),
                };
                invoke($writer, "add", <dynamic>[
                  $range,
                  <String, dynamic>{
                    "scope": "decadal",
                    "factType": "zpqz_luck_context",
                    "subjectIds": <dynamic>[$basis, "decadal"],
                    "completeness": (truth(get($direction, "confirmed")) ? "complete" : "partial"),
                    "warnings": <dynamic>[
                      "本来源五年作用的起止尚未核定，当前只记录同段结构",
                      ...valuesOf((truth(get($direction, "confirmed")) ? <dynamic>[] : <dynamic>["正式起运方案未唯一核验，仅为候选"])),
                    ],
                    "normalizedPayload": $luckPayload,
                  },
                  $raw,
                  $id,
                ]);
                if ((((truth(($scope == "yearly")) && truth(get($luckContext, "zhaoXinChouPrintedMeeting"))) &&
                        truth($verifiedFourPillars)) &&
                    truth(($direction == $selected)))) {
                  dynamic $geng = both(
                    $year,
                    () => callFn(v90_bazi_zpqz_zpqzZhaoAnnualGengCheck, <dynamic>[get($candidate, "natal"), $year]),
                  );
                  dynamic $historicalDays = <dynamic>[
                    <String, dynamic>{
                      "time": v90_bazi_zpqz_zpqzZhaoMemorialDay,
                      "evidence": <String, dynamic>{"zhaoDocumentedXinChouDay": true},
                    },
                    ...valuesOf(
                      (truth($geng)
                          ? <dynamic>[
                              <String, dynamic>{
                                "time": v90_bazi_zpqz_zpqzZhaoAnnualGengDay,
                                "evidence": <String, dynamic>{
                                  "zhaoDocumentedAnnualGengDay": true,
                                  "zhaoAnnualGengCheck": $geng,
                                },
                              },
                            ]
                          : <dynamic>[]),
                    ),
                  ];
                  for (final loop27 in valuesOf($historicalDays)) {
                    final temp28 = loop27;
                    dynamic $time = get(temp28, "time");
                    dynamic $evidence = get(temp28, "evidence");
                    {
                      dynamic $documented = <String, dynamic>{
                        "start": invoke(mathClass, "max", <dynamic>[get($range, "start"), get($time, "start")]),
                        "end": invoke(mathClass, "min", <dynamic>[get($range, "end"), get($time, "end")]),
                      };
                      if (truth(relation(get($documented, "start"), "<", get($documented, "end")))) {
                        invoke($writer, "add", <dynamic>[
                          $documented,
                          <String, dynamic>{
                            "scope": "decadal",
                            "factType": "zpqz_luck_context",
                            "subjectIds": <dynamic>[$basis, "decadal"],
                            "normalizedPayload": <String, dynamic>{...fields($luckPayload), ...fields($evidence)},
                          },
                          $raw,
                          $id,
                        ]);
                      }
                    }
                  }
                }
              }
              if (truth(maybeGet($stage, "pillar"))) {
                dynamic $school = callFn(v81_bazi_school_baziSchoolContext, <dynamic>[
                  get($candidate, "natal"),
                  (maybeGet($chart, "timeKnown") == true),
                  get(get($stage, "pillar"), "pillar"),
                ]);
                dynamic $birthAt = invoke(dateFn, "parse", <dynamic>[get(get($candidate, "natal"), "utc")]);
                dynamic $stageStart = invoke(
                  construct(dateFn, <dynamic>[get($stage, "start")]),
                  "toISOString",
                  <dynamic>[],
                );
                dynamic $entryTimeZone = ((truth($nativeClock) && truth($sourceClockReady))
                    ? get($nativeClock, "timeZone")
                    : absent);
                invoke($writer, "add", <dynamic>[
                  $range,
                  <String, dynamic>{
                    "scope": "decadal",
                    "factType": "school_context",
                    "subjectIds": <dynamic>[$basis, "decadal"],
                    "completeness": (truth(get($direction, "confirmed")) ? "complete" : "partial"),
                    "warnings": (truth(get($direction, "confirmed"))
                        ? <dynamic>[]
                        : <dynamic>["正式起运方案未唯一核验，学堂与运段关系仅为候选"]),
                    "normalizedPayload": <String, dynamic>{
                      ...fields($school),
                      "confirmed": get($direction, "confirmed"),
                      "stageStart": $stageStart,
                      "stageEnd": invoke(construct(dateFn, <dynamic>[get($stage, "end")]), "toISOString", <dynamic>[]),
                      "entryCompletedCivilYears": callFn(v81_bazi_school_schoolEntryAge, <dynamic>[
                        $birthAt,
                        get($stage, "start"),
                        $entryTimeZone,
                      ]),
                      "entryCivilClock": (truth($entryTimeZone) ? "birthplace" : "beijing"),
                    },
                  },
                  $raw,
                  $id,
                ]);
                if ((((truth(($scope == "yearly")) && truth($verifiedFourPillars)) &&
                        truth(($direction == $selected))) &&
                    truth((get($range, "start") == get($stage, "start"))))) {
                  dynamic $ages = callFn(v81_bazi_school_schoolLuckEntryAges, <dynamic>[
                    $birthAt,
                    get($stage, "start"),
                    $entryTimeZone,
                  ]);
                  if (truth($ages)) {
                    invoke($writer, "add", <dynamic>[
                      <String, dynamic>{
                        "start": get($stage, "start"),
                        "end": invoke(mathClass, "min", <dynamic>[
                          get($range, "end"),
                          plus(get($stage, "start"), 1000),
                        ]),
                      },
                      <String, dynamic>{
                        "scope": "decadal",
                        "factType": "school_entry_context",
                        "subjectIds": <dynamic>[$basis, "natal:day", "decadal"],
                        "exactInstant": $stageStart,
                        "timePrecision": "second",
                        "normalizedPayload": <String, dynamic>{
                          "profile": get(v81_bazi_school_baziSchoolPolicy, "entry"),
                          "confirmed": true,
                          "dayMaster": get($school, "dayMaster"),
                          "directSourceDayStart": get($school, "directSourceDayStart"),
                          "luckPillar": get($school, "luckPillar"),
                          "sourceLuckAtDayStart": get($school, "sourceLuckAtDayStart"),
                          "sourceSchoolAbsenceCandidate": get($school, "sourceSchoolAbsenceCandidate"),
                          "sourceLuckPhase": get($school, "sourceLuckPhase"),
                          "dayLongevityAbsent": get($school, "dayLongevityAbsent"),
                          "luckSchoolContacts": get($school, "luckSchoolContacts"),
                          "sourceLuckSchoolClashOrBreak": get($school, "sourceLuckSchoolClashOrBreak"),
                          "sourceLuckSchoolSelfPunishment": get($school, "sourceLuckSchoolSelfPunishment"),
                          "luckSchoolChecks": get($school, "luckSchoolChecks"),
                          "hasNamedNobleSchool": get($school, "hasNamedNobleSchool"),
                          "nobleSchoolWitnesses": get($school, "nobleSchoolWitnesses"),
                          "schoolEntryAgreement": both(
                            get($school, "checkedSchoolAbsenceAtLongevity"),
                            () => invoke(
                              <dynamic>[
                                get($ages, "civilYears"),
                                get($ages, "liChunOrdinal"),
                                get($ages, "lunarOrdinal"),
                              ],
                              "every",
                              <dynamic>[
                                (dynamic self, List argv) {
                                  dynamic $age = arg(argv, 0);
                                  return either(($age == 5), () => ($age == 7));
                                },
                              ],
                            ),
                          ),
                          ...fields($ages),
                        },
                      },
                      $raw,
                      $id,
                    ]);
                  }
                }
              }
              if ((truth(maybeGet($stage, "pillar")) && truth($year))) {
                invoke($writer, "add", <dynamic>[
                  $range,
                  <String, dynamic>{
                    "scope": "yearly",
                    "factType": "annual_luck_context",
                    "subjectIds": <dynamic>[$basis, "decadal"],
                    "completeness": (truth(get($direction, "confirmed")) ? "complete" : "partial"),
                    "warnings": (truth(get($direction, "confirmed")) ? <dynamic>[] : <dynamic>["正式起运方案未唯一核验，岁运关系仅为候选"]),
                    "normalizedPayload": <String, dynamic>{
                      ...fields(
                        callFn(v74_bazi_annual_luck_baziAnnualLuckContext, <dynamic>[
                          get($candidate, "natal"),
                          (maybeGet($chart, "timeKnown") == true),
                          $year,
                          get(get($stage, "pillar"), "pillar"),
                          both(both(($scope == "yearly"), () => $verifiedFourPillars), () => ($direction == $selected)),
                        ]),
                      ),
                      ...fields(
                        (((truth(($scope == "yearly")) && truth($verifiedFourPillars)) &&
                                truth(($direction == $selected)))
                            ? <String, dynamic>{
                                ...fields(
                                  callFn(v74_bazi_annual_luck_baziSmthFoundation, <dynamic>[
                                    get($candidate, "natal"),
                                    get(get($stage, "pillar"), "pillar"),
                                  ]),
                                ),
                                ...fields(
                                  callFn(v74_bazi_annual_luck_baziSmthTaiSuiContext, <dynamic>[
                                    get($candidate, "natal"),
                                    $year,
                                    get(get($stage, "pillar"), "pillar"),
                                  ]),
                                ),
                              }
                            : <String, dynamic>{}),
                      ),
                      "confirmed": get($direction, "confirmed"),
                      "selectionPolicy": get($direction, "selectionPolicy"),
                      "stageStart": invoke(
                        construct(dateFn, <dynamic>[get($stage, "start")]),
                        "toISOString",
                        <dynamic>[],
                      ),
                      "stageEnd": invoke(construct(dateFn, <dynamic>[get($stage, "end")]), "toISOString", <dynamic>[]),
                    },
                  },
                  $raw,
                  $id,
                ]);
              }
              if (truth(maybeGet($stage, "pillar"))) {
                invoke($writer, "add", <dynamic>[
                  $range,
                  <String, dynamic>{
                    "scope": "decadal",
                    "factType": "luck_conditions",
                    "subjectIds": <dynamic>[$basis, "decadal"],
                    "completeness": (truth(get($direction, "confirmed")) ? "complete" : "partial"),
                    "warnings": (truth(get($direction, "confirmed")) ? <dynamic>[] : <dynamic>["上游大运表未与唯一重算方案一致"]),
                    "normalizedPayload": <String, dynamic>{
                      ...fields(
                        callFn(v93_bazi_conditions_baziLuckConditions, <dynamic>[
                          get(get($stage, "pillar"), "pillar"),
                          get(get(get($candidate, "natal"), "day"), keyOf(0)),
                          callFn(v93_bazi_conditions_baziNatalConditions, <dynamic>[
                            get($candidate, "natal"),
                            (maybeGet($chart, "timeKnown") == true),
                          ]),
                          $year,
                        ]),
                      ),
                      "confirmed": get($direction, "confirmed"),
                      "pillar": get(get($stage, "pillar"), "pillar"),
                      "selectionPolicy": get($direction, "selectionPolicy"),
                      "stageStart": invoke(
                        construct(dateFn, <dynamic>[get($stage, "start")]),
                        "toISOString",
                        <dynamic>[],
                      ),
                      "stageEnd": invoke(construct(dateFn, <dynamic>[get($stage, "end")]), "toISOString", <dynamic>[]),
                    },
                  },
                  $raw,
                  $id,
                ]);
              }
              if (truth(maybeGet($stage, "pillar"))) {
                invoke($writer, "add", <dynamic>[
                  $range,
                  <String, dynamic>{
                    "scope": "decadal",
                    "factType": "luck_pillar",
                    "subjectIds": <dynamic>[$basis, "decadal"],
                    "completeness": (truth(get($direction, "confirmed")) ? "complete" : "partial"),
                    "warnings": (truth(get($direction, "confirmed"))
                        ? <dynamic>[]
                        : <dynamic>["出生性别与起运口径未从上游确认，分别保留顺逆方案"]),
                    "normalizedPayload": <String, dynamic>{
                      ...fields(get($stage, "pillar")),
                      "genderBasis": get($direction, "genderBasis"),
                      "direction": get($direction, "direction"),
                      "confirmed": get($direction, "confirmed"),
                      "selectionPolicy": get($direction, "selectionPolicy"),
                      "stageStart": invoke(
                        construct(dateFn, <dynamic>[get($stage, "start")]),
                        "toISOString",
                        <dynamic>[],
                      ),
                      "stageEnd": invoke(construct(dateFn, <dynamic>[get($stage, "end")]), "toISOString", <dynamic>[]),
                      "startAge": get($stage, "startAge"),
                      "endAge": get($stage, "endAge"),
                      "minorYears": invoke(
                        invoke(get($stage, "years"), "filter", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $item = arg(argv, 0);
                            return both(
                              relation(
                                get($item, "year"),
                                ">=",
                                (callFn(numberFn, <dynamic>[
                                      invoke(get($segment, "startInstant"), "slice", <dynamic>[0, 4]),
                                    ]) -
                                    1),
                              ),
                              () => relation(
                                get($item, "year"),
                                "<=",
                                plus(
                                  callFn(numberFn, <dynamic>[
                                    invoke(get($segment, "endInstantExclusive"), "slice", <dynamic>[0, 4]),
                                  ]),
                                  1,
                                ),
                              ),
                            );
                          },
                        ]),
                        "map",
                        <dynamic>[
                          (dynamic self, List argv) {
                            final temp29 = arg(argv, 0);
                            dynamic $year = get(temp29, "year");
                            dynamic $minor = get(temp29, "minor");
                            return <String, dynamic>{"year": $year, "pillar": $minor};
                          },
                        ],
                      ),
                    },
                  },
                  $raw,
                  $id,
                ]);
              }
              if (truth(maybeGet($stage, "pillar"))) {
                dynamic $usesDayStage = both(($direction == $selected), () => ($stage == $dayStage));
                dynamic $inputs = either(
                  both($usesDayStage, () => $dayLuckInputs),
                  () => <dynamic>[
                    ...valuesOf($shared),
                    <String, dynamic>{"id": "decadal", "pillar": get(get($stage, "pillar"), "pillar")},
                  ],
                );
                dynamic $compared = either(
                  both($usesDayStage, () => $dayLuckInteractions),
                  () => callFn(v33_bazi_calculation_baziInteractions, <dynamic>[$inputs]),
                );
                callFn($relations, <dynamic>[
                  $inputs,
                  $compared,
                  <String, dynamic>{
                    "genderBasis": get($direction, "genderBasis"),
                    "direction": get($direction, "direction"),
                    "confirmed": get($direction, "confirmed"),
                  },
                ]);
              }
            }
          }
        }
      }
    }
  }
  return <String, dynamic>{
    "status": (truth((get($result, "natalStatus") == "unsupported")) ? "not_supported" : "partial"),
    "nativeWindow": <String, dynamic>{"segments": $segments, "policy": get(v23_context_factPolicies, "bazi")},
    "warnings": (truth(get($native, "length"))
        ? <dynamic>[
            "身强弱、取用及合化救应条件待确认",
            ...valuesOf(
              (!truth(
                    invoke($native, "every", <dynamic>[
                      (dynamic self, List argv) {
                        final temp30 = arg(argv, 0);
                        dynamic $candidate = get(temp30, "candidate");
                        return invoke(get($candidate, "directions"), "some", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $direction = arg(argv, 0);
                            return get($direction, "confirmed");
                          },
                        ]);
                      },
                    ]),
                  )
                  ? <dynamic>["正式起运方案未与上游大运表核验一致"]
                  : <dynamic>[]),
            ),
            ...valuesOf((!truth(maybeGet($chart, "timeKnown")) ? <dynamic>["出生时刻未确认"] : <dynamic>[])),
          ]
        : <dynamic>["缺少兼容本命盘，已保留流柱区间"]),
  };
  return absent;
}
