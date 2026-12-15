// GENERATED from src/features/destiny/control/manual-subject.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v14_manual_subject_chartVersion(dynamic self, List argv) {
  final temp1 = arg(argv, 0);
  dynamic $engineName = get(temp1, "engineName");
  dynamic $engineVersion = get(temp1, "engineVersion");
  dynamic $rulesetVersion = get(temp1, "rulesetVersion");
  return <String, dynamic>{
    "engineName": $engineName,
    "engineVersion": $engineVersion,
    "rulesetVersion": $rulesetVersion,
  };
  return absent;
}

dynamic v14_manual_subject_unavailable(dynamic self, List argv) {
  dynamic $chart = arg(argv, 0);
  dynamic $reason = defaultValue(arg(argv, 1), () => "not_calculated");
  return <String, dynamic>{
    ...fields(callFn(v14_manual_subject_chartVersion, <dynamic>[$chart])),
    "status": "unavailable",
    "reason": $reason,
  };
  return absent;
}

dynamic v14_manual_subject_commonValue(dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  if (!truth(get($values, "length"))) {
    return null;
  }
  dynamic $first = invoke(jsonClass, "stringify", <dynamic>[get($values, keyOf(0))]);
  return (truth(
        invoke($values, "every", <dynamic>[
          (dynamic self, List argv) {
            dynamic $value = arg(argv, 0);
            return (invoke(jsonClass, "stringify", <dynamic>[$value]) == $first);
          },
        ]),
      )
      ? get($values, keyOf(0))
      : null);
  return absent;
}

dynamic v14_manual_subject_projectBaZi(dynamic self, List argv) {
  dynamic $chart = arg(argv, 0);
  dynamic $candidates = get($chart, "rawResult");
  if (!truth(get($candidates, "length"))) {
    return callFn(v14_manual_subject_unavailable, <dynamic>[$chart]);
  }
  dynamic $pillars = invoke(v2_charts_baziPillars, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $position = arg(argv, 0);
      dynamic $hits = invoke($candidates, "map", <dynamic>[
        (dynamic self, List argv) {
          final temp2 = arg(argv, 0);
          dynamic $shenSha = get(temp2, "shenSha");
          return invoke(get($shenSha, keyOf($position)), "map", <dynamic>[
            (dynamic self, List argv) {
              final temp3 = arg(argv, 0);
              dynamic $name = get(temp3, "name");
              dynamic $sourcePillars = get(temp3, "sourcePillars");
              return <String, dynamic>{
                "name": $name,
                "sourcePillars": invoke(v2_charts_baziPillars, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $source = arg(argv, 0);
                    return invoke($sourcePillars, "includes", <dynamic>[$source]);
                  },
                ]),
              };
            },
          ]);
        },
      ]);
      dynamic $shenSha = invoke(get($hits, keyOf(0)), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $hit = arg(argv, 0);
          return invoke($hits, "every", <dynamic>[
            (dynamic self, List argv) {
              dynamic $candidate = arg(argv, 0);
              return invoke($candidate, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $item = arg(argv, 0);
                  return both(
                    (get($item, "name") == get($hit, "name")),
                    () =>
                        (invoke(get($item, "sourcePillars"), "join", <dynamic>[","]) ==
                        invoke(get($hit, "sourcePillars"), "join", <dynamic>[","])),
                  );
                },
              ]);
            },
          ]);
        },
      ]);
      return <String, dynamic>{
        "position": $position,
        "stem": callFn(v14_manual_subject_commonValue, <dynamic>[
          invoke($candidates, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $candidate = arg(argv, 0);
              return get(get($candidate, keyOf($position)), keyOf(0));
            },
          ]),
        ]),
        "branch": callFn(v14_manual_subject_commonValue, <dynamic>[
          invoke($candidates, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $candidate = arg(argv, 0);
              return get(get($candidate, keyOf($position)), keyOf(1));
            },
          ]),
        ]),
        "hiddenStems": callFn(v14_manual_subject_commonValue, <dynamic>[
          invoke($candidates, "map", <dynamic>[
            (dynamic self, List argv) {
              final temp4 = arg(argv, 0);
              dynamic $tenGods = get(temp4, "tenGods");
              return invoke(get(get($tenGods, keyOf($position)), "hiddenStems"), "map", <dynamic>[
                (dynamic self, List argv) {
                  final temp5 = arg(argv, 0);
                  dynamic $stem = get(temp5, "stem");
                  return $stem;
                },
              ]);
            },
          ]),
        ]),
        "shenSha": $shenSha,
        "shenShaComplete": invoke($hits, "every", <dynamic>[
          (dynamic self, List argv) {
            dynamic $candidate = arg(argv, 0);
            return (get($candidate, "length") == get($shenSha, "length"));
          },
        ]),
      };
      return absent;
    },
  ]);
  if (!truth(
    invoke($pillars, "some", <dynamic>[
      (dynamic self, List argv) {
        final temp6 = arg(argv, 0);
        dynamic $stem = get(temp6, "stem");
        dynamic $branch = get(temp6, "branch");
        dynamic $hiddenStems = get(temp6, "hiddenStems");
        dynamic $shenSha = get(temp6, "shenSha");
        return either(either(either($stem, () => $branch), () => $hiddenStems), () => get($shenSha, "length"));
      },
    ]),
  )) {
    return callFn(v14_manual_subject_unavailable, <dynamic>[$chart, "ambiguous_time"]);
  }
  dynamic $luckContext = (truth((get($chart, "timeCompleteness") == "complete"))
      ? get(get($candidates, keyOf(0)), "luckContext")
      : absent);
  return <String, dynamic>{
    ...fields(callFn(v14_manual_subject_chartVersion, <dynamic>[$chart])),
    "status": (truth((get($chart, "timeCompleteness") == "complete")) ? "complete" : "partial"),
    "pillars": $pillars,
    ...fields(both($luckContext, () => <String, dynamic>{"luckContext": $luckContext})),
  };
  return absent;
}

dynamic v14_manual_subject_projectZiwei(dynamic self, List argv) {
  dynamic $chart = arg(argv, 0);
  if (!truth(get(get($chart, "rawResult"), "length"))) {
    return callFn(v14_manual_subject_unavailable, <dynamic>[$chart]);
  }
  dynamic $stars = (dynamic self, List argv) {
    dynamic $items = arg(argv, 0);
    return invoke($items, "map", <dynamic>[
      (dynamic self, List argv) {
        final temp7 = arg(argv, 0);
        dynamic $name = get(temp7, "name");
        dynamic $mutagen = get(temp7, "mutagen");
        dynamic $brightness = get(temp7, "brightness");
        dynamic $brightnessProfile = get(temp7, "brightnessProfile");
        dynamic $mutagenOrigin = get(temp7, "mutagenOrigin");
        return <String, dynamic>{
          "name": $name,
          ...fields(both($mutagen, () => <String, dynamic>{"mutagen": $mutagen})),
          ...fields(
            both(both($mutagen, () => $mutagenOrigin), () => <String, dynamic>{"mutagenOrigin": $mutagenOrigin}),
          ),
          ...fields(
            both(
              both($brightness, () => $brightnessProfile),
              () => <String, dynamic>{"brightness": $brightness, "brightnessProfile": $brightnessProfile},
            ),
          ),
        };
      },
    ]);
  };
  dynamic $candidates = invoke(get($chart, "rawResult"), "map", <dynamic>[
    (dynamic self, List argv) {
      final temp8 = arg(argv, 0);
      dynamic $palaces = get(temp8, "palaces");
      return <String, dynamic>{
        "lifePalaceBranch": maybeGet(
          invoke($palaces, "find", <dynamic>[
            (dynamic self, List argv) {
              final temp9 = arg(argv, 0);
              dynamic $name = get(temp9, "name");
              return ($name == "命宫");
            },
          ]),
          "earthlyBranch",
        ),
        "bodyPalaceBranch": maybeGet(
          invoke($palaces, "find", <dynamic>[
            (dynamic self, List argv) {
              final temp10 = arg(argv, 0);
              dynamic $isBodyPalace = get(temp10, "isBodyPalace");
              return $isBodyPalace;
            },
          ]),
          "earthlyBranch",
        ),
        "palaces": invoke($palaces, "map", <dynamic>[
          (dynamic self, List argv) {
            final temp11 = arg(argv, 0);
            dynamic $name = get(temp11, "name");
            dynamic $earthlyBranch = get(temp11, "earthlyBranch");
            dynamic $heavenlyStem = get(temp11, "heavenlyStem");
            dynamic $stemTransformations = get(temp11, "stemTransformations");
            dynamic $majorStars = get(temp11, "majorStars");
            dynamic $minorStars = get(temp11, "minorStars");
            dynamic $adjectiveStars = get(temp11, "adjectiveStars");
            return <String, dynamic>{
              "name": $name,
              "earthlyBranch": $earthlyBranch,
              "majorStars": callFn($stars, <dynamic>[$majorStars]),
              "minorStars": callFn($stars, <dynamic>[$minorStars]),
              "adjectiveStars": callFn($stars, <dynamic>[$adjectiveStars]),
              ...fields(
                (truth($stemTransformations)
                    ? <String, dynamic>{"heavenlyStem": $heavenlyStem, "stemTransformations": $stemTransformations}
                    : <String, dynamic>{}),
              ),
            };
          },
        ]),
      };
    },
  ]);
  dynamic $stable = callFn(v14_manual_subject_commonValue, <dynamic>[$candidates]);
  if (!truth($stable)) {
    return callFn(v14_manual_subject_unavailable, <dynamic>[$chart, "ambiguous_time"]);
  }
  final temp12 = $stable;
  dynamic $lifePalaceBranch = get(temp12, "lifePalaceBranch");
  dynamic $bodyPalaceBranch = get(temp12, "bodyPalaceBranch");
  dynamic $palaces = get(temp12, "palaces");
  if ((!truth($lifePalaceBranch) || !truth($bodyPalaceBranch))) {
    return callFn(v14_manual_subject_unavailable, <dynamic>[$chart]);
  }
  return <String, dynamic>{
    ...fields(callFn(v14_manual_subject_chartVersion, <dynamic>[$chart])),
    "status": "complete",
    "lifePalaceBranch": $lifePalaceBranch,
    "bodyPalaceBranch": $bodyPalaceBranch,
    "palaces": $palaces,
  };
  return absent;
}

dynamic v14_manual_subject_projectWestern(dynamic self, List argv) {
  dynamic $chart = arg(argv, 0);
  final temp13 = valuesOf(get($chart, "rawResult")).toList();
  dynamic $first = arg(temp13, 0);
  dynamic $others = temp13.skip(1).toList();
  if (!truth($first)) {
    return callFn(v14_manual_subject_unavailable, <dynamic>[$chart]);
  }
  if (truth((get($chart, "rulesetVersion") != "tropical-whole-sign-v1"))) {
    return callFn(v14_manual_subject_unavailable, <dynamic>[$chart, "unsupported_ruleset"]);
  }
  dynamic $version = <String, dynamic>{
    ...fields(callFn(v14_manual_subject_chartVersion, <dynamic>[$chart])),
    "zodiac": "tropical",
    "houseSystem": "whole-sign",
  };
  if (truth((get($chart, "timeCompleteness") == "complete"))) {
    final temp14 = $first;
    dynamic $positions = get(temp14, "positions");
    dynamic $ascendant = get(temp14, "ascendant");
    dynamic $midheaven = get(temp14, "midheaven");
    dynamic $houses = get(temp14, "houses");
    return <String, dynamic>{
      ...fields($version),
      "status": "complete",
      "ascendant": $ascendant,
      "midheaven": $midheaven,
      "houses": $houses,
      "positions": invoke($positions, "map", <dynamic>[
        (dynamic self, List argv) {
          final temp15 = arg(argv, 0);
          dynamic $planet = get(temp15, "planet");
          dynamic $longitude = get(temp15, "longitude");
          return <String, dynamic>{"planet": $planet, "longitude": $longitude};
        },
      ]),
    };
  }
  dynamic $positions = invoke(get($first, "positions"), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp16 = arg(argv, 0);
      dynamic $planet = get(temp16, "planet");
      dynamic $longitude = get(temp16, "longitude");
      dynamic $sign = callFn(v2_charts_signIndex, <dynamic>[$longitude]);
      dynamic $shared = invoke($others, "every", <dynamic>[
        (dynamic self, List argv) {
          dynamic $candidate = arg(argv, 0);
          return invoke(get($candidate, "positions"), "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $position = arg(argv, 0);
              return both(
                (get($position, "planet") == $planet),
                () => (callFn(v2_charts_signIndex, <dynamic>[get($position, "longitude")]) == $sign),
              );
            },
          ]);
        },
      ]);
      return (truth($shared)
          ? <dynamic>[
              <String, dynamic>{"planet": $planet, "signIndex": $sign},
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  return (truth(get($positions, "length"))
      ? <String, dynamic>{...fields($version), "status": "partial", "positions": $positions}
      : callFn(v14_manual_subject_unavailable, <dynamic>[$chart, "ambiguous_time"]));
  return absent;
}

dynamic v14_manual_subject_calculateManualSubjectChart(dynamic self, List argv) async {
  dynamic $profile = arg(argv, 0);
  dynamic $signal = defaultValue(arg(argv, 1), () => get(construct(abortFn, <dynamic>[]), "signal"));
  final temp17 = (await callFn(v8_local_reading_runReading, <dynamic>[
    $profile,
    $signal,
    (dynamic self, List argv) {
      return absent;
    },
  ]));
  dynamic $calculatedAt = get(temp17, "calculatedAt");
  dynamic $birthContext = get(temp17, "birthContext");
  final temp18 = valuesOf(get(temp17, "charts")).toList();
  dynamic $bazi = arg(temp18, 0);
  dynamic $ziwei = arg(temp18, 1);
  dynamic $western = arg(temp18, 2);
  return <String, dynamic>{
    "calculatedAt": $calculatedAt,
    ...fields(both($birthContext, () => <String, dynamic>{"birthContext": $birthContext})),
    "bazi": callFn(v14_manual_subject_projectBaZi, <dynamic>[$bazi]),
    "ziwei": callFn(v14_manual_subject_projectZiwei, <dynamic>[$ziwei]),
    "western": callFn(v14_manual_subject_projectWestern, <dynamic>[$western]),
  };
  return absent;
}
