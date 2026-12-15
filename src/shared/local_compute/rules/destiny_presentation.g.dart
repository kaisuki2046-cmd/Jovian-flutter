// GENERATED from tool/legacy_compute/destiny-presentation.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

dynamic v133_destiny_presentation_row = (dynamic self, List argv) {
  dynamic $label = arg(argv, 0);
  dynamic $value = arg(argv, 1);
  return <String, dynamic>{"label": $label, "value": $value};
};
dynamic v133_destiny_presentation_zodiacPosition(dynamic self, List argv) {
  dynamic $longitude = arg(argv, 0);
  dynamic $sign = callFn(v2_charts_signIndex, <dynamic>[$longitude]);
  return plus(
    plus(
      plus(get(v2_charts_zodiacNames, keyOf($sign)), " "),
      invoke(($longitude - ($sign * 30)), "toFixed", <dynamic>[1]),
    ),
    "°",
  );
  return absent;
}

dynamic v133_destiny_presentation_baziRows(dynamic self, List argv) {
  dynamic $analysis = arg(argv, 0);
  return both(
    $analysis,
    () => <dynamic>[
      callFn(v133_destiny_presentation_row, <dynamic>[
        "日主与月令",
        plus(
          plus(
            plus(
              plus(
                plus(
                  plus(
                    get(get(get(get($analysis, "L1"), "dayMaster"), "stem"), "name"),
                    get(get(get(get($analysis, "L1"), "dayMaster"), "stem"), "element"),
                  ),
                  " · ",
                ),
                get(get(get(get($analysis, "L1"), "monthCommand"), "branch"), "name"),
              ),
              "月 · ",
            ),
            get(get(get($analysis, "L1"), "monthCommand"), "season"),
          ),
          "季",
        ),
      ]),
      callFn(v133_destiny_presentation_row, <dynamic>[
        "日支藏干十神",
        invoke(
          invoke(get(get(get(get($analysis, "L2"), "localStructures"), "daySeat"), "hiddenStems"), "map", <dynamic>[
            (dynamic self, List argv) {
              final temp1 = arg(argv, 0);
              dynamic $name = get(temp1, "name");
              dynamic $tenGod = get(temp1, "tenGod");
              return plus(plus($name, " "), $tenGod);
            },
          ]),
          "join",
          <dynamic>["、"],
        ),
      ]),
      callFn(v133_destiny_presentation_row, <dynamic>[
        "天干五行计数",
        invoke(
          invoke(
            invoke(objectClass, "entries", <dynamic>[get(get(get($analysis, "L1"), "elements"), "stems")]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                final temp2 = valuesOf(arg(argv, 0)).toList();
                dynamic $name = arg(temp2, 0);
                dynamic $count = arg(temp2, 1);
                return plus($name, $count);
              },
            ],
          ),
          "join",
          <dynamic>[" · "],
        ),
      ]),
      callFn(v133_destiny_presentation_row, <dynamic>[
        "日主旺衰",
        get(get(get(get($analysis, "L2"), "assessments"), "dayMasterStrength"), "result"),
      ]),
      callFn(v133_destiny_presentation_row, <dynamic>[
        "月令取格",
        plus(
          plus(get(get(get(get($analysis, "L2"), "assessments"), "patterns"), "candidate"), "候选 · "),
          get(get(get(get($analysis, "L2"), "assessments"), "patterns"), "result"),
        ),
      ]),
      callFn(v133_destiny_presentation_row, <dynamic>[
        "十神组合候选",
        either(
          invoke(
            invoke(
              invoke(get(get($analysis, "L2"), "tenGodStructures"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  final temp4 = arg(argv, 0);
                  dynamic $candidate = get(temp4, "candidate");
                  return $candidate;
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  final temp3 = arg(argv, 0);
                  dynamic $name = get(temp3, "name");
                  return $name;
                },
              ],
            ),
            "join",
            <dynamic>["、"],
          ),
          () => "无命中",
        ),
      ]),
      callFn(v133_destiny_presentation_row, <dynamic>[
        "完整地支关系",
        either(
          invoke(
            invoke(
              invoke(get(get(get($analysis, "L2"), "stemBranchRelations"), "branches"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  final temp6 = arg(argv, 0);
                  dynamic $state = get(temp6, "state");
                  return ($state == "complete");
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  final temp5 = arg(argv, 0);
                  dynamic $type = get(temp5, "type");
                  dynamic $pattern = get(temp5, "pattern");
                  return plus($pattern, $type);
                },
              ],
            ),
            "join",
            <dynamic>["、"],
          ),
          () => "无命中",
        ),
      ]),
    ],
  );
  return absent;
}

dynamic v133_destiny_presentation_palaceDetails(dynamic self, List argv) {
  dynamic $panel = arg(argv, 0);
  dynamic $scenarioCount = arg(argv, 1);
  dynamic $stars = (dynamic self, List argv) {
    dynamic $entries = arg(argv, 0);
    return invoke(
      invoke($entries, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $star = arg(argv, 0);
          dynamic $name = fallback(
            callFn(v2_charts_ziweiAssistantBrightnessLabel, <dynamic>[$star]),
            () => get($star, "name"),
          );
          return (truth(get($star, "mutagen")) ? plus(plus($name, "化"), get($star, "mutagen")) : $name);
          return absent;
        },
      ]),
      "join",
      <dynamic>["、"],
    );
  };
  return both(
    $panel,
    () => <String, dynamic>{
      "lunarDate": get($panel, "lunarDate"),
      "className": get($panel, "className"),
      "scenarioCount": $scenarioCount,
      "palaces": maybeInvoke(get($panel, "palaces"), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $palace = arg(argv, 0);
          return <String, dynamic>{
            "name": get($palace, "name"),
            "stem": get($palace, "heavenlyStem"),
            "branch": get($palace, "earthlyBranch"),
            "body": get($palace, "isBodyPalace"),
            "major": either(callFn($stars, <dynamic>[get($palace, "majorStars")]), () => "无主星"),
            "minor": callFn($stars, <dynamic>[get($palace, "minorStars")]),
            "others": callFn($stars, <dynamic>[get($palace, "adjectiveStars")]),
          };
        },
      ]),
    },
  );
  return absent;
}

dynamic v133_destiny_presentation_westernDetails(dynamic self, List argv) {
  dynamic $summary = arg(argv, 0);
  if (!truth($summary)) {
    return null;
  }
  dynamic $exact = get($summary, "exact");
  dynamic $longitudes = construct(mapFn, <dynamic>[
    maybeInvoke(maybeGet($exact, "positions"), "map", <dynamic>[
      (dynamic self, List argv) {
        final temp7 = arg(argv, 0);
        dynamic $planet = get(temp7, "planet");
        dynamic $longitude = get(temp7, "longitude");
        return <dynamic>[$planet, $longitude];
      },
    ]),
  ]);
  dynamic $labels = construct(mapFn, <dynamic>[
    invoke(get($summary, "positions"), "map", <dynamic>[
      (dynamic self, List argv) {
        final temp8 = arg(argv, 0);
        dynamic $planet = get(temp8, "planet");
        dynamic $label = get(temp8, "label");
        return <dynamic>[$planet, $label];
      },
    ]),
  ]);
  return <String, dynamic>{
    "positions": invoke(get($summary, "positions"), "map", <dynamic>[
      (dynamic self, List argv) {
        final temp9 = arg(argv, 0);
        dynamic $planet = get(temp9, "planet");
        dynamic $label = get(temp9, "label");
        dynamic $sign = get(temp9, "sign");
        dynamic $house = get(temp9, "house");
        dynamic $longitude = invoke($longitudes, "get", <dynamic>[$planet]);
        dynamic $position = (truth(($longitude == absent))
            ? $sign
            : callFn(v133_destiny_presentation_zodiacPosition, <dynamic>[$longitude]));
        return <String, dynamic>{
          ...fields(
            callFn(v133_destiny_presentation_row, <dynamic>[
              $label,
              (truth(($house == null)) ? $position : plus(plus(plus($position, " · 第"), $house), "宫")),
            ]),
          ),
          "planet": $planet,
          "longitude": $longitude,
        };
        return absent;
      },
    ]),
    "wheel": both(
      $exact,
      () => <String, dynamic>{
        "ascendant": get($exact, "ascendant"),
        "midheaven": get($exact, "midheaven"),
        "angles": <dynamic>[
          callFn(v133_destiny_presentation_row, <dynamic>[
            "上升",
            callFn(v133_destiny_presentation_zodiacPosition, <dynamic>[get($exact, "ascendant")]),
          ]),
          callFn(v133_destiny_presentation_row, <dynamic>[
            "天顶",
            callFn(v133_destiny_presentation_zodiacPosition, <dynamic>[get($exact, "midheaven")]),
          ]),
        ],
        "houses": invoke(get($exact, "houses"), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $longitude = arg(argv, 0);
            return <String, dynamic>{
              "longitude": $longitude,
              "label": get(v2_charts_zodiacNames, keyOf(callFn(v2_charts_signIndex, <dynamic>[$longitude]))),
            };
          },
        ]),
        "aspects": invoke(get($exact, "aspects"), "map", <dynamic>[
          (dynamic self, List argv) {
            final temp10 = arg(argv, 0);
            dynamic $first = get(temp10, "first");
            dynamic $second = get(temp10, "second");
            dynamic $name = get(temp10, "name");
            dynamic $orb = get(temp10, "orb");
            return <String, dynamic>{
              ...fields(
                callFn(v133_destiny_presentation_row, <dynamic>[
                  plus(
                    plus(invoke($labels, "get", <dynamic>[$first]), " · "),
                    invoke($labels, "get", <dynamic>[$second]),
                  ),
                  plus(plus(plus($name, " · 偏差 "), invoke($orb, "toFixed", <dynamic>[1])), "°"),
                ]),
              ),
              "first": $first,
              "second": $second,
            };
          },
        ]),
      },
    ),
  };
  return absent;
}

dynamic v133_destiny_presentation_destinyPresentation(dynamic self, List argv) {
  final temp11 = valuesOf(arg(argv, 0)).toList();
  dynamic $bazi = arg(temp11, 0);
  dynamic $ziwei = arg(temp11, 1);
  dynamic $western = arg(temp11, 2);
  return <String, dynamic>{
    "bazi": callFn(v133_destiny_presentation_baziRows, <dynamic>[
      maybeGet(get(get($bazi, "rawResult"), keyOf(0)), "analysis"),
    ]),
    "ziwei": callFn(v133_destiny_presentation_palaceDetails, <dynamic>[
      get($ziwei, "summary"),
      get(get($ziwei, "rawResult"), "length"),
    ]),
    "western": callFn(v133_destiny_presentation_westernDetails, <dynamic>[get($western, "summary")]),
  };
  return absent;
}

dynamic v133_destiny_presentation_archivedPart(dynamic self, List argv) {
  dynamic $project = arg(argv, 0);
  try {
    return callFn($project, <dynamic>[]);
  } catch ($error, caughtStack) {
    traceFailure($error, caughtStack);
    {
      if (!truth(isKind($error, errorFn))) {
        throw $error;
      }
      return absent;
    }
  }
  return absent;
}

dynamic v133_destiny_presentation_single(dynamic self, List argv) {
  dynamic $results = arg(argv, 0);
  return ((truth(invoke(arrayFn, "isArray", <dynamic>[$results])) && truth((get($results, "length") == 1)))
      ? get($results, keyOf(0))
      : absent);
  return absent;
}

dynamic v133_destiny_presentation_archivedDestinyPresentation(dynamic self, List argv) {
  dynamic $snapshot = arg(argv, 0);
  if ((truth((maybeGet($snapshot, "version") != 1)) || truth((get($snapshot, "timeKnown") != true)))) {
    return <String, dynamic>{};
  }
  dynamic $bazi = callFn(v133_destiny_presentation_single, <dynamic>[maybeGet(get($snapshot, "bazi"), "rawResult")]);
  dynamic $ziwei = callFn(v133_destiny_presentation_single, <dynamic>[maybeGet(get($snapshot, "ziwei"), "rawResult")]);
  dynamic $western = callFn(v133_destiny_presentation_single, <dynamic>[
    maybeGet(get($snapshot, "western"), "rawResult"),
  ]);
  return <String, dynamic>{
    "bazi": callFn(v133_destiny_presentation_archivedPart, <dynamic>[
      (dynamic self, List argv) {
        return callFn(v133_destiny_presentation_baziRows, <dynamic>[maybeGet($bazi, "analysis")]);
      },
    ]),
    "ziwei": callFn(v133_destiny_presentation_archivedPart, <dynamic>[
      (dynamic self, List argv) {
        if ((((truth((kindOf(maybeGet($ziwei, "lunarDate")) != "string")) ||
                    truth((kindOf(get($ziwei, "fiveElementsClass")) != "string"))) ||
                truth((get(get($ziwei, "palaces"), "length") != 12))) ||
            truth(
              invoke(get($ziwei, "palaces"), "some", <dynamic>[
                (dynamic self, List argv) {
                  final temp12 = arg(argv, 0);
                  dynamic $heavenlyStem = get(temp12, "heavenlyStem");
                  return (kindOf($heavenlyStem) != "string");
                },
              ]),
            ))) {
          return absent;
        }
        return callFn(v133_destiny_presentation_palaceDetails, <dynamic>[
          <String, dynamic>{
            "lunarDate": get($ziwei, "lunarDate"),
            "className": get($ziwei, "fiveElementsClass"),
            "palaces": get($ziwei, "palaces"),
          },
          1,
        ]);
        return absent;
      },
    ]),
    "western": callFn(v133_destiny_presentation_archivedPart, <dynamic>[
      (dynamic self, List argv) {
        if (((((((!truth($western) || !truth(invoke(numberFn, "isFinite", <dynamic>[get($western, "ascendant")]))) ||
                            !truth(invoke(numberFn, "isFinite", <dynamic>[get($western, "midheaven")]))) ||
                        truth((get(get($western, "houses"), "length") != 12))) ||
                    !truth(invoke(get($western, "houses"), "every", <dynamic>[get(numberFn, "isFinite")]))) ||
                !truth(get(get($western, "positions"), "length"))) ||
            truth(
              invoke(get($western, "positions"), "some", <dynamic>[
                (dynamic self, List argv) {
                  final temp13 = arg(argv, 0);
                  dynamic $label = get(temp13, "label");
                  dynamic $longitude = get(temp13, "longitude");
                  return either(
                    (kindOf($label) != "string"),
                    () => (!truth(invoke(numberFn, "isFinite", <dynamic>[$longitude]))),
                  );
                },
              ]),
            ))) {
          return absent;
        }
        dynamic $positions = invoke(get($western, "positions"), "map", <dynamic>[
          (dynamic self, List argv) {
            final temp14 = arg(argv, 0);
            dynamic $planet = get(temp14, "planet");
            dynamic $label = get(temp14, "label");
            dynamic $longitude = get(temp14, "longitude");
            dynamic $house = get(temp14, "house");
            return <String, dynamic>{
              "planet": $planet,
              "label": $label,
              "sign": get(v2_charts_zodiacNames, keyOf(callFn(v2_charts_signIndex, <dynamic>[$longitude]))),
              "house": $house,
            };
          },
        ]);
        return callFn(v133_destiny_presentation_westernDetails, <dynamic>[
          <String, dynamic>{"positions": $positions, "exact": $western},
        ]);
        return absent;
      },
    ]),
  };
  return absent;
}
