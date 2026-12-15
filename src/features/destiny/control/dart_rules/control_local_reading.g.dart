// GENERATED from src/features/destiny/control/local-reading.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v8_local_reading_stable(dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  return ((truth(get($values, "length")) &&
          truth(
            invoke($values, "every", <dynamic>[
              (dynamic self, List argv) {
                dynamic $value = arg(argv, 0);
                return ($value == get($values, keyOf(0)));
              },
            ]),
          ))
      ? get($values, keyOf(0))
      : "随时刻变化");
  return absent;
}

dynamic v8_local_reading_formatHiddenStems(dynamic self, List argv) {
  dynamic $hiddenStems = arg(argv, 0);
  return invoke(
    invoke($hiddenStems, "map", <dynamic>[
      (dynamic self, List argv) {
        final temp1 = arg(argv, 0);
        dynamic $stem = get(temp1, "stem");
        dynamic $tenGod = get(temp1, "tenGod");
        return plus(plus($stem, " "), $tenGod);
      },
    ]),
    "join",
    <dynamic>["、"],
  );
  return absent;
}

dynamic v8_local_reading_formatBaZiDetails(dynamic self, List argv) {
  dynamic $heavenlyStem = arg(argv, 0);
  dynamic $hiddenStems = arg(argv, 1);
  dynamic $shenSha = arg(argv, 2);
  return <dynamic>[
    plus("天干十神 ", $heavenlyStem),
    plus("藏干十神 ", $hiddenStems),
    plus("神煞 ", either($shenSha, () => "无命中")),
  ];
  return absent;
}

dynamic v8_local_reading_restoreArchivedBaZiRows(dynamic self, List argv) {
  dynamic $rows = arg(argv, 0);
  dynamic $values = invoke($rows, "map", <dynamic>[
    (dynamic self, List argv) {
      final temp2 = arg(argv, 0);
      dynamic $label = get(temp2, "label");
      dynamic $value = get(temp2, "value");
      final temp3 = valuesOf(
        invoke(invoke($value, "split", <dynamic>["\n"]), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $line = arg(argv, 0);
            return invoke($line, "trim", <dynamic>[]);
          },
        ]),
      ).toList();
      dynamic $ganZhi = arg(temp3, 0);
      dynamic $savedDetails = temp3.skip(1).toList();
      return <String, dynamic>{
        "label": $label,
        "ganZhi": $ganZhi,
        "savedDetails": invoke($savedDetails, "filter", <dynamic>[booleanFn]),
        "position": invoke(v2_charts_baziPillars, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $position = arg(argv, 0);
            return (get(v2_charts_baziPillarLabels, keyOf($position)) == $label);
          },
        ]),
      };
      return absent;
    },
  ]);
  dynamic $pillars = <String, dynamic>{};
  for (final loop4 in valuesOf($values)) {
    final temp5 = loop4;
    dynamic $position = get(temp5, "position");
    dynamic $ganZhi = get(temp5, "ganZhi");
    {
      if ((truth($position) && truth(callFn(v2_charts_isBaZiPillar, <dynamic>[$ganZhi])))) {
        put($pillars, keyOf($position), $ganZhi);
      }
    }
  }
  dynamic $unknown = "归档资料不足";
  return invoke($values, "map", <dynamic>[
    (dynamic self, List argv) {
      final temp6 = arg(argv, 0);
      dynamic $label = get(temp6, "label");
      dynamic $ganZhi = get(temp6, "ganZhi");
      dynamic $savedDetails = get(temp6, "savedDetails");
      dynamic $position = get(temp6, "position");
      if ((truth(get($savedDetails, "length")) || !truth($position))) {
        return <String, dynamic>{"label": $label, "value": $ganZhi, "details": $savedDetails};
      }
      final temp7 = callFn(v2_charts_detailsFromKnownBaZiPillars, <dynamic>[$pillars, $position]);
      dynamic $tenGods = get(temp7, "tenGods");
      dynamic $shenSha = get(temp7, "shenSha");
      return <String, dynamic>{
        "label": $label,
        "value": $ganZhi,
        "details": callFn(v8_local_reading_formatBaZiDetails, <dynamic>[
          fallback(maybeGet($tenGods, "heavenlyStem"), () => $unknown),
          (truth($tenGods)
              ? callFn(v8_local_reading_formatHiddenStems, <dynamic>[get($tenGods, "hiddenStems")])
              : $unknown),
          (truth($shenSha)
              ? invoke(
                  invoke($shenSha, "map", <dynamic>[
                    (dynamic self, List argv) {
                      final temp8 = arg(argv, 0);
                      dynamic $name = get(temp8, "name");
                      return $name;
                    },
                  ]),
                  "join",
                  <dynamic>["、"],
                )
              : $unknown),
        ]),
      };
      return absent;
    },
  ]);
  return absent;
}

dynamic v8_local_reading_summarizeBaZi(dynamic self, List argv) {
  dynamic $results = arg(argv, 0);
  return invoke(v2_charts_baziPillars, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $position = arg(argv, 0);
      dynamic $value = callFn(v8_local_reading_stable, <dynamic>[
        invoke($results, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $result = arg(argv, 0);
            return get($result, keyOf($position));
          },
        ]),
      ]);
      dynamic $heavenlyStem = callFn(v8_local_reading_stable, <dynamic>[
        invoke($results, "map", <dynamic>[
          (dynamic self, List argv) {
            final temp9 = arg(argv, 0);
            dynamic $tenGods = get(temp9, "tenGods");
            return get(get($tenGods, keyOf($position)), "heavenlyStem");
          },
        ]),
      ]);
      dynamic $hiddenStems = callFn(v8_local_reading_stable, <dynamic>[
        invoke($results, "map", <dynamic>[
          (dynamic self, List argv) {
            final temp10 = arg(argv, 0);
            dynamic $tenGods = get(temp10, "tenGods");
            return callFn(v8_local_reading_formatHiddenStems, <dynamic>[
              get(get($tenGods, keyOf($position)), "hiddenStems"),
            ]);
          },
        ]),
      ]);
      dynamic $hits = invoke($results, "map", <dynamic>[
        (dynamic self, List argv) {
          final temp11 = arg(argv, 0);
          dynamic $shenSha = get(temp11, "shenSha");
          return invoke(get($shenSha, keyOf($position)), "map", <dynamic>[
            (dynamic self, List argv) {
              final temp12 = arg(argv, 0);
              dynamic $name = get(temp12, "name");
              return $name;
            },
          ]);
        },
      ]);
      dynamic $shared = invoke(get($hits, keyOf(0)), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $name = arg(argv, 0);
          return invoke($hits, "every", <dynamic>[
            (dynamic self, List argv) {
              dynamic $names = arg(argv, 0);
              return invoke($names, "includes", <dynamic>[$name]);
            },
          ]);
        },
      ]);
      dynamic $varies = invoke($hits, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $names = arg(argv, 0);
          return (get($names, "length") != get($shared, "length"));
        },
      ]);
      dynamic $shenSha = invoke(
        <dynamic>[
          ...valuesOf($shared),
          ...valuesOf((truth($varies) ? <dynamic>["其余随时刻变化"] : <dynamic>[])),
        ],
        "join",
        <dynamic>["、"],
      );
      return <String, dynamic>{
        "label": get(v2_charts_baziPillarLabels, keyOf($position)),
        "value": $value,
        "details": callFn(v8_local_reading_formatBaZiDetails, <dynamic>[$heavenlyStem, $hiddenStems, $shenSha]),
      };
      return absent;
    },
  ]);
  return absent;
}

dynamic v8_local_reading_collectCharts(dynamic self, List argv) async {
  dynamic $inputs = arg(argv, 0);
  dynamic $calculate = arg(argv, 1);
  dynamic $signal = arg(argv, 2);
  dynamic $results = <dynamic>[];
  for (final loop13 in valuesOf($inputs)) {
    dynamic $input = loop13;
    {
      if (truth(get($signal, "aborted"))) {
        throw construct(errorFn, <dynamic>["已取消测算。"]);
      }
      invoke($results, "push", <dynamic>[
        callFn($calculate, <dynamic>[$input]),
      ]);
      if (truth((remainder(get($results, "length"), 8) == 0))) {
        (await Future<void>.delayed(Duration.zero));
      }
    }
  }
  return $results;
  return absent;
}

dynamic v8_local_reading_stage(dynamic self, List argv) async {
  dynamic $signal = arg(argv, 0);
  dynamic $update = arg(argv, 1);
  dynamic $current = arg(argv, 2);
  if (truth(get($signal, "aborted"))) {
    throw construct(errorFn, <dynamic>["已取消测算。"]);
  }
  callFn($update, <dynamic>[$current]);
  (await Future<void>.delayed(Duration.zero));
  if (truth(get($signal, "aborted"))) {
    throw construct(errorFn, <dynamic>["已取消测算。"]);
  }
  return absent;
}

dynamic v8_local_reading_runReading(dynamic self, List argv) async {
  dynamic $profile = arg(argv, 0);
  dynamic $signal = arg(argv, 1);
  dynamic $update = arg(argv, 2);
  (await callFn(v8_local_reading_stage, <dynamic>[$signal, $update, "validating"]));
  if (((!truth(callFn(v9_birth_profile_isBirthDate, <dynamic>[get($profile, "date")])) ||
          !truth(callFn(v9_birth_profile_isBirthTime, <dynamic>[get($profile, "time")]))) ||
      !truth(invoke(objectClass, "hasOwn", <dynamic>[v9_birth_profile_genderLabels, get($profile, "gender")])))) {
    throw construct(errorFn, <dynamic>["请核对出生日期、时间和性别。"]);
  }
  dynamic $place = callFn(v10_birth_places_findBirthPlace, <dynamic>[get(get($profile, "place"), "id")]);
  if (!truth($place)) {
    throw construct(errorFn, <dynamic>["请选择目录中收录的出生地点。"]);
  }
  dynamic $snapshot = <String, dynamic>{...fields($profile), "place": $place};
  (await callFn(v8_local_reading_stage, <dynamic>[$signal, $update, "normalizing"]));
  dynamic $instants = callFn(v12_birth_clock_birthInstants, <dynamic>[
    get($snapshot, "date"),
    get($snapshot, "time"),
    get($place, "timeZone"),
  ]);
  dynamic $birthContext = ((truth(get(get($snapshot, "time"), "timeKnown")) && truth((get($instants, "length") == 1)))
      ? <String, dynamic>{
          "precision": "minute",
          "birthInstant": invoke(construct(dateFn, <dynamic>[get($instants, keyOf(0))]), "toISOString", <dynamic>[]),
          "latitude": get($place, "latitude"),
          "longitude": get($place, "longitude"),
          "timeZone": get($place, "timeZone"),
          "clockVersion": v12_birth_clock_birthClockVersion,
        }
      : absent);
  dynamic $wallClock = callFn(v12_birth_clock_localClock, <dynamic>[get($place, "timeZone")]);
  dynamic $timeCompleteness = (truth(get(get($snapshot, "time"), "timeKnown")) ? "complete" : "partial");
  dynamic $chart(dynamic self, List argv) async {
    dynamic $method = arg(argv, 0);
    dynamic $inputs = arg(argv, 1);
    dynamic $calculate = arg(argv, 2);
    dynamic $summarize = arg(argv, 3);
    dynamic $unavailable = arg(argv, 4);
    if (!truth($unavailable)) {
      (await callFn(v8_local_reading_stage, <dynamic>[$signal, $update, $method]));
    }
    dynamic $rawResult = absent;
    try {
      ($rawResult = (await callFn(v8_local_reading_collectCharts, <dynamic>[$inputs, $calculate, $signal])));
    } catch ($error, caughtStack) {
      traceFailure($error, caughtStack);
      {
        if (truth(get($signal, "aborted"))) {
          throw $error;
        }
        ($rawResult = <dynamic>[]);
      }
    }
    dynamic $warning = fallback($unavailable, () => (truth(get($rawResult, "length")) ? absent : "本次无法计算该盘面。"));
    return <String, dynamic>{
      "method": $method,
      ...fields(get(v2_charts_chartVersions, keyOf($method))),
      "timeCompleteness": $timeCompleteness,
      "rawResult": $rawResult,
      "summary": (truth(get($rawResult, "length")) ? callFn($summarize, <dynamic>[$rawResult]) : null),
      "warning": $warning,
    };
    return absent;
  }

  dynamic $bazi = (await callFn($chart, <dynamic>[
    "bazi",
    $instants,
    (dynamic self, List argv) {
      dynamic $instant = arg(argv, 0);
      dynamic $natal = callFn(v2_charts_calculateBaZi, <dynamic>[
        $instant,
        callFn($wallClock, <dynamic>[$instant]),
        (truth(get(get($snapshot, "time"), "timeKnown")) ? get($snapshot, "gender") : absent),
      ]);
      return <String, dynamic>{
        "utc": invoke(construct(dateFn, <dynamic>[$instant]), "toISOString", <dynamic>[]),
        ...fields($natal),
        ...fields(
          both(
            ($timeCompleteness == "complete"),
            () => <String, dynamic>{
              "analysis": callFn(v13_bazi_analysis_analyzeBaZi, <dynamic>[$natal]),
            },
          ),
        ),
      };
      return absent;
    },
    v8_local_reading_summarizeBaZi,
  ]));
  dynamic $ziwei = (await callFn($chart, <dynamic>[
    "ziwei",
    (truth((get($snapshot, "gender") == "other"))
        ? <dynamic>[]
        : <dynamic>[
            ...valuesOf(
              construct(setFn, <dynamic>[
                invoke($instants, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $instant = arg(argv, 0);
                    return callFn(v2_charts_ziweiTimeIndex, <dynamic>[
                      callFn($wallClock, <dynamic>[$instant]),
                    ]);
                  },
                ]),
              ]),
            ),
          ]),
    (dynamic self, List argv) {
      dynamic $index = arg(argv, 0);
      return <String, dynamic>{
        "timeIndex": $index,
        ...fields(callFn(v2_charts_calculateZiwei, <dynamic>[$snapshot, $index])),
      };
    },
    (dynamic self, List argv) {
      dynamic $results = arg(argv, 0);
      return <String, dynamic>{
        "lunarDate": callFn(v8_local_reading_stable, <dynamic>[
          invoke($results, "map", <dynamic>[
            (dynamic self, List argv) {
              final temp14 = arg(argv, 0);
              dynamic $lunarDate = get(temp14, "lunarDate");
              return $lunarDate;
            },
          ]),
        ]),
        "className": callFn(v8_local_reading_stable, <dynamic>[
          invoke($results, "map", <dynamic>[
            (dynamic self, List argv) {
              final temp15 = arg(argv, 0);
              dynamic $fiveElementsClass = get(temp15, "fiveElementsClass");
              return $fiveElementsClass;
            },
          ]),
        ]),
        "yearPillar": callFn(v8_local_reading_stable, <dynamic>[
          invoke($results, "map", <dynamic>[
            (dynamic self, List argv) {
              final temp16 = arg(argv, 0);
              dynamic $yearPillar = get(temp16, "yearPillar");
              return $yearPillar;
            },
          ]),
        ]),
        "yearNaYin": callFn(v8_local_reading_stable, <dynamic>[
          invoke($results, "map", <dynamic>[
            (dynamic self, List argv) {
              final temp17 = arg(argv, 0);
              dynamic $yearNaYin = get(temp17, "yearNaYin");
              return fallback($yearNaYin, () => "暂无");
            },
          ]),
        ]),
        "palaces": (truth((get($results, "length") == 1)) ? get(get($results, keyOf(0)), "palaces") : null),
      };
    },
    (truth((get($snapshot, "gender") == "other")) ? "紫微引擎需要选择男或女，本次保留其他盘面。" : absent),
  ]));
  dynamic $western = (await callFn($chart, <dynamic>[
    "western",
    $instants,
    (dynamic self, List argv) {
      dynamic $instant = arg(argv, 0);
      return <String, dynamic>{
        "utc": invoke(construct(dateFn, <dynamic>[$instant]), "toISOString", <dynamic>[]),
        ...fields(callFn(v2_charts_calculateWestern, <dynamic>[$instant, $place])),
      };
    },
    (dynamic self, List argv) {
      dynamic $results = arg(argv, 0);
      return <String, dynamic>{
        "positions": invoke(get(get($results, keyOf(0)), "positions"), "map", <dynamic>[
          (dynamic self, List argv) {
            final temp18 = arg(argv, 0);
            dynamic $planet = get(temp18, "planet");
            dynamic $label = get(temp18, "label");
            dynamic $house = get(temp18, "house");
            dynamic $index = arg(argv, 1);
            return <String, dynamic>{
              "planet": $planet,
              "label": $label,
              "sign": callFn(v8_local_reading_stable, <dynamic>[
                invoke($results, "map", <dynamic>[
                  (dynamic self, List argv) {
                    final temp19 = arg(argv, 0);
                    dynamic $positions = get(temp19, "positions");
                    return get(
                      v2_charts_zodiacNames,
                      keyOf(callFn(v2_charts_signIndex, <dynamic>[get(get($positions, keyOf($index)), "longitude")])),
                    );
                  },
                ]),
              ]),
              "house": (truth(get(get($snapshot, "time"), "timeKnown")) ? $house : null),
            };
          },
        ]),
        "exact": (truth(get(get($snapshot, "time"), "timeKnown")) ? get($results, keyOf(0)) : null),
      };
    },
  ]));
  if (truth(
    invoke(
      <dynamic>[$bazi, $ziwei, $western],
      "every",
      <dynamic>[
        (dynamic self, List argv) {
          final temp20 = arg(argv, 0);
          dynamic $rawResult = get(temp20, "rawResult");
          return (!truth(get($rawResult, "length")));
        },
      ],
    ),
  )) {
    throw construct(errorFn, <dynamic>["本次没有可用的盘面，请核对出生资料后重试。"]);
  }
  return <String, dynamic>{
    "profile": $snapshot,
    "calculatedAt": invoke(construct(dateFn, <dynamic>[]), "toISOString", <dynamic>[]),
    "birthContext": $birthContext,
    "charts": <dynamic>[$bazi, $ziwei, $western],
    "versions": <String, dynamic>{"sampling": v12_birth_clock_samplingVersion},
  };
  return absent;
}
