// GENERATED from src/features/synastry/control/compare.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v120_compare_hasUnknownBirthTime(dynamic self, List argv) {
  dynamic $chart = arg(argv, 0);
  return either(
    either(
      either(
        both(hasKey($chart, "timeKnown"), () => (get($chart, "timeKnown") == false)),
        () => (get(get($chart, "bazi"), "status") == "partial"),
      ),
      () => (get(get($chart, "western"), "status") == "partial"),
    ),
    () => invoke(
      <dynamic>[get($chart, "bazi"), get($chart, "ziwei"), get($chart, "western")],
      "some",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $section = arg(argv, 0);
          return both((get($section, "status") == "unavailable"), () => (get($section, "reason") == "ambiguous_time"));
        },
      ],
    ),
  );
  return absent;
}

dynamic v120_compare_elements = <dynamic>["木", "火", "土", "金", "水"];
dynamic v120_compare_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v120_compare_zodiac = <dynamic>["白羊", "金牛", "双子", "巨蟹", "狮子", "处女", "天秤", "天蝎", "射手", "摩羯", "水瓶", "双鱼"];
dynamic v120_compare_compareBaZi(dynamic self, List argv) {
  dynamic $a = arg(argv, 0);
  dynamic $b = arg(argv, 1);
  dynamic $section = <String, dynamic>{
    "system": "bazi",
    "versions": <dynamic>[get($a, "rulesetVersion"), get($b, "rulesetVersion")],
    "evidence": <dynamic>[],
    "coverage": "complete",
  };
  if ((truth((get($a, "status") == "unavailable")) || truth((get($b, "status") == "unavailable")))) {
    return <String, dynamic>{...fields($section), "coverage": "unavailable", "limitation": "至少一方没有可用的八字盘面。"};
  }
  if (truth((get($a, "rulesetVersion") != get($b, "rulesetVersion")))) {
    return <String, dynamic>{...fields($section), "coverage": "unavailable", "limitation": "双方八字排盘口径不同，请按同一版本重算。"};
  }
  if (truth(
    invoke(
      <dynamic>[$a, $b],
      "some",
      <dynamic>[
        (dynamic self, List argv) {
          final temp1 = arg(argv, 0);
          dynamic $status = get(temp1, "status");
          dynamic $pillars = get(temp1, "pillars");
          return either(
            ($status == "partial"),
            () =>
                (get(
                  construct(setFn, <dynamic>[
                    invoke(
                      invoke($pillars, "filter", <dynamic>[
                        (dynamic self, List argv) {
                          final temp3 = arg(argv, 0);
                          dynamic $stem = get(temp3, "stem");
                          dynamic $branch = get(temp3, "branch");
                          return both($stem, () => $branch);
                        },
                      ]),
                      "map",
                      <dynamic>[
                        (dynamic self, List argv) {
                          final temp2 = arg(argv, 0);
                          dynamic $position = get(temp2, "position");
                          return $position;
                        },
                      ],
                    ),
                  ]),
                  "size",
                ) !=
                4),
          );
        },
      ],
    ),
  )) {
    put($section, "coverage", "limited");
    put($section, "limitation", "只比较双方已确认的干支。");
  }
  dynamic $aStem = maybeGet(
    invoke(get($a, "pillars"), "find", <dynamic>[
      (dynamic self, List argv) {
        final temp4 = arg(argv, 0);
        dynamic $position = get(temp4, "position");
        return ($position == "day");
      },
    ]),
    "stem",
  );
  dynamic $bStem = maybeGet(
    invoke(get($b, "pillars"), "find", <dynamic>[
      (dynamic self, List argv) {
        final temp5 = arg(argv, 0);
        dynamic $position = get(temp5, "position");
        return ($position == "day");
      },
    ]),
    "stem",
  );
  dynamic $aElement = (truth($aStem)
      ? invoke(mathClass, "floor", <dynamic>[
          (invoke(v120_compare_stems, "indexOf", <dynamic>[$aStem]) / 2),
        ])
      : (-1));
  dynamic $bElement = (truth($bStem)
      ? invoke(mathClass, "floor", <dynamic>[
          (invoke(v120_compare_stems, "indexOf", <dynamic>[$bStem]) / 2),
        ])
      : (-1));
  if ((((truth($aStem) && truth($bStem)) && truth(relation($aElement, ">=", 0))) &&
      truth(relation($bElement, ">=", 0)))) {
    dynamic $delta = remainder(plus(($bElement - $aElement), 5), 5);
    dynamic $relations = <dynamic>["双方同五行", "A 方五行生 B 方", "A 方五行克 B 方", "B 方五行克 A 方", "B 方五行生 A 方"];
    dynamic $directions = <dynamic>["mutual", "a_to_b", "a_to_b", "b_to_a", "b_to_a"];
    invoke(get($section, "evidence"), "push", <dynamic>[
      <String, dynamic>{
        "rule": "day-stem-elements",
        "direction": get($directions, keyOf($delta)),
        "sources": <dynamic>[
          ["A 日干 ", textOf($aStem), "（", textOf(get(v120_compare_elements, keyOf($aElement))), "）"].join(),
          ["B 日干 ", textOf($bStem), "（", textOf(get(v120_compare_elements, keyOf($bElement))), "）"].join(),
        ],
        "observation": get($relations, keyOf($delta)),
        "facts": <String, dynamic>{"aStem": $aStem, "bStem": $bStem, "relation": $delta},
      },
    ]);
    for (final loop6 in valuesOf(<dynamic>[
      <dynamic>[$aStem, $bStem, "A", "B", "a_to_b"],
      <dynamic>[$bStem, $aStem, "B", "A", "b_to_a"],
    ])) {
      final temp7 = valuesOf(loop6).toList();
      dynamic $observed = arg(temp7, 0);
      dynamic $reference = arg(temp7, 1);
      dynamic $from = arg(temp7, 2);
      dynamic $to = arg(temp7, 3);
      dynamic $direction = arg(temp7, 4);
      {
        dynamic $label = get(get(lunarUtil, "SHI_SHEN"), keyOf(plus($reference, $observed)));
        if (truth($label)) {
          invoke(get($section, "evidence"), "push", <dynamic>[
            <String, dynamic>{
              "rule": "relative-ten-god",
              "direction": $direction,
              "sources": <dynamic>[
                ["", textOf($from), " 日干 ", textOf($observed), ""].join(),
                ["", textOf($to), " 日干 ", textOf($reference), ""].join(),
              ],
              "observation": ["相对十神 · ", textOf($label), ""].join(),
              "facts": <String, dynamic>{"observed": $observed, "reference": $reference, "label": $label},
            },
          ]);
        }
      }
    }
  }
  for (final loop8 in valuesOf(get($a, "pillars"))) {
    dynamic $left = loop8;
    {
      for (final loop9 in valuesOf(get($b, "pillars"))) {
        dynamic $right = loop9;
        {
          dynamic $aBranch = get($left, "branch");
          dynamic $bBranch = get($right, "branch");
          if ((!truth($aBranch) || !truth($bBranch))) {
            continue;
          }
          if (((truth((get($left, "position") == "year")) && truth((get($right, "position") == "month"))) ||
              (truth((get($left, "position") == "month")) && truth((get($right, "position") == "year"))))) {
            invoke(get($section, "evidence"), "push", <dynamic>[
              <String, dynamic>{
                "rule": "bazi-cross-year-month",
                "direction": "mutual",
                "sources": <dynamic>[
                  [
                    "A ",
                    textOf(get(v122_bazi_facts_pillarLabels, keyOf(get($left, "position")))),
                    " ",
                    textOf($aBranch),
                    "",
                  ].join(),
                  [
                    "B ",
                    textOf(get(v122_bazi_facts_pillarLabels, keyOf(get($right, "position")))),
                    " ",
                    textOf($bBranch),
                    "",
                  ].join(),
                ],
                "observation": "双方年月地支对照",
                "facts": <String, dynamic>{
                  "aBranch": $aBranch,
                  "bBranch": $bBranch,
                  "aPosition": get($left, "position"),
                  "bPosition": get($right, "position"),
                },
              },
            ]);
          }
          if (truth(($aBranch == $bBranch))) {
            continue;
          }
          dynamic $matches = (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return both(
              invoke($pair, "includes", <dynamic>[$aBranch]),
              () => invoke($pair, "includes", <dynamic>[$bBranch]),
            );
          };
          dynamic $union = invoke(v122_bazi_facts_branchUnions, "some", <dynamic>[$matches]);
          if ((!truth($union) && !truth(invoke(v122_bazi_facts_branchOppositions, "some", <dynamic>[$matches])))) {
            continue;
          }
          invoke(get($section, "evidence"), "push", <dynamic>[
            <String, dynamic>{
              "rule": (truth($union) ? "branch-union" : "branch-opposition"),
              "direction": "mutual",
              "sources": <dynamic>[
                [
                  "A ",
                  textOf(get(v122_bazi_facts_pillarLabels, keyOf(get($left, "position")))),
                  " ",
                  textOf(get($left, "branch")),
                  "",
                ].join(),
                [
                  "B ",
                  textOf(get(v122_bazi_facts_pillarLabels, keyOf(get($right, "position")))),
                  " ",
                  textOf(get($right, "branch")),
                  "",
                ].join(),
              ],
              "observation": (truth($union) ? "地支六合" : "地支六冲"),
              "facts": <String, dynamic>{
                "aBranch": $aBranch,
                "bBranch": $bBranch,
                "aPosition": get($left, "position"),
                "bPosition": get($right, "position"),
              },
            },
          ]);
        }
      }
    }
  }
  dynamic $details = callFn(v122_bazi_facts_compareBaZiDetails, <dynamic>[$a, $b]);
  invoke(get($section, "evidence"), "push", <dynamic>[...valuesOf(get($details, "evidence"))]);
  dynamic $unknownMarkers = invoke(
    <dynamic>[$a, $b],
    "some",
    <dynamic>[
      (dynamic self, List argv) {
        final temp10 = arg(argv, 0);
        dynamic $pillars = get(temp10, "pillars");
        return invoke($pillars, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pillar = arg(argv, 0);
            return (!truth(get($pillar, "shenShaComplete")));
          },
        ]);
      },
    ],
  );
  put($section, "unavailableRules", <dynamic>[
    ...valuesOf(
      (!truth(get($details, "strengthAvailable"))
          ? <dynamic>["day-master-strength-context", "cross-pillar-ten-god"]
          : <dynamic>[]),
    ),
    ...valuesOf((truth($unknownMarkers) ? <dynamic>["cross-branch-natal-marker"] : <dynamic>[])),
  ]);
  put($section, "coverageNotes", <dynamic>[
    ...valuesOf((!truth(get($details, "strengthAvailable")) ? <dynamic>["需要双方完整四柱与藏干，才能完整对照日主强弱和十神条件。"] : <dynamic>[])),
    ...valuesOf((truth($unknownMarkers) ? <dynamic>["部分本命神煞缺少已确认的标记。"] : <dynamic>[])),
  ]);
  return $section;
  return absent;
}

dynamic v120_compare_compareZiwei(dynamic self, List argv) {
  dynamic $a = arg(argv, 0);
  dynamic $b = arg(argv, 1);
  dynamic $section = <String, dynamic>{
    "system": "ziwei",
    "versions": <dynamic>[get($a, "rulesetVersion"), get($b, "rulesetVersion")],
    "evidence": <dynamic>[],
    "coverage": "complete",
  };
  if ((truth((get($a, "status") != "complete")) || truth((get($b, "status") != "complete")))) {
    return <String, dynamic>{...fields($section), "coverage": "unavailable", "limitation": "双方均有可确定的十二宫盘时，才能按地支对照宫位。"};
  }
  if (truth((get($a, "rulesetVersion") != get($b, "rulesetVersion")))) {
    return <String, dynamic>{...fields($section), "coverage": "unavailable", "limitation": "双方紫微安星口径不同，请按同一版本重算。"};
  }
  dynamic $aPalaces = callFn(v123_ziwei_facts_knownPalaces, <dynamic>[$a]);
  dynamic $bPalaces = callFn(v123_ziwei_facts_knownPalaces, <dynamic>[$b]);
  if ((truth((get($aPalaces, "size") != 12)) || truth((get($bPalaces, "size") != 12)))) {
    put($section, "coverage", "limited");
    put($section, "limitation", "仅对照双方可唯一定位的紫微宫位。");
  }
  dynamic $mapPalaces(dynamic self, List argv) {
    dynamic $source = arg(argv, 0);
    dynamic $sourcePalaces = arg(argv, 1);
    dynamic $targetPalaces = arg(argv, 2);
    dynamic $from = arg(argv, 3);
    dynamic $to = arg(argv, 4);
    dynamic $direction = (truth(($from == "A")) ? "a_to_b" : "b_to_a");
    dynamic $evidence = <dynamic>[];
    for (final loop11 in valuesOf(<dynamic>[
      <dynamic>["命宫", get($source, "lifePalaceBranch")],
      <dynamic>["身宫", get($source, "bodyPalaceBranch")],
    ])) {
      final temp12 = valuesOf(loop11).toList();
      dynamic $name = arg(temp12, 0);
      dynamic $branch = arg(temp12, 1);
      {
        dynamic $match = (truth(invoke($sourcePalaces, "has", <dynamic>[$branch]))
            ? invoke($targetPalaces, "get", <dynamic>[$branch])
            : absent);
        if (!truth($match)) {
          continue;
        }
        invoke($evidence, "push", <dynamic>[
          <String, dynamic>{
            "rule": "ziwei-palace-by-branch",
            "direction": $direction,
            "sources": <dynamic>[
              ["", textOf($from), " ", textOf($name), " · ", textOf($branch), ""].join(),
              [
                "",
                textOf($to),
                " ",
                textOf(get($match, "name")),
                " · ",
                textOf(get($match, "earthlyBranch")),
                "",
              ].join(),
            ],
            "observation": "按宫位地支对照",
            "facts": <String, dynamic>{"source": $name, "target": get($match, "name"), "branch": $branch},
          },
        ]);
      }
    }
    for (final loop13 in valuesOf(invoke($sourcePalaces, "values", <dynamic>[]))) {
      dynamic $palace = loop13;
      {
        dynamic $match = invoke($targetPalaces, "get", <dynamic>[get($palace, "earthlyBranch")]);
        if (!truth($match)) {
          continue;
        }
        for (final loop14 in valuesOf(<dynamic>[
          ...valuesOf(get($palace, "majorStars")),
          ...valuesOf(get($palace, "minorStars")),
          ...valuesOf(get($palace, "adjectiveStars")),
        ])) {
          dynamic $star = loop14;
          {
            if (!truth(get($star, "mutagen"))) {
              continue;
            }
            invoke($evidence, "push", <dynamic>[
              <String, dynamic>{
                "rule": "ziwei-transformation-by-branch",
                "direction": $direction,
                "sources": <dynamic>[
                  ["", textOf($from), " ", textOf(get($palace, "name")), " · ", textOf(get($star, "name")), ""].join(),
                  [
                    "",
                    textOf($to),
                    " ",
                    textOf(get($match, "name")),
                    " · ",
                    textOf(get($match, "earthlyBranch")),
                    "",
                  ].join(),
                ],
                "observation": ["原盘标记：化", textOf(get($star, "mutagen")), ""].join(),
                "facts": <String, dynamic>{
                  "source": get($palace, "name"),
                  "target": get($match, "name"),
                  "branch": get($palace, "earthlyBranch"),
                  "star": get($star, "name"),
                  "marker": get($star, "mutagen"),
                },
              },
            ]);
          }
        }
      }
    }
    return $evidence;
    return absent;
  }

  invoke(get($section, "evidence"), "push", <dynamic>[
    ...valuesOf(callFn($mapPalaces, <dynamic>[$a, $aPalaces, $bPalaces, "A", "B"])),
    ...valuesOf(callFn($mapPalaces, <dynamic>[$b, $bPalaces, $aPalaces, "B", "A"])),
  ]);
  dynamic $left = callFn(v123_ziwei_facts_compareZiweiDetails, <dynamic>[$a, $b, "A"]);
  dynamic $right = callFn(v123_ziwei_facts_compareZiweiDetails, <dynamic>[$b, $a, "B"]);
  invoke(get($section, "evidence"), "push", <dynamic>[
    ...valuesOf(get($left, "evidence")),
    ...valuesOf(get($right, "evidence")),
  ]);
  if ((!truth(get($left, "flightsAvailable")) || !truth(get($right, "flightsAvailable")))) {
    put($section, "unavailableRules", <dynamic>["ziwei-palace-stem-flight-overlay"]);
    put($section, "coverageNotes", <dynamic>["部分或全部宫干飞化落点暂不可用，需完整宫干、同口径四化及星曜落点。"]);
  }
  return $section;
  return absent;
}

dynamic v120_compare_compareWestern(dynamic self, List argv) {
  dynamic $left = arg(argv, 0);
  dynamic $right = arg(argv, 1);
  dynamic $section = <String, dynamic>{
    "system": "western",
    "versions": <dynamic>[get($left, "rulesetVersion"), get($right, "rulesetVersion")],
    "evidence": <dynamic>[],
    "coverage": "complete",
  };
  if ((truth((get($left, "status") == "unavailable")) || truth((get($right, "status") == "unavailable")))) {
    return <String, dynamic>{...fields($section), "coverage": "unavailable", "limitation": "至少一方没有可用的西方星盘。"};
  }
  if (((truth((get($left, "rulesetVersion") != get($right, "rulesetVersion"))) ||
          truth((get($left, "zodiac") != get($right, "zodiac")))) ||
      truth((get($left, "houseSystem") != get($right, "houseSystem"))))) {
    return <String, dynamic>{...fields($section), "coverage": "unavailable", "limitation": "双方西占的黄道、宫制或排盘规则不同。"};
  }
  if ((truth((get($left, "status") != "complete")) || truth((get($right, "status") != "complete")))) {
    put($section, "coverage", "limited");
    put($section, "limitation", "出生时刻不完整，仅对照已确认的天体星座。");
    dynamic $rightSigns = callFn(v124_western_facts_knownSigns, <dynamic>[$right]);
    for (final loop15 in valuesOf(callFn(v124_western_facts_knownSigns, <dynamic>[$left]))) {
      final temp16 = valuesOf(loop15).toList();
      dynamic $planet = arg(temp16, 0);
      dynamic $aSign = arg(temp16, 1);
      {
        dynamic $bSign = invoke($rightSigns, "get", <dynamic>[$planet]);
        if (truth(($bSign == absent))) {
          continue;
        }
        dynamic $name = get(v124_western_facts_planetLabels, keyOf($planet));
        invoke(get($section, "evidence"), "push", <dynamic>[
          <String, dynamic>{
            "rule": "western-signs",
            "direction": "mutual",
            "sources": <dynamic>[
              ["A ", textOf($name), " · ", textOf(get(v120_compare_zodiac, keyOf($aSign))), ""].join(),
              ["B ", textOf($name), " · ", textOf(get(v120_compare_zodiac, keyOf($bSign))), ""].join(),
            ],
            "observation": "星座对照",
            "facts": <String, dynamic>{"planet": $planet, "aSign": $aSign, "bSign": $bSign},
          },
        ]);
      }
    }
    return $section;
  }
  dynamic $a = callFn(v124_western_facts_knownLongitudes, <dynamic>[$left]);
  dynamic $b = callFn(v124_western_facts_knownLongitudes, <dynamic>[$right]);
  if (truth(
    invoke(
      <dynamic>[$a, $b],
      "some",
      <dynamic>[
        (dynamic self, List argv) {
          final temp17 = arg(argv, 0);
          dynamic $positions = get(temp17, "positions");
          return (get($positions, "length") !=
              get(invoke(objectClass, "keys", <dynamic>[v124_western_facts_planetLabels]), "length"));
        },
      ],
    ),
  )) {
    put($section, "coverage", "limited");
    put($section, "limitation", "仅对照盘面中可确认唯一黄经的天体。");
  }
  dynamic $overlays(dynamic self, List argv) {
    dynamic $source = arg(argv, 0);
    dynamic $target = arg(argv, 1);
    dynamic $from = arg(argv, 2);
    dynamic $to = arg(argv, 3);
    if (!truth(invoke(numberFn, "isFinite", <dynamic>[get($target, "ascendant")]))) {
      return <dynamic>[];
    }
    return invoke(get($source, "positions"), "map", <dynamic>[
      (dynamic self, List argv) {
        final temp18 = arg(argv, 0);
        dynamic $planet = get(temp18, "planet");
        dynamic $longitude = get(temp18, "longitude");
        dynamic $house = plus(
          remainder(
            plus(
              (callFn(v124_western_facts_signIndex, <dynamic>[$longitude]) -
                  callFn(v124_western_facts_signIndex, <dynamic>[get($target, "ascendant")])),
              12,
            ),
            12,
          ),
          1,
        );
        return <String, dynamic>{
          "rule": "western-whole-sign-overlay",
          "direction": (truth(($from == "A")) ? "a_to_b" : "b_to_a"),
          "sources": <dynamic>[
            [
              "",
              textOf($from),
              " ",
              textOf(get(v124_western_facts_planetLabels, keyOf($planet))),
              " · ",
              textOf(invoke($longitude, "toFixed", <dynamic>[2])),
              "°",
            ].join(),
            ["", textOf($to), " 第 ", textOf($house), " 宫"].join(),
          ],
          "observation": "热带黄道整宫制落宫",
          "facts": <String, dynamic>{
            "planet": $planet,
            "longitude": $longitude,
            "house": $house,
            "targetAscendant": get($target, "ascendant"),
          },
        };
        return absent;
      },
    ]);
    return absent;
  }

  for (final loop19 in valuesOf(get($a, "positions"))) {
    dynamic $left = loop19;
    {
      dynamic $right = invoke(get($b, "positions"), "find", <dynamic>[
        (dynamic self, List argv) {
          final temp20 = arg(argv, 0);
          dynamic $planet = get(temp20, "planet");
          return ($planet == get($left, "planet"));
        },
      ]);
      if (!truth($right)) {
        continue;
      }
      dynamic $measurement = callFn(v124_western_facts_measureLongitudes, <dynamic>[
        get($left, "longitude"),
        get($right, "longitude"),
      ]);
      if (!truth($measurement)) {
        continue;
      }
      final temp21 = $measurement;
      dynamic $firstLongitude = get(temp21, "firstLongitude");
      dynamic $secondLongitude = get(temp21, "secondLongitude");
      dynamic $degrees = get(temp21, "degrees");
      dynamic $name = get(v124_western_facts_planetLabels, keyOf(get($left, "planet")));
      invoke(get($section, "evidence"), "push", <dynamic>[
        <String, dynamic>{
          "rule": "western-matching-planet-angle",
          "direction": "mutual",
          "sources": <dynamic>[
            [
              "A ",
              textOf($name),
              " · ",
              textOf(invoke(get($left, "longitude"), "toFixed", <dynamic>[2])),
              "°",
            ].join(),
            [
              "B ",
              textOf($name),
              " · ",
              textOf(invoke(get($right, "longitude"), "toFixed", <dynamic>[2])),
              "°",
            ].join(),
          ],
          "observation": [
            "同名天体角距 ",
            textOf(invoke($degrees, "toFixed", <dynamic>[2])),
            "°",
          ].join(),
          "facts": <String, dynamic>{
            "planet": get($left, "planet"),
            "aLongitude": $firstLongitude,
            "bLongitude": $secondLongitude,
            "degrees": $degrees,
          },
        },
      ]);
    }
  }
  for (final loop22 in valuesOf(get($a, "positions"))) {
    dynamic $left = loop22;
    {
      for (final loop23 in valuesOf(get($b, "positions"))) {
        dynamic $right = loop23;
        {
          dynamic $match = callFn(v124_western_facts_findAspect, <dynamic>[
            get($left, "longitude"),
            get($right, "longitude"),
          ]);
          if (!truth($match)) {
            continue;
          }
          final temp24 = get($match, "facts");
          dynamic $degrees = get(temp24, "degrees");
          dynamic $deviation = get(temp24, "deviation");
          dynamic $orb = get(temp24, "orb");
          dynamic $sources = <dynamic>[
            [
              "A ",
              textOf(get(v124_western_facts_planetLabels, keyOf(get($left, "planet")))),
              " · ",
              textOf(invoke(get($left, "longitude"), "toFixed", <dynamic>[2])),
              "°",
            ].join(),
            [
              "B ",
              textOf(get(v124_western_facts_planetLabels, keyOf(get($right, "planet")))),
              " · ",
              textOf(invoke(get($right, "longitude"), "toFixed", <dynamic>[2])),
              "°",
            ].join(),
          ];
          dynamic $facts = <String, dynamic>{
            "aPlanet": get($left, "planet"),
            "bPlanet": get($right, "planet"),
            "aLongitude": get($match, "firstLongitude"),
            "bLongitude": get($match, "secondLongitude"),
            ...fields(get($match, "facts")),
          };
          invoke(get($section, "evidence"), "push", <dynamic>[
            <String, dynamic>{
              "rule": "western-cross-aspect",
              "direction": "mutual",
              "sources": $sources,
              "observation": [
                "",
                textOf(get($match, "label")),
                " · 角距 ",
                textOf(invoke($degrees, "toFixed", <dynamic>[2])),
                "° · 偏差 ",
                textOf(invoke($deviation, "toFixed", <dynamic>[2])),
                "° / 容许 ",
                textOf($orb),
                "°",
              ].join(),
              "facts": $facts,
            },
          ]);
          dynamic $sunSide = ((truth((get($left, "planet") == "Sun")) && truth((get($right, "planet") == "Saturn")))
              ? "A"
              : ((truth((get($left, "planet") == "Saturn")) && truth((get($right, "planet") == "Sun"))) ? "B" : null));
          if ((truth($sunSide) && truth((get(get($match, "facts"), "angle") == 0)))) {
            invoke(get($section, "evidence"), "push", <dynamic>[
              <String, dynamic>{
                "rule": "western-sun-saturn-contact",
                "direction": (truth(($sunSide == "A")) ? "a_to_b" : "b_to_a"),
                "sources": $sources,
                "observation": ["", textOf($sunSide), " 方太阳合相对方土星"].join(),
                "facts": $facts,
              },
            ]);
          }
        }
      }
    }
  }
  invoke(get($section, "evidence"), "push", <dynamic>[
    ...valuesOf(callFn($overlays, <dynamic>[$a, $b, "A", "B"])),
    ...valuesOf(callFn($overlays, <dynamic>[$b, $a, "B", "A"])),
  ]);
  invoke(get($section, "evidence"), "push", <dynamic>[
    ...valuesOf(callFn(v124_western_facts_compareClassicalPlaces, <dynamic>[$a, $b])),
  ]);
  dynamic $details = callFn(v124_western_facts_compareWesternDetails, <dynamic>[$a, $b]);
  invoke(get($section, "evidence"), "push", <dynamic>[...valuesOf(get($details, "evidence"))]);
  put($section, "unavailableRules", <dynamic>[
    ...valuesOf(
      (!truth(get($details, "axesAvailable"))
          ? <dynamic>["western-planet-to-axis", "western-axis-aspect"]
          : <dynamic>[]),
    ),
    ...valuesOf(
      (!truth(get($details, "rulersAvailable"))
          ? <dynamic>["western-house-ruler-overlay", "western-house-ruler-aspect", "western-ruler-to-ruler"]
          : <dynamic>[]),
    ),
    ...valuesOf(
      ((!truth(invoke(numberFn, "isFinite", <dynamic>[get($a, "ascendant")])) ||
              !truth(invoke(numberFn, "isFinite", <dynamic>[get($b, "ascendant")])))
          ? <dynamic>["western-whole-sign-overlay"]
          : <dynamic>[]),
    ),
  ]);
  put($section, "coverageNotes", <dynamic>[
    ...valuesOf((!truth(get($details, "axesAvailable")) ? <dynamic>["部分轴点缺少有效坐标。"] : <dynamic>[])),
    ...valuesOf((!truth(get($details, "rulersAvailable")) ? <dynamic>["部分宫主星缺少有效坐标。"] : <dynamic>[])),
  ]);
  return $section;
  return absent;
}

dynamic v120_compare_compareCharts(dynamic self, List argv) {
  dynamic $a = arg(argv, 0);
  dynamic $b = arg(argv, 1);
  if (((truth((get($b, "mode") == "account_owner")) || truth((get($a, "mode") == "invited_account"))) ||
      (truth((get($a, "mode") == "manual_subject")) && truth((get($b, "mode") != "manual_subject"))))) {
    throw construct(errorFn, <dynamic>["请选择本人盘面及一份对方盘面。"]);
  }
  if ((truth((get($a, "chart") == get($b, "chart"))) ||
      ((truth(hasKey(get($a, "chart"), "snapshotId")) && truth(hasKey(get($b, "chart"), "snapshotId"))) &&
          truth((get(get($a, "chart"), "snapshotId") == get(get($b, "chart"), "snapshotId")))))) {
    throw construct(errorFn, <dynamic>["请分别选择 A 方和 B 方盘面。"]);
  }
  return <String, dynamic>{
    "rulesVersion": v121_comparison_comparisonRulesVersion,
    "a": $a,
    "b": $b,
    "sections": callFn(v125_enrich_comparison_enrichComparison, <dynamic>[
      get($a, "chart"),
      get($b, "chart"),
      <dynamic>[
        callFn(v120_compare_compareBaZi, <dynamic>[get(get($a, "chart"), "bazi"), get(get($b, "chart"), "bazi")]),
        callFn(v120_compare_compareZiwei, <dynamic>[get(get($a, "chart"), "ziwei"), get(get($b, "chart"), "ziwei")]),
        callFn(v120_compare_compareWestern, <dynamic>[
          get(get($a, "chart"), "western"),
          get(get($b, "chart"), "western"),
        ]),
      ],
    ]),
  };
  return absent;
}
