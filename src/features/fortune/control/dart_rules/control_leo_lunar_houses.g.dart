// GENERATED from src/features/fortune/control/leo-lunar-houses.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v80_leo_lunar_houses_day = 86400000;
dynamic v80_leo_lunar_houses_natalAspectHouses = <dynamic>[4, 6, 7, 8, 9, 12];
dynamic v80_leo_lunar_houses_natalMoonDignities = <String, dynamic>{
  "1": "exaltation",
  "3": "domicile",
  "7": "fall",
  "9": "detriment",
};
dynamic v80_leo_lunar_houses_leoLunarHousePolicy = <String, dynamic>{
  "profile": "leo-lunar-house-context-v2",
  "sourceProfile": "leo-1906-source-context-v1",
  "houseProfile": "leo-original-natal",
  "houseSystem": "placidus",
  "zodiac": "tropical",
  "annualHouseProfile": "leo-1906-annual-progressed-house-v1",
  "annualFrame": "chapter-vii-birth-clock-cusps-by-symbolic-day-utc-anniversaries",
  "ascendantCrossingProfile": "leo-lunar-ascendant-crossing-v1",
  "ninthRulerProfile": "leo-lunar-ninth-rulers-by-chart-v1",
  "monthlyAspectFrame": "leo-1906-lunar-exact-radix-and-annual-cusps-v1",
  "naturalCorrespondence": "house-number-to-zodiac-sign-not-actual-cusp-sign",
  "simultaneity": "all-active-source-aspects-at-each-half-open-intersection",
  "significance": "unresolved-no-count-threshold-no-good-bad-score-no-same-nature-inference",
};
dynamic v80_leo_lunar_houses_separation = (dynamic self, List argv) {
  dynamic $first = arg(argv, 0);
  dynamic $second = arg(argv, 1);
  return <String, dynamic>{
    "longitudeSeparation": invoke(mathClass, "abs", <dynamic>[
      (remainder(plus(remainder((get($second, "longitude") - get($first, "longitude")), 360), 540), 360) - 180),
    ]),
    "absoluteDeclinationDifference": invoke(mathClass, "abs", <dynamic>[
      (invoke(mathClass, "abs", <dynamic>[get($second, "declination")]) -
          invoke(mathClass, "abs", <dynamic>[get($first, "declination")])),
    ]),
  };
};
dynamic v80_leo_lunar_houses_readVoyageDirections(dynamic self, List argv) {
  dynamic $bands = arg(argv, 0);
  dynamic $onlyAdverseNatalMoon = arg(argv, 1);
  return invoke($bands, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $band = arg(argv, 0);
      final temp1 = $band;
      dynamic $sourceBandIndex = get(temp1, "sourceBandIndex");
      dynamic $progressedBody = get(temp1, "progressedBody");
      dynamic $natalTargetId = get(temp1, "natalTargetId");
      dynamic $aspectType = get(temp1, "aspectType");
      dynamic $targetKind = fallback(get($band, "targetKind"), () => "natal");
      if (((truth(($aspectType == "sextile")) && truth(($progressedBody == "Sun"))) &&
          truth(($natalTargetId == "Uranus")))) {
        return <dynamic>[
          <String, dynamic>{
            ...fields(callFn(v71_leo_direction_support_describeLeoDirection, <dynamic>[$band])),
            "sourceBandIndex": $sourceBandIndex,
            "nature": "favourable",
            "passage": "p280",
          },
        ];
      }
      if (truth(($targetKind != "natal"))) {
        return <dynamic>[];
      }
      if (((truth(($aspectType == "sextile")) && truth(($progressedBody == "Mercury"))) &&
          truth(($natalTargetId == "Saturn")))) {
        return <dynamic>[
          <String, dynamic>{
            ...fields(callFn(v71_leo_direction_support_describeLeoDirection, <dynamic>[$band])),
            "sourceBandIndex": $sourceBandIndex,
            "nature": "favourable",
            "passage": "p110",
          },
        ];
      }
      if ((((truth($onlyAdverseNatalMoon) && truth(($aspectType == "square"))) && truth(($progressedBody == "Mars"))) &&
          truth(($natalTargetId == "Jupiter")))) {
        return <dynamic>[
          <String, dynamic>{
            ...fields(callFn(v71_leo_direction_support_describeLeoDirection, <dynamic>[$band])),
            "sourceBandIndex": $sourceBandIndex,
            "nature": "adverse",
            "passage": "p041",
          },
        ];
      }
      return <dynamic>[];
      return absent;
    },
  ]);
  return absent;
}

dynamic v80_leo_lunar_houses_splitLeoLunarHouses(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $houses = arg(argv, 1);
  dynamic $aspects = arg(argv, 2);
  dynamic $natal = arg(argv, 3);
  dynamic $cusps = arg(argv, 4);
  dynamic $annual = arg(argv, 5);
  dynamic $ninthFrames = defaultValue(arg(argv, 6), () => <dynamic>[]);
  if (((((!truth(relation(get($window, "start"), "<", get($window, "end"))) || truth((get($cusps, "length") != 12))) ||
              !truth(invoke($cusps, "every", <dynamic>[get(numberFn, "isFinite")]))) ||
          truth(
            invoke($houses, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $h = arg(argv, 0);
                return either(
                  either(
                    either(
                      (!truth(invoke(numberFn, "isInteger", <dynamic>[get($h, "house")]))),
                      () => relation(get($h, "house"), "<", 1),
                    ),
                    () => relation(get($h, "house"), ">", 12),
                  ),
                  () => (!truth(relation(get($h, "start"), "<", get($h, "end")))),
                );
              },
            ]),
          )) ||
      truth(
        invoke($aspects, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $a = arg(argv, 0);
            return either(
              either(
                (!truth(relation(get($a, "start"), "<", get($a, "end")))),
                () => (!truth(invoke(numberFn, "isFinite", <dynamic>[get($a, "allowedOrb")]))),
              ),
              () => relation(get($a, "allowedOrb"), "<=", 0),
            );
          },
        ]),
      ))) {
    throw construct(errorFn, <dynamic>["Invalid lunar house context"]);
  }
  dynamic $mercury = invoke(get($natal, "bodies"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $body = arg(argv, 0);
      return (get($body, "body") == "Mercury");
    },
  ]);
  dynamic $mercurySeparations = (truth($mercury)
      ? invoke(
          invoke(get($natal, "bodies"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $body = arg(argv, 0);
              return ($body != $mercury);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $body = arg(argv, 0);
              return <String, dynamic>{
                "body": get($body, "body"),
                ...fields(callFn(v80_leo_lunar_houses_separation, <dynamic>[$mercury, $body])),
              };
            },
          ],
        )
      : absent);
  dynamic $needsNatalAspects = invoke($houses, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $house = arg(argv, 0);
      return either(
        (get($house, "house") == 3),
        () => both(
          (!truth($annual)),
          () => invoke(v80_leo_lunar_houses_natalAspectHouses, "includes", <dynamic>[get($house, "house")]),
        ),
      );
    },
  ]);
  dynamic $fullNatalGeometry = both(
    both(
      (get(get($natal, "bodies"), "length") == get(v67_leo_source_context_leoNatalBodies, "length")),
      () => invoke(v67_leo_source_context_leoNatalBodies, "every", <dynamic>[
        (dynamic self, List argv) {
          dynamic $name = arg(argv, 0);
          return invoke(get($natal, "bodies"), "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $body = arg(argv, 0);
              return (get($body, "body") == $name);
            },
          ]);
        },
      ]),
    ),
    () => invoke(get($natal, "bodies"), "every", <dynamic>[
      (dynamic self, List argv) {
        dynamic $body = arg(argv, 0);
        return both(
          both(
            both(
              both(
                invoke(numberFn, "isFinite", <dynamic>[get($body, "longitude")]),
                () => relation(get($body, "longitude"), ">=", 0),
              ),
              () => relation(get($body, "longitude"), "<", 360),
            ),
            () => invoke(numberFn, "isFinite", <dynamic>[get($body, "declination")]),
          ),
          () => relation(invoke(mathClass, "abs", <dynamic>[get($body, "declination")]), "<=", 90),
        );
      },
    ]),
  );
  dynamic $literaryPlacements = ((!truth($annual) && truth($fullNatalGeometry))
      ? invoke(get($natal, "bodies"), "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp2 = arg(argv, 0);
            dynamic $body = get(temp2, "body");
            dynamic $house = get(temp2, "house");
            return (((truth(($body == "Mercury")) && (truth(($house == 3)) || truth(($house == 9)))) ||
                    (truth(($body == "Neptune")) && truth(($house == 3))))
                ? <dynamic>[
                    <String, dynamic>{"body": $body, "house": $house},
                  ]
                : <dynamic>[]);
          },
        ])
      : absent);
  dynamic $secondNatal =
      ((((!truth($annual) && truth($fullNatalGeometry)) &&
              truth(
                invoke(get($natal, "bodies"), "every", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $body = arg(argv, 0);
                    return (get($body, "house") != absent);
                  },
                ]),
              )) &&
          truth(
            invoke($houses, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $house = arg(argv, 0);
                return (get($house, "house") == 2);
              },
            ]),
          ))
      ? callFn(v69_leo_natal_aspects_readLeoNatalFinancialAnchors, <dynamic>[get($natal, "bodies"), $cusps])
      : absent);
  dynamic $secondTestimonies = both(
    $secondNatal,
    () => callFn(v69_leo_natal_aspects_readLeoNatalFinancialTestimonies, <dynamic>[$secondNatal]),
  );
  dynamic $natalAspects = ((truth($needsNatalAspects) && truth($fullNatalGeometry))
      ? callFn(v69_leo_natal_aspects_readLeoNatalAspectContacts, <dynamic>[get($natal, "bodies")])
      : absent);
  dynamic $afflictions = maybeInvoke($natalAspects, "filter", <dynamic>[v69_leo_natal_aspects_isLeoNatalAffliction]);
  dynamic $afflictionsFor = (dynamic self, List argv) {
    dynamic $body = arg(argv, 0);
    return maybeInvoke($afflictions, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $aspect = arg(argv, 0);
        return either((get($aspect, "first") == $body), () => (get($aspect, "second") == $body));
      },
    ]);
  };
  dynamic $supportFor = (dynamic self, List argv) {
    dynamic $body = arg(argv, 0);
    return maybeInvoke($natalAspects, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          either((get($row, "first") == $body), () => (get($row, "second") == $body)),
          () => either((get($row, "aspect") == "sextile"), () => (get($row, "aspect") == "trine")),
        );
      },
    ]);
  };
  dynamic $domesticPlacements = both(
    both((!truth($annual)), () => $afflictions),
    () => invoke(
      invoke(get($natal, "bodies"), "filter", <dynamic>[
        (dynamic self, List argv) {
          final temp4 = arg(argv, 0);
          dynamic $body = get(temp4, "body");
          dynamic $house = get(temp4, "house");
          return both(
            ($house == 4),
            () => either(
              either(($body == "Mercury"), () => ($body == "Uranus")),
              () =>
                  both(($body == "Moon"), () => (maybeGet(callFn($afflictionsFor, <dynamic>["Moon"]), "length") == 0)),
            ),
          );
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          final temp3 = arg(argv, 0);
          dynamic $body = get(temp3, "body");
          dynamic $house = get(temp3, "house");
          return <String, dynamic>{"body": $body, "house": $house};
        },
      ],
    ),
  );
  dynamic $natalMoon = invoke(get($natal, "bodies"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $body = arg(argv, 0);
      return (get($body, "body") == "Moon");
    },
  ]);
  dynamic $sixthServicePlacements = ((!truth($annual) && truth($natalAspects))
      ? invoke(
          invoke(get($natal, "bodies"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $body = arg(argv, 0);
              return (get($body, "house") == 6);
            },
          ]),
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              final temp5 = arg(argv, 0);
              dynamic $body = get(temp5, "body");
              dynamic $support = fallback(callFn($supportFor, <dynamic>[$body]), () => <dynamic>[]);
              dynamic $contrary = fallback(callFn($afflictionsFor, <dynamic>[$body]), () => <dynamic>[]);
              dynamic $qualifies = either(
                both(($body == "Moon"), () => (get($contrary, "length") == 0)),
                () => both(
                  either(($body == "Mercury"), () => ($body == "Saturn")),
                  () => relation(get($support, "length"), ">", 0),
                ),
              );
              return (truth($qualifies)
                  ? <dynamic>[
                      <String, dynamic>{"body": $body, "house": 6, "support": $support, "afflictions": $contrary},
                    ]
                  : <dynamic>[]);
              return absent;
            },
          ],
        )
      : absent);
  dynamic $twelfthPrivatePlacements = ((!truth($annual) && truth($natalAspects))
      ? invoke(
          invoke(get($natal, "bodies"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $body = arg(argv, 0);
              return (get($body, "house") == 12);
            },
          ]),
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              final temp6 = arg(argv, 0);
              dynamic $body = get(temp6, "body");
              dynamic $support = fallback(callFn($supportFor, <dynamic>[$body]), () => <dynamic>[]);
              dynamic $contrary = fallback(callFn($afflictionsFor, <dynamic>[$body]), () => <dynamic>[]);
              dynamic $qualifies = (truth(invoke(<dynamic>["Sun", "Moon", "Jupiter"], "includes", <dynamic>[$body]))
                  ? (get($contrary, "length") == 0)
                  : both(($body == "Uranus"), () => relation(get($support, "length"), ">", 0)));
              return (truth($qualifies)
                  ? <dynamic>[
                      <String, dynamic>{"body": $body, "house": 12, "support": $support, "afflictions": $contrary},
                    ]
                  : <dynamic>[]);
              return absent;
            },
          ],
        )
      : absent);
  dynamic $eighthNatalFinance = both(
    both((!truth($annual)), () => $natalAspects),
    () => (truth((maybeGet($natalMoon, "house") == 8))
        ? invoke($natalAspects, "flatMap", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              dynamic $other = (truth((get($row, "first") == "Moon"))
                  ? get($row, "second")
                  : (truth((get($row, "second") == "Moon")) ? get($row, "first") : absent));
              if (!truth($other)) {
                return <dynamic>[];
              }
              dynamic $supports = both(
                invoke(<dynamic>["Mars", "Venus", "Jupiter"], "includes", <dynamic>[$other]),
                () => invoke(<dynamic>["sextile", "trine"], "includes", <dynamic>[get($row, "aspect")]),
              );
              dynamic $nature = (truth($supports)
                  ? "favourable"
                  : (truth(callFn(v69_leo_natal_aspects_isLeoNatalAffliction, <dynamic>[$row])) ? "adverse" : absent));
              return (truth($nature)
                  ? <dynamic>[
                      <String, dynamic>{...fields($row), "nature": $nature},
                    ]
                  : <dynamic>[]);
              return absent;
            },
          ])
        : <dynamic>[]),
  );
  dynamic $careerPlacements =
      (((!truth($annual) && truth($fullNatalGeometry)) &&
          truth(
            invoke($houses, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $house = arg(argv, 0);
                return (get($house, "house") == 10);
              },
            ]),
          ))
      ? invoke(
          <dynamic>[
            <dynamic>[1, 10],
            <dynamic>[10, 1],
          ],
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              final temp7 = valuesOf(arg(argv, 0)).toList();
              dynamic $ruledHouse = arg(temp7, 0);
              dynamic $house = arg(temp7, 1);
              dynamic $ruler = callFn(v68_leo_rulership_readLeoSignRuler, <dynamic>[
                invoke(mathClass, "floor", <dynamic>[(get($cusps, keyOf(($ruledHouse - 1))) / 30)]),
              ]);
              return ((truth($ruler) &&
                      truth(
                        invoke(get($natal, "bodies"), "some", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $body = arg(argv, 0);
                            return both((get($body, "body") == $ruler), () => (get($body, "house") == $house));
                          },
                        ]),
                      ))
                  ? <dynamic>[
                      <String, dynamic>{"ruler": $ruler, "ruledHouse": $ruledHouse, "house": $house},
                    ]
                  : <dynamic>[]);
              return absent;
            },
          ],
        )
      : absent);
  dynamic $ninthLuminaries = invoke(get($natal, "bodies"), "filter", <dynamic>[
    (dynamic self, List argv) {
      final temp8 = arg(argv, 0);
      dynamic $body = get(temp8, "body");
      dynamic $house = get(temp8, "house");
      return both(($house == 9), () => either(($body == "Sun"), () => ($body == "Moon")));
    },
  ]);
  dynamic $voyageNatalAspects = both(
    (!truth($annual)),
    () => maybeInvoke($natalAspects, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return invoke($ninthLuminaries, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp9 = arg(argv, 0);
            dynamic $body = get(temp9, "body");
            dynamic $other = (truth((get($row, "first") == $body))
                ? get($row, "second")
                : (truth((get($row, "second") == $body)) ? get($row, "first") : absent));
            if (!truth($other)) {
              return <dynamic>[];
            }
            dynamic $supportivePair = either(
              ($other == "Jupiter"),
              () => both(($body == "Moon"), () => ($other == "Mercury")),
            );
            dynamic $nature =
                ((truth($supportivePair) &&
                    (truth((get($row, "aspect") == "sextile")) || truth((get($row, "aspect") == "trine"))))
                ? "favourable"
                : (((truth(($body == "Moon")) || truth(($other == "Jupiter"))) &&
                          truth(callFn(v69_leo_natal_aspects_isLeoNatalAffliction, <dynamic>[$row])))
                      ? "adverse"
                      : absent));
            return (truth($nature)
                ? <dynamic>[
                    <String, dynamic>{...fields($row), "body": $body, "house": 9, "nature": $nature},
                  ]
                : <dynamic>[]);
            return absent;
          },
        ]);
      },
    ]),
  );
  dynamic $ninthNatalRuler = (truth($annual)
      ? absent
      : callFn(v68_leo_rulership_readLeoSignRuler, <dynamic>[
          invoke(mathClass, "floor", <dynamic>[(get($cusps, keyOf(8)) / 30)]),
        ]));
  dynamic $ninthNatalAspects = (truth($ninthNatalRuler)
      ? maybeInvoke($natalAspects, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $aspect = arg(argv, 0);
            return either(
              (get($aspect, "first") == $ninthNatalRuler),
              () => (get($aspect, "second") == $ninthNatalRuler),
            );
          },
        ])
      : absent);
  dynamic $mercuryAfflictions = callFn($afflictionsFor, <dynamic>["Mercury"]);
  dynamic $targetKind = (truth($annual) ? "progressed" : "natal");
  return invoke($houses, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $house = arg(argv, 0);
      dynamic $start = invoke(mathClass, "max", <dynamic>[get($window, "start"), get($house, "start")]);
      dynamic $end = invoke(mathClass, "min", <dynamic>[get($window, "end"), get($house, "end")]);
      if (truth(relation($start, ">=", $end))) {
        return <dynamic>[];
      }
      dynamic $candidates = invoke($aspects, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $aspect = arg(argv, 0);
          dynamic $sourceBandIndex = arg(argv, 1);
          return ((truth(relation(get($aspect, "start"), "<", $end)) &&
                  truth(relation($start, "<", get($aspect, "end"))))
              ? <dynamic>[
                  <String, dynamic>{...fields($aspect), "sourceBandIndex": $sourceBandIndex},
                ]
              : <dynamic>[]);
        },
      ]);
      dynamic $frames = ((truth((get($house, "house") == 9)) && !truth($annual))
          ? invoke($ninthFrames, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $frame = arg(argv, 0);
                return both(
                  relation(get($frame, "annualStart"), "<", $end),
                  () => relation($start, "<", get($frame, "annualEnd")),
                );
              },
            ])
          : <dynamic>[]);
      dynamic $cuts = invoke(
        <dynamic>[
          ...valuesOf(
            construct(setFn, <dynamic>[
              <dynamic>[
                $start,
                $end,
                ...valuesOf(
                  invoke($candidates, "flatMap", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $a = arg(argv, 0);
                      return <dynamic>[
                        invoke(mathClass, "max", <dynamic>[$start, get($a, "start")]),
                        invoke(mathClass, "min", <dynamic>[$end, get($a, "end")]),
                      ];
                    },
                  ]),
                ),
                ...valuesOf(
                  invoke($frames, "flatMap", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $frame = arg(argv, 0);
                      return <dynamic>[
                        invoke(mathClass, "max", <dynamic>[$start, get($frame, "annualStart")]),
                        invoke(mathClass, "min", <dynamic>[$end, get($frame, "annualEnd")]),
                      ];
                    },
                  ]),
                ),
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
      dynamic $naturalSign = (get($house, "house") - 1);
      dynamic $cuspSign = invoke(mathClass, "floor", <dynamic>[(get($cusps, keyOf($naturalSign)) / 30)]);
      dynamic $firstRuler = ((truth((get($house, "house") == 7)) && !truth($annual))
          ? callFn(v68_leo_rulership_readLeoSignRuler, <dynamic>[
              invoke(mathClass, "floor", <dynamic>[(get($cusps, keyOf(0)) / 30)]),
            ])
          : absent);
      dynamic $seventhRuler = (truth($firstRuler)
          ? callFn(v68_leo_rulership_readLeoSignRuler, <dynamic>[$cuspSign])
          : absent);
      dynamic $first = invoke(get($natal, "bodies"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $body = arg(argv, 0);
          return (get($body, "body") == $firstRuler);
        },
      ]);
      dynamic $seventh = invoke(get($natal, "bodies"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $body = arg(argv, 0);
          return (get($body, "body") == $seventhRuler);
        },
      ]);
      dynamic $rulerAspects = ((truth($first) && truth($seventh))
          ? maybeInvoke($natalAspects, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $aspect = arg(argv, 0);
                return either(
                  both(
                    (get($aspect, "first") == get($first, "body")),
                    () => (get($aspect, "second") == get($seventh, "body")),
                  ),
                  () => both(
                    (get($aspect, "first") == get($seventh, "body")),
                    () => (get($aspect, "second") == get($first, "body")),
                  ),
                );
              },
            ])
          : absent);
      dynamic $rulerPair = ((truth($firstRuler) && truth($seventhRuler))
          ? <String, dynamic>{
              "first": $firstRuler,
              "seventh": $seventhRuler,
              ...fields(
                ((truth($first) && truth($seventh))
                    ? callFn(v80_leo_lunar_houses_separation, <dynamic>[$first, $seventh])
                    : <String, dynamic>{}),
              ),
              ...fields(
                (truth($rulerAspects)
                    ? <String, dynamic>{
                        "natalAspects": $rulerAspects,
                        "firstAfflictions": callFn($afflictionsFor, <dynamic>[$firstRuler]),
                        "seventhAfflictions": callFn($afflictionsFor, <dynamic>[$seventhRuler]),
                      }
                    : <String, dynamic>{}),
              ),
            }
          : absent);
      return invoke(invoke($cuts, "slice", <dynamic>[0, (-1)]), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $from = arg(argv, 0);
          dynamic $index = arg(argv, 1);
          dynamic $to = get($cuts, keyOf(plus($index, 1)));
          dynamic $activeBands = invoke($candidates, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $a = arg(argv, 0);
              return both(relation(get($a, "start"), "<=", $from), () => relation($to, "<=", get($a, "end")));
            },
          ]);
          dynamic $active = invoke($activeBands, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $a = arg(argv, 0);
              return <String, dynamic>{
                "progressedBody": get($a, "progressedBody"),
                "natalTargetId": get($a, "natalTargetId"),
                "aspectType": get($a, "aspectType"),
                "coordinate": get($a, "coordinate"),
                "allowedOrb": get($a, "allowedOrb"),
                "targetKind": fallback(get($a, "targetKind"), () => "natal"),
                "nature": (truth((get($a, "progressedBody") == "Moon"))
                    ? callFn(v70_leo_lunar_conditions_leoLunarNature, <dynamic>[$a])
                    : absent),
                "exactTimes": invoke(get($a, "exactTimes"), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $at = arg(argv, 0);
                    return both(relation($from, "<=", $at), () => relation($at, "<", $to));
                  },
                ]),
                "sourceBandIndex": get($a, "sourceBandIndex"),
              };
            },
          ]);
          dynamic $lunarAspects = invoke($active, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $a = arg(argv, 0);
              return (get($a, "progressedBody") == "Moon");
            },
          ]);
          dynamic $sameLayerMoon = invoke($lunarAspects, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $a = arg(argv, 0);
              return (get($a, "targetKind") == $targetKind);
            },
          ]);
          dynamic $lunarAspectNatures = <dynamic>[
            ...valuesOf(
              construct(setFn, <dynamic>[
                invoke(
                  invoke($sameLayerMoon, "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $a = arg(argv, 0);
                      return get($a, "nature");
                    },
                  ]),
                  "filter",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $nature = arg(argv, 0);
                      return ($nature != absent);
                    },
                  ],
                ),
              ]),
            ),
          ];
          dynamic $lunarExactAspectNatures = <dynamic>[
            ...valuesOf(
              construct(setFn, <dynamic>[
                invoke($sameLayerMoon, "flatMap", <dynamic>[
                  (dynamic self, List argv) {
                    final temp10 = arg(argv, 0);
                    dynamic $nature = get(temp10, "nature");
                    dynamic $exactTimes = get(temp10, "exactTimes");
                    return ((truth($nature) && truth(get($exactTimes, "length"))) ? <dynamic>[$nature] : <dynamic>[]);
                  },
                ]),
              ]),
            ),
          ];
          dynamic $secondFinance =
              (((truth((get($house, "house") == 2)) && truth($secondNatal)) && truth($secondTestimonies))
              ? <String, dynamic>{
                  "financeBasis": get($secondNatal, "financeBasis"),
                  "secondRuler": get($secondNatal, "secondRuler"),
                  "anchors": invoke(get($secondNatal, "financialAnchors"), "map", <dynamic>[
                    (dynamic self, List argv) {
                      final temp11 = arg(argv, 0);
                      dynamic $body = get(temp11, "body");
                      dynamic $house = get(temp11, "house");
                      return <String, dynamic>{"body": $body, "house": $house};
                    },
                  ]),
                  "natalFinancialState": get($secondTestimonies, "natalFinancialState"),
                  "contacts": invoke($sameLayerMoon, "flatMap", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $aspect = arg(argv, 0);
                      dynamic $roles = callFn(v69_leo_natal_aspects_leoNatalFinancialTargetRoles, <dynamic>[
                        $secondNatal,
                        get($aspect, "natalTargetId"),
                      ]);
                      return (truth(get($roles, "length"))
                          ? <dynamic>[
                              <String, dynamic>{
                                "target": get($aspect, "natalTargetId"),
                                "aspectType": get($aspect, "aspectType"),
                                "nature": get($aspect, "nature"),
                                "roles": $roles,
                              },
                            ]
                          : <dynamic>[]);
                      return absent;
                    },
                  ]),
                }
              : absent);
          dynamic $lunarBands = invoke($activeBands, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $band = arg(argv, 0);
              return (get($band, "progressedBody") == "Moon");
            },
          ]);
          dynamic $readTopic = (dynamic self, List argv) {
            dynamic $topic = arg(argv, 0);
            return invoke(
              callFn(v71_leo_direction_support_classifyLeoTopicDirections, <dynamic>[$lunarBands, $topic]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  final temp12 = arg(argv, 0);
                  final temp13 = get(temp12, "band");
                  dynamic $sourceBandIndex = get(temp13, "sourceBandIndex");
                  dynamic $direction = omit(temp12, ["band"]);
                  return <String, dynamic>{...fields($direction), "sourceBandIndex": $sourceBandIndex};
                },
              ],
            );
          };
          dynamic $relocationDirections = ((!truth($annual) && truth((get($house, "house") == 4)))
              ? callFn($readTopic, <dynamic>["relocation"])
              : absent);
          dynamic $speculationDirections = ((!truth($annual) && truth((get($house, "house") == 5)))
              ? callFn($readTopic, <dynamic>["speculation"])
              : absent);
          dynamic $attachmentDirections = ((!truth($annual) && truth((get($house, "house") == 5)))
              ? callFn($readTopic, <dynamic>["attachment"])
              : absent);
          dynamic $serviceDirections = ((!truth($annual) && truth((get($house, "house") == 6)))
              ? callFn($readTopic, <dynamic>["service"])
              : absent);
          dynamic $eighthOccultDirections = ((!truth($annual) && truth((get($house, "house") == 8)))
              ? callFn($readTopic, <dynamic>["metaphysical"])
              : absent);
          dynamic $careerDirections = ((!truth($annual) && truth((get($house, "house") == 10)))
              ? callFn($readTopic, <dynamic>["career"])
              : absent);
          dynamic $familyDirections = ((!truth($annual) && truth((get($house, "house") == 10)))
              ? callFn($readTopic, <dynamic>["family"])
              : absent);
          dynamic $friendshipDirections = ((!truth($annual) && truth((get($house, "house") == 11)))
              ? callFn($readTopic, <dynamic>["friendship"])
              : absent);
          dynamic $reflectionDirections = ((!truth($annual) && truth((get($house, "house") == 12)))
              ? callFn($readTopic, <dynamic>["reflection"])
              : absent);
          dynamic $topicState = (dynamic self, List argv) {
            dynamic $directions = arg(argv, 0);
            return both(
              $directions,
              () => callFn(v71_leo_direction_support_summarizeLeoDirectionNatures, <dynamic>[
                invoke($directions, "map", <dynamic>[
                  (dynamic self, List argv) {
                    final temp14 = arg(argv, 0);
                    dynamic $nature = get(temp14, "nature");
                    return $nature;
                  },
                ]),
              ]),
            );
          };
          dynamic $eighthFinance = ((truth((get($house, "house") == 8)) && truth($eighthNatalFinance))
              ? <String, dynamic>{
                  "natalAspects": $eighthNatalFinance,
                  "matchedNatures": invoke($lunarAspectNatures, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $nature = arg(argv, 0);
                      return invoke($eighthNatalFinance, "some", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $aspect = arg(argv, 0);
                          return (get($aspect, "nature") == $nature);
                        },
                      ]);
                    },
                  ]),
                }
              : absent);
          dynamic $favourableNatalTargets =
              (((truth((get($house, "house") == 7)) && !truth($annual)) && truth($afflictions))
              ? invoke(
                  <dynamic>[
                    ...valuesOf(
                      construct(setFn, <dynamic>[
                        invoke(
                          invoke($sameLayerMoon, "filter", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $a = arg(argv, 0);
                              return (get($a, "nature") == "favourable");
                            },
                          ]),
                          "map",
                          <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $a = arg(argv, 0);
                              return get($a, "natalTargetId");
                            },
                          ],
                        ),
                      ]),
                    ),
                  ],
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $body = arg(argv, 0);
                      return <String, dynamic>{
                        "body": $body,
                        "afflictions": invoke($afflictions, "filter", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $aspect = arg(argv, 0);
                            return either((get($aspect, "first") == $body), () => (get($aspect, "second") == $body));
                          },
                        ]),
                      };
                    },
                  ],
                )
              : absent);
          dynamic $ninthFrame = invoke($frames, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $frame = arg(argv, 0);
              return both(
                relation(get($frame, "annualStart"), "<=", $from),
                () => relation($to, "<=", get($frame, "annualEnd")),
              );
            },
          ]);
          dynamic $progressedCuspSign = both(
            $ninthFrame,
            () => invoke(mathClass, "floor", <dynamic>[(get(get($ninthFrame, "cusps"), keyOf(8)) / 30)]),
          );
          dynamic $ninthProgressedRuler = (truth(($progressedCuspSign == absent))
              ? absent
              : callFn(v68_leo_rulership_readLeoSignRuler, <dynamic>[$progressedCuspSign]));
          dynamic $ninthDirections = (truth($ninthProgressedRuler)
              ? invoke($active, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $aspect = arg(argv, 0);
                    return both(
                      (get($aspect, "targetKind") == "progressed"),
                      () => either(
                        (get($aspect, "progressedBody") == $ninthProgressedRuler),
                        () => (get($aspect, "natalTargetId") == $ninthProgressedRuler),
                      ),
                    );
                  },
                ])
              : <dynamic>[]);
          dynamic $distinctDirections = invoke($ninthDirections, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $aspect = arg(argv, 0);
              dynamic $index = arg(argv, 1);
              return (invoke($ninthDirections, "findIndex", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $other = arg(argv, 0);
                      return both(
                        (get($other, "aspectType") == get($aspect, "aspectType")),
                        () => either(
                          both(
                            (get($other, "progressedBody") == get($aspect, "progressedBody")),
                            () => (get($other, "natalTargetId") == get($aspect, "natalTargetId")),
                          ),
                          () => both(
                            (get($other, "progressedBody") == get($aspect, "natalTargetId")),
                            () => (get($other, "natalTargetId") == get($aspect, "progressedBody")),
                          ),
                        ),
                      );
                    },
                  ]) ==
                  $index);
            },
          ]);
          dynamic $ninthRulers = (((truth($ninthFrame) && truth($ninthNatalRuler)) && truth($ninthProgressedRuler))
              ? <String, dynamic>{
                  "natalRuler": $ninthNatalRuler,
                  "progressedRuler": $ninthProgressedRuler,
                  "progressedCuspSign": $progressedCuspSign,
                  "annualStart": get($ninthFrame, "annualStart"),
                  "annualEnd": get($ninthFrame, "annualEnd"),
                  "natalAspects": $ninthNatalAspects,
                  "progressedAspects": invoke($distinctDirections, "map", <dynamic>[
                    v71_leo_direction_support_describeLeoDirection,
                  ]),
                }
              : absent);
          dynamic $voyageDirections =
              (((!truth($annual) && truth((get($house, "house") == 9))) && truth($voyageNatalAspects))
              ? callFn(v80_leo_lunar_houses_readVoyageDirections, <dynamic>[
                  $activeBands,
                  both(
                    (get($lunarAspectNatures, "length") == 1),
                    () => (get($lunarAspectNatures, keyOf(0)) == "adverse"),
                  ),
                ])
              : absent);
          dynamic $ninthVoyage = ((truth($voyageDirections) && truth($voyageNatalAspects))
              ? <String, dynamic>{
                  "natalAspects": $voyageNatalAspects,
                  "directions": $voyageDirections,
                  "matchedNatures": invoke(
                    <dynamic>[
                      ...valuesOf(
                        construct(setFn, <dynamic>[
                          invoke($voyageDirections, "map", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $row = arg(argv, 0);
                              return get($row, "nature");
                            },
                          ]),
                        ]),
                      ),
                    ],
                    "filter",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $nature = arg(argv, 0);
                        return invoke($voyageNatalAspects, "some", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $row = arg(argv, 0);
                            return (get($row, "nature") == $nature);
                          },
                        ]);
                      },
                    ],
                  ),
                }
              : absent);
          return <String, dynamic>{
            "start": $from,
            "end": $to,
            "profile": get(v80_leo_lunar_houses_leoLunarHousePolicy, "profile"),
            "body": "Moon",
            "kind": "secondary",
            "targetKind": $targetKind,
            "annual": $annual,
            "house": get($house, "house"),
            "houseSystem": get(v80_leo_lunar_houses_leoLunarHousePolicy, "houseSystem"),
            "houseProfile": (truth($annual)
                ? get(v80_leo_lunar_houses_leoLunarHousePolicy, "annualHouseProfile")
                : get(v80_leo_lunar_houses_leoLunarHousePolicy, "houseProfile")),
            "lunarProfile": get(v70_leo_lunar_conditions_leoLunarConditionPolicy, "profile"),
            "zodiac": get(v80_leo_lunar_houses_leoLunarHousePolicy, "zodiac"),
            "naturalSign": $naturalSign,
            "cuspSign": $cuspSign,
            "naturalSignBodies": invoke(
              invoke(get($natal, "bodies"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $body = arg(argv, 0);
                  return (get($body, "sign") == $naturalSign);
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $body = arg(argv, 0);
                  return get($body, "body");
                },
              ],
            ),
            "natalHouseBodies": (truth($annual)
                ? absent
                : invoke(
                    invoke(get($natal, "bodies"), "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $body = arg(argv, 0);
                        return (get($body, "house") == get($house, "house"));
                      },
                    ]),
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $body = arg(argv, 0);
                        return get($body, "body");
                      },
                    ],
                  )),
            "natalMoon": $natalMoon,
            "dayChart": get($natal, "dayChart"),
            "mercurySeparations": (truth((get($house, "house") == 3)) ? $mercurySeparations : absent),
            "mercuryAfflictions": (truth((get($house, "house") == 3)) ? $mercuryAfflictions : absent),
            "natalMercuryAfflicted": ((truth((get($house, "house") == 3)) && truth($mercuryAfflictions))
                ? relation(get($mercuryAfflictions, "length"), ">", 0)
                : absent),
            "natalAspectProfile":
                (((truth((get($house, "house") == 3)) ||
                        (!truth($annual) &&
                            truth(
                              invoke(v80_leo_lunar_houses_natalAspectHouses, "includes", <dynamic>[
                                get($house, "house"),
                              ]),
                            ))) &&
                    truth($natalAspects))
                ? get(v69_leo_natal_aspects_leoNatalAspectPolicy, "profile")
                : absent),
            "rulerPair": $rulerPair,
            "rulerTable": (truth($rulerPair) ? get(v68_leo_rulership_leoRulershipPolicy, "profile") : absent),
            "ninthRulers": $ninthRulers,
            "ninthRulerProfile": (truth($ninthRulers)
                ? get(v80_leo_lunar_houses_leoLunarHousePolicy, "ninthRulerProfile")
                : absent),
            "hasNinthRulerTestimony": (truth(maybeGet($ninthRulers, "natalAspects"))
                ? both(
                    relation(get(get($ninthRulers, "natalAspects"), "length"), ">", 0),
                    () => relation(get(get($ninthRulers, "progressedAspects"), "length"), ">", 0),
                  )
                : absent),
            "ninthVoyage": $ninthVoyage,
            "hasNinthVoyageTestimony": both(
              $ninthVoyage,
              () => relation(get(get($ninthVoyage, "matchedNatures"), "length"), ">", 0),
            ),
            "seventhRulerAspectsReady": (truth($rulerAspects) ? true : absent),
            "favourableNatalTargets": $favourableNatalTargets,
            "hasFavourableNatalTargetWithoutAffliction": maybeInvoke($favourableNatalTargets, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get(get($row, "afflictions"), "length") == 0);
              },
            ]),
            "moonHasAdverseAspect": invoke($lunarAspectNatures, "includes", <dynamic>["adverse"]),
            "lunarAspectNatures": $lunarAspectNatures,
            "lunarExactAspectNatures": $lunarExactAspectNatures,
            "lunarAspects": $lunarAspects,
            "secondFinance": $secondFinance,
            "literaryPlacements": (truth((get($house, "house") == 2)) ? $literaryPlacements : absent),
            "hasLiteraryPlacement": ((truth((get($house, "house") == 2)) && truth($literaryPlacements))
                ? relation(get($literaryPlacements, "length"), ">", 0)
                : absent),
            "domesticPlacements": ((truth((get($house, "house") == 4)) && truth($domesticPlacements))
                ? $domesticPlacements
                : absent),
            "relocationDirections": $relocationDirections,
            "relocationDirectionState": callFn($topicState, <dynamic>[$relocationDirections]),
            "speculationDirections": $speculationDirections,
            "speculationDirectionState": callFn($topicState, <dynamic>[$speculationDirections]),
            "attachmentDirections": $attachmentDirections,
            "attachmentDirectionState": callFn($topicState, <dynamic>[$attachmentDirections]),
            "sixthServicePlacements": (truth((get($house, "house") == 6)) ? $sixthServicePlacements : absent),
            "hasSixthServicePlacement": ((truth((get($house, "house") == 6)) && truth($sixthServicePlacements))
                ? relation(get($sixthServicePlacements, "length"), ">", 0)
                : absent),
            "serviceDirections": $serviceDirections,
            "serviceDirectionState": callFn($topicState, <dynamic>[$serviceDirections]),
            "eighthFinance": $eighthFinance,
            "eighthOccultDirections": $eighthOccultDirections,
            "eighthOccultDirectionState": callFn($topicState, <dynamic>[$eighthOccultDirections]),
            "careerPlacements": (truth((get($house, "house") == 10)) ? $careerPlacements : absent),
            "careerDirections": $careerDirections,
            "careerDirectionState": callFn($topicState, <dynamic>[$careerDirections]),
            "familyDirections": $familyDirections,
            "familyDirectionState": callFn($topicState, <dynamic>[$familyDirections]),
            "friendshipDirections": $friendshipDirections,
            "friendshipDirectionState": callFn($topicState, <dynamic>[$friendshipDirections]),
            "twelfthPrivatePlacements": (truth((get($house, "house") == 12)) ? $twelfthPrivatePlacements : absent),
            "reflectionDirections": $reflectionDirections,
            "solarAspects": invoke($active, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $a = arg(argv, 0);
                return (get($a, "progressedBody") == "Sun");
              },
            ]),
            "mutualAspects": invoke($active, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $a = arg(argv, 0);
                return both((get($a, "progressedBody") != "Moon"), () => (get($a, "progressedBody") != "Sun"));
              },
            ]),
            "clippedStart": (get($house, "start") == get($window, "start")),
            "clippedEnd": (get($house, "end") == get($window, "end")),
            "geometryOnly": true,
          };
          return absent;
        },
      ]);
      return absent;
    },
  ]);
  return absent;
}

dynamic v80_leo_lunar_houses_leoAnnualHouseFrames(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $frame = arg(argv, 1);
  final temp15 = $frame;
  dynamic $birthAt = get(temp15, "birthAt");
  dynamic $armc = get(temp15, "armc");
  dynamic $latitude = get(temp15, "latitude");
  dynamic $firstYear = invoke(mathClass, "floor", <dynamic>[
    ((callFn(v26_western_progressions_progressionEpoch, <dynamic>[$birthAt, get($window, "start")]) - $birthAt) /
        v80_leo_lunar_houses_day),
  ]);
  dynamic $years = <dynamic>[];
  {
    dynamic $year = $firstYear;
    for (; true; ($year++)) {
      dynamic $annualStart = callFn(v26_western_progressions_progressionRealTime, <dynamic>[
        $birthAt,
        plus($birthAt, ($year * v80_leo_lunar_houses_day)),
      ]);
      if (truth(relation($annualStart, ">=", get($window, "end")))) {
        break;
      }
      dynamic $annualEnd = callFn(v26_western_progressions_progressionRealTime, <dynamic>[
        $birthAt,
        plus($birthAt, (plus($year, 1) * v80_leo_lunar_houses_day)),
      ]);
      dynamic $start = invoke(mathClass, "max", <dynamic>[get($window, "start"), $annualStart]);
      dynamic $end = invoke(mathClass, "min", <dynamic>[get($window, "end"), $annualEnd]);
      if (truth(relation($start, ">=", $end))) {
        continue;
      }
      dynamic $angles = callFn(v36_western_houses_progressedHouseFrame, <dynamic>[
        $birthAt,
        $annualStart,
        $armc,
        $latitude,
      ]);
      dynamic $houses = callFn(v36_western_houses_calculateHouseCusps, <dynamic>[
        get($angles, "armc"),
        $latitude,
        get($angles, "obliquity"),
        "placidus",
      ]);
      if (truth((get($houses, "status") != "ready"))) {
        continue;
      }
      invoke($years, "push", <dynamic>[
        <String, dynamic>{"annualStart": $annualStart, "annualEnd": $annualEnd, "cusps": get($houses, "cusps")},
      ]);
    }
  }
  return $years;
  return absent;
}

dynamic v80_leo_lunar_houses_leoAnnualLunarHouseBands(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $frame = arg(argv, 1);
  return invoke(callFn(v80_leo_lunar_houses_leoAnnualHouseFrames, <dynamic>[$window, $frame]), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $year = arg(argv, 0);
      return <String, dynamic>{
        ...fields($year),
        "bands": invoke(
          callFn(v36_western_houses_scanProgressedMoonHouses, <dynamic>[
            <String, dynamic>{
              "start": invoke(mathClass, "max", <dynamic>[get($window, "start"), get($year, "annualStart")]),
              "end": invoke(mathClass, "min", <dynamic>[get($window, "end"), get($year, "annualEnd")]),
            },
            get($frame, "birthAt"),
            get($year, "cusps"),
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $band = arg(argv, 0);
              return <String, dynamic>{
                ...fields($band),
                "enteredThroughAscendant": both(
                  get($band, "enteredThroughAscendant"),
                  () => relation(get($band, "start"), ">", get($year, "annualStart")),
                ),
              };
            },
          ],
        ),
      };
    },
  ]);
  return absent;
}

dynamic v80_leo_lunar_houses_readLeoMonthlyLunarFrame(dynamic self, List argv) {
  dynamic $base = arg(argv, 0);
  dynamic $exactTimes = arg(argv, 1);
  final temp16 = arg(argv, 2);
  dynamic $birthAt = get(temp16, "birthAt");
  dynamic $natal = get(temp16, "natal");
  dynamic $natalCusps = get(temp16, "natalCusps");
  dynamic $annual = get(temp16, "annual");
  dynamic $targetKind = fallback(get($base, "targetKind"), () => "natal");
  dynamic $natalTarget = invoke(get($natal, "bodies"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $body = arg(argv, 0);
      return (get($body, "body") == get($base, "natalTargetId"));
    },
  ]);
  if (!truth($natalTarget)) {
    return <dynamic>[];
  }
  return invoke($exactTimes, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $exactAt = arg(argv, 0);
      dynamic $frame = (truth(($targetKind == "progressed"))
          ? invoke($annual, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $item = arg(argv, 0);
                return both(
                  relation(get($item, "annualStart"), "<=", $exactAt),
                  () => relation($exactAt, "<", get($item, "annualEnd")),
                );
              },
            ])
          : absent);
      dynamic $cusps = (truth(($targetKind == "natal")) ? $natalCusps : maybeGet($frame, "cusps"));
      if (!truth($cusps)) {
        return <dynamic>[];
      }
      dynamic $epoch = invoke(mathClass, "round", <dynamic>[
        callFn(v26_western_progressions_progressionEpoch, <dynamic>[$birthAt, $exactAt]),
      ]);
      dynamic $moonLongitude = get(
        callFn(v67_leo_source_context_readLeoMovingPosition, <dynamic>["Moon", $epoch]),
        "longitude",
      );
      dynamic $targetLongitude = (truth(($targetKind == "progressed"))
          ? get(
              callFn(v67_leo_source_context_readLeoMovingPosition, <dynamic>[get($base, "natalTargetId"), $epoch]),
              "longitude",
            )
          : get($natalTarget, "longitude"));
      dynamic $targetRuledHouses = invoke($cusps, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $cusp = arg(argv, 0);
          dynamic $index = arg(argv, 1);
          return (truth(
                (callFn(v68_leo_rulership_readLeoSignRuler, <dynamic>[
                      invoke(mathClass, "floor", <dynamic>[($cusp / 30)]),
                    ]) ==
                    get($base, "natalTargetId")),
              )
              ? <dynamic>[plus($index, 1)]
              : <dynamic>[]);
        },
      ]);
      dynamic $radicalContacts = both(
        $frame,
        () => invoke(
          <dynamic>[
            <String, dynamic>{"body": "Moon", "longitude": $moonLongitude},
            <String, dynamic>{"body": get($base, "natalTargetId"), "longitude": $targetLongitude},
          ],
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              final temp17 = arg(argv, 0);
              dynamic $body = get(temp17, "body");
              dynamic $longitude = get(temp17, "longitude");
              return invoke(
                <dynamic>[
                  ...valuesOf(
                    invoke(get($natal, "bodies"), "map", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $point = arg(argv, 0);
                        return <String, dynamic>{"target": get($point, "body"), "longitude": get($point, "longitude")};
                      },
                    ]),
                  ),
                  ...valuesOf(
                    invoke($natalCusps, "map", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $longitude = arg(argv, 0);
                        dynamic $index = arg(argv, 1);
                        return <String, dynamic>{"target": plus($index, 1), "longitude": $longitude};
                      },
                    ]),
                  ),
                ],
                "flatMap",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $point = arg(argv, 0);
                    dynamic $angle = invoke(mathClass, "abs", <dynamic>[
                      (remainder(plus(($longitude - get($point, "longitude")), 540), 360) - 180),
                    ]);
                    return invoke(v26_western_progressions_progressedAspects, "flatMap", <dynamic>[
                      (dynamic self, List argv) {
                        final temp18 = arg(argv, 0);
                        dynamic $type = get(temp18, "type");
                        dynamic $exactAngle = get(temp18, "angle");
                        dynamic $separation = invoke(mathClass, "abs", <dynamic>[($angle - $exactAngle)]);
                        return (truth(
                              relation(
                                $separation,
                                "<=",
                                get(v26_western_progressions_progressionPolicy, "longitudeOrb"),
                              ),
                            )
                            ? <dynamic>[
                                <String, dynamic>{
                                  "body": $body,
                                  "target": get($point, "target"),
                                  "aspectType": $type,
                                  "separation": $separation,
                                },
                              ]
                            : <dynamic>[]);
                        return absent;
                      },
                    ]);
                    return absent;
                  },
                ],
              );
            },
          ],
        ),
      );
      return <dynamic>[
        <String, dynamic>{
          "exactAt": $exactAt,
          "targetKind": $targetKind,
          "houseProfile": (truth($frame)
              ? get(v80_leo_lunar_houses_leoLunarHousePolicy, "annualHouseProfile")
              : get(v80_leo_lunar_houses_leoLunarHousePolicy, "houseProfile")),
          "annualStart": maybeGet($frame, "annualStart"),
          "annualEnd": maybeGet($frame, "annualEnd"),
          "moonLongitude": $moonLongitude,
          "targetLongitude": $targetLongitude,
          "moonHouse": callFn(v36_western_houses_zodiacalHouse, <dynamic>[$moonLongitude, $cusps]),
          "targetHouse": callFn(v36_western_houses_zodiacalHouse, <dynamic>[$targetLongitude, $cusps]),
          "appendixDate": (truth((get($base, "coordinate") == "ecliptic_longitude"))
              ? callFn(v67_leo_source_context_readLeoAppendixDate, <dynamic>[$birthAt, $epoch])
              : absent),
          "targetRuledHouses": $targetRuledHouses,
          "radicalContacts": $radicalContacts,
        },
      ];
      return absent;
    },
  ]);
  return absent;
}

dynamic v80_leo_lunar_houses_readCrossingNatalMoon(dynamic self, List argv) {
  dynamic $bodies = arg(argv, 0);
  dynamic $moon = invoke($bodies, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $body = arg(argv, 0);
      return (get($body, "body") == "Moon");
    },
  ]);
  if (!truth($moon)) {
    return <String, dynamic>{};
  }
  dynamic $natalMoonContacts = invoke($bodies, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $body = arg(argv, 0);
      if (!truth(invoke(<dynamic>["Jupiter", "Venus", "Mars", "Saturn"], "includes", <dynamic>[get($body, "body")]))) {
        return <dynamic>[];
      }
      dynamic $supportive = either((get($body, "body") == "Jupiter"), () => (get($body, "body") == "Venus"));
      return invoke(
        invoke(callFn(v69_leo_natal_aspects_readLeoNatalAspects, <dynamic>[$moon, $body]), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $contact = arg(argv, 0);
            return (truth($supportive)
                ? either((get($contact, "aspect") == "sextile"), () => (get($contact, "aspect") == "trine"))
                : callFn(v69_leo_natal_aspects_isLeoNatalSquareOrOpposition, <dynamic>[$contact]));
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $contact = arg(argv, 0);
            return <String, dynamic>{...fields($contact), "first": get($moon, "body"), "second": get($body, "body")};
          },
        ],
      );
      return absent;
    },
  ]);
  return <String, dynamic>{
    "natalMoonSign": get($moon, "sign"),
    "natalMoonDignity": fallback(
      get(v80_leo_lunar_houses_natalMoonDignities, keyOf(get($moon, "sign"))),
      () => "other",
    ),
    "natalMoonContacts": $natalMoonContacts,
    "hasReviewedNatalMoonAspect": relation(get($natalMoonContacts, "length"), ">", 0),
    "natalAspectProfile": get(v69_leo_natal_aspects_leoNatalAspectPolicy, "profile"),
  };
  return absent;
}

dynamic v80_leo_lunar_houses_ascendantCrossings(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $bands = arg(argv, 1);
  dynamic $cusps = arg(argv, 2);
  dynamic $natalMoon = arg(argv, 3);
  dynamic $solar = arg(argv, 4);
  dynamic $annual = arg(argv, 5);
  dynamic $targetKind = (truth($annual) ? "progressed" : "natal");
  dynamic $houseProfile = (truth($annual)
      ? get(v80_leo_lunar_houses_leoLunarHousePolicy, "annualHouseProfile")
      : get(v80_leo_lunar_houses_leoLunarHousePolicy, "houseProfile"));
  return invoke($bands, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $band = arg(argv, 0);
      if ((((truth((get($band, "house") != 1)) || !truth(get($band, "enteredThroughAscendant"))) ||
              truth(relation(get($band, "start"), "<", get($window, "start")))) ||
          truth(relation(get($band, "start"), ">=", get($window, "end"))))) {
        return <dynamic>[];
      }
      dynamic $solarAtCrossing = maybeInvoke(
        maybeInvoke($solar, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              relation(get($row, "start"), "<=", get($band, "start")),
              () => relation(get($band, "start"), "<", get($row, "end")),
            );
          },
        ]),
        "map",
        <dynamic>[v71_leo_direction_support_describeLeoDirection],
      );
      return <dynamic>[
        <String, dynamic>{
          "start": get($band, "start"),
          "end": invoke(mathClass, "min", <dynamic>[
            plus(get($band, "start"), 1),
            get($band, "end"),
            get($window, "end"),
          ]),
          "annual": $annual,
          "targetKind": $targetKind,
          "houseProfile": $houseProfile,
          "profile": get(v80_leo_lunar_houses_leoLunarHousePolicy, "ascendantCrossingProfile"),
          "kind": "secondary",
          "body": "Moon",
          "zodiac": get(v80_leo_lunar_houses_leoLunarHousePolicy, "zodiac"),
          "houseSystem": get(v80_leo_lunar_houses_leoLunarHousePolicy, "houseSystem"),
          "fromHouse": 12,
          "house": 1,
          "cuspLongitude": get($cusps, keyOf(0)),
          "motion": "direct",
          ...fields($natalMoon),
          "solarAtCrossing": $solarAtCrossing,
          "hasProgressedSolarAtCrossing": both(
            $solarAtCrossing,
            () => relation(get($solarAtCrossing, "length"), ">", 0),
          ),
        },
      ];
      return absent;
    },
  ]);
  return absent;
}

dynamic v80_leo_lunar_houses_buildLeoLunarHouses(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $houses = arg(argv, 1);
  dynamic $leo = arg(argv, 2);
  dynamic $includeAnnual = defaultValue(arg(argv, 3), () => false);
  if ((((((!truth(hasKey($houses, "moon")) || !truth(get($houses, "moon"))) ||
                  truth((maybeGet(get($houses, "placidus"), "status") != "ready"))) ||
              truth((get($leo, "status") != "ready"))) ||
          truth((get(get($leo, "natalContext"), "houseStatus") != "ready"))) ||
      truth((get(get($houses, "frame"), "birthAt") != get($leo, "birthAt"))))) {
    return <String, dynamic>{"status": "unavailable", "policy": v80_leo_lunar_houses_leoLunarHousePolicy};
  }
  dynamic $aspects = <dynamic>[...valuesOf(get($leo, "intervals")), ...valuesOf(get($leo, "progressedPairs"))];
  dynamic $annual = (truth($includeAnnual)
      ? callFn(v80_leo_lunar_houses_leoAnnualLunarHouseBands, <dynamic>[$window, get($houses, "frame")])
      : <dynamic>[]);
  dynamic $natalMoon = callFn(v80_leo_lunar_houses_readCrossingNatalMoon, <dynamic>[
    get(get($leo, "natalContext"), "bodies"),
  ]);
  dynamic $solar = (truth($includeAnnual)
      ? invoke(get($leo, "progressedPairs"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $band = arg(argv, 0);
            return both((get($band, "progressedBody") == "Sun"), () => (get($band, "targetKind") == "progressed"));
          },
        ])
      : absent);
  dynamic $natalBands = invoke(get($houses, "moon"), "map", <dynamic>[
    (dynamic self, List argv) {
      final temp19 = arg(argv, 0);
      dynamic $start = get(temp19, "start");
      dynamic $end = get(temp19, "end");
      dynamic $natalHouse = get(temp19, "natalHouse");
      dynamic $enteredThroughAscendant = get(temp19, "enteredThroughAscendant");
      return <String, dynamic>{
        "start": $start,
        "end": $end,
        "house": $natalHouse,
        "enteredThroughAscendant": $enteredThroughAscendant,
      };
    },
  ]);
  dynamic $isStudyHouse = (dynamic self, List argv) {
    final temp20 = arg(argv, 0);
    dynamic $house = get(temp20, "house");
    return either(($house == 8), () => ($house == 9));
  };
  return <String, dynamic>{
    "status": "ready",
    "policy": v80_leo_lunar_houses_leoLunarHousePolicy,
    "annual": $annual,
    "studyBands": <dynamic>[
      ...valuesOf(
        invoke(invoke($natalBands, "filter", <dynamic>[$isStudyHouse]), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $band = arg(argv, 0);
            return <String, dynamic>{
              ...fields($band),
              "targetKind": "natal",
              "houseProfile": get(v80_leo_lunar_houses_leoLunarHousePolicy, "houseProfile"),
            };
          },
        ]),
      ),
      ...valuesOf(
        invoke($annual, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp21 = arg(argv, 0);
            dynamic $bands = get(temp21, "bands");
            return invoke(invoke($bands, "filter", <dynamic>[$isStudyHouse]), "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return <String, dynamic>{
                  ...fields($band),
                  "targetKind": "progressed",
                  "houseProfile": get(v80_leo_lunar_houses_leoLunarHousePolicy, "annualHouseProfile"),
                };
              },
            ]);
          },
        ]),
      ),
    ],
    "ascendantCrossings": <dynamic>[
      ...valuesOf(
        callFn(v80_leo_lunar_houses_ascendantCrossings, <dynamic>[
          $window,
          $natalBands,
          get(get($houses, "placidus"), "cusps"),
          $natalMoon,
          $solar,
        ]),
      ),
      ...valuesOf(
        invoke($annual, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp22 = arg(argv, 0);
            dynamic $annualStart = get(temp22, "annualStart");
            dynamic $annualEnd = get(temp22, "annualEnd");
            dynamic $cusps = get(temp22, "cusps");
            dynamic $bands = get(temp22, "bands");
            return callFn(v80_leo_lunar_houses_ascendantCrossings, <dynamic>[
              $window,
              $bands,
              $cusps,
              $natalMoon,
              $solar,
              <String, dynamic>{"annualStart": $annualStart, "annualEnd": $annualEnd},
            ]);
          },
        ]),
      ),
    ],
    "intervals": <dynamic>[
      ...valuesOf(
        callFn(v80_leo_lunar_houses_splitLeoLunarHouses, <dynamic>[
          $window,
          $natalBands,
          $aspects,
          get($leo, "natalContext"),
          get(get($houses, "placidus"), "cusps"),
          absent,
          $annual,
        ]),
      ),
      ...valuesOf(
        invoke($annual, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp23 = arg(argv, 0);
            dynamic $annualStart = get(temp23, "annualStart");
            dynamic $annualEnd = get(temp23, "annualEnd");
            dynamic $cusps = get(temp23, "cusps");
            dynamic $bands = get(temp23, "bands");
            return callFn(v80_leo_lunar_houses_splitLeoLunarHouses, <dynamic>[
              $window,
              $bands,
              $aspects,
              get($leo, "natalContext"),
              $cusps,
              <String, dynamic>{"annualStart": $annualStart, "annualEnd": $annualEnd},
            ]);
          },
        ]),
      ),
    ],
  };
  return absent;
}
