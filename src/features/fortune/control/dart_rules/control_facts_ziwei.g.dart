// GENERATED from src/features/fortune/control/facts/ziwei.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v112_ziwei_ziweiFacts(dynamic self, List argv) {
  dynamic $writer = arg(argv, 0);
  dynamic $time = arg(argv, 1);
  dynamic $reference = arg(argv, 2);
  dynamic $result = callFn(v25_ziwei_flows_buildZiweiFactWindow, <dynamic>[
    get($time, "window"),
    get(get($time, "displayWindow"), "periodType"),
    maybeGet($reference, "chart"),
  ]);
  dynamic $candidates = (truth(hasKey($result, "candidates")) ? get($result, "candidates") : absent);
  dynamic $nativeWindow = <String, dynamic>{
    "config": get($result, "config"),
    "policy": get(v23_context_factPolicies, "ziwei"),
    "segments": invoke(objectClass, "fromEntries", <dynamic>[
      invoke(invoke(objectClass, "entries", <dynamic>[get($result, "segments")]), "map", <dynamic>[
        (dynamic self, List argv) {
          final temp1 = valuesOf(arg(argv, 0)).toList();
          dynamic $scope = arg(temp1, 0);
          dynamic $items = arg(temp1, 1);
          return <dynamic>[
            $scope,
            invoke($items, "map", <dynamic>[
              (dynamic self, List argv) {
                final temp2 = arg(argv, 0);
                dynamic $start = get(temp2, "start");
                dynamic $end = get(temp2, "end");
                dynamic $rest = omit(temp2, ["start", "end"]);
                return <String, dynamic>{
                  ...fields($rest),
                  ...fields(callFn(v19_fact_time_context_utcRange, <dynamic>[$start, $end])),
                };
              },
            ]),
          ];
        },
      ]),
    ]),
    "decadalByCandidate": maybeInvoke($candidates, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $candidate = arg(argv, 0);
        return (truth((get($candidate, "status") == "ready"))
            ? <dynamic>[
                <String, dynamic>{
                  "candidateId": get($candidate, "candidateId"),
                  "intervals": invoke(
                    invoke(get($candidate, "scopes"), "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $item = arg(argv, 0);
                        return (get($item, "scope") == "decadal");
                      },
                    ]),
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $item = arg(argv, 0);
                        return <String, dynamic>{
                          ...fields(
                            callFn(v19_fact_time_context_utcRange, <dynamic>[get($item, "start"), get($item, "end")]),
                          ),
                          "palaceIndex": get(get($item, "output"), "index"),
                        };
                      },
                    ],
                  ),
                },
              ]
            : <dynamic>[]);
      },
    ]),
  };
  if (!truth($candidates)) {
    return <String, dynamic>{
      "status": (truth((get($result, "status") == "missing")) ? "unavailable" : "not_supported"),
      "nativeWindow": $nativeWindow,
      "warnings": <dynamic>[(truth((get($result, "status") == "missing")) ? "缺少紫微本命盘" : "紫微版本不兼容")],
    };
  }
  dynamic $incomplete = false;
  dynamic $profileWarnings = construct(setFn, <dynamic>[]);
  dynamic $yearOpenings = construct(mapFn, <dynamic>[]);
  dynamic $yunCaseWindow = (truth((get(get($time, "displayWindow"), "periodType") == "month"))
      ? callFn(v66_ziwei_yun_yunSunJiCaseWindow, <dynamic>[])
      : absent);
  dynamic $yunCaseComparison =
      (((truth($yunCaseWindow) &&
              truth(relation(get(get($time, "window"), "start"), "<", get($yunCaseWindow, "end")))) &&
          truth(relation(get($yunCaseWindow, "start"), "<", get(get($time, "window"), "end"))))
      ? callFn(v25_ziwei_flows_buildZiweiFactWindow, <dynamic>[$yunCaseWindow, "year", maybeGet($reference, "chart")])
      : absent);
  for (final loop3 in valuesOf($candidates)) {
    dynamic $candidate = loop3;
    {
      if (truth((get($candidate, "status") != "ready"))) {
        ($incomplete = true);
        continue;
      }
      dynamic $basis = plus("ziwei:candidate:", get($candidate, "candidateId"));
      dynamic $natal = get(
        get(get(get($reference, "chart"), "ziwei"), "rawResult"),
        keyOf(get($candidate, "candidateId")),
      );
      dynamic $raw = invoke($writer, "raw", <dynamic>[
        <String, dynamic>{
          "natal": maybeGet(
            maybeGet(maybeGet(maybeGet($reference, "chart"), "ziwei"), "rawResult"),
            keyOf(get($candidate, "candidateId")),
          ),
          "config": get($result, "config"),
        },
      ]);
      dynamic $displayPeriod = get(get($time, "displayWindow"), "periodType");
      dynamic $canBindLimitHalves = both(
        both((maybeGet(maybeGet($reference, "chart"), "timeKnown") == true), () => (get($candidates, "length") == 1)),
        () => ($displayPeriod == "year"),
      );
      dynamic $doujunMonths = callFn(v58_ziwei_doujun_months_buildQuanshuDoujunMonths, <dynamic>[
        get($time, "window"),
        $natal,
      ]);
      if (truth(($displayPeriod == "month"))) {
        for (final loop4 in valuesOf($doujunMonths)) {
          dynamic $row = loop4;
          {
            dynamic $source = invoke($writer, "raw", <dynamic>[
              <String, dynamic>{"policy": v58_ziwei_doujun_months_quanshuDoujunMonthPolicy, "calculation": $row},
            ]);
            invoke($writer, "add", <dynamic>[
              $row,
              <String, dynamic>{
                "scope": "monthly",
                "factType": "quanshu_doujun_month",
                "subjectIds": (truth(get(get($row, "data"), "ready"))
                    ? <dynamic>[$basis, plus("palace:", get(get($row, "data"), "palaceIndex"))]
                    : <dynamic>[$basis]),
                "completeness": (truth(get(get($row, "data"), "ready")) ? "complete" : "partial"),
                "normalizedPayload": get($row, "data"),
              },
              $source,
              $raw,
            ]);
            if (!truth(get(get($row, "data"), "ready"))) {
              ($incomplete = true);
              invoke($profileWarnings, "add", <dynamic>["《全书》斗君月段的闰月取法或本命依据未核实"]);
            }
          }
        }
      }
      for (final loop5 in valuesOf(get($candidate, "natalTransformations"))) {
        dynamic $item = loop5;
        {
          invoke($writer, "add", <dynamic>[
            get($time, "window"),
            <String, dynamic>{
              "scope": "natal",
              "factType": "transformation",
              "subjectIds": <dynamic>[$basis, get($item, "star")],
              "normalizedPayload": <String, dynamic>{
                ...fields($item),
                "transformationTableVersion": get($result, "natalRules"),
              },
            },
            $raw,
          ]);
        }
      }
      for (final loop6 in valuesOf(get($candidate, "scopes"))) {
        dynamic $item = loop6;
        {
          final temp7 = $item;
          dynamic $output = get(temp7, "output");
          dynamic $scope = get(temp7, "scope");
          dynamic $source = invoke($writer, "raw", <dynamic>[$item]);
          if (truth(($scope == "yearly"))) {
            dynamic $context = callFn(v30_ziwei_quanshu_quanshuAnnualContext, <dynamic>[
              $natal,
              get($item, "lunarYear"),
              get($output, "heavenlyStem"),
            ]);
            invoke($writer, "add", <dynamic>[
              $item,
              <String, dynamic>{
                "scope": $scope,
                "factType": "quanshu_annual_context",
                "subjectIds": <dynamic>[$basis],
                "completeness": (truth(get($context, "ready")) ? "complete" : "partial"),
                "normalizedPayload": $context,
              },
              $source,
              $raw,
            ]);
            if (!truth(get($context, "ready"))) {
              ($incomplete = true);
              invoke($profileWarnings, "add", <dynamic>["《全书》本命布宫或禄羊陀依据不一致，未作为确定事实"]);
            }
          }
          if (truth(($scope == "decadal"))) {
            dynamic $phase = callFn(v30_ziwei_quanshu_quanshuLimitPhase, <dynamic>[
              $natal,
              get($output, "index"),
              get($item, "age"),
              get($item, "start"),
            ]);
            if (!truth(get($phase, "ready"))) {
              ($incomplete = true);
            }
            invoke($writer, "add", <dynamic>[
              $item,
              <String, dynamic>{
                "scope": $scope,
                "factType": "quanshu_limit_phase",
                "subjectIds": <dynamic>[$basis],
                "completeness": (truth(get($phase, "ready")) ? "complete" : "partial"),
                "normalizedPayload": $phase,
              },
              $source,
              $raw,
            ]);
          }
          if ((truth(($scope == "decadal")) || truth(($scope == "minor")))) {
            dynamic $condition = callFn(v30_ziwei_quanshu_quanshuTianxingCondition, <dynamic>[
              $natal,
              get($output, "index"),
            ]);
            invoke($writer, "add", <dynamic>[
              $item,
              <String, dynamic>{
                "scope": $scope,
                "factType": "quanshu_tianxing_condition",
                "subjectIds": <dynamic>[$basis, plus("palace:", get($output, "index"))],
                "completeness": (truth(get($condition, "ready")) ? "complete" : "partial"),
                "normalizedPayload": $condition,
              },
              $source,
              $raw,
            ]);
            if (!truth(get($condition, "ready"))) {
              ($incomplete = true);
              invoke($profileWarnings, "add", <dynamic>["《全书》天刑生月安星或本命依据未核实，未作为确定二限条件"]);
            }
          }
          dynamic $palaceCompleteness =
              ((((truth((get(get($output, "palaces"), "length") == 12)) &&
                          truth(relation(get($output, "index"), ">=", 0))) &&
                      (truth(($scope != "monthly")) || truth((get($item, "monthPart") != absent)))) &&
                  truth(
                    invoke(get($output, "palaces"), "every", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $palace = arg(argv, 0);
                        return get($palace, "flowName");
                      },
                    ]),
                  ))
              ? "complete"
              : "partial");
          if (truth(($palaceCompleteness == "partial"))) {
            ($incomplete = true);
          }
          invoke($writer, "add", <dynamic>[
            $item,
            <String, dynamic>{
              "scope": $scope,
              "factType": "time_segment",
              "subjectIds": <dynamic>[$basis],
              "completeness": $palaceCompleteness,
              "normalizedPayload": <String, dynamic>{
                "date": get($item, "date"),
                "lunarYear": get($item, "lunarYear"),
                "lunarMonth": get($item, "lunarMonth"),
                "lunarDay": get($item, "lunarDay"),
                "leap": get($item, "leap"),
                "monthPart": get($item, "monthPart"),
                "dayRange": get($item, "dayRange"),
                "boundary": get($item, "boundary"),
                "nominalAge": get($item, "age"),
                "lifePalaceIndex": get($output, "index"),
                "stem": get($output, "heavenlyStem"),
                "branch": get($output, "earthlyBranch"),
                "timeZone": "Asia/Shanghai",
              },
            },
            $source,
          ]);
          for (final loop8 in valuesOf(get($output, "palaces"))) {
            dynamic $palace = loop8;
            {
              dynamic $condition = callFn(v30_ziwei_quanshu_quanshuPalaceCondition, <dynamic>[
                $natal,
                get($palace, "index"),
                get($palace, "flowName"),
              ]);
              invoke($writer, "add", <dynamic>[
                $item,
                <String, dynamic>{
                  "scope": $scope,
                  "factType": "quanshu_palace_condition",
                  "subjectIds": <dynamic>[$basis, plus("palace:", get($palace, "index"))],
                  "completeness":
                      ((truth(get($condition, "ready")) &&
                          !truth(maybeGet(get($condition, "unlocatedTransformationStars"), "length")))
                      ? $palaceCompleteness
                      : "partial"),
                  "normalizedPayload": $condition,
                },
                $source,
                $raw,
              ]);
              invoke($writer, "add", <dynamic>[
                $item,
                <String, dynamic>{
                  "scope": $scope,
                  "factType": "palace_condition",
                  "subjectIds": <dynamic>[$basis, plus("palace:", get($palace, "index"))],
                  "completeness": $palaceCompleteness,
                  "normalizedPayload": callFn(v113_ziwei_conditions_ziweiPalaceConditions, <dynamic>[
                    $palace,
                    get($output, "palaces"),
                    get($output, "transformations"),
                  ]),
                },
                $source,
                $raw,
              ]);
              invoke($writer, "add", <dynamic>[
                $item,
                <String, dynamic>{
                  "scope": $scope,
                  "factType": "palace_mapping",
                  "subjectIds": <dynamic>[$basis, plus("palace:", get($palace, "index"))],
                  "completeness": $palaceCompleteness,
                  "normalizedPayload": $palace,
                },
                $source,
                $raw,
              ]);
              dynamic $area = <dynamic>[
                get($palace, "index"),
                get($palace, "oppositeIndex"),
                ...valuesOf(get($palace, "triadIndices")),
              ];
              invoke($writer, "add", <dynamic>[
                $item,
                <String, dynamic>{
                  "scope": $scope,
                  "factType": "palace_star_structure",
                  "subjectIds": <dynamic>[$basis, plus("palace:", get($palace, "index"))],
                  "completeness": $palaceCompleteness,
                  "normalizedPayload": <String, dynamic>{
                    "index": get($palace, "index"),
                    "flowName": get($palace, "flowName"),
                    "natalName": get($palace, "natalName"),
                    "stars": get($palace, "natalStars"),
                    "movingStarIds": fallback(get($palace, "movingStarIds"), () => <dynamic>[]),
                    "surrounding": invoke(
                      invoke(get($output, "palaces"), "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $p = arg(argv, 0);
                          return invoke($area, "includes", <dynamic>[get($p, "index")]);
                        },
                      ]),
                      "map",
                      <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $p = arg(argv, 0);
                          return <String, dynamic>{
                            "index": get($p, "index"),
                            "natalName": get($p, "natalName"),
                            "flowName": get($p, "flowName"),
                            "stars": get($p, "natalStars"),
                            "movingStarIds": fallback(get($p, "movingStarIds"), () => <dynamic>[]),
                          };
                        },
                      ],
                    ),
                    "transformations": invoke(get($output, "transformations"), "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $t = arg(argv, 0);
                        return invoke(get($t, "natalPalaceIndices"), "some", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $index = arg(argv, 0);
                            return invoke($area, "includes", <dynamic>[$index]);
                          },
                        ]);
                      },
                    ]),
                    "tableVersion": get($result, "natalRules"),
                    "transformationStem": get($output, "heavenlyStem"),
                    "calendarPolicy": get(get(v23_context_factPolicies, "ziwei"), "boundary"),
                  },
                },
                $source,
                $raw,
              ]);
            }
          }
          for (final loop9 in valuesOf(get($output, "transformations"))) {
            dynamic $transformation = loop9;
            {
              invoke($writer, "add", <dynamic>[
                $item,
                <String, dynamic>{
                  "scope": $scope,
                  "factType": "transformation",
                  "subjectIds": <dynamic>[$basis, get($transformation, "star")],
                  "completeness": (truth(get(get($transformation, "natalPalaceIndices"), "length"))
                      ? $palaceCompleteness
                      : "partial"),
                  "normalizedPayload": <String, dynamic>{
                    ...fields($transformation),
                    "transformationTableVersion": get($result, "natalRules"),
                    "sourcePalaceStem": get($output, "heavenlyStem"),
                    "placements": invoke(get($output, "palaces"), "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $palace = arg(argv, 0);
                        return invoke(get($transformation, "natalPalaceIndices"), "includes", <dynamic>[
                          get($palace, "index"),
                        ]);
                      },
                    ]),
                  },
                },
                $source,
                $raw,
              ]);
            }
          }
        }
      }
      for (final loop10 in valuesOf(
        invoke(get($candidate, "scopes"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $s = arg(argv, 0);
            return invoke(<dynamic>["decadal", "minor", "yearly"], "includes", <dynamic>[get($s, "scope")]);
          },
        ]),
      )) {
        dynamic $item = loop10;
        {
          for (final loop11 in valuesOf(
            invoke(get($candidate, "scopes"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $s = arg(argv, 0);
                return (get($s, "scope") == "yearly");
              },
            ]),
          )) {
            dynamic $year = loop11;
            {
              dynamic $start = invoke(mathClass, "max", <dynamic>[get($item, "start"), get($year, "start")]);
              dynamic $end = invoke(mathClass, "min", <dynamic>[get($item, "end"), get($year, "end")]);
              if (truth(relation($start, ">=", $end))) {
                continue;
              }
              dynamic $condition = callFn(v34_ziwei_kongjie_quanshuKongJieCondition, <dynamic>[
                $natal,
                get(get($item, "output"), "index"),
                get($year, "lunarYear"),
              ]);
              dynamic $source = invoke($writer, "raw", <dynamic>[
                <String, dynamic>{
                  "policy": v34_ziwei_kongjie_quanshuKongJiePolicy,
                  "limit": $item,
                  "annual": $year,
                  "calculation": $condition,
                },
              ]);
              invoke($writer, "add", <dynamic>[
                <String, dynamic>{"start": $start, "end": $end},
                <String, dynamic>{
                  "scope": get($item, "scope"),
                  "factType": "quanshu_kongjie_condition",
                  "subjectIds": <dynamic>[$basis, plus("palace:", get(get($item, "output"), "index"))],
                  "completeness": (truth(get($condition, "ready")) ? "complete" : "partial"),
                  "normalizedPayload": $condition,
                },
                $source,
                $raw,
              ]);
              if (!truth(get($condition, "ready"))) {
                ($incomplete = true);
                invoke($profileWarnings, "add", <dynamic>["《全书》空劫时支重算与归档位置未核实，不以现代同名天空代替"]);
              }
            }
          }
        }
      }
      dynamic $timedSupportInputs = <dynamic>[];
      for (final loop12 in valuesOf(
        callFn(v35_ziwei_source_support_bindQuanshuSupportScopes, <dynamic>[get($candidate, "scopes")]),
      )) {
        dynamic $interval = loop12;
        {
          dynamic $condition = callFn(v35_ziwei_source_support_quanshuSupportCondition, <dynamic>[
            $natal,
            get(get(get($interval, "focus"), "output"), "index"),
            get(get(get($interval, "year"), "output"), "index"),
            get(get($interval, "year"), "lunarYear"),
            get(get($interval, "focus"), "scope"),
            maybeGet(maybeGet(get($interval, "other"), "output"), "index"),
          ]);
          dynamic $source = invoke($writer, "raw", <dynamic>[
            <String, dynamic>{
              "policy": v35_ziwei_source_support_quanshuSupportPolicy,
              "interval": $interval,
              "calculation": $condition,
            },
          ]);
          invoke($writer, "add", <dynamic>[
            $interval,
            <String, dynamic>{
              "scope": get(get($interval, "focus"), "scope"),
              "factType": "quanshu_support_condition",
              "subjectIds": <dynamic>[$basis, plus("palace:", get(get(get($interval, "focus"), "output"), "index"))],
              "completeness": (truth(get($condition, "ready")) ? "complete" : "partial"),
              "normalizedPayload": $condition,
            },
            $source,
            $raw,
          ]);
          final temp13 = get($interval, "focus");
          dynamic $scope = get(temp13, "scope");
          if ((truth($canBindLimitHalves) && (truth(($scope == "decadal")) || truth(($scope == "minor"))))) {
            invoke($timedSupportInputs, "push", <dynamic>[
              <String, dynamic>{"interval": $interval, "condition": $condition, "scope": $scope, "source": $source},
            ]);
          }
          if (!truth(get($condition, "ready"))) {
            ($incomplete = true);
            invoke($profileWarnings, "add", <dynamic>["《全书》昌曲辅弼或岁限共同依据未核，不借默认星位作为确定扶救"]);
          }
        }
      }
      dynamic $sourceYearIntervals = callFn(v45_ziwei_source_year_bindQuanshuYearScopes, <dynamic>[
        get($candidate, "scopes"),
      ]);
      for (final loop14 in valuesOf($sourceYearIntervals)) {
        dynamic $interval = loop14;
        {
          dynamic $args = <dynamic>[
            $natal,
            get(get(get($interval, "focus"), "output"), "index"),
            get(get(get($interval, "year"), "output"), "index"),
            get(get($interval, "year"), "lunarYear"),
            get(get($interval, "focus"), "scope"),
            maybeGet(maybeGet(get($interval, "decadal"), "output"), "index"),
            maybeGet(maybeGet(get($interval, "minor"), "output"), "index"),
          ];
          for (final loop15 in valuesOf(<dynamic>[
            <dynamic>["quanshu_doujun_context", v45_ziwei_source_year_quanshuDoujunCondition],
            <dynamic>["quanshu_kuxu_condition", v45_ziwei_source_year_quanshuKuXuCondition],
            <dynamic>["quanshu_shangshi_condition", v45_ziwei_source_year_quanshuShangShiCondition],
            <dynamic>["quanshu_firebell_context", v41_ziwei_firebell_quanshuFireBellCondition],
            <dynamic>["quanshu_body_limit_context", v40_ziwei_body_limits_quanshuBodyLimitCondition],
            <dynamic>["quanshu_horse_void_context", v102_ziwei_horse_voids_quanshuHorseVoidCondition],
            <dynamic>["quanshu_tiger_layer_context", v56_ziwei_tiger_layers_quanshuTigerCondition],
            <dynamic>["quanshu_yang_taboo_context", v103_ziwei_yang_taboos_quanshuYangTabooCondition],
          ])) {
            final temp16 = valuesOf(loop15).toList();
            dynamic $factType = arg(temp16, 0);
            dynamic $calculate = arg(temp16, 1);
            {
              dynamic $condition =
                  (((truth(($factType == "quanshu_firebell_context")) ||
                          truth(($factType == "quanshu_horse_void_context"))) &&
                      truth((get(get($interval, "focus"), "scope") == "yearly")))
                  ? callFn($calculate, <dynamic>[
                      ...valuesOf($args),
                      get(get(get($interval, "year"), "output"), "palaces"),
                    ])
                  : callFn($calculate, <dynamic>[...valuesOf($args)]));
              dynamic $yearStart = (truth(hasKey($condition, "yearStart")) ? get($condition, "yearStart") : absent);
              dynamic $queryIncludesNewYear = (truth($yearStart)
                  ? both(
                      relation(
                        get(get($time, "window"), "start"),
                        "<=",
                        invoke(dateFn, "parse", <dynamic>[$yearStart]),
                      ),
                      () => relation(
                        invoke(dateFn, "parse", <dynamic>[$yearStart]),
                        "<",
                        get(get($time, "window"), "end"),
                      ),
                    )
                  : absent);
              dynamic $monthTimeline =
                  (((truth($yearStart) && truth(($displayPeriod == "year"))) &&
                      truth((get(get($interval, "focus"), "scope") == "yearly")))
                  ? invoke($doujunMonths, "flatMap", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $month = arg(argv, 0);
                        dynamic $start = invoke(mathClass, "max", <dynamic>[
                          get($month, "start"),
                          get($interval, "start"),
                        ]);
                        dynamic $end = invoke(mathClass, "min", <dynamic>[get($month, "end"), get($interval, "end")]);
                        if ((truth(relation($start, ">=", $end)) ||
                            truth(
                              (get(get($month, "data"), "lunarYear") != get(get($interval, "year"), "lunarYear")),
                            ))) {
                          return <dynamic>[];
                        }
                        final temp17 = get($month, "data");
                        dynamic $lunarMonth = get(temp17, "lunarMonth");
                        dynamic $leap = get(temp17, "leap");
                        dynamic $ready = get(temp17, "ready");
                        return <dynamic>[
                          <String, dynamic>{
                            ...fields(callFn(v19_fact_time_context_utcRange, <dynamic>[$start, $end])),
                            "lunarMonth": $lunarMonth,
                            "leap": $leap,
                            "ready": $ready,
                            ...fields(
                              (truth(get(get($month, "data"), "ready"))
                                  ? <String, dynamic>{
                                      "branch": get(get($month, "data"), "branch"),
                                      "natalName": get(get($month, "data"), "natalName"),
                                    }
                                  : <String, dynamic>{}),
                            ),
                          },
                        ];
                        return absent;
                      },
                    ])
                  : absent);
              dynamic $source = invoke($writer, "raw", <dynamic>[
                <String, dynamic>{
                  "policy": (truth(($factType == "quanshu_firebell_context"))
                      ? v41_ziwei_firebell_quanshuFireBellPolicy
                      : (truth(($factType == "quanshu_body_limit_context"))
                            ? v40_ziwei_body_limits_quanshuBodyLimitPolicy
                            : (truth(($factType == "quanshu_horse_void_context"))
                                  ? v102_ziwei_horse_voids_quanshuHorseVoidPolicy
                                  : (truth(($factType == "quanshu_tiger_layer_context"))
                                        ? v56_ziwei_tiger_layers_quanshuTigerPolicy
                                        : (truth(($factType == "quanshu_yang_taboo_context"))
                                              ? v103_ziwei_yang_taboos_quanshuYangTabooPolicy
                                              : v45_ziwei_source_year_quanshuYearPolicy))))),
                  "interval": $interval,
                  "calculation": $condition,
                  "monthTimeline": $monthTimeline,
                },
              ]);
              invoke($writer, "add", <dynamic>[
                $interval,
                <String, dynamic>{
                  "scope": get(get($interval, "focus"), "scope"),
                  "factType": $factType,
                  "subjectIds": <dynamic>[
                    $basis,
                    plus("palace:", get(get(get($interval, "focus"), "output"), "index")),
                  ],
                  "completeness": (truth(get($condition, "ready")) ? "complete" : "partial"),
                  "normalizedPayload": <String, dynamic>{
                    ...fields($condition),
                    ...fields(
                      (truth($yearStart)
                          ? <String, dynamic>{
                              "queryIncludesNewYear": $queryIncludesNewYear,
                              "monthTimeline": $monthTimeline,
                            }
                          : <String, dynamic>{}),
                    ),
                  },
                },
                $source,
                $raw,
              ]);
              if (!truth(get($condition, "ready"))) {
                ($incomplete = true);
                invoke($profileWarnings, "add", <dynamic>[
                  (truth(($factType == "quanshu_yang_taboo_context"))
                      ? "《全书》擎羊与本生忌候选的共同依据未核，不据宫名补造全盘强弱"
                      : (truth(($factType == "quanshu_tiger_layer_context"))
                            ? "《全书》白虎与岁限共同依据未核，不跨层补作加临条件"
                            : (truth(($factType == "quanshu_horse_void_context"))
                                  ? "《全书》本命天马或岁限共同依据未核，不用任意空星补作来源条件"
                                  : (truth(($factType == "quanshu_body_limit_context"))
                                        ? "《全书》身命独立定位或岁限共同依据未核，不作为确定来源条件"
                                        : "《全书》斗君、哭虚、伤使或火铃的本条依据未核，不作为确定来源条件")))),
                ]);
              }
            }
          }
        }
      }
      dynamic $productDays = invoke(get($candidate, "scopes"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $item = arg(argv, 0);
          return (get($item, "scope") == "daily");
        },
      ]);
      for (final loop18 in valuesOf(
        invoke($sourceYearIntervals, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $item = arg(argv, 0);
            return (get(get($item, "focus"), "scope") == "yearly");
          },
        ]),
      )) {
        dynamic $interval = loop18;
        {
          dynamic $frame = <String, dynamic>{
            "lunarYear": get(get($interval, "year"), "lunarYear"),
            "age": get(get($interval, "year"), "age"),
            "yearIndex": get(get(get($interval, "year"), "output"), "index"),
            "decadalIndex": maybeGet(maybeGet(get($interval, "decadal"), "output"), "index"),
            "minorIndex": maybeGet(maybeGet(get($interval, "minor"), "output"), "index"),
            "windowEnd": get(get($time, "window"), "end"),
          };
          dynamic $writeChapter = (dynamic self, List argv) {
            dynamic $start = arg(argv, 0);
            dynamic $end = arg(argv, 1);
            dynamic $scope = arg(argv, 2);
            dynamic $monthIndex = arg(argv, 3);
            dynamic $dayIndex = arg(argv, 4);
            dynamic $anchors = <String, dynamic>{
              ...fields($frame),
              "at": $start,
              "monthIndex": $monthIndex,
              "dayIndex": $dayIndex,
              "dayEnd": (truth(($scope == "daily")) ? $end : absent),
            };
            dynamic $condition = callFn(v43_ziwei_limit_chapter_quanshuLimitChapter, <dynamic>[$natal, $anchors]);
            dynamic $source = invoke($writer, "raw", <dynamic>[
              <String, dynamic>{
                "policy": v43_ziwei_limit_chapter_quanshuLimitChapterPolicy,
                "anchors": $anchors,
                "start": $start,
                "end": $end,
              },
            ]);
            if (!truth(get($condition, "ready"))) {
              invoke($writer, "add", <dynamic>[
                <String, dynamic>{"start": $start, "end": $end},
                <String, dynamic>{
                  "scope": $scope,
                  "factType": "quanshu_limit_chapter",
                  "subjectIds": <dynamic>[$basis],
                  "completeness": "partial",
                  "normalizedPayload": $condition,
                },
                $source,
                $raw,
              ]);
              return absent;
            }
            final temp19 = $condition;
            dynamic $jielanHourlyWitnesses = get(temp19, "jielanHourlyWitnesses");
            dynamic $normalizedPayload = omit(temp19, ["jielanHourlyWitnesses"]);
            invoke($writer, "add", <dynamic>[
              <String, dynamic>{"start": $start, "end": $end},
              <String, dynamic>{
                "scope": $scope,
                "factType": "quanshu_limit_chapter",
                "subjectIds": <dynamic>[$basis],
                "normalizedPayload": $normalizedPayload,
              },
              $source,
              $raw,
            ]);
            for (final loop20 in valuesOf($jielanHourlyWitnesses)) {
              final temp21 = loop20;
              dynamic $start = get(temp21, "start");
              dynamic $end = get(temp21, "end");
              dynamic $jielanHourWitness = omit(temp21, ["start", "end"]);
              {
                invoke($writer, "add", <dynamic>[
                  <String, dynamic>{"start": $start, "end": $end},
                  <String, dynamic>{
                    "scope": $scope,
                    "factType": "quanshu_limit_chapter",
                    "subjectIds": <dynamic>[$basis],
                    "normalizedPayload": <String, dynamic>{
                      "ready": true,
                      "profile": get($condition, "profile"),
                      "lunarYear": get($condition, "lunarYear"),
                      "starPlacementProof": get($condition, "starPlacementProof"),
                      "limitPlacementProof": get($condition, "limitPlacementProof"),
                      "jielanHourVerified": true,
                      "jielanHourProfile": get(v43_ziwei_limit_chapter_quanshuLimitChapterPolicy, "jielanHour"),
                      "jielanHourWitness": $jielanHourWitness,
                    },
                  },
                  $source,
                  $raw,
                ]);
              }
            }
            if ((((truth(($scope == "yearly")) && truth(relation(($end - $start), ">=", 1000))) &&
                    truth(
                      (invoke(dateFn, "parse", <dynamic>[fallback(get($condition, "stageEnd"), () => "")]) == $end),
                    )) &&
                ((truth((get($condition, "exitNamedGuards") == true)) ||
                        truth((get($condition, "exitMingFewNamedSupportsCandidate") == true))) ||
                    truth((get($condition, "exitMingFourHelpersCandidate") == true))))) {
              invoke($writer, "add", <dynamic>[
                <String, dynamic>{"start": ($end - 1000), "end": $end},
                <String, dynamic>{
                  "scope": $scope,
                  "factType": "quanshu_limit_chapter",
                  "subjectIds": <dynamic>[$basis],
                  "normalizedPayload": <String, dynamic>{
                    ...fields($normalizedPayload),
                    "exitVerifiedNamedSupportAtBoundary": either(
                      (get($condition, "exitNamedGuards") == true),
                      () => absent,
                    ),
                    "exitVerifiedFewNamedSupportsAtBoundary": either(
                      (get($condition, "exitMingFewNamedSupportsCandidate") == true),
                      () => absent,
                    ),
                    "exitVerifiedMingFourHelpersAtBoundary": either(
                      (get($condition, "exitMingFourHelpersCandidate") == true),
                      () => absent,
                    ),
                  },
                },
                $source,
                $raw,
              ]);
            }
            return absent;
          };
          if (truth(($displayPeriod == "year"))) {
            callFn($writeChapter, <dynamic>[get($interval, "start"), get($interval, "end"), "yearly"]);
            dynamic $yearOutput = get(get($interval, "year"), "output");
            dynamic $annual = callFn(v30_ziwei_quanshu_quanshuAnnualContext, <dynamic>[
              $natal,
              get($frame, "lunarYear"),
              get($yearOutput, "heavenlyStem"),
            ]);
            dynamic $migration = invoke(get($yearOutput, "palaces"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "flowName") == "迁移");
              },
            ]);
            dynamic $limitBranches = callFn(v50_ziwei_limit_branches_quanshuLimitBranches, <dynamic>[$natal, $frame]);
            dynamic $annualSha = callFn(v48_ziwei_annual_sha_quanshuAnnualSha, <dynamic>[
              $natal,
              $annual,
              get($yearOutput, "earthlyBranch"),
              (truth((get($migration, "length") == 1)) ? get(get($migration, keyOf(0)), "branch") : absent),
              $limitBranches,
            ]);
            dynamic $echo = callFn(v38_ziwei_killer_echo_quanshuKillerEcho, <dynamic>[
              $natal,
              $annual,
              get($yearOutput, "earthlyBranch"),
              $frame,
            ]);
            if (!truth(get($echo, "ready"))) {
              ($incomplete = true);
              invoke($profileWarnings, "add", <dynamic>["《全书》七杀重逢所需的本命七杀或生年、流年宫位未核实"]);
            }
            dynamic $transformations = callFn(v46_ziwei_transform_limits_quanshuTransformLimits, <dynamic>[
              $natal,
              $frame,
            ]);
            dynamic $yearAndLimits =
                ((truth((maybeGet(maybeGet($reference, "chart"), "timeKnown") == true)) &&
                    truth((get($candidates, "length") == 1)))
                ? callFn(v52_ziwei_year_and_limits_quanshuYearAndLimits, <dynamic>[$natal, $limitBranches, $annual])
                : <String, dynamic>{"ready": false});
            dynamic $encounters = callFn(v57_ziwei_year_encounters_quanshuYearEncounters, <dynamic>[
              $natal,
              $limitBranches,
              $interval,
              $doujunMonths,
              (dynamic self, List argv) {
                dynamic $firstInstant = arg(argv, 0);
                dynamic $opening = invoke($yearOpenings, "get", <dynamic>[$firstInstant]);
                if (!truth($opening)) {
                  ($opening = callFn(v25_ziwei_flows_buildZiweiFactWindow, <dynamic>[
                    <String, dynamic>{"start": $firstInstant, "end": plus($firstInstant, 1)},
                    "year",
                    maybeGet($reference, "chart"),
                  ]));
                  invoke($yearOpenings, "set", <dynamic>[$firstInstant, $opening]);
                }
                dynamic $source = (truth(hasKey($opening, "candidates"))
                    ? maybeInvoke(get($opening, "candidates"), "find", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return (get($row, "candidateId") == get($candidate, "candidateId"));
                        },
                      ])
                    : absent);
                if (truth((maybeGet($source, "status") != "ready"))) {
                  return absent;
                }
                dynamic $annual = invoke(get($source, "scopes"), "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "scope") == "yearly");
                  },
                ]);
                if (!truth($annual)) {
                  return absent;
                }
                return <String, dynamic>{
                  "lunarYear": get($annual, "lunarYear"),
                  "annualBranch": get(get($annual, "output"), "earthlyBranch"),
                  "decadalBranch": maybeGet(
                    maybeGet(
                      invoke(get($source, "scopes"), "find", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return (get($row, "scope") == "decadal");
                        },
                      ]),
                      "output",
                    ),
                    "earthlyBranch",
                  ),
                  "minorBranch": maybeGet(
                    maybeGet(
                      invoke(get($source, "scopes"), "find", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return (get($row, "scope") == "minor");
                        },
                      ]),
                      "output",
                    ),
                    "earthlyBranch",
                  ),
                };
                return absent;
              },
              both(
                (maybeGet(maybeGet($reference, "chart"), "timeKnown") == true),
                () => (get($candidates, "length") == 1),
              ),
            ]);
            final temp22 = (truth(get($encounters, "ready"))
                ? $encounters
                : <String, dynamic>{...fields($encounters), "monthlyReviews": <dynamic>[]});
            dynamic $monthlyReviews = get(temp22, "monthlyReviews");
            dynamic $yearEncounters = omit(temp22, ["monthlyReviews"]);
            dynamic $verse = callFn(v53_ziwei_limit_verse_contacts_quanshuLimitVerseContacts, <dynamic>[
              $limitBranches,
            ]);
            dynamic $solarWuPo = callFn(v54_ziwei_solar_wu_po_limits_quanshuSolarWuPoLimits, <dynamic>[
              $limitBranches,
              $transformations,
            ]);
            dynamic $xingJiTiger = callFn(v55_ziwei_xing_ji_tiger_quanshuXingJiTiger, <dynamic>[
              $natal,
              get($frame, "yearIndex"),
              $limitBranches,
            ]);
            dynamic $bodyLimits = callFn(v39_ziwei_body_limit_encounters_quanshuBodyLimitEncounters, <dynamic>[
              $natal,
              get($frame, "yearIndex"),
              $limitBranches,
            ]);
            dynamic $annualSources = construct(mapFn, <dynamic>[]);
            for (final loop23 in valuesOf(<dynamic>[
              <dynamic>["quanshu_killer_echo", v38_ziwei_killer_echo_quanshuKillerEchoPolicy, $echo],
              <dynamic>["quanshu_annual_sha", v48_ziwei_annual_sha_quanshuAnnualShaPolicy, $annualSha],
              <dynamic>[
                "quanshu_transform_limits",
                v46_ziwei_transform_limits_quanshuTransformLimitPolicy,
                $transformations,
              ],
              <dynamic>[
                "quanshu_limit_combinations",
                v47_ziwei_limit_combinations_quanshuLimitCombinationPolicy,
                callFn(v47_ziwei_limit_combinations_quanshuLimitCombinations, <dynamic>[$natal, $frame]),
              ],
              <dynamic>[
                "quanshu_literary_limits",
                v49_ziwei_literary_limits_quanshuLiteraryLimitsPolicy,
                callFn(v49_ziwei_literary_limits_quanshuLiteraryLimits, <dynamic>[
                  $natal,
                  $transformations,
                  get(get(get($interval, "year"), "output"), "palaces"),
                ]),
              ],
              <dynamic>["quanshu_limit_branches", v50_ziwei_limit_branches_quanshuLimitBranchesPolicy, $limitBranches],
              <dynamic>[
                "quanshu_year_and_limits",
                v52_ziwei_year_and_limits_quanshuYearAndLimitsPolicy,
                $yearAndLimits,
              ],
              <dynamic>[
                "quanshu_shangshi_limits",
                v59_ziwei_shangshi_limits_quanshuShangShiLimitPolicy,
                callFn(v59_ziwei_shangshi_limits_quanshuShangShiLimits, <dynamic>[$limitBranches]),
              ],
              <dynamic>[
                "quanshu_kongjie_limits",
                v44_ziwei_kongjie_limits_quanshuKongJieLimitPolicy,
                callFn(v44_ziwei_kongjie_limits_quanshuKongJieLimits, <dynamic>[$natal, $limitBranches]),
              ],
              <dynamic>[
                "quanshu_limit_verse_contacts",
                v53_ziwei_limit_verse_contacts_quanshuLimitVerseContactPolicy,
                $verse,
              ],
              <dynamic>["quanshu_solar_wu_po_limits", v54_ziwei_solar_wu_po_limits_quanshuSolarWuPoPolicy, $solarWuPo],
              <dynamic>["quanshu_xing_ji_tiger", v55_ziwei_xing_ji_tiger_quanshuXingJiTigerPolicy, $xingJiTiger],
              <dynamic>[
                "quanshu_body_limit_encounters",
                v39_ziwei_body_limit_encounters_quanshuBodyLimitEncounterPolicy,
                $bodyLimits,
              ],
            ])) {
              final temp24 = valuesOf(loop23).toList();
              dynamic $factType = arg(temp24, 0);
              dynamic $policy = arg(temp24, 1);
              dynamic $condition = arg(temp24, 2);
              {
                dynamic $source = invoke($writer, "raw", <dynamic>[
                  <String, dynamic>{"policy": $policy, "interval": $interval},
                ]);
                if (truth($canBindLimitHalves)) {
                  invoke($annualSources, "set", <dynamic>[$factType, $source]);
                }
                invoke($writer, "add", <dynamic>[
                  $interval,
                  <String, dynamic>{
                    "scope": "yearly",
                    "factType": $factType,
                    "subjectIds": <dynamic>[$basis],
                    "completeness": (truth(get($condition, "ready")) ? "complete" : "partial"),
                    "normalizedPayload": $condition,
                  },
                  $source,
                  $raw,
                ]);
              }
            }
            if (truth($canBindLimitHalves)) {
              dynamic $missingSupport = invoke($timedSupportInputs, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both(
                    (!truth(get(get($row, "condition"), "ready"))),
                    () =>
                        (get(get(get($row, "interval"), "year"), "lunarYear") ==
                        get(get($interval, "year"), "lunarYear")),
                  );
                },
              ]);
              dynamic $independentSupport = ((truth($missingSupport) && truth(get($limitBranches, "ready")))
                  ? callFn(v35_ziwei_source_support_quanshuMingGroupsFromVerifiedLimits, <dynamic>[$limitBranches])
                  : absent);
              for (final loop25 in valuesOf(
                callFn(v51_ziwei_limit_timing_quanshuLimitTiming, <dynamic>[$natal, $limitBranches, $interval, $frame]),
              )) {
                dynamic $timing = loop25;
                {
                  dynamic $source = invoke($writer, "raw", <dynamic>[
                    <String, dynamic>{
                      "policy": v51_ziwei_limit_timing_quanshuLimitTimingPolicy,
                      "interval": $interval,
                      "frame": $frame,
                      "calculation": $timing,
                    },
                  ]);
                  invoke($writer, "add", <dynamic>[
                    $timing,
                    <String, dynamic>{
                      "scope": "yearly",
                      "factType": "quanshu_limit_star_timing",
                      "subjectIds": <dynamic>[$basis],
                      "normalizedPayload": get($timing, "data"),
                    },
                    $source,
                    $raw,
                  ]);
                  dynamic $annualConditions = <dynamic>[
                    ...valuesOf(
                      (truth(get($solarWuPo, "ready"))
                          ? <dynamic>[
                              callFn(v114_ziwei_timed_limit_conditions_quanshuTimedWu, <dynamic>[
                                get($timing, "data"),
                                $solarWuPo,
                              ]),
                              callFn(v114_ziwei_timed_limit_conditions_quanshuTimedPo, <dynamic>[
                                get($timing, "data"),
                                $solarWuPo,
                              ]),
                            ]
                          : <dynamic>[]),
                    ),
                    ...valuesOf(
                      (truth(get($bodyLimits, "ready"))
                          ? callFn(v114_ziwei_timed_limit_conditions_quanshuTimedBody, <dynamic>[
                              get($timing, "data"),
                              $bodyLimits,
                            ])
                          : <dynamic>[]),
                    ),
                    ...valuesOf(
                      (truth(get($verse, "ready"))
                          ? <dynamic>[
                              callFn(v114_ziwei_timed_limit_conditions_quanshuTimedTong, <dynamic>[
                                get($timing, "data"),
                                $verse,
                              ]),
                              callFn(v114_ziwei_timed_limit_conditions_quanshuTimedBell, <dynamic>[
                                get($timing, "data"),
                                $verse,
                              ]),
                            ]
                          : <dynamic>[]),
                    ),
                    callFn(v114_ziwei_timed_limit_conditions_quanshuTimedLianzhen, <dynamic>[
                      get($timing, "data"),
                      $xingJiTiger,
                    ]),
                    callFn(v114_ziwei_timed_limit_conditions_quanshuTimedTianji, <dynamic>[
                      get($timing, "data"),
                      $transformations,
                    ]),
                  ];
                  for (final loop26 in valuesOf($annualConditions)) {
                    dynamic $normalizedPayload = loop26;
                    {
                      invoke($writer, "add", <dynamic>[
                        $timing,
                        <String, dynamic>{
                          "scope": "yearly",
                          "factType": v114_ziwei_timed_limit_conditions_quanshuTimedLimitFactType,
                          "subjectIds": <dynamic>[$basis],
                          "normalizedPayload": $normalizedPayload,
                        },
                        $source,
                        invoke($annualSources, "get", <dynamic>[get($normalizedPayload, "sourceFactType")]),
                        $raw,
                      ]);
                    }
                  }
                  if (truth(get($limitBranches, "ready"))) {
                    for (final loop27 in valuesOf(
                      callFn(v114_ziwei_timed_limit_conditions_quanshuTimedTempleChangQu, <dynamic>[
                        get($timing, "data"),
                        $limitBranches,
                      ]),
                    )) {
                      dynamic $normalizedPayload = loop27;
                      {
                        invoke($writer, "add", <dynamic>[
                          $timing,
                          <String, dynamic>{
                            "scope": "yearly",
                            "factType": "quanshu_limit_branches",
                            "subjectIds": <dynamic>[$basis],
                            "normalizedPayload": $normalizedPayload,
                          },
                          $source,
                          invoke($annualSources, "get", <dynamic>[get($normalizedPayload, "sourceFactType")]),
                          $raw,
                        ]);
                      }
                    }
                  }
                  for (final loop28 in valuesOf($timedSupportInputs)) {
                    dynamic $row = loop28;
                    {
                      if (truth(
                        (get(get(get($row, "interval"), "year"), "lunarYear") !=
                            get(get($timing, "data"), "lunarYear")),
                      )) {
                        continue;
                      }
                      dynamic $start = invoke(mathClass, "max", <dynamic>[
                        get($timing, "start"),
                        get(get($row, "interval"), "start"),
                      ]);
                      dynamic $end = invoke(mathClass, "min", <dynamic>[
                        get($timing, "end"),
                        get(get($row, "interval"), "end"),
                      ]);
                      if (truth(relation($start, ">=", $end))) {
                        continue;
                      }
                      final temp29 = get(get(get($row, "interval"), "focus"), "output");
                      dynamic $index = get(temp29, "index");
                      dynamic $palace = invoke(get($natal, "palaces"), "find", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $palace = arg(argv, 0);
                          return (get($palace, "index") == $index);
                        },
                      ]);
                      if (!truth($palace)) {
                        continue;
                      }
                      for (final loop30 in valuesOf(
                        callFn(v114_ziwei_timed_limit_conditions_quanshuTimedSupport, <dynamic>[
                          get($timing, "data"),
                          get($row, "condition"),
                          get($row, "scope"),
                          get($palace, "earthlyBranch"),
                          $independentSupport,
                        ]),
                      )) {
                        dynamic $normalizedPayload = loop30;
                        {
                          invoke($writer, "add", <dynamic>[
                            <String, dynamic>{"start": $start, "end": $end},
                            <String, dynamic>{
                              "scope": get($row, "scope"),
                              "factType": v114_ziwei_timed_limit_conditions_quanshuTimedLimitFactType,
                              "subjectIds": <dynamic>[$basis, plus("palace:", $index)],
                              "normalizedPayload": $normalizedPayload,
                            },
                            $source,
                            get($row, "source"),
                            $raw,
                          ]);
                        }
                      }
                    }
                  }
                }
              }
            }
            dynamic $yearSource = invoke($writer, "raw", <dynamic>[
              <String, dynamic>{"policy": v57_ziwei_year_encounters_quanshuYearEncountersPolicy, "interval": $interval},
            ]);
            invoke($writer, "add", <dynamic>[
              $interval,
              <String, dynamic>{
                "scope": "yearly",
                "factType": "quanshu_year_encounters",
                "subjectIds": <dynamic>[$basis],
                "completeness": (truth(get($yearEncounters, "ready")) ? "complete" : "partial"),
                "normalizedPayload": $yearEncounters,
              },
              $yearSource,
              $raw,
            ]);
            for (final loop31 in valuesOf($monthlyReviews)) {
              dynamic $month = loop31;
              {
                dynamic $source = invoke($writer, "raw", <dynamic>[
                  <String, dynamic>{
                    "profile": get(v57_ziwei_year_encounters_quanshuYearEncountersPolicy, "monthReview"),
                    "lunarMonth": get(get($month, "data"), "lunarMonth"),
                    "nativeStart": get(get($month, "data"), "nativeStart"),
                    "nativeEnd": get(get($month, "data"), "nativeEnd"),
                    "branch": get(get($month, "data"), "branch"),
                  },
                ]);
                invoke($writer, "add", <dynamic>[
                  $month,
                  <String, dynamic>{
                    "scope": "monthly",
                    "factType": "quanshu_doujun_year_month",
                    "subjectIds": <dynamic>[$basis, plus("palace:", get(get($month, "data"), "palaceIndex"))],
                    "normalizedPayload": get($month, "data"),
                  },
                  $source,
                  $yearSource,
                  $raw,
                ]);
              }
            }
          }
          for (final loop32 in valuesOf($productDays)) {
            dynamic $day = loop32;
            {
              for (final loop33 in valuesOf($doujunMonths)) {
                dynamic $month = loop33;
                {
                  if ((truth((get(get($month, "data"), "lunarYear") != get(get($interval, "year"), "lunarYear"))) ||
                      truth((get($day, "lunarYear") != get(get($interval, "year"), "lunarYear"))))) {
                    continue;
                  }
                  dynamic $start = invoke(mathClass, "max", <dynamic>[
                    get($interval, "start"),
                    get($day, "start"),
                    get($month, "start"),
                  ]);
                  dynamic $end = invoke(mathClass, "min", <dynamic>[
                    get($interval, "end"),
                    get($day, "end"),
                    get($month, "end"),
                  ]);
                  if (truth(relation($start, ">=", $end))) {
                    continue;
                  }
                  dynamic $monthIndex = (truth(get(get($month, "data"), "ready"))
                      ? get(get($month, "data"), "palaceIndex")
                      : absent);
                  dynamic $lateZi = callFn(v43_ziwei_limit_chapter_quanshuLateZiStart, <dynamic>[$start]);
                  if (((truth(($monthIndex != absent)) && truth(relation($start, "<", $lateZi))) &&
                      truth(relation($lateZi, "<", $end)))) {
                    callFn($writeChapter, <dynamic>[
                      $start,
                      $lateZi,
                      "daily",
                      $monthIndex,
                      get(get($day, "output"), "index"),
                    ]);
                    callFn($writeChapter, <dynamic>[
                      $lateZi,
                      $end,
                      "daily",
                      $monthIndex,
                      get(get($day, "output"), "index"),
                    ]);
                  } else {
                    callFn($writeChapter, <dynamic>[
                      $start,
                      $end,
                      "daily",
                      $monthIndex,
                      get(get($day, "output"), "index"),
                    ]);
                  }
                }
              }
            }
          }
        }
      }
      dynamic $activeScopes = get($candidate, "scopes");
      {
        dynamic $i = 0;
        for (; truth(relation($i, "<", get($activeScopes, "length"))); ($i = plus($i, 1))) {
          dynamic $first = get($activeScopes, keyOf($i));
          for (final loop34 in valuesOf(invoke($activeScopes, "slice", <dynamic>[plus($i, 1)]))) {
            dynamic $second = loop34;
            {
              dynamic $start = invoke(mathClass, "max", <dynamic>[get($first, "start"), get($second, "start")]);
              dynamic $end = invoke(mathClass, "min", <dynamic>[get($first, "end"), get($second, "end")]);
              if ((truth(relation($start, ">=", $end)) || truth((get($first, "scope") == get($second, "scope"))))) {
                continue;
              }
              dynamic $source = invoke($writer, "raw", <dynamic>[
                <String, dynamic>{"first": $first, "second": $second},
              ]);
              invoke($writer, "add", <dynamic>[
                <String, dynamic>{"start": $start, "end": $end},
                <String, dynamic>{
                  "scope": get($first, "scope"),
                  "factType": "layer_overlap",
                  "subjectIds": <dynamic>[$basis],
                  "normalizedPayload": <String, dynamic>{
                    "firstScope": get($first, "scope"),
                    "secondScope": get($second, "scope"),
                    "firstIndex": get(get($first, "output"), "index"),
                    "secondIndex": get(get($second, "output"), "index"),
                    "samePalace": (get(get($first, "output"), "index") == get(get($second, "output"), "index")),
                    "opposite":
                        (remainder(plus(get(get($first, "output"), "index"), 6), 12) ==
                        get(get($second, "output"), "index")),
                    "firstOnSecond": maybeGet(
                      invoke(get(get($second, "output"), "palaces"), "find", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $p = arg(argv, 0);
                          return (get($p, "index") == get(get($first, "output"), "index"));
                        },
                      ]),
                      "flowName",
                    ),
                    "secondOnFirst": maybeGet(
                      invoke(get(get($first, "output"), "palaces"), "find", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $p = arg(argv, 0);
                          return (get($p, "index") == get(get($second, "output"), "index"));
                        },
                      ]),
                      "flowName",
                    ),
                  },
                },
                $source,
                $raw,
              ]);
            }
          }
        }
      }
      dynamic $yunDecades = (dynamic self, List argv) {
        dynamic $scopes = arg(argv, 0);
        return invoke(
          invoke($scopes, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $item = arg(argv, 0);
              return (get($item, "scope") == "decadal");
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $item = arg(argv, 0);
              return <String, dynamic>{
                "start": get($item, "start"),
                "end": get($item, "end"),
                "stem": get(get($item, "output"), "heavenlyStem"),
                "branch": get(get($item, "output"), "earthlyBranch"),
              };
            },
          ],
        );
      };
      dynamic $yun = callFn(v66_ziwei_yun_buildYunZiweiWindow, <dynamic>[
        get($time, "window"),
        get(get($time, "displayWindow"), "periodType"),
        $natal,
        callFn($yunDecades, <dynamic>[get($candidate, "scopes")]),
      ]);
      dynamic $yunCaseCandidate = ((truth($yunCaseComparison) && truth(hasKey($yunCaseComparison, "candidates")))
          ? invoke(get($yunCaseComparison, "candidates"), "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $item = arg(argv, 0);
                return (get($item, "candidateId") == get($candidate, "candidateId"));
              },
            ])
          : absent);
      dynamic $yunCaseEvidence = ((truth($yunCaseWindow) && truth((maybeGet($yunCaseCandidate, "status") == "ready")))
          ? callFn(v66_ziwei_yun_yunSunJiCaseEvidence, <dynamic>[
              get(
                callFn(v66_ziwei_yun_buildYunZiweiWindow, <dynamic>[
                  $yunCaseWindow,
                  "month",
                  $natal,
                  callFn($yunDecades, <dynamic>[get($yunCaseCandidate, "scopes")]),
                ]),
                "rows",
              ),
              $yunCaseWindow,
            ])
          : absent);
      invoke(get($yun, "warnings"), "forEach", <dynamic>[
        (dynamic self, List argv) {
          dynamic $warning = arg(argv, 0);
          return invoke($profileWarnings, "add", <dynamic>[$warning]);
        },
      ]);
      if (truth((get($yun, "status") != "ready"))) {
        ($incomplete = true);
      }
      for (final loop35 in valuesOf(get($yun, "rows"))) {
        dynamic $row = loop35;
        {
          final temp36 = $row;
          dynamic $palaces = get(temp36, "palaces");
          dynamic $contacts = get(temp36, "contacts");
          dynamic $financeMonthEnd = get(temp36, "financeMonthEnd");
          dynamic $_start = get(temp36, "start");
          dynamic $_end = get(temp36, "end");
          dynamic $common = omit(temp36, ["palaces", "contacts", "financeMonthEnd", "start", "end"]);
          dynamic $nominalLeapBirth = (get($row, "birthMonthBasis") == "nominal-intercalary-month");
          dynamic $sourceCase = both(
            both(
              both(both((!truth($nominalLeapBirth)), () => $yunCaseWindow), () => (get($row, "scope") == "monthly")),
              () => (get($row, "lunarYear") == get($yunCaseWindow, "lunarYear")),
            ),
            () => (get($row, "lunarMonth") == 9),
          );
          dynamic $pairedSunJi = (truth($sourceCase) ? $yunCaseEvidence : absent);
          dynamic $source = invoke($writer, "raw", <dynamic>[
            <String, dynamic>{
              "policy": v66_ziwei_yun_yunZiweiPolicy,
              "calculation": $row,
              "sunJiNinthPair": $pairedSunJi,
            },
          ]);
          dynamic $timeEvidence = (truth((get($row, "scope") == "monthly"))
              ? <String, dynamic>{
                  ...fields($common),
                  "sunJiNinthPairVerified": callFn(booleanFn, <dynamic>[$pairedSunJi]),
                  "sunJiNinthPair": $pairedSunJi,
                }
              : $common);
          if (!truth($nominalLeapBirth)) {
            invoke($writer, "add", <dynamic>[
              $row,
              <String, dynamic>{
                "scope": get($row, "scope"),
                "factType": "yun_time_segment",
                "subjectIds": <dynamic>[$basis],
                "normalizedPayload": $timeEvidence,
              },
              $source,
              $raw,
            ]);
          }
          dynamic $verifiedMonth =
              ((truth(($financeMonthEnd != absent)) && truth(relation(get($row, "start"), "<", $financeMonthEnd)))
              ? <String, dynamic>{
                  "start": get($row, "start"),
                  "end": invoke(mathClass, "min", <dynamic>[get($row, "end"), $financeMonthEnd]),
                }
              : absent);
          if (truth($verifiedMonth)) {
            for (final loop37 in valuesOf(callFn(v66_ziwei_yun_yunMonthlyFinanceAreas, <dynamic>[$row]))) {
              dynamic $area = loop37;
              {
                invoke($writer, "add", <dynamic>[
                  $verifiedMonth,
                  <String, dynamic>{
                    "scope": "monthly",
                    "factType": "yun_month_finance_area",
                    "subjectIds": <dynamic>[$basis, plus("branch:", get($area, "branch")), get($area, "area")],
                    "normalizedPayload": <String, dynamic>{"profile": get($row, "profile"), ...fields($area)},
                  },
                  $source,
                  $raw,
                ]);
              }
            }
            if (truth($pairedSunJi)) {
              invoke($writer, "add", <dynamic>[
                $verifiedMonth,
                <String, dynamic>{
                  "scope": "monthly",
                  "factType": "yun_sun_ji_pair",
                  "subjectIds": <dynamic>[$basis, "太阳", plus("branch:", get($pairedSunJi, "yearLifeBranch"))],
                  "normalizedPayload": <String, dynamic>{
                    ...fields($timeEvidence),
                    "sunJiOccurrenceCount": get($pairedSunJi, "occurrenceCount"),
                  },
                },
                $source,
                $raw,
              ]);
            }
          }
          if (!truth($nominalLeapBirth)) {
            for (final loop38 in valuesOf(callFn(v66_ziwei_yun_yunDailyReadings, <dynamic>[$row]))) {
              dynamic $reading = loop38;
              {
                invoke($writer, "add", <dynamic>[
                  $row,
                  <String, dynamic>{
                    "scope": "daily",
                    "factType": "yun_daily_reading",
                    "subjectIds": <dynamic>[
                      $basis,
                      plus("palace:", get($reading, "palaceIndex")),
                      ...valuesOf(
                        construct(setFn, <dynamic>[
                          invoke(get($reading, "receivingContacts"), "map", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $contact = arg(argv, 0);
                              return get($contact, "star");
                            },
                          ]),
                        ]),
                      ),
                    ],
                    "normalizedPayload": <String, dynamic>{...fields($common), ...fields($reading)},
                  },
                  $source,
                  $raw,
                ]);
              }
            }
            for (final loop39 in valuesOf($palaces)) {
              dynamic $palace = loop39;
              {
                invoke($writer, "add", <dynamic>[
                  $row,
                  <String, dynamic>{
                    "scope": get($row, "scope"),
                    "factType": "yun_palace_condition",
                    "subjectIds": <dynamic>[$basis, plus("palace:", get($palace, "palaceIndex"))],
                    "normalizedPayload": <String, dynamic>{...fields($common), ...fields($palace)},
                  },
                  $source,
                  $raw,
                ]);
              }
            }
          }
          for (final loop40 in valuesOf($contacts)) {
            final temp41 = loop40;
            dynamic $monthlyFinanceSupport = get(temp41, "monthlyFinanceSupport");
            dynamic $monthlyPropertyContact = get(temp41, "monthlyPropertyContact");
            dynamic $contact = omit(temp41, ["monthlyFinanceSupport", "monthlyPropertyContact"]);
            {
              dynamic $subjectIds = <dynamic>[
                $basis,
                get($contact, "star"),
                plus("palace:", get($contact, "palaceIndex")),
              ];
              dynamic $normalizedPayload = <String, dynamic>{...fields($common), ...fields($contact)};
              if (!truth($nominalLeapBirth)) {
                invoke($writer, "add", <dynamic>[
                  $row,
                  <String, dynamic>{
                    "scope": get($row, "scope"),
                    "factType": "yun_transformation_contact",
                    "subjectIds": $subjectIds,
                    "normalizedPayload": $normalizedPayload,
                  },
                  $source,
                  $raw,
                ]);
              }
              if ((((truth($verifiedMonth) && truth(get($contact, "verifiedMajorSeat"))) &&
                      truth((get($contact, "flowName") == "命宫"))) &&
                  truth((get($contact, "sourceScope") == "yearly")))) {
                final temp42 = $contact;
                dynamic $branch = get(temp42, "branch");
                dynamic $natalName = get(temp42, "natalName");
                dynamic $yearlyName = get(temp42, "yearlyName");
                dynamic $star = get(temp42, "star");
                dynamic $kind = get(temp42, "kind");
                dynamic $sourceScope = get(temp42, "sourceScope");
                dynamic $sourceStem = get(temp42, "sourceStem");
                invoke($writer, "add", <dynamic>[
                  $verifiedMonth,
                  <String, dynamic>{
                    "scope": "monthly",
                    "factType": "yun_month_annual_major_contact",
                    "subjectIds": $subjectIds,
                    "normalizedPayload": <String, dynamic>{
                      "profile": get($row, "profile"),
                      "tableVersion": get($row, "tableVersion"),
                      "branch": $branch,
                      "natalName": $natalName,
                      "yearlyName": $yearlyName,
                      "star": $star,
                      "kind": $kind,
                      "sourceScope": $sourceScope,
                      "sourceStem": $sourceStem,
                    },
                  },
                  $source,
                  $raw,
                ]);
              }
              if (((((truth($verifiedMonth) && truth(get($contact, "verifiedMajorSeat"))) &&
                          truth((get($contact, "flowName") == "命宫"))) &&
                      truth(get($contact, "intrinsicWealthStar"))) &&
                  truth(invoke(<dynamic>["yearly", "minor"], "includes", <dynamic>[get($contact, "sourceScope")])))) {
                final temp43 = $contact;
                dynamic $branch = get(temp43, "branch");
                dynamic $natalName = get(temp43, "natalName");
                dynamic $yearlyName = get(temp43, "yearlyName");
                dynamic $star = get(temp43, "star");
                dynamic $kind = get(temp43, "kind");
                dynamic $sourceScope = get(temp43, "sourceScope");
                dynamic $sourceStem = get(temp43, "sourceStem");
                dynamic $atWealth = get(temp43, "atWealth");
                dynamic $atProperty = get(temp43, "atProperty");
                invoke($writer, "add", <dynamic>[
                  $verifiedMonth,
                  <String, dynamic>{
                    "scope": "monthly",
                    "factType": "yun_month_wealth_star_contact",
                    "subjectIds": $subjectIds,
                    "normalizedPayload": <String, dynamic>{
                      "profile": get($row, "profile"),
                      "tableVersion": get($row, "tableVersion"),
                      "branch": $branch,
                      "natalName": $natalName,
                      "yearlyName": $yearlyName,
                      "star": $star,
                      "kind": $kind,
                      "sourceScope": $sourceScope,
                      "sourceStem": $sourceStem,
                      "atWealth": $atWealth,
                      "atProperty": $atProperty,
                    },
                  },
                  $source,
                  $raw,
                ]);
              }
              if ((((((truth($verifiedMonth) && truth(get($contact, "verifiedMajorSeat"))) &&
                              truth(get($contact, "verifiedDiJieAtSeat"))) &&
                          truth((get($contact, "flowName") == "命宫"))) &&
                      truth((get($contact, "kind") == "忌"))) &&
                  (truth((get($contact, "sourceScope") == "yearly")) ||
                      truth((get($contact, "sourceScope") == "minor"))))) {
                final temp44 = $contact;
                dynamic $branch = get(temp44, "branch");
                dynamic $natalName = get(temp44, "natalName");
                dynamic $yearlyName = get(temp44, "yearlyName");
                dynamic $star = get(temp44, "star");
                dynamic $sourceScope = get(temp44, "sourceScope");
                dynamic $sourceStem = get(temp44, "sourceStem");
                dynamic $atWealth = get(temp44, "atWealth");
                dynamic $atProperty = get(temp44, "atProperty");
                invoke($writer, "add", <dynamic>[
                  $verifiedMonth,
                  <String, dynamic>{
                    "scope": "monthly",
                    "factType": "yun_month_di_jie_contact",
                    "subjectIds": $subjectIds,
                    "normalizedPayload": <String, dynamic>{
                      "profile": get($row, "profile"),
                      "tableVersion": get($row, "tableVersion"),
                      "branch": $branch,
                      "natalName": $natalName,
                      "yearlyName": $yearlyName,
                      "star": $star,
                      "sourceScope": $sourceScope,
                      "sourceStem": $sourceStem,
                      "atWealth": $atWealth,
                      "atProperty": $atProperty,
                    },
                  },
                  $source,
                  $raw,
                ]);
              }
              if (((!truth($nominalLeapBirth) && truth($monthlyFinanceSupport)) && truth($verifiedMonth))) {
                invoke($writer, "add", <dynamic>[
                  $verifiedMonth,
                  <String, dynamic>{
                    "scope": "monthly",
                    "factType": "yun_month_finance_support",
                    "subjectIds": $subjectIds,
                    "normalizedPayload": <String, dynamic>{
                      ...fields($normalizedPayload),
                      "monthlyFinanceSupport": $monthlyFinanceSupport,
                      "monthlyFinanceSupportCount": get($monthlyFinanceSupport, "length"),
                    },
                  },
                  $source,
                  $raw,
                ]);
              }
              if (((truth($verifiedMonth) && truth($monthlyPropertyContact)) &&
                  (!truth($nominalLeapBirth) ||
                      truth((get($monthlyPropertyContact, "propertyReading") == "upper-taboo"))))) {
                final temp45 = $contact;
                dynamic $branch = get(temp45, "branch");
                dynamic $natalName = get(temp45, "natalName");
                dynamic $yearlyName = get(temp45, "yearlyName");
                dynamic $monthlyName = get(temp45, "monthlyName");
                dynamic $star = get(temp45, "star");
                dynamic $kind = get(temp45, "kind");
                dynamic $sourceScope = get(temp45, "sourceScope");
                dynamic $sourceStem = get(temp45, "sourceStem");
                invoke($writer, "add", <dynamic>[
                  $verifiedMonth,
                  <String, dynamic>{
                    "scope": "monthly",
                    "factType": "yun_month_property_contact",
                    "subjectIds": $subjectIds,
                    "normalizedPayload": <String, dynamic>{
                      "profile": get($row, "profile"),
                      "branch": $branch,
                      "natalName": $natalName,
                      "yearlyName": $yearlyName,
                      "monthlyName": $monthlyName,
                      "star": $star,
                      "kind": $kind,
                      "sourceScope": $sourceScope,
                      "sourceStem": $sourceStem,
                      ...fields($monthlyPropertyContact),
                      ...fields(
                        both(
                          get($row, "birthMonthLayerProof"),
                          () => <String, dynamic>{"birthMonthLayerProof": get($row, "birthMonthLayerProof")},
                        ),
                      ),
                    },
                  },
                  $source,
                  $raw,
                ]);
              }
            }
          }
        }
      }
      dynamic $ling = callFn(v27_ziwei_ling_buildLingZiweiWindow, <dynamic>[
        get($time, "window"),
        get(get($time, "displayWindow"), "periodType"),
        $natal,
        invoke(
          invoke(get($candidate, "scopes"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $item = arg(argv, 0);
              return (get($item, "scope") == "decadal");
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $item = arg(argv, 0);
              return <String, dynamic>{
                "start": get($item, "start"),
                "end": get($item, "end"),
                "stem": get(get($item, "output"), "heavenlyStem"),
                "branch": get(get($item, "output"), "earthlyBranch"),
              };
            },
          ],
        ),
      ]);
      invoke(get($ling, "warnings"), "forEach", <dynamic>[
        (dynamic self, List argv) {
          dynamic $warning = arg(argv, 0);
          return invoke($profileWarnings, "add", <dynamic>[plus("令东来口径：", $warning)]);
        },
      ]);
      if (truth((get($ling, "status") != "ready"))) {
        ($incomplete = true);
      }
      for (final loop46 in valuesOf(get($ling, "rows"))) {
        dynamic $row = loop46;
        {
          dynamic $source = invoke($writer, "raw", <dynamic>[
            <String, dynamic>{"policy": v27_ziwei_ling_lingZiweiPolicy, "calculation": $row},
          ]);
          dynamic $common = <String, dynamic>{
            "profile": get($row, "profile"),
            "tableVersion": get($row, "tableVersion"),
            "ready": get($row, "ready"),
            "calendarReady": get($row, "calendarReady"),
            "sourceStem": get($row, "sourceStem"),
            "lifeBranch": get($row, "lifeBranch"),
            "lunarYear": get($row, "lunarYear"),
            "lunarMonth": get($row, "lunarMonth"),
            "lunarDay": get($row, "lunarDay"),
            "sourceDayAgreed": get($row, "sourceDayAgreed"),
          };
          dynamic $completeness = (truth(get($row, "ready")) ? "complete" : "partial");
          invoke($writer, "add", <dynamic>[
            $row,
            <String, dynamic>{
              "scope": get($row, "scope"),
              "factType": "ling_time_segment",
              "subjectIds": <dynamic>[$basis],
              "completeness": (truth(get($row, "monthJie")) ? "complete" : $completeness),
              "warnings": (truth(get($row, "reason")) ? <dynamic>[get($row, "reason")] : <dynamic>[]),
              "normalizedPayload": <String, dynamic>{
                ...fields($common),
                "boundary": get(v27_ziwei_ling_lingZiweiPolicy, "dayBoundary"),
                "monthPolicy": get(v27_ziwei_ling_lingZiweiPolicy, "monthBoundary"),
                "lifePalaceIndex": maybeGet(
                  invoke(get($row, "palaces"), "find", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $p = arg(argv, 0);
                      return (get($p, "flowName") == "命宫");
                    },
                  ]),
                  "palaceIndex",
                ),
                "lunarMonthIsLeap": get($row, "lunarMonthIsLeap"),
                "monthJie": get($row, "monthJie"),
                "samePalaceJieChangedStem": callFn(booleanFn, <dynamic>[get($row, "monthJie")]),
                "transformationCount": get(
                  invoke(get($row, "contacts"), "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $contact = arg(argv, 0);
                      return (get($contact, "sourceScope") == get($row, "scope"));
                    },
                  ]),
                  "length",
                ),
              },
            },
            $source,
            $raw,
          ]);
          for (final loop47 in valuesOf(get($row, "palaces"))) {
            dynamic $palace = loop47;
            {
              dynamic $areaBranches = <dynamic>[
                get($palace, "branch"),
                ...valuesOf(
                  invoke(
                    <dynamic>[4, 6, 8],
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $distance = arg(argv, 0);
                        return get(
                          "子丑寅卯辰巳午未申酉戌亥",
                          keyOf(
                            remainder(
                              plus(invoke("子丑寅卯辰巳午未申酉戌亥", "indexOf", <dynamic>[get($palace, "branch")]), $distance),
                              12,
                            ),
                          ),
                        );
                      },
                    ],
                  ),
                ),
              ];
              dynamic $contacts = invoke(get($row, "contacts"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $contact = arg(argv, 0);
                  return invoke(get($contact, "placements"), "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $p = arg(argv, 0);
                      return (get($p, "palaceIndex") == get($palace, "palaceIndex"));
                    },
                  ]);
                },
              ]);
              dynamic $surrounding = invoke(get($row, "palaces"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $p = arg(argv, 0);
                  return invoke($areaBranches, "includes", <dynamic>[get($p, "branch")]);
                },
              ]);
              dynamic $lifeConditions = (truth((get($palace, "flowName") == "命宫"))
                  ? get($row, "lifeConditions")
                  : absent);
              dynamic $verifiedLiteraryPair = both(
                both($lifeConditions, () => hasKey($lifeConditions, "yearLifeLiteraryPairVerified")),
                () => either(
                  either(
                    get($lifeConditions, "yearLifeLiteraryPairVerified"),
                    () => get($lifeConditions, "yearLifeExamStructureVerified"),
                  ),
                  () => get($lifeConditions, "yearLifeExamKeWithNoblesVerified"),
                ),
              );
              dynamic $verifiedRomancePair = both(
                $lifeConditions,
                () => either(
                  both(
                    hasKey($lifeConditions, "yearLifeRomancePairVerified"),
                    () => get($lifeConditions, "yearLifeRomancePairVerified"),
                  ),
                  () => both(
                    hasKey($lifeConditions, "decadeLifeTaiyinWenchangVerified"),
                    () => get($lifeConditions, "decadeLifeTaiyinWenchangVerified"),
                  ),
                ),
              );
              dynamic $verifiedDailyStudy = both(
                both(
                  both((get($row, "sourceDayAgreed") == true), () => $lifeConditions),
                  () => hasKey($lifeConditions, "dailyLearningVoidPairAtLife"),
                ),
                () => (get($lifeConditions, "dailyLearningVoidPairAtLife") == true),
              );
              invoke($writer, "add", <dynamic>[
                $row,
                <String, dynamic>{
                  "scope": get($row, "scope"),
                  "factType": "ling_palace_condition",
                  "subjectIds": <dynamic>[$basis, plus("palace:", get($palace, "palaceIndex"))],
                  "completeness":
                      (((truth($verifiedLiteraryPair) || truth($verifiedRomancePair)) || truth($verifiedDailyStudy))
                      ? "complete"
                      : $completeness),
                  "normalizedPayload": <String, dynamic>{
                    ...fields($common),
                    ...fields($palace),
                    ...fields($lifeConditions),
                    "localTransformations": invoke($contacts, "map", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $contact = arg(argv, 0);
                        return plus(
                          plus(plus(plus(get($contact, "sourceScope"), ":"), get($contact, "kind")), ":"),
                          get($contact, "star"),
                        );
                      },
                    ]),
                    "surroundingStarNames": <dynamic>[
                      ...valuesOf(
                        construct(setFn, <dynamic>[
                          invoke($surrounding, "flatMap", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $p = arg(argv, 0);
                              return get($p, "localStarNames");
                            },
                          ]),
                        ]),
                      ),
                    ],
                    "surroundingTransformationKinds": <dynamic>[
                      ...valuesOf(
                        construct(setFn, <dynamic>[
                          invoke(
                            invoke(get($row, "contacts"), "filter", <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $contact = arg(argv, 0);
                                return invoke(get($contact, "placements"), "some", <dynamic>[
                                  (dynamic self, List argv) {
                                    dynamic $p = arg(argv, 0);
                                    return invoke($areaBranches, "includes", <dynamic>[get($p, "branch")]);
                                  },
                                ]);
                              },
                            ]),
                            "map",
                            <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $contact = arg(argv, 0);
                                return get($contact, "kind");
                              },
                            ],
                          ),
                        ]),
                      ),
                    ],
                  },
                },
                $source,
                $raw,
              ]);
            }
          }
          for (final loop48 in valuesOf(get($row, "contacts"))) {
            dynamic $contact = loop48;
            {
              for (final loop49 in valuesOf(get($contact, "placements"))) {
                dynamic $palace = loop49;
                {
                  dynamic $subjectIds = <dynamic>[
                    $basis,
                    get($contact, "star"),
                    plus("palace:", get($palace, "palaceIndex")),
                  ];
                  final temp50 = $contact;
                  dynamic $star = get(temp50, "star");
                  dynamic $kind = get(temp50, "kind");
                  dynamic $sourceScope = get(temp50, "sourceScope");
                  dynamic $sourceStem = get(temp50, "sourceStem");
                  invoke($writer, "add", <dynamic>[
                    $row,
                    <String, dynamic>{
                      "scope": get($row, "scope"),
                      "factType": "ling_transformation_contact",
                      "subjectIds": $subjectIds,
                      "completeness": (truth(get($contact, "located")) ? $completeness : "partial"),
                      "normalizedPayload": <String, dynamic>{
                        ...fields($common),
                        ...fields($palace),
                        "star": $star,
                        "kind": $kind,
                        "sourceScope": $sourceScope,
                        "sourceStem": $sourceStem,
                        "located": get($contact, "located"),
                        "inLifeArea": invoke(get($row, "lifeAreaBranches"), "includes", <dynamic>[
                          get($palace, "branch"),
                        ]),
                      },
                    },
                    $source,
                    $raw,
                  ]);
                  if (truth(get($contact, "verifiedYearlyMajorRecipient"))) {
                    invoke($writer, "add", <dynamic>[
                      $row,
                      <String, dynamic>{
                        "scope": "yearly",
                        "factType": "ling_year_major_transformation",
                        "subjectIds": $subjectIds,
                        "normalizedPayload": <String, dynamic>{
                          "profile": get($row, "profile"),
                          "tableVersion": get($row, "tableVersion"),
                          "lifeBranch": get($row, "lifeBranch"),
                          "lunarYear": get($row, "lunarYear"),
                          "branch": get($palace, "branch"),
                          "flowName": get($palace, "flowName"),
                          "star": $star,
                          "kind": $kind,
                          "sourceScope": $sourceScope,
                          "sourceStem": $sourceStem,
                        },
                      },
                      $source,
                      $raw,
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
  if (truth((get($result, "status") == "failed"))) {
    return <String, dynamic>{
      "status": "failed",
      "nativeWindow": $nativeWindow,
      "warnings": <dynamic>["紫微候选计算失败"],
    };
  }
  dynamic $uncertain = either(
    (maybeGet(maybeGet($reference, "chart"), "timeKnown") != true),
    () => relation(get($candidates, "length"), ">", 1),
  );
  return <String, dynamic>{
    "status": ((truth($incomplete) || truth($uncertain)) ? "partial" : "completed"),
    "nativeWindow": $nativeWindow,
    "warnings": <dynamic>[
      ...valuesOf((truth($incomplete) ? <dynamic>["部分流限或来源计算口径不可用"] : <dynamic>[])),
      ...valuesOf($profileWarnings),
      ...valuesOf((truth($uncertain) ? <dynamic>["候选盘分别保留"] : <dynamic>[])),
    ],
  };
  return absent;
}
