// GENERATED from src/features/destiny/requests/report.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v15_report_sharedFacts(dynamic self, List argv) {
  dynamic $scenarios = arg(argv, 0);
  final temp1 = valuesOf($scenarios).toList();
  dynamic $first = defaultValue(arg(temp1, 0), () => <dynamic>[]);
  dynamic $others = temp1.skip(1).toList();
  dynamic $candidates = construct(mapFn, <dynamic>[
    invoke($first, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $fact = arg(argv, 0);
        return <dynamic>[
          invoke(jsonClass, "stringify", <dynamic>[$fact]),
          $fact,
        ];
      },
    ]),
  ]);
  for (final loop2 in valuesOf($others)) {
    dynamic $scenario = loop2;
    {
      dynamic $keys = construct(setFn, <dynamic>[
        invoke($scenario, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $fact = arg(argv, 0);
            return invoke(jsonClass, "stringify", <dynamic>[$fact]);
          },
        ]),
      ]);
      for (final loop3 in valuesOf(invoke($candidates, "keys", <dynamic>[]))) {
        dynamic $key = loop3;
        {
          if (!truth(invoke($keys, "has", <dynamic>[$key]))) {
            invoke($candidates, "delete", <dynamic>[$key]);
          }
        }
      }
      if (!truth(get($candidates, "size"))) {
        break;
      }
    }
  }
  return <dynamic>[...valuesOf(invoke($candidates, "values", <dynamic>[]))];
  return absent;
}

dynamic v15_report_buildReportRequest(dynamic self, List argv) {
  dynamic $reading = arg(argv, 0);
  final temp4 = valuesOf(get($reading, "charts")).toList();
  dynamic $bazi = arg(temp4, 0);
  dynamic $ziwei = arg(temp4, 1);
  dynamic $western = arg(temp4, 2);
  final temp5 = get(get($reading, "profile"), "time");
  dynamic $timeKnown = get(temp5, "timeKnown");
  dynamic $gender = (truth((get(get($reading, "profile"), "gender") == "male"))
      ? "男"
      : (truth((get(get($reading, "profile"), "gender") == "female")) ? "女" : absent));
  dynamic $sects = construct(setFn, <dynamic>[
    invoke(get($western, "rawResult"), "map", <dynamic>[
      (dynamic self, List argv) {
        final temp6 = arg(argv, 0);
        dynamic $sect = get(temp6, "sect");
        return $sect;
      },
    ]),
  ]);
  final temp7 = valuesOf($sects).toList();
  dynamic $sect = arg(temp7, 0);
  dynamic $daylight = (((truth($timeKnown) && truth((get($sects, "size") == 1))) && truth($sect))
      ? <dynamic>[
          <String, dynamic>{"kind": "natal_daylight", "sect": $sect},
        ]
      : <dynamic>[]);
  dynamic $zone = callFn(v2_charts_classicalBirthRegion, <dynamic>[get(get($reading, "profile"), "place")]);
  dynamic $birthplace = (truth($zone)
      ? <dynamic>[
          <String, dynamic>{"kind": "natal_classical_region", "zone": $zone},
        ]
      : <dynamic>[]);
  dynamic $chartQueries = invoke(
    <dynamic>[
      <String, dynamic>{
        "method": get($bazi, "method"),
        "rulesetVersion": get($bazi, "rulesetVersion"),
        ...fields(
          both($timeKnown, () => <String, dynamic>{"birthYear": get(get(get($reading, "profile"), "date"), "year")}),
        ),
        "confirmedFacts": callFn(v15_report_sharedFacts, <dynamic>[
          invoke(get($bazi, "rawResult"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $chart = arg(argv, 0);
              dynamic $facts = <dynamic>[
                ...valuesOf(invoke(v2_charts_chartFacts, "bazi", <dynamic>[$chart])),
                ...valuesOf($daylight),
                ...valuesOf($birthplace),
                ...valuesOf(
                  (truth($gender)
                      ? <dynamic>[
                          <String, dynamic>{"kind": "natal_gender", "gender": $gender},
                        ]
                      : <dynamic>[]),
                ),
              ];
              dynamic $assessments = maybeGet(maybeGet(get($chart, "analysis"), "L2"), "assessments");
              if (!truth($assessments)) {
                return $facts;
              }
              final temp9 = $assessments;
              dynamic $dayMasterStrength = get(temp9, "dayMasterStrength");
              dynamic $fiveElementStrength = get(temp9, "fiveElementStrength");
              dynamic $temperament = get($fiveElementStrength, "temperament");
              return <dynamic>[
                ...valuesOf($facts),
                <String, dynamic>{
                  "kind": "day_master_strength",
                  "result": get($dayMasterStrength, "result"),
                  "profile": get($dayMasterStrength, "method"),
                },
                ...valuesOf(
                  fallback(
                    maybeInvoke(maybeGet($temperament, "indicators"), "map", <dynamic>[
                      (dynamic self, List argv) {
                        final temp10 = arg(argv, 0);
                        dynamic $element = get(temp10, "element");
                        dynamic $classification = get(temp10, "classification");
                        return <String, dynamic>{
                          "kind": "bazi_element_temperament",
                          "element": $element,
                          "classification": $classification,
                          "profile": get($temperament, "method"),
                        };
                      },
                    ]),
                    () => <dynamic>[],
                  ),
                ),
              ];
              return absent;
            },
          ]),
        ]),
      },
      <String, dynamic>{
        "method": get($ziwei, "method"),
        "rulesetVersion": get($ziwei, "rulesetVersion"),
        "confirmedFacts": callFn(v15_report_sharedFacts, <dynamic>[
          invoke(get($ziwei, "rawResult"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $chart = arg(argv, 0);
              return <dynamic>[
                ...valuesOf(invoke(v2_charts_chartFacts, "ziwei", <dynamic>[$chart])),
                ...valuesOf($daylight),
                ...valuesOf($birthplace),
              ];
            },
          ]),
        ]),
      },
      <String, dynamic>{
        "method": get($western, "method"),
        "rulesetVersion": get($western, "rulesetVersion"),
        "confirmedFacts": invoke(
          <dynamic>[
            ...valuesOf(
              callFn(v15_report_sharedFacts, <dynamic>[
                invoke(get($western, "rawResult"), "map", <dynamic>[get(v2_charts_chartFacts, "western")]),
              ]),
            ),
            ...valuesOf(
              (truth($gender)
                  ? <dynamic>[
                      <String, dynamic>{"kind": "natal_gender", "gender": $gender},
                    ]
                  : <dynamic>[]),
            ),
          ],
          "filter",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $fact = arg(argv, 0);
              return either($timeKnown, () => (!truth(callFn(v2_charts_isWesternTimeFact, <dynamic>[$fact]))));
            },
          ],
        ),
      },
    ],
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        final temp8 = arg(argv, 0);
        dynamic $confirmedFacts = get(temp8, "confirmedFacts");
        return get($confirmedFacts, "length");
      },
    ],
  );
  return <String, dynamic>{"timeKnown": $timeKnown, "chartQueries": $chartQueries};
  return absent;
}
