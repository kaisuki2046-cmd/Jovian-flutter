// GENERATED from src/features/fortune/control/sepharial-lunation.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v64_sepharial_lunation_day = 86400000;
dynamic v64_sepharial_lunation_rad = (get(mathClass, "PI") / 180);
dynamic v64_sepharial_lunation_normalize = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return remainder(plus(remainder($value, 360), 360), 360);
};
dynamic v64_sepharial_lunation_distance = (dynamic self, List argv) {
  dynamic $a = arg(argv, 0);
  dynamic $b = arg(argv, 1);
  return invoke(mathClass, "abs", <dynamic>[
    (callFn(v64_sepharial_lunation_normalize, <dynamic>[plus(($a - $b), 180)]) - 180),
  ]);
};
dynamic v64_sepharial_lunation_planets = <dynamic>[
  "Sun",
  "Moon",
  "Mercury",
  "Venus",
  "Mars",
  "Jupiter",
  "Saturn",
  "Uranus",
  "Neptune",
];
dynamic v64_sepharial_lunation_angles = <dynamic>["ASC", "MC"];
dynamic v64_sepharial_lunation_majorTransitOrder = <dynamic>["Neptune", "Uranus", "Saturn", "Jupiter", "Mars"];
dynamic v64_sepharial_lunation_majorTransits = construct(setFn, <dynamic>[v64_sepharial_lunation_majorTransitOrder]);
dynamic v64_sepharial_lunation_natalSignificators = construct(setFn, <dynamic>[
  <dynamic>["Sun", "Moon", ...valuesOf(v64_sepharial_lunation_angles)],
]);
dynamic v64_sepharial_lunation_aspectOffsets = <dynamic>[
  <String, dynamic>{"aspect": "conjunction", "offset": 0},
  <String, dynamic>{"aspect": "semisquare", "offset": 45},
  <String, dynamic>{"aspect": "sextile", "offset": 60},
  <String, dynamic>{"aspect": "square", "offset": 90},
  <String, dynamic>{"aspect": "trine", "offset": 120},
  <String, dynamic>{"aspect": "sesquiquadrate", "offset": 135},
  <String, dynamic>{"aspect": "opposition", "offset": 180},
];
dynamic v64_sepharial_lunation_lunationAspects = invoke(v64_sepharial_lunation_aspectOffsets, "filter", <dynamic>[
  (dynamic self, List argv) {
    dynamic $row = arg(argv, 0);
    return invoke(<dynamic>["conjunction", "sextile", "trine"], "includes", <dynamic>[get($row, "aspect")]);
  },
]);
dynamic v64_sepharial_lunation_sepharialLunationPolicy = <String, dynamic>{
  "profile": "sepharial-lunation-hierarchy-v1",
  "zodiac": "tropical",
  "order": <dynamic>["primary", "transit", "lunar_direction", "lunation"],
  "angularMeasure": "forward-ecliptic-midheaven-arc-one-degree-per-year",
  "sphericalPrimaryProfile": v65_sepharial_primary_directions_sepharialSphericalPrimaryProfile,
  "lunarClock": "sepharial-1914-january-noon-monthly-motion-v1",
  "annualProgressedLunarDirectionProfile": "sepharial-1914-calendar-year-progressed-planet-v1",
  "newMoonSignificatorProfile": "sepharial-1914-new-moon-at-natal-significators-v1",
  "lunarDayInterpolation": "utc-month-uniform-clock-candidate",
  "natalContact": "exact-conjunction-with-seconds-precision-tolerance",
  "stationContact": "actual-major-planet-station-exactly-on-natal-significator",
  "exactTolerance": get(v36_western_houses_westernHousePolicy, "sepharialLunationTolerance"),
  "duplicateLunationContactMs": 5000,
};
dynamic v64_sepharial_lunation_angularDirectionNature(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $aspect = arg(argv, 1);
  if ((truth(($aspect == "sextile")) || truth(($aspect == "trine")))) {
    return "favourable";
  }
  if ((((truth(($aspect == "opposition")) || truth(($aspect == "square"))) || truth(($aspect == "semisquare"))) ||
      truth(($aspect == "sesquiquadrate")))) {
    return "adverse";
  }
  if (truth(($aspect == "conjunction"))) {
    if ((((truth(($body == "Jupiter")) || truth(($body == "Venus"))) || truth(($body == "Sun"))) ||
        truth(($body == "Moon")))) {
      return "favourable";
    }
    if ((((truth(($body == "Neptune")) || truth(($body == "Uranus"))) || truth(($body == "Saturn"))) ||
        truth(($body == "Mars")))) {
      return "adverse";
    }
  }
  return "unclassified";
  return absent;
}

dynamic v64_sepharial_lunation_mercuryNatalCondition(dynamic self, List argv) {
  dynamic $targets = arg(argv, 0);
  dynamic $mercury = invoke($targets, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "body") == "Mercury");
    },
  ]);
  dynamic $contacts = invoke(
    invoke(
      invoke($targets, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both(
            both((get($row, "body") != "Mercury"), () => (get($row, "body") != "ASC")),
            () => (get($row, "body") != "MC"),
          );
        },
      ]),
      "flatMap",
      <dynamic>[
        (dynamic self, List argv) {
          final temp1 = arg(argv, 0);
          dynamic $body = get(temp1, "body");
          dynamic $longitude = get(temp1, "longitude");
          dynamic $separation = callFn(v64_sepharial_lunation_distance, <dynamic>[
            get($mercury, "longitude"),
            $longitude,
          ]);
          dynamic $orb = ((truth(($body == "Sun")) || truth(($body == "Moon"))) ? 7 : 5);
          return invoke(v64_sepharial_lunation_aspectOffsets, "flatMap", <dynamic>[
            (dynamic self, List argv) {
              final temp2 = arg(argv, 0);
              dynamic $aspect = get(temp2, "aspect");
              dynamic $offset = get(temp2, "offset");
              dynamic $difference = invoke(mathClass, "abs", <dynamic>[($separation - $offset)]);
              return (truth(relation($difference, ">", $orb))
                  ? <dynamic>[]
                  : <dynamic>[
                      <String, dynamic>{
                        "body": $body,
                        "aspect": $aspect,
                        "difference": $difference,
                        "orb": $orb,
                        "nature": callFn(v64_sepharial_lunation_angularDirectionNature, <dynamic>[$body, $aspect]),
                      },
                    ]);
              return absent;
            },
          ]);
          return absent;
        },
      ],
    ),
    "sort",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $first = arg(argv, 0);
        dynamic $second = arg(argv, 1);
        return (get($first, "difference") - get($second, "difference"));
      },
    ],
  );
  dynamic $nearest = invoke($contacts, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $contact = arg(argv, 0);
      return (get($contact, "difference") == maybeGet(get($contacts, keyOf(0)), "difference"));
    },
  ]);
  dynamic $sign = invoke(mathClass, "floor", <dynamic>[(get($mercury, "longitude") / 30)]);
  dynamic $signCondition = (truth(invoke(<dynamic>[2, 5], "includes", <dynamic>[$sign]))
      ? "domicile"
      : (truth(invoke(<dynamic>[8, 11], "includes", <dynamic>[$sign])) ? "opposite" : "other"));
  dynamic $nature =
      ((truth(get($nearest, keyOf(0))) &&
          truth(
            invoke($nearest, "every", <dynamic>[
              (dynamic self, List argv) {
                dynamic $contact = arg(argv, 0);
                return (get($contact, "nature") == get(get($nearest, keyOf(0)), "nature"));
              },
            ]),
          ))
      ? get(get($nearest, keyOf(0)), "nature")
      : "unclassified");
  dynamic $agreesWithSign = both(
    either(($signCondition != "domicile"), () => ($nature == "favourable")),
    () => either(($signCondition != "opposite"), () => ($nature == "adverse")),
  );
  return <String, dynamic>{
    "sign": $sign,
    "signCondition": $signCondition,
    "nearest": $nearest,
    "nature": (truth($agreesWithSign) ? $nature : "unclassified"),
  };
  return absent;
}

dynamic v64_sepharial_lunation_aspectPoints(dynamic self, List argv) {
  dynamic $longitude = arg(argv, 0);
  return invoke(v64_sepharial_lunation_aspectOffsets, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp3 = arg(argv, 0);
      dynamic $aspect = get(temp3, "aspect");
      dynamic $offset = get(temp3, "offset");
      return invoke(
        ((truth(($offset == 0)) || truth(($offset == 180))) ? <dynamic>[$offset] : <dynamic>[$offset, (-$offset)]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $delta = arg(argv, 0);
            return <String, dynamic>{
              "aspect": $aspect,
              "longitude": callFn(v64_sepharial_lunation_normalize, <dynamic>[plus($longitude, $delta)]),
            };
          },
        ],
      );
    },
  ]);
  return absent;
}

dynamic v64_sepharial_lunation_sepharialMidheavenAtRising(dynamic self, List argv) {
  dynamic $longitude = arg(argv, 0);
  dynamic $latitude = arg(argv, 1);
  dynamic $obliquity = arg(argv, 2);
  final temp4 = callFn(v36_western_houses_eclipticEquator, <dynamic>[$longitude, $obliquity]);
  dynamic $rightAscension = get(temp4, "rightAscension");
  dynamic $declination = get(temp4, "declination");
  dynamic $hourAngleCosine =
      ((-math.tan(($latitude * v64_sepharial_lunation_rad))) * math.tan(($declination * v64_sepharial_lunation_rad)));
  if (truth(relation(invoke(mathClass, "abs", <dynamic>[$hourAngleCosine]), ">=", 1))) {
    return absent;
  }
  return get(
    callFn(v36_western_houses_anglesFromFrame, <dynamic>[
      ($rightAscension - (math.acos($hourAngleCosine) / v64_sepharial_lunation_rad)),
      $latitude,
      $obliquity,
    ]),
    "midheaven",
  );
  return absent;
}

dynamic v64_sepharial_lunation_angularDirections(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $frame = arg(argv, 1);
  dynamic $targets = arg(argv, 2);
  dynamic $cusps = arg(argv, 3);
  final temp5 = $frame;
  dynamic $birthAt = get(temp5, "birthAt");
  dynamic $latitude = get(temp5, "latitude");
  dynamic $obliquity = get(temp5, "obliquity");
  dynamic $mercury = callFn(v64_sepharial_lunation_mercuryNatalCondition, <dynamic>[$targets]);
  return invoke(
    invoke(
      invoke($targets, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $target = arg(argv, 0);
          return both((get($target, "body") != "ASC"), () => (get($target, "body") != "MC"));
        },
      ]),
      "flatMap",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $target = arg(argv, 0);
          return invoke(
            callFn(v64_sepharial_lunation_aspectPoints, <dynamic>[get($target, "longitude")]),
            "flatMap",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $place = arg(argv, 0);
                return invoke(v64_sepharial_lunation_angles, "flatMap", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $angle = arg(argv, 0);
                    dynamic $mc = (truth(($angle == "MC"))
                        ? get($place, "longitude")
                        : callFn(v64_sepharial_lunation_sepharialMidheavenAtRising, <dynamic>[
                            get($place, "longitude"),
                            $latitude,
                            $obliquity,
                          ]));
                    if (truth(($mc == absent))) {
                      return <dynamic>[];
                    }
                    dynamic $arc = callFn(v64_sepharial_lunation_normalize, <dynamic>[($mc - get($cusps, keyOf(9)))]);
                    dynamic $at = invoke(mathClass, "round", <dynamic>[
                      callFn(v26_western_progressions_progressionRealTime, <dynamic>[
                        $birthAt,
                        plus($birthAt, ($arc * v64_sepharial_lunation_day)),
                      ]),
                    ]);
                    dynamic $mercuryCondition =
                        ((truth((get($target, "body") == "Mercury")) && truth((get($place, "aspect") == "conjunction")))
                        ? $mercury
                        : absent);
                    return ((truth(relation(get($window, "start"), "<=", $at)) &&
                            truth(relation($at, "<", get($window, "end"))))
                        ? <dynamic>[
                            <String, dynamic>{
                              "at": $at,
                              "angle": $angle,
                              "body": get($target, "body"),
                              "aspect": get($place, "aspect"),
                              "natalHouse": callFn(v36_western_houses_zodiacalHouse, <dynamic>[
                                get($target, "longitude"),
                                $cusps,
                              ]),
                              "arc": $arc,
                              "nature": fallback(
                                maybeGet($mercuryCondition, "nature"),
                                () => callFn(v64_sepharial_lunation_angularDirectionNature, <dynamic>[
                                  get($target, "body"),
                                  get($place, "aspect"),
                                ]),
                              ),
                              ...fields(
                                both($mercuryCondition, () => <String, dynamic>{"mercuryCondition": $mercuryCondition}),
                              ),
                            },
                          ]
                        : <dynamic>[]);
                    return absent;
                  },
                ]);
              },
            ],
          );
        },
      ],
    ),
    "sort",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $a = arg(argv, 0);
        dynamic $b = arg(argv, 1);
        return (get($a, "at") - get($b, "at"));
      },
    ],
  );
  return absent;
}

dynamic v64_sepharial_lunation_sphericalDirections(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $frame = arg(argv, 1);
  final temp6 = $frame;
  dynamic $birthAt = get(temp6, "birthAt");
  dynamic $positions = construct(mapFn, <dynamic>[
    invoke(v64_sepharial_lunation_planets, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $body = arg(argv, 0);
        return <dynamic>[
          $body,
          callFn(v65_sepharial_primary_directions_sepharialNatalEquatorialPosition, <dynamic>[$body, $birthAt]),
        ];
      },
    ]),
  ]);
  dynamic $luminaries = construct(setFn, <dynamic>[
    <dynamic>["Sun", "Moon"],
  ]);
  dynamic $timed = invoke(v64_sepharial_lunation_planets, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $body = arg(argv, 0);
      dynamic $position = invoke($positions, "get", <dynamic>[$body]);
      dynamic $contacts = <dynamic>[
        ...valuesOf(callFn(v65_sepharial_primary_directions_sepharialMundaneAngleArcs, <dynamic>[$frame, $position])),
        ...valuesOf(
          invoke(v64_sepharial_lunation_planets, "flatMap", <dynamic>[
            (dynamic self, List argv) {
              dynamic $indicator = arg(argv, 0);
              if ((truth(($body == $indicator)) ||
                  (!truth(invoke($luminaries, "has", <dynamic>[$body])) &&
                      !truth(invoke($luminaries, "has", <dynamic>[$indicator]))))) {
                return <dynamic>[];
              }
              dynamic $arc = callFn(v65_sepharial_primary_directions_sepharialMundaneConjunctionArc, <dynamic>[
                $frame,
                $position,
                invoke($positions, "get", <dynamic>[$indicator]),
              ]);
              return (truth(($arc == absent))
                  ? <dynamic>[]
                  : <dynamic>[
                      <String, dynamic>{
                        "indicator": $indicator,
                        "aspect": "conjunction",
                        "sphericalPoint": "luminary-semiarc",
                        "arc": $arc,
                      },
                    ]);
              return absent;
            },
          ]),
        ),
      ];
      return invoke($contacts, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          final temp7 = arg(argv, 0);
          dynamic $arc = get(temp7, "arc");
          dynamic $contact = omit(temp7, ["arc"]);
          dynamic $arcDegrees = invoke(mathClass, "abs", <dynamic>[$arc]);
          dynamic $at = invoke(mathClass, "round", <dynamic>[
            callFn(v26_western_progressions_progressionRealTime, <dynamic>[
              $birthAt,
              plus($birthAt, ($arcDegrees * v64_sepharial_lunation_day)),
            ]),
          ]);
          return ((truth(relation(get($window, "start"), "<=", $at)) && truth(relation($at, "<", get($window, "end"))))
              ? <dynamic>[
                  <String, dynamic>{
                    ...fields($contact),
                    "body": $body,
                    "at": $at,
                    "arcDegrees": $arcDegrees,
                    "motion": (truth(relation($arc, "<", 0)) ? "converse" : "direct"),
                  },
                ]
              : <dynamic>[]);
          return absent;
        },
      ]);
      return absent;
    },
  ]);
  return invoke($timed, "sort", <dynamic>[
    (dynamic self, List argv) {
      dynamic $first = arg(argv, 0);
      dynamic $second = arg(argv, 1);
      return (get($first, "at") - get($second, "at"));
    },
  ]);
  return absent;
}

dynamic v64_sepharial_lunation_exactSolarContacts(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $birthAt = arg(argv, 1);
  dynamic $target = arg(argv, 2);
  dynamic $places = callFn(v64_sepharial_lunation_aspectPoints, <dynamic>[get($target, "longitude")]);
  dynamic $read = (dynamic self, List argv) {
    dynamic $at = arg(argv, 0);
    return get(
      callFn(v26_western_progressions_readProgressionPosition, <dynamic>[
        "Sun",
        callFn(v26_western_progressions_progressionEpoch, <dynamic>[$birthAt, $at]),
        $birthAt,
      ]),
      "longitude",
    );
  };
  return invoke(
    get(
      callFn(v36_western_houses_scanCircularRegions, <dynamic>[
        $window,
        $read,
        invoke($places, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $place = arg(argv, 0);
            return get($place, "longitude");
          },
        ]),
        (2 * v64_sepharial_lunation_day),
      ]),
      "crossings",
    ),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $hit = arg(argv, 0);
        return <String, dynamic>{
          "at": get($hit, "at"),
          "aspect": get(get($places, keyOf(get($hit, "boundaryIndex"))), "aspect"),
        };
      },
    ],
  );
  return absent;
}

dynamic v64_sepharial_lunation_buildSepharialLunarYearTable(dynamic self, List argv) {
  dynamic $birthAt = arg(argv, 0);
  dynamic $year = arg(argv, 1);
  dynamic $birth = construct(dateFn, <dynamic>[$birthAt]);
  dynamic $civilMonths =
      ((($year - invoke($birth, "getUTCFullYear", <dynamic>[])) * 12) - invoke($birth, "getUTCMonth", <dynamic>[]));
  dynamic $symbolicDay = (4 * 60000);
  dynamic $epochAt = plus(
    plus($birthAt, ($civilMonths * (v64_sepharial_lunation_day / 12))),
    ((1 - invoke($birth, "getUTCDate", <dynamic>[])) * $symbolicDay),
  );
  dynamic $precedingNoon = plus(
    (invoke(mathClass, "floor", <dynamic>[
          (($epochAt - (v64_sepharial_lunation_day / 2)) / v64_sepharial_lunation_day),
        ]) *
        v64_sepharial_lunation_day),
    (v64_sepharial_lunation_day / 2),
  );
  dynamic $longitudeAt = (dynamic self, List argv) {
    dynamic $at = arg(argv, 0);
    return get(callFn(v26_western_progressions_readProgressionPosition, <dynamic>["Moon", $at, $birthAt]), "longitude");
  };
  dynamic $januaryLongitude = callFn($longitudeAt, <dynamic>[$epochAt]);
  dynamic $dailyMotion = callFn(v64_sepharial_lunation_normalize, <dynamic>[
    (callFn($longitudeAt, <dynamic>[plus($precedingNoon, v64_sepharial_lunation_day)]) -
        callFn($longitudeAt, <dynamic>[$precedingNoon])),
  ]);
  dynamic $monthlyMotion = (invoke(mathClass, "round", <dynamic>[(($dailyMotion * 60) / 12)]) / 60);
  return <String, dynamic>{
    "epochAt": $epochAt,
    "precedingNoon": $precedingNoon,
    "januaryLongitude": $januaryLongitude,
    "monthlyMotion": $monthlyMotion,
  };
  return absent;
}

dynamic v64_sepharial_lunation_lunarTableMonths(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $birthAt = arg(argv, 1);
  dynamic $startDate = construct(dateFn, <dynamic>[get($window, "start")]);
  dynamic $endDate = construct(dateFn, <dynamic>[(get($window, "end") - 1)]);
  dynamic $birthYear = invoke(construct(dateFn, <dynamic>[$birthAt]), "getUTCFullYear", <dynamic>[]);
  dynamic $months = <dynamic>[];
  {
    dynamic $year = invoke($startDate, "getUTCFullYear", <dynamic>[]);
    for (; truth(relation($year, "<=", invoke($endDate, "getUTCFullYear", <dynamic>[]))); ($year++)) {
      final temp8 = callFn(v64_sepharial_lunation_buildSepharialLunarYearTable, <dynamic>[$birthAt, $year]);
      dynamic $januaryLongitude = get(temp8, "januaryLongitude");
      dynamic $monthlyMotion = get(temp8, "monthlyMotion");
      dynamic $first = (truth(($year == invoke($startDate, "getUTCFullYear", <dynamic>[])))
          ? invoke($startDate, "getUTCMonth", <dynamic>[])
          : 0);
      dynamic $last = (truth(($year == invoke($endDate, "getUTCFullYear", <dynamic>[])))
          ? invoke($endDate, "getUTCMonth", <dynamic>[])
          : 11);
      {
        dynamic $month = $first;
        for (; truth(relation($month, "<=", $last)); ($month++)) {
          invoke($months, "push", <dynamic>[
            <String, dynamic>{
              "start": invoke(dateFn, "UTC", <dynamic>[$year, $month, 1]),
              "end": invoke(dateFn, "UTC", <dynamic>[$year, plus($month, 1), 1]),
              "longitude": callFn(v64_sepharial_lunation_normalize, <dynamic>[
                plus($januaryLongitude, ($month * $monthlyMotion)),
              ]),
              "monthlyMotion": $monthlyMotion,
              "annualEphemerisAt": plus($birthAt, (($year - $birthYear) * v64_sepharial_lunation_day)),
            },
          ]);
        }
      }
    }
  }
  return $months;
  return absent;
}

dynamic v64_sepharial_lunation_lunarTableContacts(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $month = arg(argv, 1);
  dynamic $places = arg(argv, 2);
  return invoke($places, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp9 = arg(argv, 0);
      dynamic $aspect = get(temp9, "aspect");
      dynamic $longitude = get(temp9, "longitude");
      dynamic $arc = callFn(v64_sepharial_lunation_normalize, <dynamic>[($longitude - get($month, "longitude"))]);
      if (truth(relation($arc, ">=", get($month, "monthlyMotion")))) {
        return <dynamic>[];
      }
      dynamic $at = invoke(mathClass, "round", <dynamic>[
        plus(
          get($month, "start"),
          (($arc / get($month, "monthlyMotion")) * (get($month, "end") - get($month, "start"))),
        ),
      ]);
      return (((truth(relation(get($window, "start"), "<=", $at)) && truth(relation($at, "<", get($window, "end")))) &&
              truth(relation($at, "<", get($month, "end"))))
          ? <dynamic>[
              <String, dynamic>{"at": $at, "aspect": $aspect},
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  return absent;
}

dynamic v64_sepharial_lunation_lunarDirectionsWithPrimaryContext(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $months = arg(argv, 1);
  dynamic $target = arg(argv, 2);
  dynamic $primaryDirections = arg(argv, 3);
  dynamic $targets = arg(argv, 4);
  dynamic $sameIndicator = invoke($primaryDirections, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $direction = arg(argv, 0);
      return get($direction, "sameNatalIndicator");
    },
  ]);
  dynamic $primaryNature = maybeGet(get($sameIndicator, keyOf(0)), "nature");
  dynamic $agreedPrimaryNature =
      (((truth(($primaryNature != absent)) && truth(($primaryNature != "unclassified"))) &&
          truth(
            invoke($sameIndicator, "every", <dynamic>[
              (dynamic self, List argv) {
                dynamic $direction = arg(argv, 0);
                return (get($direction, "nature") == $primaryNature);
              },
            ]),
          ))
      ? $primaryNature
      : absent);
  dynamic $places = callFn(v64_sepharial_lunation_aspectPoints, <dynamic>[get($target, "longitude")]);
  dynamic $contacts = invoke(
    invoke($months, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $month = arg(argv, 0);
        return callFn(v64_sepharial_lunation_lunarTableContacts, <dynamic>[$window, $month, $places]);
      },
    ]),
    "sort",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $first = arg(argv, 0);
        dynamic $second = arg(argv, 1);
        return (get($first, "at") - get($second, "at"));
      },
    ],
  );
  return invoke($contacts, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $contact = arg(argv, 0);
      dynamic $nature =
          ((truth((get($target, "body") == "Mercury")) && truth((get($contact, "aspect") == "conjunction")))
          ? get(callFn(v64_sepharial_lunation_mercuryNatalCondition, <dynamic>[$targets]), "nature")
          : callFn(v64_sepharial_lunation_angularDirectionNature, <dynamic>[
              get($target, "body"),
              get($contact, "aspect"),
            ]));
      if ((!truth($agreedPrimaryNature) || truth(($nature == "unclassified")))) {
        return <String, dynamic>{...fields($contact), "nature": $nature};
      }
      dynamic $primaryRelation = (truth(($nature == $agreedPrimaryNature))
          ? "reinforcing"
          : (truth(($agreedPrimaryNature == "favourable")) ? "brief_disturbance" : "temporary_relief"));
      return <String, dynamic>{...fields($contact), "nature": $nature, "primaryRelation": $primaryRelation};
      return absent;
    },
  ]);
  return absent;
}

dynamic v64_sepharial_lunation_annualProgressedLunarDirections(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $months = arg(argv, 1);
  dynamic $target = arg(argv, 2);
  dynamic $birthAt = arg(argv, 3);
  final temp10 = $target;
  dynamic $body = get(temp10, "body");
  if (((truth(($body == "ASC")) || truth(($body == "MC"))) || truth(($body == "Moon")))) {
    return <dynamic>[];
  }
  return invoke(
    invoke($months, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $month = arg(argv, 0);
        final temp11 = $month;
        dynamic $annualEphemerisAt = get(temp11, "annualEphemerisAt");
        dynamic $annualLongitude = get(
          callFn(v26_western_progressions_readProgressionPosition, <dynamic>[$body, $annualEphemerisAt, $birthAt]),
          "longitude",
        );
        return invoke(
          callFn(v64_sepharial_lunation_lunarTableContacts, <dynamic>[
            $window,
            $month,
            callFn(v64_sepharial_lunation_aspectPoints, <dynamic>[$annualLongitude]),
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              return <String, dynamic>{
                ...fields($contact),
                "annualEphemerisAt": $annualEphemerisAt,
                "annualLongitude": $annualLongitude,
              };
            },
          ],
        );
        return absent;
      },
    ]),
    "sort",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $first = arg(argv, 0);
        dynamic $second = arg(argv, 1);
        return (get($first, "at") - get($second, "at"));
      },
    ],
  );
  return absent;
}

dynamic v64_sepharial_lunation_buildSepharialLunationContexts(dynamic self, List argv) {
  dynamic $lunations = arg(argv, 0);
  dynamic $houses = arg(argv, 1);
  dynamic $facts = arg(argv, 2);
  if ((truth((get(get($houses, "placidus"), "status") != "ready")) || !truth(get($lunations, "length")))) {
    return <dynamic>[];
  }
  final temp12 = $houses;
  dynamic $frame = get(temp12, "frame");
  final temp13 = $frame;
  dynamic $birthAt = get(temp13, "birthAt");
  final temp14 = get($houses, "placidus");
  dynamic $cusps = get(temp14, "cusps");
  dynamic $targets = <dynamic>[
    ...valuesOf(
      invoke(v64_sepharial_lunation_planets, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $body = arg(argv, 0);
          return <String, dynamic>{
            "body": $body,
            "longitude": get(
              callFn(v26_western_progressions_readProgressionPosition, <dynamic>[$body, $birthAt, $birthAt]),
              "longitude",
            ),
          };
        },
      ]),
    ),
    <String, dynamic>{"body": "ASC", "longitude": get($cusps, keyOf(0))},
    <String, dynamic>{"body": "MC", "longitude": get($cusps, keyOf(9))},
  ];
  dynamic $significators = invoke($targets, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $target = arg(argv, 0);
      return invoke(v64_sepharial_lunation_natalSignificators, "has", <dynamic>[get($target, "body")]);
    },
  ]);
  dynamic $transits = invoke($facts, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $fact = arg(argv, 0);
      final temp15 = get($fact, "normalizedPayload");
      dynamic $natalTargetId = get(temp15, "natalTargetId");
      dynamic $transitBody = get(temp15, "transitBody");
      dynamic $transitMotion = get(temp15, "transitMotion");
      dynamic $natalLongitude = get(temp15, "natalLongitude");
      dynamic $aspectType = get(temp15, "aspectType");
      if (((((((((truth((get($fact, "method") != "western")) || truth((get($fact, "scope") != "transit"))) ||
                                  truth((get($fact, "factType") != "aspect_exact"))) ||
                              truth((get($fact, "completeness") != "complete"))) ||
                          truth(($aspectType != "conjunction"))) ||
                      !truth(get($fact, "exactInstant"))) ||
                  truth((kindOf($natalLongitude) != "number"))) ||
              !truth(
                invoke(v64_sepharial_lunation_planets, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $body = arg(argv, 0);
                    return ($body == $transitBody);
                  },
                ]),
              )) ||
          truth((kindOf($natalTargetId) != "string")))) {
        return <dynamic>[];
      }
      return <dynamic>[
        <String, dynamic>{
          "at": invoke(dateFn, "parse", <dynamic>[get($fact, "exactInstant")]),
          "body": callFn(stringFn, <dynamic>[$transitBody]),
          "target": $natalTargetId,
          "natalLongitude": $natalLongitude,
          "motion": $transitMotion,
          "sourceFactIds": get($fact, "sourceFactIds"),
        },
      ];
      return absent;
    },
  ]);
  dynamic $stations = invoke($facts, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $fact = arg(argv, 0);
      final temp16 = get($fact, "normalizedPayload");
      dynamic $natalTargetId = get(temp16, "natalTargetId");
      dynamic $transitBody = get(temp16, "transitBody");
      dynamic $natalLongitude = get(temp16, "natalLongitude");
      dynamic $stationLongitude = get(temp16, "stationLongitude");
      dynamic $directionAfter = get(temp16, "directionAfter");
      dynamic $exactConjunction = get(temp16, "exactConjunction");
      if (((((((((((truth((get($fact, "method") != "western")) || truth((get($fact, "scope") != "transit"))) ||
                                          truth((get($fact, "factType") != "station_natal_contact"))) ||
                                      truth((get($fact, "completeness") != "complete"))) ||
                                  !truth(get($fact, "exactInstant"))) ||
                              truth(($exactConjunction != true))) ||
                          !truth(invoke(v64_sepharial_lunation_majorTransits, "has", <dynamic>[$transitBody]))) ||
                      !truth(invoke(v64_sepharial_lunation_natalSignificators, "has", <dynamic>[$natalTargetId]))) ||
                  truth((kindOf($stationLongitude) != "number"))) ||
              truth((kindOf($natalLongitude) != "number"))) ||
          (truth(($directionAfter != "direct")) && truth(($directionAfter != "retrograde"))))) {
        return <dynamic>[];
      }
      dynamic $target = invoke($targets, "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "body") == $natalTargetId);
        },
      ]);
      if ((!truth($target) ||
          !(truth(
                relation(
                  callFn(v64_sepharial_lunation_distance, <dynamic>[$stationLongitude, get($target, "longitude")]),
                  "<=",
                  0.000001,
                ),
              ) &&
              truth(
                relation(
                  callFn(v64_sepharial_lunation_distance, <dynamic>[$natalLongitude, get($target, "longitude")]),
                  "<=",
                  0.000001,
                ),
              )))) {
        return <dynamic>[];
      }
      return <dynamic>[
        <String, dynamic>{
          "at": invoke(dateFn, "parse", <dynamic>[get($fact, "exactInstant")]),
          "body": callFn(stringFn, <dynamic>[$transitBody]),
          "target": get($target, "body"),
          "directionAfter": $directionAfter,
          "sourceFactIds": get($fact, "sourceFactIds"),
        },
      ];
      return absent;
    },
  ]);
  dynamic $natalMoon = invoke($targets, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $target = arg(argv, 0);
      return (get($target, "body") == "Moon");
    },
  ]);
  dynamic $moonOppositionStations = invoke($facts, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $fact = arg(argv, 0);
      dynamic $body = get(get($fact, "subjectIds"), keyOf(0));
      if (((((((truth((get($fact, "method") != "western")) || truth((get($fact, "scope") != "transit"))) ||
                          truth((get($fact, "factType") != "station"))) ||
                      truth((get($fact, "completeness") != "complete"))) ||
                  truth((get($fact, "sourceEngine") != "astronomy-engine"))) ||
              !truth(get($fact, "exactInstant"))) ||
          !truth(invoke(v64_sepharial_lunation_majorTransits, "has", <dynamic>[$body])))) {
        return <dynamic>[];
      }
      final temp17 = get($fact, "normalizedPayload");
      dynamic $longitude = get(temp17, "longitude");
      dynamic $directionAfter = get(temp17, "directionAfter");
      if ((((truth((kindOf($longitude) != "number")) || !truth(invoke(numberFn, "isFinite", <dynamic>[$longitude]))) ||
              truth(
                relation(
                  invoke(mathClass, "abs", <dynamic>[
                    (callFn(v64_sepharial_lunation_distance, <dynamic>[$longitude, get($natalMoon, "longitude")]) -
                        180),
                  ]),
                  ">",
                  0.000001,
                ),
              )) ||
          (truth(($directionAfter != "direct")) && truth(($directionAfter != "retrograde"))))) {
        return <dynamic>[];
      }
      return <dynamic>[
        <String, dynamic>{
          "at": invoke(dateFn, "parse", <dynamic>[get($fact, "exactInstant")]),
          "body": $body,
          "target": get($natalMoon, "body"),
          "directionAfter": $directionAfter,
          "aspect": "opposition",
          "sourceFactIds": get($fact, "sourceFactIds"),
        },
      ];
      return absent;
    },
  ]);
  return invoke($lunations, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $lunation = arg(argv, 0);
      dynamic $inWindow = <String, dynamic>{"start": get($lunation, "start"), "end": get($lunation, "end")};
      dynamic $anchors = invoke($targets, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $target = arg(argv, 0);
          dynamic $separation = callFn(v64_sepharial_lunation_distance, <dynamic>[
            get($lunation, "longitude"),
            get($target, "longitude"),
          ]);
          dynamic $contact = invoke(v64_sepharial_lunation_lunationAspects, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                either(
                  (get($row, "aspect") == "conjunction"),
                  () => both((get($target, "body") != "ASC"), () => (get($target, "body") != "MC")),
                ),
                () => relation(
                  invoke(mathClass, "abs", <dynamic>[($separation - get($row, "offset"))]),
                  "<=",
                  get(v64_sepharial_lunation_sepharialLunationPolicy, "exactTolerance"),
                ),
              );
            },
          ]);
          return (truth($contact)
              ? <dynamic>[
                  <String, dynamic>{
                    "target": $target,
                    "separation": $separation,
                    "aspect": get($contact, "aspect"),
                    "deviation": invoke(mathClass, "abs", <dynamic>[($separation - get($contact, "offset"))]),
                  },
                ]
              : <dynamic>[]);
          return absent;
        },
      ]);
      dynamic $primaryDirections = (truth(get($anchors, "length"))
          ? callFn(v64_sepharial_lunation_angularDirections, <dynamic>[$inWindow, $frame, $targets, $cusps])
          : <dynamic>[]);
      dynamic $sphericalPrimaryDirections = (truth(get($anchors, "length"))
          ? callFn(v64_sepharial_lunation_sphericalDirections, <dynamic>[$inWindow, $frame])
          : <dynamic>[]);
      dynamic $lunarMonths = (truth(get($anchors, "length"))
          ? callFn(v64_sepharial_lunation_lunarTableMonths, <dynamic>[$inWindow, $birthAt])
          : <dynamic>[]);
      dynamic $newMoonSignificatorContacts = invoke(
        invoke(v64_sepharial_lunation_planets, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $body = arg(argv, 0);
            return both(($body != "Sun"), () => ($body != "Moon"));
          },
        ]),
        "flatMap",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $body = arg(argv, 0);
            dynamic $longitude = callFn(v24_solar_transits_readTransitLongitude, <dynamic>[
              $body,
              get($lunation, "newMoonAt"),
            ]);
            return invoke($significators, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                final temp18 = arg(argv, 0);
                dynamic $natalTarget = get(temp18, "body");
                dynamic $natalLongitude = get(temp18, "longitude");
                dynamic $separation = callFn(v64_sepharial_lunation_distance, <dynamic>[$longitude, $natalLongitude]);
                dynamic $contact = invoke(v64_sepharial_lunation_aspectOffsets, "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return relation(
                      invoke(mathClass, "abs", <dynamic>[($separation - get($row, "offset"))]),
                      "<=",
                      get(v64_sepharial_lunation_sepharialLunationPolicy, "exactTolerance"),
                    );
                  },
                ]);
                return (truth($contact)
                    ? <dynamic>[
                        <String, dynamic>{
                          "body": $body,
                          "natalTarget": $natalTarget,
                          "aspect": get($contact, "aspect"),
                          "longitude": $longitude,
                          "natalLongitude": $natalLongitude,
                          "separation": $separation,
                          "deviation": invoke(mathClass, "abs", <dynamic>[($separation - get($contact, "offset"))]),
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
      dynamic $solarMeridianNatures = <String, dynamic>{
        "conjunction": construct(setFn, <dynamic>[]),
        "aspect": construct(setFn, <dynamic>[]),
      };
      dynamic $lunarHorizonNatures = <String, dynamic>{
        "conjunction": construct(setFn, <dynamic>[]),
        "aspect": construct(setFn, <dynamic>[]),
      };
      for (final loop19 in valuesOf($newMoonSignificatorContacts)) {
        dynamic $contact = loop19;
        {
          if (truth((get($contact, "body") == "Mercury"))) {
            continue;
          }
          dynamic $area =
              ((truth((get($contact, "natalTarget") == "Sun")) || truth((get($contact, "natalTarget") == "MC")))
              ? $solarMeridianNatures
              : $lunarHorizonNatures);
          dynamic $natures = (truth((get($contact, "aspect") == "conjunction"))
              ? get($area, "conjunction")
              : get($area, "aspect"));
          invoke($natures, "add", <dynamic>[
            callFn(v64_sepharial_lunation_angularDirectionNature, <dynamic>[
              get($contact, "body"),
              get($contact, "aspect"),
            ]),
          ]);
        }
      }
      dynamic $base = <String, dynamic>{
        ...fields($lunation),
        "profile": get(v64_sepharial_lunation_sepharialLunationPolicy, "profile"),
        "order": get(v64_sepharial_lunation_sepharialLunationPolicy, "order"),
        "exactTolerance": get(v64_sepharial_lunation_sepharialLunationPolicy, "exactTolerance"),
        "lunarClock": get(v64_sepharial_lunation_sepharialLunationPolicy, "lunarClock"),
        "lunarDayInterpolation": get(v64_sepharial_lunation_sepharialLunationPolicy, "lunarDayInterpolation"),
        "annualProgressedLunarDirectionProfile": get(
          v64_sepharial_lunation_sepharialLunationPolicy,
          "annualProgressedLunarDirectionProfile",
        ),
        "sphericalPrimaryProfile": get(v64_sepharial_lunation_sepharialLunationPolicy, "sphericalPrimaryProfile"),
        "newMoonSignificatorProfile": get(v64_sepharial_lunation_sepharialLunationPolicy, "newMoonSignificatorProfile"),
        "hasExactNewMoonSignificatorContact": relation(get($newMoonSignificatorContacts, "length"), ">", 0),
        "newMoonSignificatorContacts": $newMoonSignificatorContacts,
        "newMoonSolarMeridianBeneficConjunction": invoke(get($solarMeridianNatures, "conjunction"), "has", <dynamic>[
          "favourable",
        ]),
        "newMoonLunarHorizonBeneficConjunction": invoke(get($lunarHorizonNatures, "conjunction"), "has", <dynamic>[
          "favourable",
        ]),
        "newMoonSolarMeridianAdverseConjunction": invoke(get($solarMeridianNatures, "conjunction"), "has", <dynamic>[
          "adverse",
        ]),
        "newMoonLunarHorizonAdverseConjunction": invoke(get($lunarHorizonNatures, "conjunction"), "has", <dynamic>[
          "adverse",
        ]),
        "newMoonSolarMeridianFavourableAspect": invoke(get($solarMeridianNatures, "aspect"), "has", <dynamic>[
          "favourable",
        ]),
        "newMoonLunarHorizonFavourableAspect": invoke(get($lunarHorizonNatures, "aspect"), "has", <dynamic>[
          "favourable",
        ]),
        "newMoonSolarMeridianAdverseAspect": invoke(get($solarMeridianNatures, "aspect"), "has", <dynamic>["adverse"]),
        "newMoonLunarHorizonAdverseAspect": invoke(get($lunarHorizonNatures, "aspect"), "has", <dynamic>["adverse"]),
      };
      return invoke((truth(get($anchors, "length")) ? $anchors : <dynamic>[absent]), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $contact = arg(argv, 0);
          dynamic $target = maybeGet($contact, "target");
          dynamic $passing = (truth($target)
              ? invoke($transits, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $transit = arg(argv, 0);
                    return both(
                      both(
                        both(
                          both(
                            (get($transit, "target") == get($target, "body")),
                            () => relation(get($inWindow, "start"), "<=", get($transit, "at")),
                          ),
                          () => relation(get($transit, "at"), "<", get($inWindow, "end")),
                        ),
                        () => relation(
                          callFn(v64_sepharial_lunation_distance, <dynamic>[
                            get($transit, "natalLongitude"),
                            get($target, "longitude"),
                          ]),
                          "<=",
                          get(v64_sepharial_lunation_sepharialLunationPolicy, "exactTolerance"),
                        ),
                      ),
                      () =>
                          (!((truth((get($transit, "body") == "Sun")) || truth((get($transit, "body") == "Moon"))) &&
                              truth(
                                relation(
                                  invoke(mathClass, "abs", <dynamic>[
                                    (get($transit, "at") - get($lunation, "newMoonAt")),
                                  ]),
                                  "<=",
                                  get(v64_sepharial_lunation_sepharialLunationPolicy, "duplicateLunationContactMs"),
                                ),
                              ))),
                    );
                  },
                ])
              : <dynamic>[]);
          dynamic $stationary = (truth($target)
              ? invoke(
                  <dynamic>[...valuesOf($stations), ...valuesOf($moonOppositionStations)],
                  "filter",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $station = arg(argv, 0);
                      return both(
                        relation(get($inWindow, "start"), "<=", get($station, "at")),
                        () => relation(get($station, "at"), "<", get($inWindow, "end")),
                      );
                    },
                  ],
                )
              : <dynamic>[]);
          dynamic $primary = invoke($primaryDirections, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $direction = arg(argv, 0);
              return <String, dynamic>{
                ...fields($direction),
                "sameNatalIndicator": either(
                  (get($direction, "body") == maybeGet($target, "body")),
                  () => (get($direction, "angle") == maybeGet($target, "body")),
                ),
              };
            },
          ]);
          dynamic $majorPasses = construct(setFn, <dynamic>[
            invoke($passing, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $transit = arg(argv, 0);
                return get($transit, "body");
              },
            ]),
          ]);
          dynamic $comparedMajorTransits = invoke(v64_sepharial_lunation_majorTransitOrder, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $body = arg(argv, 0);
              return invoke($majorPasses, "has", <dynamic>[$body]);
            },
          ]);
          return <String, dynamic>{
            ...fields($base),
            "natalTarget": maybeGet($target, "body"),
            "natalLongitude": maybeGet($target, "longitude"),
            "separation": maybeGet($contact, "separation"),
            "exactNatalContact": (maybeGet($contact, "aspect") == "conjunction"),
            "natalLunationAspect": maybeGet($contact, "aspect"),
            "exactNatalSupportAspect": either(
              (maybeGet($contact, "aspect") == "sextile"),
              () => (maybeGet($contact, "aspect") == "trine"),
            ),
            "natalLunationDeviation": maybeGet($contact, "deviation"),
            "natalHouse": (truth($target)
                ? callFn(v36_western_houses_zodiacalHouse, <dynamic>[get($target, "longitude"), $cusps])
                : absent),
            "lunarDirections": (truth($target)
                ? callFn(v64_sepharial_lunation_lunarDirectionsWithPrimaryContext, <dynamic>[
                    $inWindow,
                    $lunarMonths,
                    $target,
                    $primary,
                    $targets,
                  ])
                : <dynamic>[]),
            "annualProgressedLunarDirections": (truth($target)
                ? callFn(v64_sepharial_lunation_annualProgressedLunarDirections, <dynamic>[
                    $inWindow,
                    $lunarMonths,
                    $target,
                    $birthAt,
                  ])
                : <dynamic>[]),
            "solarDirections":
                (((!truth($target) || truth((get($target, "body") == "ASC"))) || truth((get($target, "body") == "MC")))
                ? <dynamic>[]
                : callFn(v64_sepharial_lunation_exactSolarContacts, <dynamic>[$inWindow, $birthAt, $target])),
            "transits": invoke($passing, "map", <dynamic>[
              (dynamic self, List argv) {
                final temp20 = arg(argv, 0);
                dynamic $at = get(temp20, "at");
                dynamic $body = get(temp20, "body");
                dynamic $motion = get(temp20, "motion");
                return <String, dynamic>{
                  "at": $at,
                  "body": $body,
                  "motion": $motion,
                  "majorRetrograde": both(
                    invoke(v64_sepharial_lunation_majorTransits, "has", <dynamic>[$body]),
                    () => ($motion == "retrograde"),
                  ),
                };
              },
            ]),
            "majorTransitPrecedence": (truth(relation(get($comparedMajorTransits, "length"), ">", 1))
                ? $comparedMajorTransits
                : absent),
            "stationaryTransits": invoke($stationary, "map", <dynamic>[
              (dynamic self, List argv) {
                final temp21 = arg(argv, 0);
                dynamic $_ids = get(temp21, "sourceFactIds");
                dynamic $station = omit(temp21, ["sourceFactIds"]);
                return <String, dynamic>{
                  ...fields($station),
                  "sameNatalIndicator": (get($station, "target") == maybeGet($target, "body")),
                };
              },
            ]),
            "primaryDirections": $primary,
            "sphericalPrimaryDirections": invoke($sphericalPrimaryDirections, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $direction = arg(argv, 0);
                return <String, dynamic>{
                  ...fields($direction),
                  "sameNatalIndicator": either(
                    (get($direction, "body") == maybeGet($target, "body")),
                    () => (get($direction, "indicator") == maybeGet($target, "body")),
                  ),
                };
              },
            ]),
            "sourceFactIds": <dynamic>[
              ...valuesOf(
                construct(setFn, <dynamic>[
                  invoke(
                    <dynamic>[...valuesOf($passing), ...valuesOf($stationary)],
                    "flatMap",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $transit = arg(argv, 0);
                        return get($transit, "sourceFactIds");
                      },
                    ],
                  ),
                ]),
              ),
            ],
          };
          return absent;
        },
      ]);
      return absent;
    },
  ]);
  return absent;
}
