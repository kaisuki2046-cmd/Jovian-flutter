// GENERATED from src/features/fortune/control/fortune-facts.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v22_fortune_facts_almanacFacts(dynamic self, List argv) {
  dynamic $writer = arg(argv, 0);
  dynamic $time = arg(argv, 1);
  if (truth((get(get($time, "displayWindow"), "periodType") != "day"))) {
    return <String, dynamic>{
      "status": "unavailable",
      "warnings": <dynamic>["通用黄历按天提供"],
    };
  }
  dynamic $partial = false;
  {
    dynamic $at = get(get($time, "window"), "start");
    for (; truth(relation($at, "<", get(get($time, "window"), "end")));) {
      dynamic $date = callFn(v16_almanac_buildAlmanacDay, <dynamic>[$at]);
      dynamic $end = invoke(mathClass, "min", <dynamic>[
        plus(invoke(dateFn, "parse", <dynamic>[plus(get($date, "date"), "T00:00:00+08:00")]), 86400000),
        get(get($time, "window"), "end"),
      ]);
      invoke($writer, "add", <dynamic>[
        <String, dynamic>{"start": $at, "end": $end},
        <String, dynamic>{
          "scope": "almanac",
          "factType": "general_almanac",
          "subjectIds": <dynamic>[get($date, "date")],
          "completeness": get($date, "completeness"),
          "normalizedPayload": $date,
        },
        invoke($writer, "raw", <dynamic>[$date]),
      ]);
      if (truth((get($date, "completeness") != "complete"))) {
        ($partial = true);
      }
      ($at = $end);
    }
  }
  return <String, dynamic>{"status": (truth($partial) ? "partial" : "completed"), "warnings": <dynamic>[]};
  return absent;
}

dynamic v22_fortune_facts_validateFortuneFacts(dynamic self, List argv) {
  dynamic $run = arg(argv, 0);
  dynamic $sources = construct(mapFn, <dynamic>[
    invoke(get($run, "rawFacts"), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $item = arg(argv, 0);
        return <dynamic>[get($item, "rawFactId"), get($item, "method")];
      },
    ]),
  ]);
  if (truth((get($sources, "size") != get(get($run, "rawFacts"), "length")))) {
    throw construct(errorFn, <dynamic>["Duplicate raw fact ID"]);
  }
  dynamic $facts = construct(setFn, <dynamic>[]);
  dynamic $groups = construct(mapFn, <dynamic>[]);
  for (final loop1 in valuesOf(get($run, "facts"))) {
    dynamic $item = loop1;
    {
      dynamic $start = invoke(dateFn, "parse", <dynamic>[get($item, "activeFrom")]);
      dynamic $end = invoke(dateFn, "parse", <dynamic>[get($item, "activeTo")]);
      if (((((((((((truth(invoke($facts, "has", <dynamic>[get($item, "factId")])) ||
                                              !((truth(
                                                        relation(
                                                          get(get(get($run, "time"), "window"), "start"),
                                                          "<=",
                                                          $start,
                                                        ),
                                                      ) &&
                                                      truth(relation($start, "<", $end))) &&
                                                  truth(
                                                    relation($end, "<=", get(get(get($run, "time"), "window"), "end")),
                                                  ))) ||
                                          !truth(get(get($item, "subjectIds"), "length"))) ||
                                      truth(
                                        (callFn(v19_fact_time_context_isoUtc, <dynamic>[$start]) !=
                                            get($item, "activeFrom")),
                                      )) ||
                                  truth(
                                    (callFn(v19_fact_time_context_isoUtc, <dynamic>[$end]) != get($item, "activeTo")),
                                  )) ||
                              !truth(get(get($item, "sourceFactIds"), "length"))) ||
                          truth(
                            invoke(get($item, "sourceFactIds"), "some", <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $id = arg(argv, 0);
                                return (invoke($sources, "get", <dynamic>[$id]) != get($item, "method"));
                              },
                            ]),
                          )) ||
                      !truth(get($item, "sourceEngine"))) ||
                  !truth(get($item, "engineVersion"))) ||
              !truth(get($item, "rulesetVersion"))) ||
          !truth(get($item, "timeZone")))) {
        throw construct(errorFn, <dynamic>["Invalid fortune fact"]);
      }
      if (truth((get($item, "exactInstant") != absent))) {
        dynamic $exact = invoke(dateFn, "parse", <dynamic>[get($item, "exactInstant")]);
        if ((!(truth(relation($start, "<=", $exact)) && truth(relation($exact, "<", $end))) ||
            truth((callFn(v19_fact_time_context_isoUtc, <dynamic>[$exact]) != get($item, "exactInstant"))))) {
          throw construct(errorFn, <dynamic>["Fortune event outside fact interval"]);
        }
      }
      if (truth(get($item, "parentSignalId"))) {
        dynamic $subjectIds = invoke(jsonClass, "stringify", <dynamic>[get($item, "subjectIds")]);
        dynamic $parent = invoke($groups, "get", <dynamic>[get($item, "parentSignalId")]);
        if ((truth($parent) &&
            (truth((get($parent, "method") != get($item, "method"))) ||
                truth((get($parent, "subjectIds") != $subjectIds))))) {
          throw construct(errorFn, <dynamic>["Fortune signal combines distinct subjects"]);
        }
        invoke($groups, "set", <dynamic>[
          get($item, "parentSignalId"),
          <String, dynamic>{"method": get($item, "method"), "subjectIds": $subjectIds},
        ]);
      }
      invoke($facts, "add", <dynamic>[get($item, "factId")]);
    }
  }
  return absent;
}

dynamic v22_fortune_facts_calculateFortuneFacts(dynamic self, List argv) {
  dynamic $input = arg(argv, 0);
  dynamic $time = arg(argv, 1);
  dynamic $runId = arg(argv, 2);
  dynamic $reference = arg(argv, 3);
  dynamic $returnLocation = arg(argv, 4);
  dynamic $results = <String, dynamic>{
    "bazi": v111_bazi_baziFacts,
    "ziwei": v112_ziwei_ziweiFacts,
    "western": v115_western_westernFacts,
    "almanac": v22_fortune_facts_almanacFacts,
  };
  dynamic $methods = <String, dynamic>{};
  dynamic $facts = <dynamic>[];
  dynamic $rawFacts = <dynamic>[];
  for (final loop2 in valuesOf(invoke(objectClass, "keys", <dynamic>[$results]))) {
    dynamic $method = loop2;
    {
      if (!truth(
        callFn(v117_fortune_facts_isFortuneMethodEnabled, <dynamic>[
          get(get($time, "displayWindow"), "periodType"),
          $method,
        ]),
      )) {
        put($methods, keyOf($method), <String, dynamic>{"status": "not_supported", "warnings": <dynamic>[]});
        continue;
      }
      dynamic $writer = callFn(v23_context_createWriter, <dynamic>[$method, $input, $reference, $runId]);
      try {
        put(
          $methods,
          keyOf($method),
          invoke($results, keyOf($method), <dynamic>[$writer, $time, $reference, $returnLocation]),
        );
        callFn(v22_fortune_facts_validateFortuneFacts, <dynamic>[
          <String, dynamic>{"time": $time, "facts": get($writer, "facts"), "rawFacts": get($writer, "rawFacts")},
        ]);
        invoke($facts, "push", <dynamic>[...valuesOf(get($writer, "facts"))]);
        invoke($rawFacts, "push", <dynamic>[...valuesOf(get($writer, "rawFacts"))]);
      } catch (caughtError, caughtStack) {
        traceFailure(caughtError, caughtStack);
        {
          put($methods, keyOf($method), <String, dynamic>{
            "status": "failed",
            "warnings": <dynamic>["术数计算或事实校验失败"],
          });
        }
      }
    }
  }
  return <String, dynamic>{
    "version": v23_context_factLayerVersion,
    "calculationRunId": $runId,
    "time": $time,
    "methods": $methods,
    "facts": $facts,
    "rawFacts": $rawFacts,
    "factGroups": invoke(objectClass, "fromEntries", <dynamic>[
      invoke(invoke(objectClass, "keys", <dynamic>[$results]), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $method = arg(argv, 0);
          return <dynamic>[
            $method,
            <String, dynamic>{
              "factIds": invoke(
                invoke($facts, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $fact = arg(argv, 0);
                    return (get($fact, "method") == $method);
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $fact = arg(argv, 0);
                    return get($fact, "factId");
                  },
                ],
              ),
              "rawFactIds": invoke(
                invoke($rawFacts, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $fact = arg(argv, 0);
                    return (get($fact, "method") == $method);
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $fact = arg(argv, 0);
                    return get($fact, "rawFactId");
                  },
                ],
              ),
            },
          ];
        },
      ]),
    ]),
    "natalChartSnapshotId": maybeGet($reference, "snapshotId"),
    "profileId": maybeGet($reference, "profileId"),
    "birthProfileVersion": maybeGet($reference, "profileVersion"),
    "archivedAt": maybeGet($reference, "createdAt"),
    "engines": v23_context_factPolicies,
  };
  return absent;
}
