// GENERATED from src/features/fortune/control/ziwei-flows.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v25_ziwei_flows_engineVersion = "2.6.5";
dynamic v25_ziwei_flows_natalRules = "standard-new-year-leap-split-late-zi-current-v1";
dynamic v25_ziwei_flows_version = "fortune-ziwei-flow-v1";
dynamic v25_ziwei_flows_dayMs = 86400000;
dynamic v25_ziwei_flows_beijingOffset = (8 * 3600000);
dynamic v25_ziwei_flows_scopes = <String, dynamic>{
  "day": "daily",
  "week": "daily",
  "month": "monthly",
  "year": "yearly",
};
dynamic v25_ziwei_flows_config = <String, dynamic>{
  "language": "zh-CN",
  "yearDivide": "normal",
  "horoscopeDivide": "normal",
  "ageDivide": "normal",
  "dayDivide": "current",
  "algorithm": "default",
  "mutagens": <String, dynamic>{},
  "brightness": <String, dynamic>{},
};
dynamic v25_ziwei_flows_ziweiFlowConfig = <String, dynamic>{...fields(v25_ziwei_flows_config), "fixLeap": true};
dynamic v25_ziwei_flows_Astrolabe = (truth((kindOf(ziweiConstructor()) == "function"))
    ? ziweiConstructor()
    : get(ziweiConstructor(), "default"));
dynamic v25_ziwei_flows_restoreAstrolabe(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  return construct(v25_ziwei_flows_Astrolabe, <dynamic>[
    <String, dynamic>{
      ...fields($natal),
      "palaces": invoke(get($natal, "palaces"), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $palace = arg(argv, 0);
          return <String, dynamic>{
            ...fields($palace),
            "minorStars": invoke(get($palace, "minorStars"), "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $star = arg(argv, 0);
                return <String, dynamic>{
                  ...fields($star),
                  "brightness": (truth((get($star, "brightness") == "闲")) ? "" : get($star, "brightness")),
                };
              },
            ]),
          };
        },
      ]),
    },
  ]);
  return absent;
}

dynamic v25_ziwei_flows_isCompatible(dynamic self, List argv) {
  dynamic $chart = arg(argv, 0);
  return both(
    both((get($chart, "engineName") == "iztro"), () => (get($chart, "engineVersion") == v25_ziwei_flows_engineVersion)),
    () => (get($chart, "rulesetVersion") == v25_ziwei_flows_natalRules),
  );
  return absent;
}

dynamic v25_ziwei_flows_runZiwei(dynamic self, List argv) {
  dynamic $calculate = arg(argv, 0);
  return callFn(ziweiConfig(), <dynamic>[
    v25_ziwei_flows_config,
    (dynamic self, List argv) {
      return callFn(withLanguage, <dynamic>[get(v25_ziwei_flows_config, "language"), $calculate]);
    },
  ]);
  return absent;
}

dynamic v25_ziwei_flows_plainStars(dynamic self, List argv) {
  dynamic $stars = arg(argv, 0);
  return maybeInvoke($stars, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $items = arg(argv, 0);
      return invoke($items, "map", <dynamic>[
        (dynamic self, List argv) {
          final temp1 = arg(argv, 0);
          dynamic $name = get(temp1, "name");
          dynamic $type = get(temp1, "type");
          dynamic $scope = get(temp1, "scope");
          dynamic $brightness = get(temp1, "brightness");
          dynamic $mutagen = get(temp1, "mutagen");
          return <String, dynamic>{
            "name": $name,
            "type": $type,
            "scope": $scope,
            "brightness": $brightness,
            "mutagen": $mutagen,
          };
        },
      ]);
    },
  ]);
  return absent;
}

dynamic v25_ziwei_flows_fullScope(dynamic self, List argv) {
  dynamic $scope = arg(argv, 0);
  dynamic $natal = arg(argv, 1);
  dynamic $transformations = invoke(get($scope, "mutagen"), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $star = arg(argv, 0);
      dynamic $index = arg(argv, 1);
      return <String, dynamic>{
        "kind": get(<dynamic>["禄", "权", "科", "忌"], keyOf($index)),
        "star": $star,
        "natalPalaceIndices": invoke(
          invoke(get($natal, "palaces"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $palace = arg(argv, 0);
              return either(
                invoke(get($palace, "majorStars"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $item = arg(argv, 0);
                    return (get($item, "name") == $star);
                  },
                ]),
                () => invoke(get($palace, "minorStars"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $item = arg(argv, 0);
                    return (get($item, "name") == $star);
                  },
                ]),
              );
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $palace = arg(argv, 0);
              return get($palace, "index");
            },
          ],
        ),
      };
    },
  ]);
  dynamic $stars = callFn(v25_ziwei_flows_plainStars, <dynamic>[get($scope, "stars")]);
  return <String, dynamic>{
    ...fields($scope),
    "stars": $stars,
    "transformations": $transformations,
    "palaces": invoke(get($natal, "palaces"), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $palace = arg(argv, 0);
        return <String, dynamic>{
          "index": get($palace, "index"),
          "natalName": get($palace, "name"),
          "flowName": get(get($scope, "palaceNames"), keyOf(get($palace, "index"))),
          "stem": get($palace, "heavenlyStem"),
          "branch": get($palace, "earthlyBranch"),
          "natalStarIds": invoke(
            <dynamic>[
              ...valuesOf(get($palace, "majorStars")),
              ...valuesOf(get($palace, "minorStars")),
              ...valuesOf(get($palace, "adjectiveStars")),
            ],
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $star = arg(argv, 0);
                return get($star, "name");
              },
            ],
          ),
          "natalStars": invoke(
            <dynamic>[
              ...valuesOf(get($palace, "majorStars")),
              ...valuesOf(get($palace, "minorStars")),
              ...valuesOf(get($palace, "adjectiveStars")),
            ],
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                final temp2 = arg(argv, 0);
                dynamic $name = get(temp2, "name");
                dynamic $type = get(temp2, "type");
                dynamic $brightness = get(temp2, "brightness");
                dynamic $mutagen = get(temp2, "mutagen");
                return <String, dynamic>{"name": $name, "type": $type, "brightness": $brightness, "mutagen": $mutagen};
              },
            ],
          ),
          "movingStarIds": maybeInvoke(maybeGet($stars, keyOf(get($palace, "index"))), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $star = arg(argv, 0);
              return get($star, "name");
            },
          ]),
          "yearlySuiqianStar": (truth(hasKey($scope, "yearlyDecStar"))
              ? get(get(get($scope, "yearlyDecStar"), "suiqian12"), keyOf(get($palace, "index")))
              : absent),
          "yearlyJiangqianStar": (truth(hasKey($scope, "yearlyDecStar"))
              ? get(get(get($scope, "yearlyDecStar"), "jiangqian12"), keyOf(get($palace, "index")))
              : absent),
          "oppositeIndex": remainder(plus(get($palace, "index"), 6), 12),
          "triadIndices": <dynamic>[
            remainder(plus(get($palace, "index"), 4), 12),
            remainder(plus(get($palace, "index"), 8), 12),
          ],
        };
      },
    ]),
  };
  return absent;
}

dynamic v25_ziwei_flows_buildZiweiFactWindow(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $period = arg(argv, 1);
  dynamic $snapshot = arg(argv, 2);
  dynamic $chart = maybeGet($snapshot, "ziwei");
  if (!(((truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "start")])) &&
              truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "end")]))) &&
          truth(relation(get($window, "end"), ">", get($window, "start")))) &&
      truth(relation((get($window, "end") - get($window, "start")), "<=", (368 * v25_ziwei_flows_dayMs))))) {
    throw construct(errorFn, <dynamic>["Invalid Ziwei fact window"]);
  }
  dynamic $firstDay =
      ((invoke(mathClass, "floor", <dynamic>[
            (plus(get($window, "start"), v25_ziwei_flows_beijingOffset) / v25_ziwei_flows_dayMs),
          ]) *
          v25_ziwei_flows_dayMs) -
      v25_ziwei_flows_beijingOffset);
  dynamic $segments = <String, dynamic>{
    "decadal": <dynamic>[],
    "minor": <dynamic>[],
    "yearly": <dynamic>[],
    "monthly": <dynamic>[],
    "daily": <dynamic>[],
  };
  dynamic $lastYear = absent;
  dynamic $lastMonth = "";
  dynamic $take = (dynamic self, List argv) {
    dynamic $scope = arg(argv, 0);
    dynamic $item = arg(argv, 1);
    dynamic $changed = arg(argv, 2);
    dynamic $previous = invoke(get($segments, keyOf($scope)), "at", <dynamic>[(-1)]);
    if ((truth($changed) || !truth($previous))) {
      invoke(get($segments, keyOf($scope)), "push", <dynamic>[$item]);
    } else {
      put($previous, "end", get($item, "end"));
    }
    return absent;
  };
  {
    dynamic $day = $firstDay;
    for (; truth(relation($day, "<", get($window, "end"))); ($day = plus($day, v25_ziwei_flows_dayMs))) {
      dynamic $lunar = callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[plus($day, (12 * 3600000))]);
      dynamic $lunarYear = invoke($lunar, "getYear", <dynamic>[]);
      dynamic $month = invoke($lunar, "getMonth", <dynamic>[]);
      dynamic $lunarDay = invoke($lunar, "getDay", <dynamic>[]);
      dynamic $date = invoke(
        invoke(construct(dateFn, <dynamic>[plus($day, v25_ziwei_flows_beijingOffset)]), "toISOString", <dynamic>[]),
        "slice",
        <dynamic>[0, 10],
      );
      dynamic $item = <String, dynamic>{
        "start": invoke(mathClass, "max", <dynamic>[$day, get($window, "start")]),
        "end": invoke(mathClass, "min", <dynamic>[plus($day, v25_ziwei_flows_dayMs), get($window, "end")]),
        "date": $date,
        "lunarYear": $lunarYear,
        "lunarMonth": invoke(mathClass, "abs", <dynamic>[$month]),
        "lunarDay": $lunarDay,
        "leap": relation($month, "<", 0),
        "boundary": "北京午夜",
      };
      dynamic $monthKey = plus(
        plus(plus(plus($lunarYear, ":"), $month), ":"),
        both(relation($month, "<", 0), () => relation($lunarDay, ">", 15)),
      );
      callFn($take, <dynamic>[
        "yearly",
        <String, dynamic>{...fields($item), "boundary": (truth(($lastYear == absent)) ? "展示窗口起点" : "农历新年")},
        ($lastYear != $lunarYear),
      ]);
      if (truth(($period != "year"))) {
        callFn($take, <dynamic>[
          "monthly",
          <String, dynamic>{
            ...fields($item),
            "boundary": (!truth($lastMonth)
                ? "展示窗口起点"
                : ((truth(relation($month, "<", 0)) && truth(($lunarDay == 16))) ? "闰月第十六日" : "农历月初")),
          },
          ($lastMonth != $monthKey),
        ]);
      }
      if ((truth(($period == "week")) || truth(($period == "day")))) {
        callFn($take, <dynamic>["daily", $item, true]);
      }
      ($lastYear = $lunarYear);
      ($lastMonth = $monthKey);
    }
  }
  dynamic $calendar = <String, dynamic>{
    "engineVersion": v25_ziwei_flows_engineVersion,
    "natalRules": v25_ziwei_flows_natalRules,
    "config": v25_ziwei_flows_ziweiFlowConfig,
    "segments": $segments,
  };
  if (!truth(maybeGet(maybeGet($chart, "rawResult"), "length"))) {
    return <String, dynamic>{"status": "missing", ...fields($calendar)};
  }
  if (!truth(callFn(v25_ziwei_flows_isCompatible, <dynamic>[$chart]))) {
    return <String, dynamic>{"status": "unsupported", ...fields($calendar)};
  }
  dynamic $candidates = callFn(v25_ziwei_flows_runZiwei, <dynamic>[
    (dynamic self, List argv) {
      return invoke(get($chart, "rawResult"), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $natal = arg(argv, 0);
          dynamic $candidateId = arg(argv, 1);
          try {
            dynamic $astrolabe = callFn(v25_ziwei_flows_restoreAstrolabe, <dynamic>[$natal]);
            dynamic $monthLists = construct(mapFn, <dynamic>[]);
            dynamic $scopes = invoke(invoke(objectClass, "keys", <dynamic>[$segments]), "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $scope = arg(argv, 0);
                dynamic $periods = ((truth(($scope == "decadal")) || truth(($scope == "minor")))
                    ? get($segments, "yearly")
                    : get($segments, keyOf($scope)));
                dynamic $output = invoke($periods, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $item = arg(argv, 0);
                    dynamic $horoscope = invoke($astrolabe, "horoscope", <dynamic>[get($item, "date"), 6]);
                    dynamic $output = callFn(v25_ziwei_flows_fullScope, <dynamic>[
                      (truth(($scope == "minor")) ? get($horoscope, "age") : get($horoscope, keyOf($scope))),
                      $natal,
                    ]);
                    dynamic $month = absent;
                    if (truth(($scope == "monthly"))) {
                      dynamic $list = fallback(
                        invoke($monthLists, "get", <dynamic>[get($item, "lunarYear")]),
                        () => invoke($astrolabe, "monthlyList", <dynamic>[get($item, "lunarYear"), true]),
                      );
                      invoke($monthLists, "set", <dynamic>[get($item, "lunarYear"), $list]);
                      ($month = invoke($list, "find", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $entry = arg(argv, 0);
                          return both(
                            both(
                              both(
                                (get($entry, "month") == get($item, "lunarMonth")),
                                () => (get($entry, "isLeapMonth") == get($item, "leap")),
                              ),
                              () => relation(get(get($entry, "dayRange"), keyOf(0)), "<=", get($item, "lunarDay")),
                            ),
                            () => relation(get($item, "lunarDay"), "<=", get(get($entry, "dayRange"), keyOf(1))),
                          );
                        },
                      ]));
                    }
                    return <String, dynamic>{
                      ...fields($item),
                      "scope": $scope,
                      "output": $output,
                      "age": get(get($horoscope, "age"), "nominalAge"),
                      "monthPart": maybeGet($month, "part"),
                      "dayRange": maybeGet($month, "dayRange"),
                    };
                    return absent;
                  },
                ]);
                if (truth(($scope != "decadal"))) {
                  return $output;
                }
                dynamic $decadal = <dynamic>[];
                for (final loop3 in valuesOf($output)) {
                  dynamic $item = loop3;
                  {
                    dynamic $last = invoke($decadal, "at", <dynamic>[(-1)]);
                    dynamic $previous = maybeGet($last, "output");
                    if (((((truth($last) &&
                                    truth((maybeGet($previous, "index") == get(get($item, "output"), "index")))) &&
                                truth((get($previous, "name") == get(get($item, "output"), "name")))) &&
                            truth((get($previous, "heavenlyStem") == get(get($item, "output"), "heavenlyStem")))) &&
                        truth((get($previous, "earthlyBranch") == get(get($item, "output"), "earthlyBranch"))))) {
                      put($last, "end", get($item, "end"));
                    } else {
                      invoke($decadal, "push", <dynamic>[$item]);
                    }
                  }
                }
                return $decadal;
                return absent;
              },
            ]);
            dynamic $natalTransformations = invoke(get($natal, "palaces"), "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $palace = arg(argv, 0);
                return invoke(
                  invoke(
                    <dynamic>[...valuesOf(get($palace, "majorStars")), ...valuesOf(get($palace, "minorStars"))],
                    "filter",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $star = arg(argv, 0);
                        return get($star, "mutagen");
                      },
                    ],
                  ),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $star = arg(argv, 0);
                      return <String, dynamic>{
                        "star": get($star, "name"),
                        "kind": get($star, "mutagen"),
                        "palaceIndex": get($palace, "index"),
                        "palaceName": get($palace, "name"),
                        "palaceStem": get($palace, "heavenlyStem"),
                      };
                    },
                  ],
                );
              },
            ]);
            return <String, dynamic>{
              "status": "ready",
              "candidateId": $candidateId,
              "scopes": $scopes,
              "natalTransformations": $natalTransformations,
            };
          } catch (caughtError, caughtStack) {
            traceFailure(caughtError, caughtStack);
            {
              return <String, dynamic>{"status": "failed", "candidateId": $candidateId};
            }
          }
          return absent;
        },
      ]);
    },
  ]);
  return <String, dynamic>{
    "status":
        (truth(
          invoke($candidates, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $item = arg(argv, 0);
              return (get($item, "status") == "ready");
            },
          ]),
        )
        ? "ready"
        : "failed"),
    ...fields($calendar),
    "candidates": $candidates,
  };
  return absent;
}

dynamic v25_ziwei_flows_readZiweiCalculation(dynamic self, List argv) {
  dynamic $at = arg(argv, 0);
  dynamic $snapshot = arg(argv, 1);
  dynamic $chart = maybeGet($snapshot, "ziwei");
  if (!truth(maybeGet(maybeGet($chart, "rawResult"), "length"))) {
    return <String, dynamic>{"status": "missing"};
  }
  if (!truth(callFn(v25_ziwei_flows_isCompatible, <dynamic>[$chart]))) {
    return <String, dynamic>{"status": "unsupported"};
  }
  dynamic $local = construct(dateFn, <dynamic>[plus($at, v25_ziwei_flows_beijingOffset)]);
  dynamic $date = invoke(invoke($local, "toISOString", <dynamic>[]), "slice", <dynamic>[0, 10]);
  dynamic $timeIndex = invoke(mathClass, "floor", <dynamic>[(plus(invoke($local, "getUTCHours", <dynamic>[]), 1) / 2)]);
  dynamic $candidates = callFn(v25_ziwei_flows_runZiwei, <dynamic>[
    (dynamic self, List argv) {
      return invoke(get($chart, "rawResult"), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $natal = arg(argv, 0);
          dynamic $candidateId = arg(argv, 1);
          try {
            dynamic $astrolabe = callFn(v25_ziwei_flows_restoreAstrolabe, <dynamic>[$natal]);
            dynamic $horoscope = invoke($astrolabe, "horoscope", <dynamic>[$date, $timeIndex]);
            dynamic $lunarYear =
                (plus(
                  get(get(get($natal, "rawDates"), "lunarDate"), "lunarYear"),
                  get(get($horoscope, "age"), "nominalAge"),
                ) -
                1);
            dynamic $scopes = <String, dynamic>{
              "decadal": callFn(v25_ziwei_flows_fullScope, <dynamic>[get($horoscope, "decadal"), $natal]),
              "age": callFn(v25_ziwei_flows_fullScope, <dynamic>[get($horoscope, "age"), $natal]),
              "yearly": callFn(v25_ziwei_flows_fullScope, <dynamic>[get($horoscope, "yearly"), $natal]),
              "monthly": callFn(v25_ziwei_flows_fullScope, <dynamic>[get($horoscope, "monthly"), $natal]),
              "daily": callFn(v25_ziwei_flows_fullScope, <dynamic>[get($horoscope, "daily"), $natal]),
              "hourly": callFn(v25_ziwei_flows_fullScope, <dynamic>[get($horoscope, "hourly"), $natal]),
            };
            return <String, dynamic>{
              "status": "ready",
              "candidateId": $candidateId,
              "natal": $natal,
              "solarDate": get($horoscope, "solarDate"),
              "lunarDate": get($horoscope, "lunarDate"),
              "lunarYear": $lunarYear,
              "scopes": $scopes,
              "decades": invoke(invoke($astrolabe, "decadalList", <dynamic>[]), "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $item = arg(argv, 0);
                  return <String, dynamic>{
                    ...fields($item),
                    "stars": callFn(v25_ziwei_flows_plainStars, <dynamic>[get($item, "stars")]),
                  };
                },
              ]),
              "yearMonths": invoke(invoke($astrolabe, "monthlyList", <dynamic>[$lunarYear]), "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $item = arg(argv, 0);
                  return <String, dynamic>{
                    ...fields($item),
                    "stars": callFn(v25_ziwei_flows_plainStars, <dynamic>[get($item, "stars")]),
                  };
                },
              ]),
            };
          } catch (caughtError, caughtStack) {
            traceFailure(caughtError, caughtStack);
            {
              return <String, dynamic>{"status": "failed", "candidateId": $candidateId, "natal": $natal};
            }
          }
          return absent;
        },
      ]);
    },
  ]);
  return <String, dynamic>{
    "status":
        (truth(
          invoke($candidates, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $candidate = arg(argv, 0);
              return (get($candidate, "status") == "ready");
            },
          ]),
        )
        ? "ready"
        : "failed"),
    "version": "fortune-ziwei-engine-output-v1",
    "engineVersion": v25_ziwei_flows_engineVersion,
    "natalRules": v25_ziwei_flows_natalRules,
    "at": $at,
    "date": $date,
    "timeIndex": $timeIndex,
    "timeKnown": maybeGet($snapshot, "timeKnown"),
    "candidates": $candidates,
  };
  return absent;
}

dynamic v25_ziwei_flows_readScope(dynamic self, List argv) {
  dynamic $scope = arg(argv, 0);
  dynamic $palaces = arg(argv, 1);
  dynamic $palace = invoke($palaces, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $item = arg(argv, 0);
      return (get($item, "index") == get($scope, "index"));
    },
  ]);
  if (!truth($palace)) {
    return null;
  }
  return <String, dynamic>{
    "name": get($scope, "name"),
    "palace": get($palace, "name"),
    "pillar": plus(get($scope, "heavenlyStem"), get($scope, "earthlyBranch")),
    "transformations": <dynamic>[...valuesOf(get($scope, "mutagen"))],
  };
  return absent;
}

dynamic v25_ziwei_flows_buildZiweiFlows(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $period = arg(argv, 1);
  dynamic $snapshot = arg(argv, 2);
  dynamic $chart = maybeGet($snapshot, "ziwei");
  if (!truth(maybeGet(maybeGet($chart, "rawResult"), "length"))) {
    return <String, dynamic>{"status": "missing"};
  }
  if (!truth(callFn(v25_ziwei_flows_isCompatible, <dynamic>[$chart]))) {
    return <String, dynamic>{"status": "unsupported"};
  }
  if ((!truth(maybeGet($snapshot, "timeKnown")) || truth((get(get($chart, "rawResult"), "length") != 1)))) {
    return <String, dynamic>{"status": "uncertain"};
  }
  try {
    if ((((!truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "start")])) ||
                !truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "end")]))) ||
            !truth(relation(get($window, "end"), ">", get($window, "start")))) ||
        truth(relation((get($window, "end") - get($window, "start")), ">", (368 * v25_ziwei_flows_dayMs))))) {
      throw construct(errorFn, <dynamic>["Invalid Ziwei window"]);
    }
    dynamic $natal = get(get($chart, "rawResult"), keyOf(0));
    dynamic $scale = get(v25_ziwei_flows_scopes, keyOf($period));
    dynamic $intervals = <dynamic>[];
    dynamic $astrolabe = callFn(v25_ziwei_flows_restoreAstrolabe, <dynamic>[$natal]);
    callFn(v25_ziwei_flows_runZiwei, <dynamic>[
      (dynamic self, List argv) {
        dynamic $firstDay =
            ((invoke(mathClass, "floor", <dynamic>[
                  (plus(get($window, "start"), v25_ziwei_flows_beijingOffset) / v25_ziwei_flows_dayMs),
                ]) *
                v25_ziwei_flows_dayMs) -
            v25_ziwei_flows_beijingOffset);
        dynamic $lastDay = plus(
          $firstDay,
          (invoke(mathClass, "floor", <dynamic>[(((get($window, "end") - 1) - $firstDay) / v25_ziwei_flows_dayMs)]) *
              v25_ziwei_flows_dayMs),
        );
        dynamic $read(dynamic self, List argv) {
          dynamic $day = arg(argv, 0);
          dynamic $date = invoke(
            invoke(construct(dateFn, <dynamic>[plus($day, v25_ziwei_flows_beijingOffset)]), "toISOString", <dynamic>[]),
            "slice",
            <dynamic>[0, 10],
          );
          dynamic $horoscope = invoke($astrolabe, "horoscope", <dynamic>[$date, 6]);
          dynamic $flow = callFn(v25_ziwei_flows_readScope, <dynamic>[
            get($horoscope, keyOf($scale)),
            get($natal, "palaces"),
          ]);
          if (!truth($flow)) {
            throw construct(errorFn, <dynamic>["Missing Ziwei flow palace"]);
          }
          dynamic $decadal = callFn(v25_ziwei_flows_readScope, <dynamic>[
            get($horoscope, "decadal"),
            get($natal, "palaces"),
          ]);
          return <String, dynamic>{
            "flow": $flow,
            "decadal": $decadal,
            "signature": invoke(jsonClass, "stringify", <dynamic>[
              <dynamic>[$flow, $decadal],
            ]),
          };
          return absent;
        }

        dynamic $previousSignature = "";
        {
          dynamic $day = $firstDay;
          for (; truth(relation($day, "<=", $lastDay));) {
            final temp4 = callFn($read, <dynamic>[$day]);
            dynamic $flow = get(temp4, "flow");
            dynamic $decadal = get(temp4, "decadal");
            dynamic $signature = get(temp4, "signature");
            dynamic $next = plus($day, v25_ziwei_flows_dayMs);
            if ((truth(($scale == "yearly")) && truth(relation($day, "<", $lastDay)))) {
              dynamic $low = $day;
              dynamic $high = invoke(mathClass, "min", <dynamic>[plus($day, (28 * v25_ziwei_flows_dayMs)), $lastDay]);
              if (truth((get(callFn($read, <dynamic>[$high]), "signature") == $signature))) {
                ($next = plus($high, v25_ziwei_flows_dayMs));
              } else {
                while (truth(relation(($high - $low), ">", v25_ziwei_flows_dayMs))) {
                  dynamic $middle = plus(
                    $low,
                    (invoke(mathClass, "floor", <dynamic>[(($high - $low) / (2 * v25_ziwei_flows_dayMs))]) *
                        v25_ziwei_flows_dayMs),
                  );
                  if (truth((get(callFn($read, <dynamic>[$middle]), "signature") == $signature))) {
                    ($low = $middle);
                  } else {
                    ($high = $middle);
                  }
                }
                ($next = $high);
              }
            }
            dynamic $start = invoke(mathClass, "max", <dynamic>[$day, get($window, "start")]);
            dynamic $end = invoke(mathClass, "min", <dynamic>[$next, get($window, "end")]);
            dynamic $previous = invoke($intervals, "at", <dynamic>[(-1)]);
            if ((truth($previous) && truth(($signature == $previousSignature)))) {
              put($previous, "end", $end);
            } else {
              invoke($intervals, "push", <dynamic>[
                <String, dynamic>{
                  "id": ["ziwei:", textOf($scale), ":", textOf($start), ""].join(),
                  "start": $start,
                  "end": $end,
                  "flow": $flow,
                  "decadal": $decadal,
                },
              ]);
              ($previousSignature = $signature);
            }
            ($day = $next);
          }
        }
        return absent;
      },
    ]);
    return <String, dynamic>{
      "status": "ready",
      "version": v25_ziwei_flows_version,
      "engineVersion": v25_ziwei_flows_engineVersion,
      "scale": $scale,
      "intervals": $intervals,
    };
  } catch (caughtError, caughtStack) {
    traceFailure(caughtError, caughtStack);
    {
      return <String, dynamic>{"status": "failed"};
    }
  }
  return absent;
}
