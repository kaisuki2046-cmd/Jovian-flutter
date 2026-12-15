// GENERATED from src/features/synastry/control/western-facts.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v124_western_facts_planetLabels = <String, dynamic>{
  "Sun": "太阳",
  "Moon": "月亮",
  "Mercury": "水星",
  "Venus": "金星",
  "Mars": "火星",
  "Jupiter": "木星",
  "Saturn": "土星",
  "Uranus": "天王星",
  "Neptune": "海王星",
  "Pluto": "冥王星",
};
dynamic v124_western_facts_normalize = (dynamic self, List argv) {
  dynamic $angle = arg(argv, 0);
  return remainder(plus(remainder($angle, 360), 360), 360);
};
dynamic v124_western_facts_signIndex = (dynamic self, List argv) {
  dynamic $longitude = arg(argv, 0);
  return invoke(mathClass, "floor", <dynamic>[
    (callFn(v124_western_facts_normalize, <dynamic>[$longitude]) / 30),
  ]);
};
dynamic v124_western_facts_angularDistance = (dynamic self, List argv) {
  dynamic $a = arg(argv, 0);
  dynamic $b = arg(argv, 1);
  return invoke(mathClass, "abs", <dynamic>[
    (callFn(v124_western_facts_normalize, <dynamic>[plus(($a - $b), 180)]) - 180),
  ]);
};
dynamic v124_western_facts_signAspect = (dynamic self, List argv) {
  dynamic $first = arg(argv, 0);
  dynamic $second = arg(argv, 1);
  return callFn(v124_western_facts_angularDistance, <dynamic>[($first * 30), ($second * 30)]);
};
dynamic v124_western_facts_aspectComparisonEpsilon = 1e-9;
dynamic v124_western_facts_aspects = <dynamic>[
  <dynamic>[0, 6, "合相"],
  <dynamic>[60, 4, "六合相"],
  <dynamic>[90, 5, "四分相"],
  <dynamic>[120, 5, "三分相"],
  <dynamic>[180, 6, "对分相"],
];
dynamic v124_western_facts_rulers = <dynamic>[
  "Mars",
  "Venus",
  "Mercury",
  "Moon",
  "Sun",
  "Mercury",
  "Venus",
  "Mars",
  "Jupiter",
  "Saturn",
  "Saturn",
  "Jupiter",
];
dynamic v124_western_facts_rulership = "traditional-domicile-v1";
dynamic v124_western_facts_traditionalSignRuler = (dynamic self, List argv) {
  dynamic $sign = arg(argv, 0);
  return get(v124_western_facts_rulers, keyOf($sign));
};
dynamic v124_western_facts_canonicalLongitude = (dynamic self, List argv) {
  dynamic $longitude = arg(argv, 0);
  return ((truth(relation($longitude, ">=", 0)) && truth(relation($longitude, "<", 360)))
      ? $longitude
      : callFn(v124_western_facts_normalize, <dynamic>[$longitude]));
};
dynamic v124_western_facts_uniqueMeasurements(dynamic self, List argv) {
  dynamic $positions = arg(argv, 0);
  dynamic $read = arg(argv, 1);
  dynamic $byPlanet = construct(mapFn, <dynamic>[]);
  for (final loop1 in valuesOf($positions)) {
    dynamic $item = loop1;
    {
      if (!truth(invoke(objectClass, "hasOwn", <dynamic>[v124_western_facts_planetLabels, get($item, "planet")]))) {
        continue;
      }
      dynamic $value = callFn($read, <dynamic>[$item]);
      if (truth(($value == absent))) {
        continue;
      }
      dynamic $previous = invoke($byPlanet, "get", <dynamic>[get($item, "planet")]);
      invoke($byPlanet, "set", <dynamic>[
        get($item, "planet"),
        ((truth(($previous == absent)) || truth(($previous == $value))) ? $value : null),
      ]);
    }
  }
  return invoke(
    <dynamic>[...valuesOf($byPlanet)],
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        final temp2 = valuesOf(arg(argv, 0)).toList();
        dynamic $planet = arg(temp2, 0);
        dynamic $value = arg(temp2, 1);
        return (truth(($value == null))
            ? <dynamic>[]
            : <dynamic>[
                <String, dynamic>{"planet": $planet, "value": $value},
              ]);
      },
    ],
  );
  return absent;
}

dynamic v124_western_facts_knownLongitudes(dynamic self, List argv) {
  dynamic $chart = arg(argv, 0);
  dynamic $positions = invoke(
    callFn(v124_western_facts_uniqueMeasurements, <dynamic>[
      get($chart, "positions"),
      (dynamic self, List argv) {
        final temp4 = arg(argv, 0);
        dynamic $longitude = get(temp4, "longitude");
        return (truth(invoke(numberFn, "isFinite", <dynamic>[$longitude]))
            ? callFn(v124_western_facts_canonicalLongitude, <dynamic>[$longitude])
            : absent);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp3 = arg(argv, 0);
        dynamic $planet = get(temp3, "planet");
        dynamic $value = get(temp3, "value");
        return <String, dynamic>{"planet": $planet, "longitude": $value};
      },
    ],
  );
  final temp5 = $chart;
  dynamic $ascendant = get(temp5, "ascendant");
  dynamic $midheaven = get(temp5, "midheaven");
  return <String, dynamic>{
    ...fields($chart),
    "positions": $positions,
    "ascendant": (truth(invoke(numberFn, "isFinite", <dynamic>[$ascendant]))
        ? callFn(v124_western_facts_canonicalLongitude, <dynamic>[$ascendant])
        : $ascendant),
    "midheaven": (truth(invoke(numberFn, "isFinite", <dynamic>[$midheaven]))
        ? callFn(v124_western_facts_canonicalLongitude, <dynamic>[$midheaven])
        : $midheaven),
  };
  return absent;
}

dynamic v124_western_facts_knownSigns(dynamic self, List argv) {
  dynamic $chart = arg(argv, 0);
  return (truth((get($chart, "status") == "complete"))
      ? construct(mapFn, <dynamic>[
          invoke(get(callFn(v124_western_facts_knownLongitudes, <dynamic>[$chart]), "positions"), "map", <dynamic>[
            (dynamic self, List argv) {
              final temp6 = arg(argv, 0);
              dynamic $planet = get(temp6, "planet");
              dynamic $longitude = get(temp6, "longitude");
              return <dynamic>[
                $planet,
                callFn(v124_western_facts_signIndex, <dynamic>[$longitude]),
              ];
            },
          ]),
        ])
      : construct(mapFn, <dynamic>[
          invoke(
            callFn(v124_western_facts_uniqueMeasurements, <dynamic>[
              get($chart, "positions"),
              (dynamic self, List argv) {
                final temp8 = arg(argv, 0);
                dynamic $signIndex = get(temp8, "signIndex");
                return (((truth(invoke(numberFn, "isInteger", <dynamic>[$signIndex])) &&
                            truth(relation($signIndex, ">=", 0))) &&
                        truth(relation($signIndex, "<", 12)))
                    ? $signIndex
                    : absent);
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                final temp7 = arg(argv, 0);
                dynamic $planet = get(temp7, "planet");
                dynamic $value = get(temp7, "value");
                return <dynamic>[$planet, $value];
              },
            ],
          ),
        ]));
  return absent;
}

dynamic v124_western_facts_measureLongitudes(dynamic self, List argv) {
  dynamic $first = arg(argv, 0);
  dynamic $second = arg(argv, 1);
  if ((!truth(invoke(numberFn, "isFinite", <dynamic>[$first])) ||
      !truth(invoke(numberFn, "isFinite", <dynamic>[$second])))) {
    return null;
  }
  dynamic $firstLongitude = callFn(v124_western_facts_canonicalLongitude, <dynamic>[$first]);
  dynamic $secondLongitude = callFn(v124_western_facts_canonicalLongitude, <dynamic>[$second]);
  return <String, dynamic>{
    "firstLongitude": $firstLongitude,
    "secondLongitude": $secondLongitude,
    "degrees": callFn(v124_western_facts_angularDistance, <dynamic>[$firstLongitude, $secondLongitude]),
  };
  return absent;
}

dynamic v124_western_facts_findAspect(dynamic self, List argv) {
  dynamic $first = arg(argv, 0);
  dynamic $second = arg(argv, 1);
  dynamic $measurement = callFn(v124_western_facts_measureLongitudes, <dynamic>[$first, $second]);
  if (!truth($measurement)) {
    return null;
  }
  final temp9 = $measurement;
  dynamic $firstLongitude = get(temp9, "firstLongitude");
  dynamic $secondLongitude = get(temp9, "secondLongitude");
  dynamic $degrees = get(temp9, "degrees");
  dynamic $match = invoke(v124_western_facts_aspects, "find", <dynamic>[
    (dynamic self, List argv) {
      final temp10 = valuesOf(arg(argv, 0)).toList();
      dynamic $angle = arg(temp10, 0);
      dynamic $orb = arg(temp10, 1);
      return relation(
        invoke(mathClass, "abs", <dynamic>[($degrees - $angle)]),
        "<=",
        plus($orb, v124_western_facts_aspectComparisonEpsilon),
      );
    },
  ]);
  if (!truth($match)) {
    return null;
  }
  final temp11 = valuesOf($match).toList();
  dynamic $angle = arg(temp11, 0);
  dynamic $orb = arg(temp11, 1);
  dynamic $label = arg(temp11, 2);
  dynamic $deviation = invoke(mathClass, "abs", <dynamic>[($degrees - $angle)]);
  return <String, dynamic>{
    "label": $label,
    "firstLongitude": $firstLongitude,
    "secondLongitude": $secondLongitude,
    "facts": <String, dynamic>{"degrees": $degrees, "deviation": $deviation, "angle": $angle, "orb": $orb},
  };
  return absent;
}

dynamic v124_western_facts_compareClassicalPlaces(dynamic self, List argv) {
  dynamic $a = arg(argv, 0);
  dynamic $b = arg(argv, 1);
  dynamic $luminaries = (dynamic self, List argv) {
    dynamic $chart = arg(argv, 0);
    return <String, dynamic>{
      "Sun": maybeGet(
        invoke(get($chart, "positions"), "find", <dynamic>[
          (dynamic self, List argv) {
            final temp12 = arg(argv, 0);
            dynamic $planet = get(temp12, "planet");
            return ($planet == "Sun");
          },
        ]),
        "longitude",
      ),
      "Moon": maybeGet(
        invoke(get($chart, "positions"), "find", <dynamic>[
          (dynamic self, List argv) {
            final temp13 = arg(argv, 0);
            dynamic $planet = get(temp13, "planet");
            return ($planet == "Moon");
          },
        ]),
        "longitude",
      ),
    };
  };
  dynamic $left = callFn($luminaries, <dynamic>[$a]);
  dynamic $right = callFn($luminaries, <dynamic>[$b]);
  dynamic $evidence = <dynamic>[];
  for (final loop14 in valuesOf(<dynamic>[
    <dynamic>["Sun", "Moon"],
    <dynamic>["Moon", "Sun"],
  ])) {
    final temp15 = valuesOf(loop14).toList();
    dynamic $aBody = arg(temp15, 0);
    dynamic $bBody = arg(temp15, 1);
    {
      dynamic $first = get($left, keyOf($aBody));
      dynamic $second = get($right, keyOf($bBody));
      if ((truth(($first == absent)) || truth(($second == absent)))) {
        continue;
      }
      dynamic $aSign = callFn(v124_western_facts_signIndex, <dynamic>[$first]);
      dynamic $bSign = callFn(v124_western_facts_signIndex, <dynamic>[$second]);
      invoke($evidence, "push", <dynamic>[
        <String, dynamic>{
          "rule": "western-luminary-sign-aspect",
          "direction": "mutual",
          "sources": <dynamic>[
            plus("A ", get(v124_western_facts_planetLabels, keyOf($aBody))),
            plus("B ", get(v124_western_facts_planetLabels, keyOf($bBody))),
          ],
          "observation": "双盘日月星座角距",
          "facts": <String, dynamic>{
            "aBody": $aBody,
            "bBody": $bBody,
            "aSign": $aSign,
            "bSign": $bSign,
            "angle": callFn(v124_western_facts_signAspect, <dynamic>[$aSign, $bSign]),
          },
        },
      ]);
    }
  }
  dynamic $ascending = callFn(v124_western_facts_measureLongitudes, <dynamic>[
    get($a, "ascendant"),
    get($b, "ascendant"),
  ]);
  if (!truth($ascending)) {
    return $evidence;
  }
  dynamic $aAscSign = callFn(v124_western_facts_signIndex, <dynamic>[get($ascending, "firstLongitude")]);
  dynamic $bAscSign = callFn(v124_western_facts_signIndex, <dynamic>[get($ascending, "secondLongitude")]);
  invoke($evidence, "push", <dynamic>[
    <String, dynamic>{
      "rule": "western-ascendant-sign-comparison",
      "direction": "mutual",
      "observation": "双方上升星座对照",
      "sources": <dynamic>["A 上升点", "B 上升点"],
      "facts": <String, dynamic>{
        "aLongitude": get($ascending, "firstLongitude"),
        "bLongitude": get($ascending, "secondLongitude"),
        "aAscSign": $aAscSign,
        "bAscSign": $bAscSign,
        "sameSign": callFn(numberFn, <dynamic>[($aAscSign == $bAscSign)]),
      },
    },
  ]);
  if ((((truth((get($left, "Sun") == absent)) || truth((get($left, "Moon") == absent))) ||
          truth((get($right, "Sun") == absent))) ||
      truth((get($right, "Moon") == absent)))) {
    return $evidence;
  }
  dynamic $aFortune = callFn(v124_western_facts_normalize, <dynamic>[
    (plus(get($a, "ascendant"), get($left, "Moon")) - get($left, "Sun")),
  ]);
  dynamic $bFortune = callFn(v124_western_facts_normalize, <dynamic>[
    (plus(get($b, "ascendant"), get($right, "Moon")) - get($right, "Sun")),
  ]);
  dynamic $aSunSign = callFn(v124_western_facts_signIndex, <dynamic>[get($left, "Sun")]);
  dynamic $bSunSign = callFn(v124_western_facts_signIndex, <dynamic>[get($right, "Sun")]);
  dynamic $aMoonSign = callFn(v124_western_facts_signIndex, <dynamic>[get($left, "Moon")]);
  dynamic $bMoonSign = callFn(v124_western_facts_signIndex, <dynamic>[get($right, "Moon")]);
  dynamic $aFortuneSign = callFn(v124_western_facts_signIndex, <dynamic>[$aFortune]);
  dynamic $bFortuneSign = callFn(v124_western_facts_signIndex, <dynamic>[$bFortune]);
  dynamic $sameSignCount = get(
    invoke(
      <dynamic>[
        <dynamic>[$aSunSign, $bSunSign],
        <dynamic>[$aMoonSign, $bMoonSign],
        <dynamic>[$aAscSign, $bAscSign],
        <dynamic>[$aFortuneSign, $bFortuneSign],
      ],
      "filter",
      <dynamic>[
        (dynamic self, List argv) {
          final temp16 = valuesOf(arg(argv, 0)).toList();
          dynamic $first = arg(temp16, 0);
          dynamic $second = arg(temp16, 1);
          return ($first == $second);
        },
      ],
    ),
    "length",
  );
  invoke($evidence, "push", <dynamic>[
    <String, dynamic>{
      "rule": "western-four-places-by-sign",
      "direction": "mutual",
      "observation": "双盘日月、上升及福点的星座对照",
      "sources": <dynamic>["A 日月、上升及福点", "B 日月、上升及福点"],
      "facts": <String, dynamic>{
        "aSunSign": $aSunSign,
        "bSunSign": $bSunSign,
        "aMoonSign": $aMoonSign,
        "bMoonSign": $bMoonSign,
        "aAscSign": $aAscSign,
        "bAscSign": $bAscSign,
        "aFortuneSign": $aFortuneSign,
        "bFortuneSign": $bFortuneSign,
        "sameSignCount": $sameSignCount,
      },
    },
  ]);
  return $evidence;
  return absent;
}

dynamic v124_western_facts_axes(dynamic self, List argv) {
  dynamic $chart = arg(argv, 0);
  return invoke(
    <dynamic>[
      <String, dynamic>{"axis": "ASC", "label": "上升点", "longitude": get($chart, "ascendant")},
      <String, dynamic>{
        "axis": "DSC",
        "label": "下降点",
        "longitude": (truth(invoke(numberFn, "isFinite", <dynamic>[get($chart, "ascendant")]))
            ? callFn(v124_western_facts_normalize, <dynamic>[plus(get($chart, "ascendant"), 180)])
            : double.nan),
      },
      <String, dynamic>{"axis": "MC", "label": "天顶", "longitude": get($chart, "midheaven")},
      <String, dynamic>{
        "axis": "IC",
        "label": "天底",
        "longitude": (truth(invoke(numberFn, "isFinite", <dynamic>[get($chart, "midheaven")]))
            ? callFn(v124_western_facts_normalize, <dynamic>[plus(get($chart, "midheaven"), 180)])
            : double.nan),
      },
    ],
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        final temp17 = arg(argv, 0);
        dynamic $longitude = get(temp17, "longitude");
        return invoke(numberFn, "isFinite", <dynamic>[$longitude]);
      },
    ],
  );
  return absent;
}

dynamic v124_western_facts_houseRulers(dynamic self, List argv) {
  dynamic $chart = arg(argv, 0);
  if (!truth(invoke(numberFn, "isFinite", <dynamic>[get($chart, "ascendant")]))) {
    return <dynamic>[];
  }
  return invoke(
    invoke(arrayFn, "from", <dynamic>[
      <String, dynamic>{"length": 12},
      (dynamic self, List argv) {
        dynamic $_ = arg(argv, 0);
        dynamic $index = arg(argv, 1);
        dynamic $sign = remainder(
          plus(callFn(v124_western_facts_signIndex, <dynamic>[get($chart, "ascendant")]), $index),
          12,
        );
        dynamic $planet = callFn(v124_western_facts_traditionalSignRuler, <dynamic>[$sign]);
        return <String, dynamic>{
          "house": plus($index, 1),
          "sign": $sign,
          "planet": $planet,
          "longitude": maybeGet(
            invoke(get($chart, "positions"), "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $position = arg(argv, 0);
                return (get($position, "planet") == $planet);
              },
            ]),
            "longitude",
          ),
        };
        return absent;
      },
    ]),
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $item = arg(argv, 0);
        return invoke(numberFn, "isFinite", <dynamic>[get($item, "longitude")]);
      },
    ],
  );
  return absent;
}

dynamic v124_western_facts_directional(dynamic self, List argv) {
  dynamic $source = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  dynamic $from = arg(argv, 2);
  dynamic $to = (truth(($from == "A")) ? "B" : "A");
  dynamic $direction = (truth(($from == "A")) ? "a_to_b" : "b_to_a");
  dynamic $evidence = <dynamic>[];
  dynamic $targetAxes = callFn(v124_western_facts_axes, <dynamic>[$target]);
  for (final loop18 in valuesOf(get($source, "positions"))) {
    final temp19 = loop18;
    dynamic $planet = get(temp19, "planet");
    dynamic $longitude = get(temp19, "longitude");
    {
      for (final loop20 in valuesOf($targetAxes)) {
        dynamic $axis = loop20;
        {
          dynamic $match = callFn(v124_western_facts_findAspect, <dynamic>[$longitude, get($axis, "longitude")]);
          if (!truth($match)) {
            continue;
          }
          invoke($evidence, "push", <dynamic>[
            <String, dynamic>{
              "rule": "western-planet-to-axis",
              "direction": $direction,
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
                [
                  "",
                  textOf($to),
                  " ",
                  textOf(get($axis, "label")),
                  " · ",
                  textOf(invoke(get($axis, "longitude"), "toFixed", <dynamic>[2])),
                  "°",
                ].join(),
              ],
              "observation": ["天体与轴点 · ", textOf(get($match, "label")), ""].join(),
              "facts": <String, dynamic>{
                "planet": $planet,
                "axis": get($axis, "axis"),
                "longitude": get($match, "firstLongitude"),
                "axisLongitude": get($match, "secondLongitude"),
                ...fields(get($match, "facts")),
              },
            },
          ]);
        }
      }
    }
  }
  for (final loop21 in valuesOf(callFn(v124_western_facts_houseRulers, <dynamic>[$source]))) {
    final temp22 = loop21;
    dynamic $house = get(temp22, "house");
    dynamic $planet = get(temp22, "planet");
    dynamic $longitude = get(temp22, "longitude");
    dynamic $sign = get(temp22, "sign");
    {
      dynamic $label = [
        "",
        textOf($from),
        " 第 ",
        textOf($house),
        " 宫主 ",
        textOf(get(v124_western_facts_planetLabels, keyOf($planet))),
        "",
      ].join();
      if (truth(invoke(numberFn, "isFinite", <dynamic>[get($target, "ascendant")]))) {
        dynamic $targetHouse = plus(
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
        invoke($evidence, "push", <dynamic>[
          <String, dynamic>{
            "rule": "western-house-ruler-overlay",
            "direction": $direction,
            "sources": <dynamic>[
              $label,
              ["", textOf($to), " 第 ", textOf($targetHouse), " 宫"].join(),
            ],
            "observation": "传统宫主星跨盘落宫",
            "facts": <String, dynamic>{
              "house": $house,
              "sign": $sign,
              "ruler": $planet,
              "longitude": $longitude,
              "targetHouse": $targetHouse,
              "targetAscendant": get($target, "ascendant"),
              "rulership": v124_western_facts_rulership,
            },
          },
        ]);
      }
      for (final loop23 in valuesOf(get($target, "positions"))) {
        dynamic $other = loop23;
        {
          dynamic $match = callFn(v124_western_facts_findAspect, <dynamic>[$longitude, get($other, "longitude")]);
          if (!truth($match)) {
            continue;
          }
          invoke($evidence, "push", <dynamic>[
            <String, dynamic>{
              "rule": "western-house-ruler-aspect",
              "direction": $direction,
              "sources": <dynamic>[
                $label,
                [
                  "",
                  textOf($to),
                  " ",
                  textOf(get(v124_western_facts_planetLabels, keyOf(get($other, "planet")))),
                  "",
                ].join(),
              ],
              "observation": ["宫主星与天体 · ", textOf(get($match, "label")), ""].join(),
              "facts": <String, dynamic>{
                "house": $house,
                "sign": $sign,
                "ruler": $planet,
                "longitude": get($match, "firstLongitude"),
                "targetPlanet": get($other, "planet"),
                "targetLongitude": get($match, "secondLongitude"),
                "rulership": v124_western_facts_rulership,
                ...fields(get($match, "facts")),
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

dynamic v124_western_facts_compareWesternDetails(dynamic self, List argv) {
  dynamic $a = arg(argv, 0);
  dynamic $b = arg(argv, 1);
  dynamic $aAxes = callFn(v124_western_facts_axes, <dynamic>[$a]);
  dynamic $bAxes = callFn(v124_western_facts_axes, <dynamic>[$b]);
  dynamic $aRulers = callFn(v124_western_facts_houseRulers, <dynamic>[$a]);
  dynamic $bRulers = callFn(v124_western_facts_houseRulers, <dynamic>[$b]);
  dynamic $evidence = <dynamic>[
    ...valuesOf(callFn(v124_western_facts_directional, <dynamic>[$a, $b, "A"])),
    ...valuesOf(callFn(v124_western_facts_directional, <dynamic>[$b, $a, "B"])),
  ];
  for (final loop24 in valuesOf($aAxes)) {
    dynamic $left = loop24;
    {
      for (final loop25 in valuesOf($bAxes)) {
        dynamic $right = loop25;
        {
          dynamic $match = callFn(v124_western_facts_findAspect, <dynamic>[
            get($left, "longitude"),
            get($right, "longitude"),
          ]);
          if (!truth($match)) {
            continue;
          }
          invoke($evidence, "push", <dynamic>[
            <String, dynamic>{
              "rule": "western-axis-aspect",
              "direction": "mutual",
              "sources": <dynamic>[
                [
                  "A ",
                  textOf(get($left, "label")),
                  " · ",
                  textOf(invoke(get($left, "longitude"), "toFixed", <dynamic>[2])),
                  "°",
                ].join(),
                [
                  "B ",
                  textOf(get($right, "label")),
                  " · ",
                  textOf(invoke(get($right, "longitude"), "toFixed", <dynamic>[2])),
                  "°",
                ].join(),
              ],
              "observation": ["双方轴点 · ", textOf(get($match, "label")), ""].join(),
              "facts": <String, dynamic>{
                "aAxis": get($left, "axis"),
                "bAxis": get($right, "axis"),
                "aLongitude": get($match, "firstLongitude"),
                "bLongitude": get($match, "secondLongitude"),
                ...fields(get($match, "facts")),
              },
            },
          ]);
        }
      }
    }
  }
  for (final loop26 in valuesOf($aRulers)) {
    dynamic $left = loop26;
    {
      for (final loop27 in valuesOf($bRulers)) {
        dynamic $right = loop27;
        {
          dynamic $match = callFn(v124_western_facts_findAspect, <dynamic>[
            get($left, "longitude"),
            get($right, "longitude"),
          ]);
          if (!truth($match)) {
            continue;
          }
          invoke($evidence, "push", <dynamic>[
            <String, dynamic>{
              "rule": "western-ruler-to-ruler",
              "direction": "mutual",
              "sources": <dynamic>[
                [
                  "A 第 ",
                  textOf(get($left, "house")),
                  " 宫主 ",
                  textOf(get(v124_western_facts_planetLabels, keyOf(get($left, "planet")))),
                  "",
                ].join(),
                [
                  "B 第 ",
                  textOf(get($right, "house")),
                  " 宫主 ",
                  textOf(get(v124_western_facts_planetLabels, keyOf(get($right, "planet")))),
                  "",
                ].join(),
              ],
              "observation": ["双方宫主星 · ", textOf(get($match, "label")), ""].join(),
              "facts": <String, dynamic>{
                "aHouse": get($left, "house"),
                "bHouse": get($right, "house"),
                "aSign": get($left, "sign"),
                "bSign": get($right, "sign"),
                "aRuler": get($left, "planet"),
                "bRuler": get($right, "planet"),
                "aLongitude": get($match, "firstLongitude"),
                "bLongitude": get($match, "secondLongitude"),
                "rulership": v124_western_facts_rulership,
                ...fields(get($match, "facts")),
              },
            },
          ]);
        }
      }
    }
  }
  return <String, dynamic>{
    "evidence": $evidence,
    "axesAvailable": both((get($aAxes, "length") == 4), () => (get($bAxes, "length") == 4)),
    "rulersAvailable": both((get($aRulers, "length") == 12), () => (get($bRulers, "length") == 12)),
  };
  return absent;
}
