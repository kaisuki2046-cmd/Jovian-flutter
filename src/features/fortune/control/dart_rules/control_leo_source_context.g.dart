// GENERATED from src/features/fortune/control/leo-source-context.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v67_leo_source_context_day = 86400000;
dynamic v67_leo_source_context_rad = (get(mathClass, "PI") / 180);
dynamic v67_leo_source_context_leoNatalBodies = <dynamic>[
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
dynamic v67_leo_source_context_leoVenusNeptuneOtherBodies = construct(setFn, <dynamic>[
  <dynamic>["Mercury", "Mars", "Jupiter", "Saturn", "Uranus"],
]);
dynamic v67_leo_source_context_targets = <String, dynamic>{
  "Sun": invoke(v67_leo_source_context_leoNatalBodies, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $b = arg(argv, 0);
      return ($b != "Sun");
    },
  ]),
  "Moon": invoke(v67_leo_source_context_leoNatalBodies, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $b = arg(argv, 0);
      return ($b != "Moon");
    },
  ]),
  "Mercury": <dynamic>["Venus", "Mars", "Jupiter", "Saturn", "Uranus", "Neptune"],
  "Venus": <dynamic>["Mars", "Jupiter", "Saturn", "Uranus", "Neptune"],
  "Mars": <dynamic>["Jupiter", "Saturn", "Uranus", "Neptune"],
};
dynamic v67_leo_source_context_slowPlanetPairs = <String, dynamic>{
  "Jupiter": <dynamic>["Saturn", "Uranus", "Neptune"],
  "Saturn": <dynamic>["Uranus", "Neptune"],
  "Uranus": <dynamic>["Neptune"],
};
dynamic v67_leo_source_context_canScanLeoProgressedPair(dynamic self, List argv) {
  dynamic $first = arg(argv, 0);
  dynamic $second = arg(argv, 1);
  return callFn(booleanFn, <dynamic>[
    either(
      maybeInvoke(get(v67_leo_source_context_targets, keyOf($first)), "includes", <dynamic>[$second]),
      () => maybeInvoke(get(v67_leo_source_context_targets, keyOf($second)), "includes", <dynamic>[$first]),
    ),
  ]);
  return absent;
}

dynamic v67_leo_source_context_arc = (dynamic self, List argv) {
  dynamic $n = arg(argv, 0);
  return (remainder(plus(remainder($n, 360), 540), 360) - 180);
};
dynamic v67_leo_source_context_angularHouses = <dynamic>[1, 4, 7, 10];
dynamic v67_leo_source_context_lunarBridgeNatalTargets = <dynamic>["Sun", "Mercury"];
dynamic v67_leo_source_context_signBoundaries = invoke(arrayFn, "from", <dynamic>[
  <String, dynamic>{"length": 12},
  (dynamic self, List argv) {
    dynamic $_ = arg(argv, 0);
    dynamic $sign = arg(argv, 1);
    return ($sign * 30);
  },
]);
dynamic v67_leo_source_context_leoSourcePolicy = <String, dynamic>{
  "profile": "leo-1906-source-context-v1",
  "zodiac": "tropical",
  "timeKey": get(v26_western_progressions_progressionPolicy, "version"),
  "longitudeOrb": get(v26_western_progressions_progressionPolicy, "longitudeOrb"),
  "longitudeOrbStatus": "declared-product-threshold-not-universal-source-orb",
  "parallelOrb": 1,
  "parallelComparison": "absolute-declination-north-south-not-required",
  "declinationFrame": "geocentric-apparent-equator-of-each-ephemeris-date",
  "natalHouseSystem": "placidus",
  "lunarLink": "same-body-in-same-chart-and-real-time-intersection-not-same-nature",
  "directionLists": "progressed-to-natal-and-progressed-to-progressed",
  "sourceConflict": "source-normalized-same-hemisphere-text-differs-from-1906-calculation-instructions",
  "rulership": v68_leo_rulership_leoRulershipPolicy,
  "directionSignProfile": "leo-1906-moving-and-natal-signs-v1",
  "natalProminence": "leo-green-angular-houses-and-shortest-natal-longitude-distance-to-midheaven",
  "natalFinancialProfile": v69_leo_natal_aspects_leoNatalFinancialProfile,
  "appendixDateProfile": "leo-1906-appendix-v-greenwich-noon-v1",
  "lunarExactObservationProfile": "leo-1906-lunar-exact-observation-v1",
  "mutualExactObservationProfile": "leo-1906-mutual-exact-observation-v1",
};
dynamic v67_leo_source_context_readLeoAppendixDate(dynamic self, List argv) {
  dynamic $birthAt = arg(argv, 0);
  dynamic $ephemerisAt = arg(argv, 1);
  dynamic $hour = 3600000;
  dynamic $siderealRate = plus(1, (1 / 365.2422));
  dynamic $birthNoon = plus(
    (invoke(mathClass, "floor", <dynamic>[($birthAt / v67_leo_source_context_day)]) * v67_leo_source_context_day),
    (v67_leo_source_context_day / 2),
  );
  dynamic $symbolicNoon = plus(
    (invoke(mathClass, "floor", <dynamic>[
          (($ephemerisAt - (v67_leo_source_context_day / 2)) / v67_leo_source_context_day),
        ]) *
        v67_leo_source_context_day),
    (v67_leo_source_context_day / 2),
  );
  dynamic $symbolicDays = (($symbolicNoon - $birthNoon) / v67_leo_source_context_day);
  dynamic $nativeNoonSidereal = callFn(v3_astronomy_SiderealTime, <dynamic>[
    construct(dateFn, <dynamic>[$birthNoon]),
  ]);
  dynamic $rawNoonGap =
      ($nativeNoonSidereal -
      callFn(v3_astronomy_SiderealTime, <dynamic>[
        construct(dateFn, <dynamic>[$birthAt]),
      ]));
  dynamic $nominalNoonGap = ((($birthNoon - $birthAt) / $hour) * $siderealRate);
  dynamic $noonGap = plus(
    $rawNoonGap,
    (24 * invoke(mathClass, "round", <dynamic>[(($nominalNoonGap - $rawNoonGap) / 24)])),
  );
  dynamic $elapsedSidereal = plus($noonGap, ((($ephemerisAt - $symbolicNoon) / $hour) * $siderealRate));
  dynamic $exactAge = plus($symbolicDays, ($elapsedSidereal / 24));
  if (truth(relation($exactAge, "<", 0))) {
    return absent;
  }
  dynamic $meanDate = callFn(v26_western_progressions_progressionRealTime, <dynamic>[
    $birthAt,
    plus($birthAt, ($exactAge * v67_leo_source_context_day)),
  ]);
  dynamic $meanNoon = plus(
    (invoke(mathClass, "floor", <dynamic>[($meanDate / v67_leo_source_context_day)]) * v67_leo_source_context_day),
    (v67_leo_source_context_day / 2),
  );
  dynamic $signedHours = (dynamic self, List argv) {
    dynamic $value = arg(argv, 0);
    return (callFn(v67_leo_source_context_arc, <dynamic>[($value * 15)]) / 15);
  };
  dynamic $targetHours = plus($nativeNoonSidereal, $elapsedSidereal);
  dynamic $difference = (dynamic self, List argv) {
    dynamic $noon = arg(argv, 0);
    return callFn($signedHours, <dynamic>[
      ($targetHours -
          callFn(v3_astronomy_SiderealTime, <dynamic>[
            construct(dateFn, <dynamic>[$noon]),
          ])),
    ]);
  };
  dynamic $guess = plus(
    $meanNoon,
    (invoke(mathClass, "round", <dynamic>[
          (callFn($difference, <dynamic>[$meanNoon]) / (($siderealRate - 1) * 24)),
        ]) *
        v67_leo_source_context_day),
  );
  dynamic $nearest = invoke(
    invoke(
      <dynamic>[(-1), 0, 1],
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $offset = arg(argv, 0);
          dynamic $noon = plus($guess, ($offset * v67_leo_source_context_day));
          return <String, dynamic>{
            "noon": $noon,
            "residualSeconds":
                (invoke(mathClass, "abs", <dynamic>[
                  callFn($difference, <dynamic>[$noon]),
                ]) *
                3600),
          };
          return absent;
        },
      ],
    ),
    "sort",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $a = arg(argv, 0);
        dynamic $b = arg(argv, 1);
        return (get($a, "residualSeconds") - get($b, "residualSeconds"));
      },
    ],
  );
  return <String, dynamic>{
    "date": invoke(
      invoke(construct(dateFn, <dynamic>[get(get($nearest, keyOf(0)), "noon")]), "toISOString", <dynamic>[]),
      "slice",
      <dynamic>[0, 10],
    ),
    "residualSeconds": get(get($nearest, keyOf(0)), "residualSeconds"),
  };
  return absent;
}

dynamic v67_leo_source_context_readLeoEquatorial(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $at = arg(argv, 1);
  return callFn(v3_astronomy_EquatorFromVector, <dynamic>[
    callFn(v3_astronomy_RotateVector, <dynamic>[
      callFn(v3_astronomy_Rotation_EQJ_EQD, <dynamic>[
        construct(dateFn, <dynamic>[$at]),
      ]),
      callFn(v3_astronomy_GeoVector, <dynamic>[
        get(v3_astronomy_Body, keyOf($body)),
        construct(dateFn, <dynamic>[$at]),
        true,
      ]),
    ]),
  ]);
  return absent;
}

dynamic v67_leo_source_context_readLeoTransitDeclinations(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $at = arg(argv, 1);
  dynamic $natalDeclination = arg(argv, 2);
  dynamic $transitDeclination = get(callFn(v67_leo_source_context_readLeoEquatorial, <dynamic>[$body, $at]), "dec");
  return <String, dynamic>{
    "natalDeclination": $natalDeclination,
    "transitDeclination": $transitDeclination,
    "difference": invoke(mathClass, "abs", <dynamic>[($transitDeclination - $natalDeclination)]),
  };
  return absent;
}

dynamic v67_leo_source_context_leoParallelDifference(dynamic self, List argv) {
  dynamic $first = arg(argv, 0);
  dynamic $second = arg(argv, 1);
  if (!truth(
    invoke(
      <dynamic>[$first, $second],
      "every",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $n = arg(argv, 0);
          return both(
            invoke(numberFn, "isFinite", <dynamic>[$n]),
            () => relation(invoke(mathClass, "abs", <dynamic>[$n]), "<=", 90),
          );
        },
      ],
    ),
  )) {
    throw construct(errorFn, <dynamic>["Invalid Leo declination"]);
  }
  return invoke(mathClass, "abs", <dynamic>[
    (invoke(mathClass, "abs", <dynamic>[$first]) - invoke(mathClass, "abs", <dynamic>[$second])),
  ]);
  return absent;
}

dynamic v67_leo_source_context_readLeoMovingPosition(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $epoch = arg(argv, 1);
  dynamic $date = construct(dateFn, <dynamic>[$epoch]);
  dynamic $vector = callFn(v3_astronomy_GeoVector, <dynamic>[get(v3_astronomy_Body, keyOf($body)), $date, true]);
  return <String, dynamic>{
    "longitude": (truth(($body == "Sun"))
        ? get(callFn(v3_astronomy_SunPosition, <dynamic>[$date]), "elon")
        : get(callFn(v3_astronomy_Ecliptic, <dynamic>[$vector]), "elon")),
    "declination": get(
      callFn(v3_astronomy_EquatorFromVector, <dynamic>[
        callFn(v3_astronomy_RotateVector, <dynamic>[
          callFn(v3_astronomy_Rotation_EQJ_EQD, <dynamic>[$date]),
          $vector,
        ]),
      ]),
      "dec",
    ),
  };
  return absent;
}

dynamic v67_leo_source_context_readVenusNeptuneAffliction(dynamic self, List argv) {
  dynamic $contacts = arg(argv, 0);
  dynamic $venusSign = arg(argv, 1);
  dynamic $neptuneSign = arg(argv, 2);
  if (truth(invoke($contacts, "some", <dynamic>[v69_leo_natal_aspects_isLeoNatalAffliction]))) {
    return <String, dynamic>{"state": "adverse"};
  }
  dynamic $has = (dynamic self, List argv) {
    dynamic $aspect = arg(argv, 0);
    return invoke($contacts, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $contact = arg(argv, 0);
        return (get($contact, "aspect") == $aspect);
      },
    ]);
  };
  dynamic $aspect = ((truth(($venusSign == $neptuneSign)) && truth(callFn($has, <dynamic>["conjunction"])))
      ? "conjunction"
      : (((truth(callFn($has, <dynamic>["parallel"])) && !truth(callFn($has, <dynamic>["sextile"]))) &&
                !truth(callFn($has, <dynamic>["trine"])))
            ? "parallel"
            : absent));
  if (!truth($aspect)) {
    return <String, dynamic>{
      "state": (truth(callFn($has, <dynamic>["quincunx"])) ? "weak" : "clear"),
    };
  }
  dynamic $venusDignity = (truth(($venusSign == get(v67_leo_source_context_leoExaltations, "Venus")))
      ? "exaltation"
      : (truth((callFn(v68_leo_rulership_readLeoSignRuler, <dynamic>[$venusSign]) == "Venus")) ? "domicile" : absent));
  dynamic $neptunePiscesDignityDisputed = ($neptuneSign == 11);
  dynamic $basis = (truth($venusDignity)
      ? "qualified-by-venus-dignity"
      : (truth($neptunePiscesDignityDisputed) ? "neptune-pisces-dignity-disputed" : "general-unfavourable"));
  return <String, dynamic>{
    "state": "qualified",
    "variableContact": <String, dynamic>{
      "aspect": $aspect,
      "basis": $basis,
      "venusDignity": $venusDignity,
      "neptunePiscesDignityDisputed": $neptunePiscesDignityDisputed,
    },
  };
  return absent;
}

dynamic v67_leo_source_context_leoSolarDignity(dynamic self, List argv) {
  dynamic $sign = arg(argv, 0);
  if (truth(($sign == 0))) {
    return <String, dynamic>{"sign": $sign, "kind": "exaltation"};
  }
  if (truth(($sign == 4))) {
    return <String, dynamic>{"sign": $sign, "kind": "domicile"};
  }
  return absent;
  return absent;
}

dynamic v67_leo_source_context_leoStrengthHouses = <dynamic>[1, 10, 7];
dynamic v67_leo_source_context_leoExaltations = <String, dynamic>{
  "Sun": 0,
  "Moon": 1,
  "Mercury": 5,
  "Venus": 11,
  "Mars": 9,
  "Jupiter": 3,
  "Saturn": 6,
};
dynamic v67_leo_source_context_measureNatalLeoAngularPosition(dynamic self, List argv) {
  dynamic $position = arg(argv, 0);
  dynamic $cusps = arg(argv, 1);
  final temp1 = $position;
  dynamic $body = get(temp1, "body");
  dynamic $sign = get(temp1, "sign");
  dynamic $house = get(temp1, "house");
  dynamic $longitude = get(temp1, "longitude");
  dynamic $dignity = (truth((callFn(v68_leo_rulership_readLeoSignRuler, <dynamic>[$sign]) == $body))
      ? "domicile"
      : (truth(($sign == get(v67_leo_source_context_leoExaltations, keyOf($body)))) ? "exaltation" : "none"));
  dynamic $nearest =
      ((truth(($house != absent)) &&
          truth(invoke(v67_leo_source_context_leoStrengthHouses, "includes", <dynamic>[$house])))
      ? get(
          invoke(
            invoke(v67_leo_source_context_leoStrengthHouses, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $cuspHouse = arg(argv, 0);
                dynamic $cusp = get($cusps, keyOf(($cuspHouse - 1)));
                return <String, dynamic>{
                  "cuspHouse": $cuspHouse,
                  "cusp": $cusp,
                  "distance": invoke(mathClass, "abs", <dynamic>[
                    callFn(v67_leo_source_context_arc, <dynamic>[($longitude - $cusp)]),
                  ]),
                };
                return absent;
              },
            ]),
            "sort",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $a = arg(argv, 0);
                dynamic $b = arg(argv, 1);
                return (get($a, "distance") - get($b, "distance"));
              },
            ],
          ),
          keyOf(0),
        )
      : absent);
  return <String, dynamic>{"body": $body, "sign": $sign, "house": $house, "dignity": $dignity, ...fields($nearest)};
  return absent;
}

dynamic v67_leo_source_context_rankNatalLeoAngularPositions(dynamic self, List argv) {
  dynamic $positions = arg(argv, 0);
  dynamic $angular = invoke($positions, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (truth((get($row, "distance") == absent))
          ? <dynamic>[]
          : <dynamic>[
              <String, dynamic>{...fields($row), "distance": get($row, "distance")},
            ]);
    },
  ]);
  if (truth((get($angular, "length") == 1))) {
    return <String, dynamic>{"witness": get($angular, keyOf(0)), "basis": "only-in-angular-house"};
  }
  dynamic $dignified = invoke(
    invoke($angular, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "dignity") != "none");
      },
    ]),
    "sort",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $a = arg(argv, 0);
        dynamic $b = arg(argv, 1);
        return (get($a, "distance") - get($b, "distance"));
      },
    ],
  );
  final temp2 = valuesOf($dignified).toList();
  dynamic $first = arg(temp2, 0);
  dynamic $second = arg(temp2, 1);
  if ((truth($first) && !truth($second))) {
    return <String, dynamic>{"witness": $first, "basis": "one-dignified"};
  }
  if (((truth($first) && truth($second)) &&
      truth(relation((get($second, "distance") - get($first, "distance")), ">", 1e-8)))) {
    return <String, dynamic>{"witness": $first, "basis": "closer-dignified-cusp"};
  }
  return <String, dynamic>{"witness": absent, "basis": "undetermined"};
  return absent;
}

dynamic v67_leo_source_context_scanLeoSolarDignities(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $longitudeAt = arg(argv, 1);
  final temp3 = callFn(v36_western_houses_scanCircularRegions, <dynamic>[
    $window,
    $longitudeAt,
    <dynamic>[0, 30, 120, 150],
    (2 * v67_leo_source_context_day),
  ]);
  dynamic $intervals = get(temp3, "intervals");
  return invoke($intervals, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp4 = arg(argv, 0);
      dynamic $start = get(temp4, "start");
      dynamic $end = get(temp4, "end");
      dynamic $longitude = get(temp4, "longitude");
      dynamic $dignity = callFn(v67_leo_source_context_leoSolarDignity, <dynamic>[
        invoke(mathClass, "floor", <dynamic>[($longitude / 30)]),
      ]);
      return (truth($dignity)
          ? <dynamic>[
              <String, dynamic>{"start": $start, "end": $end, "dignity": $dignity},
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  return absent;
}

dynamic v67_leo_source_context_splitLeoLongitudeBandAtSigns(dynamic self, List argv) {
  dynamic $band = arg(argv, 0);
  dynamic $longitudeAt = arg(argv, 1);
  dynamic $boundaries = arg(argv, 2);
  dynamic $angle = arg(argv, 3);
  final temp5 = $band;
  dynamic $natalLongitude = get(temp5, "natalLongitude");
  if (truth(($natalLongitude == absent))) {
    return <dynamic>[$band];
  }
  dynamic $minute = 60000;
  dynamic $motion = (dynamic self, List argv) {
    dynamic $at = arg(argv, 0);
    return callFn(v67_leo_source_context_arc, <dynamic>[
      (callFn($longitudeAt, <dynamic>[plus($at, $minute)]) - callFn($longitudeAt, <dynamic>[($at - $minute)])),
    ]);
  };
  dynamic $stations =
      invoke(callFn(v26_western_progressions_scanProgressionBand, <dynamic>[$band, $motion, 180]), "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "exactTimes");
        },
      ]);
  return invoke(
    get(
      callFn(v36_western_houses_scanCircularRegions, <dynamic>[
        $band,
        $longitudeAt,
        $boundaries,
        (get(v26_western_progressions_progressionPolicy, "sampleDays") * v67_leo_source_context_day),
        $stations,
      ]),
      "intervals",
    ),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp6 = arg(argv, 0);
        dynamic $start = get(temp6, "start");
        dynamic $end = get(temp6, "end");
        dynamic $longitude = get(temp6, "longitude");
        return <String, dynamic>{
          ...fields($band),
          "start": $start,
          "end": $end,
          "progressedLongitude": $longitude,
          "progressedBodySign": invoke(mathClass, "floor", <dynamic>[($longitude / 30)]),
          "separation": invoke(mathClass, "abs", <dynamic>[
            (invoke(mathClass, "abs", <dynamic>[
                  callFn(v67_leo_source_context_arc, <dynamic>[($longitude - $natalLongitude)]),
                ]) -
                $angle),
          ]),
          "exactTimes": invoke(get($band, "exactTimes"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $at = arg(argv, 0);
              return both(relation($start, "<=", $at), () => relation($at, "<", $end));
            },
          ]),
          "clippedStart": both(get($band, "clippedStart"), () => ($start == get($band, "start"))),
          "clippedEnd": both(get($band, "clippedEnd"), () => ($end == get($band, "end"))),
        };
      },
    ],
  );
  return absent;
}

dynamic v67_leo_source_context_splitLeoConjunctionAtSigns(dynamic self, List argv) {
  dynamic $band = arg(argv, 0);
  dynamic $longitudeAt = arg(argv, 1);
  final temp7 = $band;
  dynamic $natalLongitude = get(temp7, "natalLongitude");
  if (truth(($natalLongitude == absent))) {
    return <dynamic>[$band];
  }
  dynamic $natalSign = invoke(mathClass, "floor", <dynamic>[($natalLongitude / 30)]);
  dynamic $nearby = invoke(
    <dynamic>[($natalSign * 30), (remainder(plus($natalSign, 1), 12) * 30)],
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $boundary = arg(argv, 0);
        return relation(
          invoke(mathClass, "abs", <dynamic>[
            callFn(v67_leo_source_context_arc, <dynamic>[($natalLongitude - $boundary)]),
          ]),
          "<=",
          get($band, "allowedOrb"),
        );
      },
    ],
  );
  if (!truth(get($nearby, "length"))) {
    return <dynamic>[
      <String, dynamic>{...fields($band), "conjunctionSign": $natalSign},
    ];
  }
  return invoke(
    callFn(v67_leo_source_context_splitLeoLongitudeBandAtSigns, <dynamic>[$band, $longitudeAt, $nearby, 0]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp8 = arg(argv, 0);
        dynamic $progressedBodySign = get(temp8, "progressedBodySign");
        dynamic $slice = omit(temp8, ["progressedBodySign"]);
        return <String, dynamic>{
          ...fields($slice),
          "conjunctionSign": (truth(($progressedBodySign == $natalSign)) ? $natalSign : "split"),
        };
      },
    ],
  );
  return absent;
}

dynamic v67_leo_source_context_splitLeoRulershipDirectionAtSigns(dynamic self, List argv) {
  dynamic $band = arg(argv, 0);
  dynamic $longitudeAt = arg(argv, 1);
  dynamic $marsNeptune = both(
    both((get($band, "progressedBody") == "Mars"), () => (get($band, "natalTargetId") == "Neptune")),
    () => (get($band, "aspectType") == "semisextile"),
  );
  dynamic $venusJupiter = both(
    both((get($band, "progressedBody") == "Venus"), () => (get($band, "natalTargetId") == "Jupiter")),
    () => (get($band, "aspectType") == "quincunx"),
  );
  if (((truth((get($band, "targetKind") == "progressed")) ||
          truth((get($band, "coordinate") != "ecliptic_longitude"))) ||
      (!truth($marsNeptune) && !truth($venusJupiter)))) {
    return <dynamic>[$band];
  }
  return invoke(
    callFn(v67_leo_source_context_splitLeoLongitudeBandAtSigns, <dynamic>[
      $band,
      $longitudeAt,
      v67_leo_source_context_signBoundaries,
      (truth($marsNeptune) ? 30 : 150),
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $slice = arg(argv, 0);
        return <String, dynamic>{...fields($slice), "sourceBandStart": get($band, "start")};
      },
    ],
  );
  return absent;
}

dynamic v67_leo_source_context_scanLeoParallel(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $read = arg(argv, 1);
  dynamic $natalDeclination = arg(argv, 2);
  if ((!truth(invoke(numberFn, "isFinite", <dynamic>[$natalDeclination])) ||
      truth(relation(invoke(mathClass, "abs", <dynamic>[$natalDeclination]), ">", 90)))) {
    throw construct(errorFn, <dynamic>["Invalid Leo natal declination"]);
  }
  dynamic $magnitude = invoke(mathClass, "abs", <dynamic>[$natalDeclination]);
  return invoke(
    invoke(
      <dynamic>[1, (-1)],
      "flatMap",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $side = arg(argv, 0);
          return invoke(
            callFn(v26_western_progressions_scanProgressionBand, <dynamic>[
              $window,
              (dynamic self, List argv) {
                dynamic $at = arg(argv, 0);
                return (($side * callFn($read, <dynamic>[$at])) - $magnitude);
              },
              get(v67_leo_source_context_leoSourcePolicy, "parallelOrb"),
              <dynamic>[(-$magnitude)],
              (dynamic self, List argv) {
                dynamic $value = arg(argv, 0);
                return relation(plus($value, $magnitude), ">=", 0);
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return <String, dynamic>{...fields($band), "declinationSide": $side};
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
        return (get($a, "start") - get($b, "start"));
      },
    ],
  );
  return absent;
}

dynamic v67_leo_source_context_leoContactSharesEndpoint(dynamic self, List argv) {
  dynamic $base = arg(argv, 0);
  dynamic $contact = arg(argv, 1);
  dynamic $targetKind = fallback(get($base, "targetKind"), () => "natal");
  dynamic $contactTargetKind = fallback(get($contact, "targetKind"), () => "natal");
  dynamic $reachesFirst = both(
    ($contactTargetKind == "progressed"),
    () => (get($contact, "natalTargetId") == get($base, "progressedBody")),
  );
  dynamic $reachesSecond = both(
    ($contactTargetKind == $targetKind),
    () => (get($contact, "natalTargetId") == get($base, "natalTargetId")),
  );
  return both(
    either($reachesFirst, () => $reachesSecond),
    () =>
        (!((truth(($targetKind == "progressed")) && truth((get($base, "natalTargetId") == "Moon"))) &&
            truth($reachesFirst))),
  );
  return absent;
}

dynamic v67_leo_source_context_linkLeoLunarContacts(dynamic self, List argv) {
  dynamic $bands = arg(argv, 0);
  dynamic $lunar = invoke($bands, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $band = arg(argv, 0);
      dynamic $index = arg(argv, 1);
      return (truth((get($band, "progressedBody") == "Moon"))
          ? <dynamic>[
              <String, dynamic>{"band": $band, "index": $index},
            ]
          : <dynamic>[]);
    },
  ]);
  return invoke($bands, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $base = arg(argv, 0);
      dynamic $baseIndex = arg(argv, 1);
      return (truth((get($base, "progressedBody") == "Moon"))
          ? <dynamic>[]
          : invoke($lunar, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                final temp9 = arg(argv, 0);
                dynamic $moon = get(temp9, "band");
                dynamic $moonIndex = get(temp9, "index");
                if (!truth(callFn(v67_leo_source_context_leoContactSharesEndpoint, <dynamic>[$base, $moon]))) {
                  return <dynamic>[];
                }
                dynamic $targetKind = fallback(get($base, "targetKind"), () => "natal");
                dynamic $lunarTargetKind = fallback(get($moon, "targetKind"), () => "natal");
                dynamic $start = invoke(mathClass, "max", <dynamic>[get($base, "start"), get($moon, "start")]);
                dynamic $end = invoke(mathClass, "min", <dynamic>[get($base, "end"), get($moon, "end")]);
                if (truth(relation($start, ">=", $end))) {
                  return <dynamic>[];
                }
                return <dynamic>[
                  <String, dynamic>{
                    "start": $start,
                    "end": $end,
                    "baseIndex": $baseIndex,
                    "moonIndex": $moonIndex,
                    "progressedBody": get($base, "progressedBody"),
                    "natalTargetId": get($base, "natalTargetId"),
                    "targetKind": $targetKind,
                    "aspectType": get($base, "aspectType"),
                    "lunarTargetId": get($moon, "natalTargetId"),
                    "lunarTargetKind": $lunarTargetKind,
                    "lunarAspectType": get($moon, "aspectType"),
                    "sharedBody": get($moon, "natalTargetId"),
                    "geometryOnly": true,
                    "lunarExactTimes": invoke(get($moon, "exactTimes"), "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $at = arg(argv, 0);
                        return both(relation($start, "<=", $at), () => relation($at, "<", $end));
                      },
                    ]),
                  },
                ];
                return absent;
              },
            ]));
    },
  ]);
  return absent;
}

dynamic v67_leo_source_context_scanLeoMovingParallel(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $readFirst = arg(argv, 1);
  dynamic $readSecond = arg(argv, 2);
  dynamic $equators = arg(argv, 3);
  dynamic $cuts = invoke(
    <dynamic>[
      ...valuesOf(
        construct(setFn, <dynamic>[
          <dynamic>[
            get($window, "start"),
            ...valuesOf(
              invoke($equators, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $at = arg(argv, 0);
                  return both(relation(get($window, "start"), "<", $at), () => relation($at, "<", get($window, "end")));
                },
              ]),
            ),
            get($window, "end"),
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
  dynamic $difference = (dynamic self, List argv) {
    dynamic $at = arg(argv, 0);
    return (invoke(mathClass, "abs", <dynamic>[
          callFn($readFirst, <dynamic>[$at]),
        ]) -
        invoke(mathClass, "abs", <dynamic>[
          callFn($readSecond, <dynamic>[$at]),
        ]));
  };
  return invoke(invoke($cuts, "slice", <dynamic>[0, (-1)]), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $start = arg(argv, 0);
      dynamic $index = arg(argv, 1);
      return invoke(
        callFn(v26_western_progressions_scanProgressionBand, <dynamic>[
          <String, dynamic>{"start": $start, "end": get($cuts, keyOf(plus($index, 1)))},
          $difference,
          get(v67_leo_source_context_leoSourcePolicy, "parallelOrb"),
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $band = arg(argv, 0);
            return <String, dynamic>{
              ...fields($band),
              "clippedStart": (get($band, "start") == get($window, "start")),
              "clippedEnd": (get($band, "end") == get($window, "end")),
            };
          },
        ],
      );
    },
  ]);
  return absent;
}

dynamic v67_leo_source_context_buildLeoProgressedPairs(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $birthAt = arg(argv, 1);
  dynamic $partnersByBody = defaultValue(arg(argv, 2), () => v67_leo_source_context_targets);
  dynamic $bands = <dynamic>[];
  dynamic $positions = construct(mapFn, <dynamic>[]);
  dynamic $equators = construct(mapFn, <dynamic>[]);
  dynamic $position = (dynamic self, List argv) {
    dynamic $body = arg(argv, 0);
    dynamic $at = arg(argv, 1);
    dynamic $epoch = invoke(mathClass, "round", <dynamic>[
      callFn(v26_western_progressions_progressionEpoch, <dynamic>[$birthAt, $at]),
    ]);
    dynamic $key = plus(plus($body, ":"), $epoch);
    if (!truth(invoke($positions, "has", <dynamic>[$key]))) {
      invoke($positions, "set", <dynamic>[
        $key,
        callFn(v67_leo_source_context_readLeoMovingPosition, <dynamic>[$body, $epoch]),
      ]);
    }
    return invoke($positions, "get", <dynamic>[$key]);
    return absent;
  };
  dynamic $equatorTimes(dynamic self, List argv) {
    dynamic $body = arg(argv, 0);
    if (!truth(invoke($equators, "has", <dynamic>[$body]))) {
      invoke($equators, "set", <dynamic>[
        $body,
        invoke(
          callFn(v26_western_progressions_scanProgressionBand, <dynamic>[
            $window,
            (dynamic self, List argv) {
              dynamic $at = arg(argv, 0);
              return get(callFn($position, <dynamic>[$body, $at]), "declination");
            },
            90,
          ]),
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $band = arg(argv, 0);
              return get($band, "exactTimes");
            },
          ],
        ),
      ]);
    }
    return invoke($equators, "get", <dynamic>[$body]);
    return absent;
  }

  for (final loop10 in valuesOf(invoke(objectClass, "entries", <dynamic>[$partnersByBody]))) {
    final temp11 = valuesOf(loop10).toList();
    dynamic $body = arg(temp11, 0);
    dynamic $partners = arg(temp11, 1);
    {
      for (final loop12 in valuesOf($partners)) {
        dynamic $partner = loop12;
        {
          dynamic $first = (dynamic self, List argv) {
            dynamic $at = arg(argv, 0);
            return callFn($position, <dynamic>[$body, $at]);
          };
          dynamic $second = (dynamic self, List argv) {
            dynamic $at = arg(argv, 0);
            return callFn($position, <dynamic>[$partner, $at]);
          };
          dynamic $pair = <String, dynamic>{
            "progressedBody": $body,
            "natalTargetId": $partner,
            "targetKind": "progressed",
          };
          dynamic $delta = (dynamic self, List argv) {
            dynamic $at = arg(argv, 0);
            return callFn(v67_leo_source_context_arc, <dynamic>[
              (get(callFn($first, <dynamic>[$at]), "longitude") - get(callFn($second, <dynamic>[$at]), "longitude")),
            ]);
          };
          dynamic $initial = callFn($delta, <dynamic>[get($window, "start")]);
          for (final loop13 in valuesOf(v26_western_progressions_progressedAspects)) {
            dynamic $aspect = loop13;
            {
              dynamic $offsets = ((truth((get($aspect, "angle") == 0)) || truth((get($aspect, "angle") == 180)))
                  ? <dynamic>[get($aspect, "angle")]
                  : <dynamic>[get($aspect, "angle"), (-get($aspect, "angle"))]);
              for (final loop14 in valuesOf($offsets)) {
                dynamic $offset = loop14;
                {
                  dynamic $center = plus($initial, callFn(v67_leo_source_context_arc, <dynamic>[($offset - $initial)]));
                  dynamic $error = (dynamic self, List argv) {
                    dynamic $at = arg(argv, 0);
                    return (plus(
                          $initial,
                          callFn(v67_leo_source_context_arc, <dynamic>[
                            (callFn($delta, <dynamic>[$at]) - $initial),
                          ]),
                        ) -
                        $center);
                  };
                  for (final loop15 in valuesOf(
                    callFn(v26_western_progressions_scanProgressionBand, <dynamic>[
                      $window,
                      $error,
                      get(v67_leo_source_context_leoSourcePolicy, "longitudeOrb"),
                    ]),
                  )) {
                    dynamic $band = loop15;
                    {
                      dynamic $middle = (plus(get($band, "start"), get($band, "end")) / 2);
                      invoke($bands, "push", <dynamic>[
                        <String, dynamic>{
                          ...fields($pair),
                          ...fields($band),
                          "aspectType": get($aspect, "type"),
                          "coordinate": "ecliptic_longitude",
                          "allowedOrb": get(v67_leo_source_context_leoSourcePolicy, "longitudeOrb"),
                          "progressedLongitude": get(callFn($first, <dynamic>[$middle]), "longitude"),
                          "targetLongitude": get(callFn($second, <dynamic>[$middle]), "longitude"),
                          "separation": invoke(mathClass, "abs", <dynamic>[
                            callFn($error, <dynamic>[$middle]),
                          ]),
                        },
                      ]);
                    }
                  }
                }
              }
            }
          }
          for (final loop16 in valuesOf(
            callFn(v67_leo_source_context_scanLeoMovingParallel, <dynamic>[
              $window,
              (dynamic self, List argv) {
                dynamic $at = arg(argv, 0);
                return get(callFn($first, <dynamic>[$at]), "declination");
              },
              (dynamic self, List argv) {
                dynamic $at = arg(argv, 0);
                return get(callFn($second, <dynamic>[$at]), "declination");
              },
              <dynamic>[
                ...valuesOf(callFn($equatorTimes, <dynamic>[get($pair, "progressedBody")])),
                ...valuesOf(callFn($equatorTimes, <dynamic>[$partner])),
              ],
            ]),
          )) {
            dynamic $band = loop16;
            {
              dynamic $middle = (plus(get($band, "start"), get($band, "end")) / 2);
              dynamic $progressedDeclination = get(callFn($first, <dynamic>[$middle]), "declination");
              dynamic $targetDeclination = get(callFn($second, <dynamic>[$middle]), "declination");
              invoke($bands, "push", <dynamic>[
                <String, dynamic>{
                  ...fields($pair),
                  ...fields($band),
                  "aspectType": "parallel",
                  "coordinate": "equatorial_declination_of_date",
                  "allowedOrb": get(v67_leo_source_context_leoSourcePolicy, "parallelOrb"),
                  "progressedDeclination": $progressedDeclination,
                  "targetDeclination": $targetDeclination,
                  "separation": callFn(v67_leo_source_context_leoParallelDifference, <dynamic>[
                    $progressedDeclination,
                    $targetDeclination,
                  ]),
                  "sameHemisphere": ((truth(($progressedDeclination != 0)) && truth(($targetDeclination != 0)))
                      ? (invoke(mathClass, "sign", <dynamic>[$progressedDeclination]) ==
                            invoke(mathClass, "sign", <dynamic>[$targetDeclination]))
                      : absent),
                },
              ]);
            }
          }
        }
      }
    }
  }
  return $bands;
  return absent;
}

dynamic v67_leo_source_context_buildLeoSourceContext(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $chart = arg(argv, 1);
  dynamic $progression = arg(argv, 2);
  dynamic $includeProgressedPairs = defaultValue(arg(argv, 3), () => false);
  if (truth((get($progression, "status") != "ready"))) {
    return <String, dynamic>{"status": get($progression, "status"), "policy": v67_leo_source_context_leoSourcePolicy};
  }
  dynamic $birthAt = get($progression, "birthAt");
  dynamic $birth = callFn(v26_western_progressions_readProgressionBirth, <dynamic>[$chart]);
  if (((((((((!truth($chart) || truth((get($birth, "status") != "ready"))) ||
                              truth((get($birth, "birthAt") != $birthAt))) ||
                          !truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "start")]))) ||
                      !truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "end")]))) ||
                  truth(relation(get($window, "start"), "<=", plus($birthAt, 60000)))) ||
              truth(relation(get($window, "end"), "<=", get($window, "start")))) ||
          truth(relation((get($window, "end") - get($window, "start")), ">", (368 * v67_leo_source_context_day)))) ||
      truth(
        invoke(get($progression, "intervals"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $b = arg(argv, 0);
            return either(
              relation(get($b, "start"), "<", get($window, "start")),
              () => relation(get($b, "end"), ">", get($window, "end")),
            );
          },
        ]),
      ))) {
    return <String, dynamic>{"status": "unavailable", "policy": v67_leo_source_context_leoSourcePolicy};
  }
  dynamic $frame = callFn(v36_western_houses_readWesternHouseFrame, <dynamic>[$chart]);
  dynamic $houses = (truth((get($frame, "status") == "ready"))
      ? callFn(v36_western_houses_calculateHouseCusps, <dynamic>[
          get($frame, "armc"),
          get($frame, "latitude"),
          get($frame, "obliquity"),
          "placidus",
        ])
      : absent);
  dynamic $natal = invoke(v67_leo_source_context_leoNatalBodies, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $body = arg(argv, 0);
      dynamic $position = invoke(get($progression, "positions"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $p = arg(argv, 0);
          return (get($p, "body") == $body);
        },
      ]);
      dynamic $eq = callFn(v67_leo_source_context_readLeoEquatorial, <dynamic>[$body, $birthAt]);
      return <String, dynamic>{
        "body": $body,
        "longitude": get($position, "natalLongitude"),
        "declination": get($eq, "dec"),
        "sign": invoke(mathClass, "floor", <dynamic>[(get($position, "natalLongitude") / 30)]),
        "house": (truth((maybeGet($houses, "status") == "ready"))
            ? callFn(v36_western_houses_zodiacalHouse, <dynamic>[
                get($position, "natalLongitude"),
                get($houses, "cusps"),
              ])
            : absent),
      };
      return absent;
    },
  ]);
  dynamic $mercury = invoke($natal, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "body") == "Mercury");
    },
  ]);
  dynamic $mercuryDomicileAngular = (truth((get($mercury, "house") == absent))
      ? absent
      : both(
          (callFn(v68_leo_rulership_readLeoSignRuler, <dynamic>[get($mercury, "sign")]) == "Mercury"),
          () => invoke(v67_leo_source_context_angularHouses, "includes", <dynamic>[get($mercury, "house")]),
        ));
  dynamic $midheaven = (truth((maybeGet($houses, "status") == "ready"))
      ? get(get($houses, "cusps"), keyOf(9))
      : absent);
  dynamic $natalNeptuneElevation = ((truth((maybeGet($houses, "status") != "ready")) || truth(($midheaven == absent)))
      ? absent
      : callFn((dynamic self, List argv) {
          dynamic $distances = invoke($natal, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return <String, dynamic>{
                "body": get($row, "body"),
                "distance": invoke(mathClass, "abs", <dynamic>[
                  callFn(v67_leo_source_context_arc, <dynamic>[(get($row, "longitude") - $midheaven)]),
                ]),
              };
            },
          ]);
          dynamic $neptune = invoke($distances, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "body") == "Neptune");
            },
          ]);
          dynamic $position = invoke($natal, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "body") == "Neptune");
            },
          ]);
          dynamic $nearestOther = get(
            invoke(
              invoke($distances, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "body") != "Neptune");
                },
              ]),
              "sort",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $a = arg(argv, 0);
                  dynamic $b = arg(argv, 1);
                  return (get($a, "distance") - get($b, "distance"));
                },
              ],
            ),
            keyOf(0),
          );
          return <String, dynamic>{
            "midheaven": $midheaven,
            "distance": get($neptune, "distance"),
            "nearestOther": $nearestOther,
            "isClosest": relation(plus(get($neptune, "distance"), 1e-9), "<", get($nearestOther, "distance")),
            "angularCuspApproach": callFn(v69_leo_natal_aspects_readLeoAngularCuspApproach, <dynamic>[
              $position,
              get($houses, "cusps"),
            ]),
          };
          return absent;
        }, <dynamic>[]));
  dynamic $sun = invoke($natal, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "body") == "Sun");
    },
  ]);
  dynamic $sunEq = callFn(v67_leo_source_context_readLeoEquatorial, <dynamic>["Sun", $birthAt]);
  dynamic $sunAltitude = (truth((get($frame, "status") == "ready"))
      ? (math.asin(
              plus(
                (orbitSin((get($frame, "latitude") * v67_leo_source_context_rad)) *
                    orbitSin((get($sunEq, "dec") * v67_leo_source_context_rad))),
                ((orbitCos((get($frame, "latitude") * v67_leo_source_context_rad)) *
                        orbitCos((get($sunEq, "dec") * v67_leo_source_context_rad))) *
                    orbitCos(((get($frame, "armc") - (get($sunEq, "ra") * 15)) * v67_leo_source_context_rad))),
              ),
            ) /
            v67_leo_source_context_rad)
      : absent);
  dynamic $natalContext = <String, dynamic>{
    "profile": get(v67_leo_source_context_leoSourcePolicy, "profile"),
    "bodies": $natal,
    "ascendantLongitude": (truth((get($frame, "status") == "ready"))
        ? get(get(get(get($chart, "western"), "rawResult"), keyOf(0)), "ascendant")
        : absent),
    "ascendantSign": (truth((get($frame, "status") == "ready"))
        ? invoke(mathClass, "floor", <dynamic>[
            (get(get(get(get($chart, "western"), "rawResult"), keyOf(0)), "ascendant") / 30),
          ])
        : absent),
    "sunSign": get($sun, "sign"),
    "sunHouse": get($sun, "house"),
    "sunAltitude": $sunAltitude,
    "dayChart":
        ((truth(($sunAltitude == absent)) ||
            truth(relation(invoke(mathClass, "abs", <dynamic>[$sunAltitude]), "<", 1e-8)))
        ? absent
        : relation($sunAltitude, ">", 0)),
    "houseStatus": (truth((maybeGet($houses, "status") == "ready")) ? "ready" : "unavailable"),
    "houseSystem": (truth((maybeGet($houses, "status") == "ready")) ? "placidus" : absent),
  };
  dynamic $natalContacts = callFn(v69_leo_natal_aspects_readLeoNatalAspectContacts, <dynamic>[$natal]);
  dynamic $natalLuminaryContacts = invoke(
    <dynamic>["Sun", "Moon"],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $luminary = arg(argv, 0);
        return <String, dynamic>{
          "luminary": $luminary,
          "contacts": invoke($natalContacts, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return either((get($row, "first") == $luminary), () => (get($row, "second") == $luminary));
            },
          ]),
        };
      },
    ],
  );
  dynamic $natalNeptuneSoleLuminaryContacts = invoke($natalLuminaryContacts, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp17 = arg(argv, 0);
      dynamic $luminary = get(temp17, "luminary");
      dynamic $contacts = get(temp17, "contacts");
      return (truth(
            invoke($contacts, "every", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return either((get($row, "first") == "Neptune"), () => (get($row, "second") == "Neptune"));
              },
            ]),
          )
          ? invoke($contacts, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return <String, dynamic>{...fields($row), "luminary": $luminary};
              },
            ])
          : <dynamic>[]);
      return absent;
    },
  ]);
  dynamic $natalNeptuneClosestComparableLuminaryContacts = invoke($natalLuminaryContacts, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp18 = arg(argv, 0);
      dynamic $luminary = get(temp18, "luminary");
      dynamic $contacts = get(temp18, "contacts");
      dynamic $isNeptune = (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return either((get($row, "first") == "Neptune"), () => (get($row, "second") == "Neptune"));
      };
      dynamic $contact = invoke($contacts, "find", <dynamic>[$isNeptune]);
      if ((!truth($contact) ||
          truth(
            invoke($contacts, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return either(
                  (get($row, "aspect") != get($contact, "aspect")),
                  () => (get($row, "coordinate") != get($contact, "coordinate")),
                );
              },
            ]),
          ))) {
        return <dynamic>[];
      }
      dynamic $closestOther = get(
        invoke(
          invoke($contacts, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (!truth(callFn($isNeptune, <dynamic>[$row])));
            },
          ]),
          "sort",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $a = arg(argv, 0);
              dynamic $b = arg(argv, 1);
              return (get($a, "difference") - get($b, "difference"));
            },
          ],
        ),
        keyOf(0),
      );
      return ((truth($closestOther) &&
              truth(relation((get($closestOther, "difference") - get($contact, "difference")), ">", 1e-9)))
          ? <dynamic>[
              <String, dynamic>{...fields($contact), "luminary": $luminary, "closestOther": $closestOther},
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  dynamic $natalAngularPositions = (truth((maybeGet($houses, "status") == "ready"))
      ? invoke($natal, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v67_leo_source_context_measureNatalLeoAngularPosition, <dynamic>[
              $row,
              get($houses, "cusps"),
            ]);
          },
        ])
      : absent);
  dynamic $natalAngularStrength = both(
    $natalAngularPositions,
    () => callFn(v67_leo_source_context_rankNatalLeoAngularPositions, <dynamic>[$natalAngularPositions]),
  );
  dynamic $natalMarsJupiterProminence = both(
    $natalAngularPositions,
    () => callFn((dynamic self, List argv) {
      dynamic $first = invoke($natalAngularPositions, "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "body") == "Mars");
        },
      ]);
      dynamic $second = invoke($natalAngularPositions, "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "body") == "Jupiter");
        },
      ]);
      final temp19 = callFn(v67_leo_source_context_rankNatalLeoAngularPositions, <dynamic>[
        <dynamic>[$first, $second],
      ]);
      dynamic $witness = get(temp19, "witness");
      dynamic $basis = get(temp19, "basis");
      dynamic $strongest = maybeGet($natalAngularStrength, "witness");
      dynamic $dominant = ((truth($strongest) && truth((get($strongest, "body") == maybeGet($witness, "body"))))
          ? <String, dynamic>{...fields($strongest), "basis": maybeGet($natalAngularStrength, "basis")}
          : absent);
      return <String, dynamic>{
        "first": $first,
        "second": $second,
        "candidate": fallback(maybeGet($witness, "body"), () => "undetermined"),
        "basis": $basis,
        "dominant": $dominant,
      };
      return absent;
    }, <dynamic>[]),
  );
  dynamic $natalSolarContacts = invoke($natalContacts, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return either((get($row, "first") == "Sun"), () => (get($row, "second") == "Sun"));
    },
  ]);
  dynamic $supportive = invoke($natalContacts, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return either((get($row, "aspect") == "sextile"), () => (get($row, "aspect") == "trine"));
    },
  ]);
  dynamic $natalSunNeptuneCreativeContacts = invoke($supportive, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "first") == "Sun"), () => (get($row, "second") == "Neptune"));
    },
  ]);
  dynamic $favourable = invoke($natalContacts, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(<dynamic>["semisextile", "sextile", "trine"], "includes", <dynamic>[get($row, "aspect")]);
    },
  ]);
  dynamic $mercuryAbilityContacts = invoke(
    <dynamic>[
      ...valuesOf($favourable),
      ...valuesOf(
        invoke($natalContacts, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "aspect") == "conjunction");
          },
        ]),
      ),
    ],
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        dynamic $other = (truth((get($row, "first") == "Mercury"))
            ? get($row, "second")
            : (truth((get($row, "second") == "Mercury")) ? get($row, "first") : absent));
        dynamic $ability = ((truth(($other == "Mars")) && truth((get($row, "aspect") != "conjunction")))
            ? "engineering"
            : (truth(($other == "Uranus"))
                  ? "inventiveness"
                  : (truth(($other == "Jupiter")) ? "writing-and-judgment" : absent)));
        if (!truth($ability)) {
          return <dynamic>[];
        }
        if ((truth((get($row, "aspect") == "conjunction")) &&
            truth(
              (get(
                    invoke($natal, "find", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $position = arg(argv, 0);
                        return (get($position, "body") == get($row, "first"));
                      },
                    ]),
                    "sign",
                  ) !=
                  get(
                    invoke($natal, "find", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $position = arg(argv, 0);
                        return (get($position, "body") == get($row, "second"));
                      },
                    ]),
                    "sign",
                  )),
            ))) {
          return <dynamic>[];
        }
        return <dynamic>[
          <String, dynamic>{...fields($row), "ability": $ability},
        ];
        return absent;
      },
    ],
  );
  dynamic $mercuryBroadStudyContacts = invoke($mercuryAbilityContacts, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "ability") == "writing-and-judgment"), () => (get($row, "aspect") != "semisextile"));
    },
  ]);
  dynamic $hard = invoke($natalContacts, "filter", <dynamic>[v69_leo_natal_aspects_isLeoNatalSquareOrOpposition]);
  dynamic $afflictions = invoke($natalContacts, "filter", <dynamic>[v69_leo_natal_aspects_isLeoNatalAffliction]);
  dynamic $natalJupiterAfflictionContacts = invoke($afflictions, "filter", <dynamic>[
    (dynamic self, List argv) {
      final temp20 = arg(argv, 0);
      dynamic $first = get(temp20, "first");
      dynamic $second = get(temp20, "second");
      return either(($first == "Jupiter"), () => ($second == "Jupiter"));
    },
  ]);
  dynamic $hasNatalUranusAffliction = invoke($afflictions, "some", <dynamic>[
    (dynamic self, List argv) {
      final temp21 = arg(argv, 0);
      dynamic $first = get(temp21, "first");
      dynamic $second = get(temp21, "second");
      return either(($first == "Uranus"), () => ($second == "Uranus"));
    },
  ]);
  dynamic $natalNeptuneContacts = invoke($natalContacts, "filter", <dynamic>[
    (dynamic self, List argv) {
      final temp22 = arg(argv, 0);
      dynamic $first = get(temp22, "first");
      dynamic $second = get(temp22, "second");
      return either(($first == "Neptune"), () => ($second == "Neptune"));
    },
  ]);
  dynamic $natalNeptuneAfflictionContacts = invoke($natalNeptuneContacts, "filter", <dynamic>[
    v69_leo_natal_aspects_isLeoNatalAffliction,
  ]);
  dynamic $natalNeptuneParallelOverindulgenceContacts = invoke($natalNeptuneAfflictionContacts, "filter", <dynamic>[
    (dynamic self, List argv) {
      final temp23 = arg(argv, 0);
      dynamic $first = get(temp23, "first");
      dynamic $second = get(temp23, "second");
      return either(
        either(either(($first == "Moon"), () => ($first == "Mars")), () => ($second == "Moon")),
        () => ($second == "Mars"),
      );
    },
  ]);
  dynamic $natalNeptuneParallelVenusJupiterAdverseContacts = invoke(
    $natalNeptuneAfflictionContacts,
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          callFn(v69_leo_natal_aspects_isLeoNatalSquareOrOpposition, <dynamic>[$row]),
          () => invoke(
            <dynamic>[get($row, "first"), get($row, "second")],
            "some",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $body = arg(argv, 0);
                return either(($body == "Venus"), () => ($body == "Jupiter"));
              },
            ],
          ),
        );
      },
    ],
  );
  dynamic $natalNeptuneParallelAdditionalAfflictionContacts = invoke(
    $natalNeptuneAfflictionContacts,
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        final temp24 = arg(argv, 0);
        dynamic $first = get(temp24, "first");
        dynamic $second = get(temp24, "second");
        return invoke(
          <dynamic>[$first, $second],
          "some",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $body = arg(argv, 0);
              return either(
                either(either(($body == "Sun"), () => ($body == "Mercury")), () => ($body == "Saturn")),
                () => ($body == "Uranus"),
              );
            },
          ],
        );
      },
    ],
  );
  dynamic $neptune = invoke($natal, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "body") == "Neptune");
    },
  ]);
  dynamic $natalNeptuneParallelReviews = invoke(
    invoke($natal, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return ($row != $neptune);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $first = arg(argv, 0);
        dynamic $contacts = invoke(
          callFn(v69_leo_natal_aspects_readLeoGreenNatalAspects, <dynamic>[$first, $neptune]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              return <String, dynamic>{
                ...fields($contact),
                "first": get($first, "body"),
                "second": get($neptune, "body"),
              };
            },
          ],
        );
        dynamic $favourableConjunction =
            (truth(invoke(<dynamic>["Moon", "Mercury", "Jupiter"], "includes", <dynamic>[get($first, "body")]))
            ? invoke($contacts, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "aspect") == "conjunction");
                },
              ])
            : absent);
        dynamic $preferred = fallback(
          $favourableConjunction,
          () => invoke($contacts, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return either(
                either(
                  callFn(v69_leo_natal_aspects_isLeoNatalSquareOrOpposition, <dynamic>[$row]),
                  () => (get($row, "aspect") == "sextile"),
                ),
                () => (get($row, "aspect") == "trine"),
              );
            },
          ]),
        );
        dynamic $parallel = invoke($contacts, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "aspect") == "parallel");
          },
        ]);
        return <String, dynamic>{
          "favourableConjunction": $favourableConjunction,
          "superseded": ((truth($parallel) && truth($preferred))
              ? <String, dynamic>{...fields($parallel), "preferredAspect": get($preferred, "aspect")}
              : absent),
          "weakAdverse": invoke($contacts, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "aspect") == "quincunx");
            },
          ]),
          "weakFavourable": invoke($contacts, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "aspect") == "semisextile");
            },
          ]),
          "unclassified": invoke($contacts, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return either(
                both((get($row, "aspect") == "parallel"), () => (!truth($preferred))),
                () => both((get($row, "aspect") == "conjunction"), () => (!truth($favourableConjunction))),
              );
            },
          ]),
        };
        return absent;
      },
    ],
  );
  dynamic $natalNeptuneBeforeAngularCusp = both(
    $natalNeptuneElevation,
    () => callFn(booleanFn, <dynamic>[get($natalNeptuneElevation, "angularCuspApproach")]),
  );
  dynamic $natalNeptuneProminenceKnown = either(
    either(
      either(
        either(
          both(
            (get($neptune, "house") != absent),
            () => invoke(v67_leo_source_context_angularHouses, "includes", <dynamic>[get($neptune, "house")]),
          ),
          () => maybeGet($natalNeptuneElevation, "isClosest"),
        ),
        () => $natalNeptuneBeforeAngularCusp,
      ),
      () => relation(get($natalNeptuneSoleLuminaryContacts, "length"), ">", 0),
    ),
    () => relation(get($natalNeptuneClosestComparableLuminaryContacts, "length"), ">", 0),
  );
  dynamic $solarNeptuneNatalEvidenceState = (truth((get($natalNeptuneContacts, "length") == 0))
      ? "no-reviewed-contact"
      : (truth($natalNeptuneProminenceKnown) ? "qualified" : "prominence-unreviewed"));
  dynamic $solarNeptuneNatalEvidence = <String, dynamic>{
    "solarNeptuneNatalEvidenceState": $solarNeptuneNatalEvidenceState,
    "natalTargetHouse": get($neptune, "house"),
    "natalTargetAspectContacts": $natalNeptuneContacts,
    "hasNatalTargetAspect": relation(get($natalNeptuneContacts, "length"), ">", 0),
    "natalNeptuneElevation": $natalNeptuneElevation,
    "natalNeptuneClosestToMidheaven": maybeGet($natalNeptuneElevation, "isClosest"),
    "natalNeptuneBeforeAngularCusp": $natalNeptuneBeforeAngularCusp,
    "natalNeptuneSoleLuminaryContacts": $natalNeptuneSoleLuminaryContacts,
    "hasNatalNeptuneSoleLuminaryContact": relation(get($natalNeptuneSoleLuminaryContacts, "length"), ">", 0),
    "natalNeptuneClosestComparableLuminaryContacts": $natalNeptuneClosestComparableLuminaryContacts,
    "hasNatalNeptuneClosestComparableLuminaryContact": relation(
      get($natalNeptuneClosestComparableLuminaryContacts, "length"),
      ">",
      0,
    ),
  };
  dynamic $natalNeptuneTestimonies = invoke($natalContacts, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      dynamic $other = (truth((get($row, "first") == "Neptune"))
          ? get($row, "second")
          : (truth((get($row, "second") == "Neptune")) ? get($row, "first") : absent));
      if ((((truth(($other != "Mercury")) && truth(($other != "Venus"))) && truth(($other != "Jupiter"))) &&
          truth(($other != "Moon")))) {
        return <dynamic>[];
      }
      dynamic $isFavourable = either(
        either((get($row, "aspect") == "sextile"), () => (get($row, "aspect") == "trine")),
        () => both(
          both(($other != "Venus"), () => (get($row, "aspect") == "conjunction")),
          () =>
              (get(
                invoke($natal, "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $position = arg(argv, 0);
                    return (get($position, "body") == $other);
                  },
                ]),
                "sign",
              ) ==
              get($neptune, "sign")),
        ),
      );
      dynamic $nature = (truth($isFavourable)
          ? "favourable"
          : (((truth(($other == "Mercury")) || truth(($other == "Moon"))) &&
                    truth(callFn(v69_leo_natal_aspects_isLeoNatalAffliction, <dynamic>[$row])))
                ? "adverse"
                : absent));
      return (truth($nature)
          ? <dynamic>[
              <String, dynamic>{...fields($row), "other": $other, "nature": $nature},
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  dynamic $natalMercuryNeptuneTestimonies = invoke($natalNeptuneTestimonies, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "other") == "Mercury");
    },
  ]);
  dynamic $natalMercuryNeptuneWritingContacts = invoke($natalMercuryNeptuneTestimonies, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return either((get($row, "aspect") == "sextile"), () => (get($row, "aspect") == "trine"));
    },
  ]);
  dynamic $natalMercuryNeptuneWritingAffliction = invoke($afflictions, "some", <dynamic>[
    (dynamic self, List argv) {
      final temp25 = arg(argv, 0);
      dynamic $first = get(temp25, "first");
      dynamic $second = get(temp25, "second");
      return either(
        either(either(($first == "Mercury"), () => ($second == "Mercury")), () => ($first == "Neptune")),
        () => ($second == "Neptune"),
      );
    },
  ]);
  dynamic $natalMercuryContactBodies = <dynamic>[
    ...valuesOf(
      construct(setFn, <dynamic>[
        invoke($natalContacts, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp26 = arg(argv, 0);
            dynamic $first = get(temp26, "first");
            dynamic $second = get(temp26, "second");
            dynamic $aspect = get(temp26, "aspect");
            dynamic $other = (truth(($first == "Mercury"))
                ? $second
                : (truth(($second == "Mercury")) ? $first : absent));
            if ((!truth($other) ||
                (truth(($aspect == "conjunction")) &&
                    truth(
                      (get(
                            invoke($natal, "find", <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $position = arg(argv, 0);
                                return (get($position, "body") == $other);
                              },
                            ]),
                            "sign",
                          ) !=
                          get($mercury, "sign")),
                    )))) {
              return <dynamic>[];
            }
            return <dynamic>[$other];
            return absent;
          },
        ]),
      ]),
    ),
  ];
  dynamic $natalNeptuneArtContacts = invoke($natalNeptuneTestimonies, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return either((get($row, "other") == "Venus"), () => (get($row, "other") == "Jupiter"));
    },
  ]);
  dynamic $natalNeptuneJupiterArtisticContacts = invoke($natalNeptuneArtContacts, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "other") == "Jupiter");
    },
  ]);
  dynamic $lunarNeptuneEvidence = <String, dynamic>{
    "sextile": invoke($natalMercuryNeptuneTestimonies, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "nature") == "favourable");
      },
    ]),
    "sesquiquadrate": invoke($natalMercuryNeptuneTestimonies, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "nature") == "adverse");
      },
    ]),
    "quincunx": invoke($natalNeptuneTestimonies, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return either((get($row, "other") == "Mercury"), () => (get($row, "other") == "Moon"));
      },
    ]),
  };
  dynamic $natalNeptuneCreativeTestimonies = invoke($natalNeptuneTestimonies, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        (get($row, "nature") == "favourable"),
        () => either((get($row, "other") == "Moon"), () => (get($row, "other") == "Venus")),
      );
    },
  ]);
  dynamic $venusArtContacts = invoke($natalContacts, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      dynamic $other = (truth((get($row, "first") == "Venus"))
          ? get($row, "second")
          : (truth((get($row, "second") == "Venus")) ? get($row, "first") : absent));
      if ((truth(($other == "Mercury")) || truth(($other == "Jupiter")))) {
        dynamic $sameSign = both(
          (get($row, "aspect") == "conjunction"),
          () =>
              (get(
                invoke($natal, "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $position = arg(argv, 0);
                    return (get($position, "body") == $other);
                  },
                ]),
                "sign",
              ) ==
              get(
                invoke($natal, "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $position = arg(argv, 0);
                    return (get($position, "body") == "Venus");
                  },
                ]),
                "sign",
              )),
        );
        return either(
          either($sameSign, () => (get($row, "aspect") == "sextile")),
          () => both(($other == "Jupiter"), () => (get($row, "aspect") == "trine")),
        );
      }
      return both(
        either(($other == "Uranus"), () => ($other == "Neptune")),
        () => either((get($row, "aspect") == "sextile"), () => (get($row, "aspect") == "trine")),
      );
      return absent;
    },
  ]);
  dynamic $natalMercuryVenusArtisticContacts = invoke($venusArtContacts, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "first") == "Mercury"), () => (get($row, "second") == "Venus"));
    },
  ]);
  dynamic $mercuryMentalContacts = <dynamic>[
    ...valuesOf(
      invoke($mercuryAbilityContacts, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "aspect") != "semisextile");
        },
      ]),
    ),
    ...valuesOf(
      invoke($supportive, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return either(
            both((get($row, "first") == "Mercury"), () => (get($row, "second") == "Saturn")),
            () => both((get($row, "first") == "Saturn"), () => (get($row, "second") == "Mercury")),
          );
        },
      ]),
    ),
  ];
  dynamic $devotionalContacts = invoke($natalNeptuneArtContacts, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "other") == "Jupiter");
    },
  ]);
  dynamic $natalMoon = invoke($natal, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "body") == "Moon");
    },
  ]);
  dynamic $natalJupiter = invoke($natal, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "body") == "Jupiter");
    },
  ]);
  dynamic $natalMoonJupiterPositive = invoke($natalContacts, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        both((get($row, "first") == "Moon"), () => (get($row, "second") == "Jupiter")),
        () => either(
          either((get($row, "aspect") == "sextile"), () => (get($row, "aspect") == "trine")),
          () => both(
            (get($row, "aspect") == "conjunction"),
            () => (get($natalMoon, "sign") == get($natalJupiter, "sign")),
          ),
        ),
      );
    },
  ]);
  dynamic $moonJupiterDevotion = <dynamic>[...valuesOf($natalMoonJupiterPositive), ...valuesOf($devotionalContacts)];
  dynamic $natalMercury = invoke($natal, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "body") == "Mercury");
    },
  ]);
  dynamic $moonJupiterInvestment = (truth((get($natalMercury, "house") == absent))
      ? absent
      : invoke($supportive, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both(
                (get($natalMercury, "house") == 5),
                () => invoke(<dynamic>[get($row, "first"), get($row, "second")], "includes", <dynamic>["Mercury"]),
              ),
              () => either(
                invoke(<dynamic>["Jupiter", "Saturn"], "includes", <dynamic>[get($row, "first")]),
                () => invoke(<dynamic>["Jupiter", "Saturn"], "includes", <dynamic>[get($row, "second")]),
              ),
            );
          },
        ]));
  dynamic $natalMercuryImpulsivenessContacts = invoke($natalContacts, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      dynamic $other = (truth((get($row, "first") == "Mercury"))
          ? get($row, "second")
          : (truth((get($row, "second") == "Mercury")) ? get($row, "first") : absent));
      if ((truth(($other != "Mars")) && truth(($other != "Jupiter")))) {
        return false;
      }
      if (truth(callFn(v69_leo_natal_aspects_isLeoNatalAffliction, <dynamic>[$row]))) {
        return true;
      }
      return both(
        both(($other == "Mars"), () => (get($row, "aspect") == "conjunction")),
        () =>
            (get(
              invoke($natal, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $position = arg(argv, 0);
                  return (get($position, "body") == "Mercury");
                },
              ]),
              "sign",
            ) ==
            get(
              invoke($natal, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $position = arg(argv, 0);
                  return (get($position, "body") == "Mars");
                },
              ]),
              "sign",
            )),
      );
      return absent;
    },
  ]);
  dynamic $afflictionsWithQuincunxes = <dynamic>[
    ...valuesOf($afflictions),
    ...valuesOf(
      invoke($natalContacts, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "aspect") == "quincunx");
        },
      ]),
    ),
  ];
  dynamic $natalFinancialContext =
      ((truth((maybeGet($houses, "status") == "ready")) &&
          truth(
            invoke($natal, "every", <dynamic>[
              (dynamic self, List argv) {
                dynamic $body = arg(argv, 0);
                return (get($body, "house") != absent);
              },
            ]),
          ))
      ? callFn((dynamic self, List argv) {
          dynamic $anchors = callFn(v69_leo_natal_aspects_readLeoNatalFinancialAnchors, <dynamic>[
            $natal,
            get($houses, "cusps"),
          ]);
          final temp27 = $anchors;
          dynamic $secondRuler = get(temp27, "secondRuler");
          dynamic $rulerAfflictions = invoke(
            <dynamic>[5, 11],
            "flatMap",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $house = arg(argv, 0);
                dynamic $ruler = callFn(v68_leo_rulership_readLeoSignRuler, <dynamic>[
                  invoke(mathClass, "floor", <dynamic>[(get(get($houses, "cusps"), keyOf(($house - 1))) / 30)]),
                ]);
                return invoke(
                  invoke($afflictions, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      final temp29 = arg(argv, 0);
                      dynamic $first = get(temp29, "first");
                      dynamic $second = get(temp29, "second");
                      return either(
                        both(($first == $secondRuler), () => ($second == $ruler)),
                        () => both(($second == $secondRuler), () => ($first == $ruler)),
                      );
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      final temp28 = arg(argv, 0);
                      dynamic $aspect = get(temp28, "aspect");
                      dynamic $difference = get(temp28, "difference");
                      dynamic $orb = get(temp28, "orb");
                      return <String, dynamic>{
                        "house": $house,
                        "ruler": $ruler,
                        "aspect": $aspect,
                        "difference": $difference,
                        "orb": $orb,
                      };
                    },
                  ],
                );
                return absent;
              },
            ],
          );
          dynamic $twelfthBodies = construct(setFn, <dynamic>[
            invoke(
              invoke($natal, "filter", <dynamic>[
                (dynamic self, List argv) {
                  final temp31 = arg(argv, 0);
                  dynamic $house = get(temp31, "house");
                  return ($house == 12);
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  final temp30 = arg(argv, 0);
                  dynamic $body = get(temp30, "body");
                  return $body;
                },
              ],
            ),
          ]);
          dynamic $secondRulerTwelfthHouseAfflictions = invoke($hard, "flatMap", <dynamic>[
            (dynamic self, List argv) {
              final temp32 = arg(argv, 0);
              dynamic $first = get(temp32, "first");
              dynamic $second = get(temp32, "second");
              dynamic $aspect = get(temp32, "aspect");
              dynamic $difference = get(temp32, "difference");
              dynamic $orb = get(temp32, "orb");
              dynamic $afflicted = (truth(($first == $secondRuler))
                  ? $second
                  : (truth(($second == $secondRuler)) ? $first : absent));
              return ((truth($afflicted) && truth(invoke($twelfthBodies, "has", <dynamic>[$afflicted])))
                  ? <dynamic>[
                      <String, dynamic>{
                        "ruler": $secondRuler,
                        "afflicted": $afflicted,
                        "house": 12,
                        "aspect": $aspect,
                        "difference": $difference,
                        "orb": $orb,
                      },
                    ]
                  : <dynamic>[]);
              return absent;
            },
          ]);
          return <String, dynamic>{
            "profile": v69_leo_natal_aspects_leoNatalFinancialProfile,
            "financeBasis": get($anchors, "financeBasis"),
            "secondRuler": $secondRuler,
            "anchors": invoke(get($anchors, "financialAnchors"), "map", <dynamic>[
              (dynamic self, List argv) {
                final temp33 = arg(argv, 0);
                dynamic $body = get(temp33, "body");
                dynamic $house = get(temp33, "house");
                return <String, dynamic>{"body": $body, "house": $house};
              },
            ]),
            ...fields(callFn(v69_leo_natal_aspects_readLeoNatalFinancialTestimonies, <dynamic>[$anchors])),
            "rulerAfflictions": $rulerAfflictions,
            "secondRulerTwelfthHouseAfflictions": $secondRulerTwelfthHouseAfflictions,
          };
          return absent;
        }, <dynamic>[])
      : absent);
  dynamic $enrich = (dynamic self, List argv) {
    dynamic $b = arg(argv, 0);
    dynamic $first = invoke($natal, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $n = arg(argv, 0);
        return (get($n, "body") == get($b, "progressedBody"));
      },
    ]);
    dynamic $second = invoke($natal, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $n = arg(argv, 0);
        return (get($n, "body") == get($b, "natalTargetId"));
      },
    ]);
    dynamic $endpoints = <dynamic>[get($first, "body"), get($second, "body")];
    dynamic $contacts = invoke(
      <dynamic>[...valuesOf($supportive), ...valuesOf($hard)],
      "filter",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return either(
            invoke($endpoints, "includes", <dynamic>[get($row, "first")]),
            () => invoke($endpoints, "includes", <dynamic>[get($row, "second")]),
          );
        },
      ],
    );
    dynamic $natalPairAspects = invoke(
      invoke($natalContacts, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both(
            invoke($endpoints, "includes", <dynamic>[get($row, "first")]),
            () => invoke($endpoints, "includes", <dynamic>[get($row, "second")]),
          );
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          final temp34 = arg(argv, 0);
          dynamic $aspect = get(temp34, "aspect");
          dynamic $difference = get(temp34, "difference");
          dynamic $orb = get(temp34, "orb");
          dynamic $coordinate = get(temp34, "coordinate");
          return <String, dynamic>{
            "aspect": $aspect,
            "difference": $difference,
            "orb": $orb,
            "coordinate": $coordinate,
          };
        },
      ],
    );
    dynamic $linkedBodies = (dynamic self, List argv) {
      dynamic $rows = arg(argv, 0);
      return invoke($endpoints, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $body = arg(argv, 0);
          return invoke($rows, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return either((get($row, "first") == $body), () => (get($row, "second") == $body));
            },
          ]);
        },
      ]);
    };
    dynamic $natalTarget = (get($b, "targetKind") != "progressed");
    dynamic $venusNeptuneSemisextile = both(
      both(both($natalTarget, () => (get($first, "body") == "Venus")), () => (get($second, "body") == "Neptune")),
      () => (get($b, "aspectType") == "semisextile"),
    );
    dynamic $venusNeptuneAffliction = (truth($venusNeptuneSemisextile)
        ? callFn(v67_leo_source_context_readVenusNeptuneAffliction, <dynamic>[
            $natalPairAspects,
            get($first, "sign"),
            get($second, "sign"),
          ])
        : absent);
    dynamic $ascendantSign = (truth((maybeGet($houses, "status") == "ready"))
        ? invoke(mathClass, "floor", <dynamic>[(get(get($houses, "cusps"), keyOf(0)) / 30)])
        : absent);
    dynamic $literaryVenusNeptuneAspect =
        ((((((truth($venusNeptuneSemisextile) && truth(($ascendantSign != absent))) &&
                        truth((callFn(v68_leo_rulership_readLeoSignRuler, <dynamic>[$ascendantSign]) == "Venus"))) &&
                    truth((get($first, "house") == 3))) &&
                truth((get($second, "house") == 3))) &&
            truth((get($first, "sign") == get($second, "sign"))))
        ? invoke($natalPairAspects, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both((get($row, "aspect") == "conjunction"), () => (get($row, "coordinate") == "longitude"));
            },
          ])
        : absent);
    dynamic $natalVenusNeptuneLiteraryConjunction = both(
      $literaryVenusNeptuneAspect,
      () => <String, dynamic>{
        ...fields($literaryVenusNeptuneAspect),
        "house": 3,
        "sign": get($first, "sign"),
        "ascendantSign": $ascendantSign,
      },
    );
    dynamic $moonJupiter = both((get($first, "body") == "Moon"), () => (get($second, "body") == "Jupiter"));
    dynamic $natalMoonJupiterInvestment = ((truth($moonJupiter) && truth((get($b, "aspectType") == "trine")))
        ? $moonJupiterInvestment
        : absent);
    dynamic $natalMoonJupiterDevotion = ((truth($moonJupiter) && truth((get($b, "aspectType") == "trine")))
        ? $moonJupiterDevotion
        : absent);
    dynamic $natalMoonJupiterPromise = ((truth($moonJupiter) && truth((get($b, "aspectType") == "parallel")))
        ? $natalMoonJupiterPositive
        : absent);
    dynamic $mercuryVenus = both(
      both($natalTarget, () => (get($first, "body") == "Mercury")),
      () => (get($second, "body") == "Venus"),
    );
    dynamic $natalVenusArtTestimonies =
        ((truth($mercuryVenus) &&
            truth(invoke(<dynamic>["semisextile", "sextile"], "includes", <dynamic>[get($b, "aspectType")])))
        ? $venusArtContacts
        : absent);
    dynamic $natalMercuryMentalTestimonies = ((truth($mercuryVenus) && truth((get($b, "aspectType") == "sextile")))
        ? $mercuryMentalContacts
        : absent);
    dynamic $natalDevotionalTestimonies = ((truth($mercuryVenus) && truth((get($b, "aspectType") == "semisextile")))
        ? $devotionalContacts
        : absent);
    dynamic $natalMercuryBroadStudyContacts =
        ((((truth($natalTarget) && truth((get($first, "body") == "Mercury"))) &&
                truth((get($second, "body") == "Uranus"))) &&
            truth((get($b, "aspectType") == "quincunx")))
        ? $mercuryBroadStudyContacts
        : absent);
    dynamic $mercuryNeptune = both(
      both($natalTarget, () => (get($first, "body") == "Mercury")),
      () => (get($second, "body") == "Neptune"),
    );
    dynamic $mercuryNeptuneParallel = both($mercuryNeptune, () => (get($b, "aspectType") == "parallel"));
    dynamic $neptuneReceptivity =
        ((truth($mercuryNeptune) &&
            truth(
              invoke(
                <dynamic>["conjunction", "semisquare", "sesquiquadrate"],
                "includes",
                <dynamic>[get($b, "aspectType")],
              ),
            ))
        ? $natalMercuryNeptuneTestimonies
        : absent);
    dynamic $mercuryNeptuneComparison =
        ((truth($mercuryNeptune) &&
            truth(invoke(<dynamic>["semisquare", "sesquiquadrate"], "includes", <dynamic>[get($b, "aspectType")])))
        ? $natalMercuryContactBodies
        : absent);
    dynamic $lunarNeptune = both((get($first, "body") == "Moon"), () => (get($second, "body") == "Neptune"));
    dynamic $lunarNeptuneTestimonies = (truth($lunarNeptune)
        ? get($lunarNeptuneEvidence, keyOf(get($b, "aspectType")))
        : absent);
    dynamic $lunarNeptuneQuincunx = both($lunarNeptune, () => (get($b, "aspectType") == "quincunx"));
    dynamic $neptuneCusp = (truth($lunarNeptuneQuincunx)
        ? maybeGet($natalNeptuneElevation, "angularCuspApproach")
        : absent);
    dynamic $natalNeptuneAscendantApproach =
        ((truth((maybeGet($neptuneCusp, "fromHouse") == 12)) && truth((get($neptuneCusp, "nextHouse") == 1)))
        ? $neptuneCusp
        : absent);
    dynamic $neptuneArts =
        ((truth($mercuryNeptune) &&
            truth(
              invoke(<dynamic>["conjunction", "sextile", "parallel"], "includes", <dynamic>[get($b, "aspectType")]),
            ))
        ? $natalNeptuneArtContacts
        : absent);
    dynamic $mercuryNeptuneArtistry =
        ((truth($mercuryNeptune) &&
            (truth((get($b, "aspectType") == "sextile")) || truth((get($b, "aspectType") == "parallel"))))
        ? $natalMercuryVenusArtisticContacts
        : absent);
    dynamic $natalNeptuneMinorAfflictionContacts = (truth($mercuryNeptuneParallel)
        ? invoke($natalNeptuneAfflictionContacts, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return either((get($row, "aspect") == "semisquare"), () => (get($row, "aspect") == "sesquiquadrate"));
            },
          ])
        : absent);
    dynamic $mercuryMars = both(
      both($natalTarget, () => (get($first, "body") == "Mercury")),
      () => (get($second, "body") == "Mars"),
    );
    dynamic $mercuryImpulsiveness =
        ((truth($mercuryMars) &&
            (truth((get($b, "aspectType") == "square")) || truth((get($b, "aspectType") == "quincunx"))))
        ? $natalMercuryImpulsivenessContacts
        : absent);
    dynamic $marsUranus = both(
      both($natalTarget, () => (get($first, "body") == "Mars")),
      () => (get($second, "body") == "Uranus"),
    );
    dynamic $marsUranusSesquiquadrate = both($marsUranus, () => (get($b, "aspectType") == "sesquiquadrate"));
    dynamic $natalAbilityContacts =
        ((truth($marsUranus) &&
            truth(invoke(<dynamic>["semisextile", "sextile"], "includes", <dynamic>[get($b, "aspectType")])))
        ? invoke($mercuryAbilityContacts, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return either(
                (get($b, "aspectType") == "sextile"),
                () => (get($row, "ability") != "writing-and-judgment"),
              );
            },
          ])
        : absent);
    dynamic $checksNatalMarsJupiter = both(
      both(both($natalTarget, () => (get($first, "body") == "Mars")), () => (get($second, "body") == "Jupiter")),
      () => (get($b, "aspectType") == "quincunx"),
    );
    dynamic $marsNeptune = both(
      both($natalTarget, () => (get($first, "body") == "Mars")),
      () => (get($second, "body") == "Neptune"),
    );
    dynamic $marsNeptuneConjunction = both($marsNeptune, () => (get($b, "aspectType") == "conjunction"));
    dynamic $checksJupiterNeptuneArt = either($marsNeptuneConjunction, () => $mercuryNeptuneParallel);
    dynamic $marsNeptuneCuspApproach =
        ((truth($marsNeptuneConjunction) && truth((maybeGet($houses, "status") == "ready")))
        ? callFn(v69_leo_natal_aspects_readLeoCuspApproach, <dynamic>[$second, get($houses, "cusps")])
        : absent);
    dynamic $marsNeptuneCreativeAfflictions = (truth($marsNeptuneConjunction)
        ? $natalNeptuneAfflictionContacts
        : absent);
    dynamic $marsNeptuneStrength = both(
      both($marsNeptune, () => (get($b, "aspectType") == "square")),
      () => $natalAngularStrength,
    );
    dynamic $solarNeptune = both((get($first, "body") == "Sun"), () => (get($second, "body") == "Neptune"));
    dynamic $checksSolarNeptuneNatal = both(
      $solarNeptune,
      () => either((get($b, "aspectType") == "conjunction"), () => (get($b, "aspectType") == "parallel")),
    );
    dynamic $neptuneCreative =
        (((truth($marsNeptuneConjunction) ||
                (truth($mercuryNeptune) &&
                    (truth((get($b, "aspectType") == "sextile")) || truth((get($b, "aspectType") == "parallel"))))) ||
            truth($checksSolarNeptuneNatal))
        ? $natalNeptuneCreativeTestimonies
        : absent);
    dynamic $strongMarsNeptune = both(
      both($marsNeptuneStrength, () => get($marsNeptuneStrength, "witness")),
      () => invoke($endpoints, "includes", <dynamic>[get(get($marsNeptuneStrength, "witness"), "body")]),
    );
    dynamic $lunarSolarSemisextile = both(
      both((get($first, "body") == "Moon"), () => (get($second, "body") == "Sun")),
      () => (get($b, "aspectType") == "semisextile"),
    );
    dynamic $checksNatalFavourable = either(
      $lunarSolarSemisextile,
      () => both($marsUranus, () => (get($b, "aspectType") == "sextile")),
    );
    dynamic $natalFavourableContacts = (truth($checksNatalFavourable)
        ? invoke($favourable, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return either(
                invoke($endpoints, "includes", <dynamic>[get($row, "first")]),
                () => invoke($endpoints, "includes", <dynamic>[get($row, "second")]),
              );
            },
          ])
        : absent);
    dynamic $jupiterConjunction = both(
      both((get($first, "body") == "Sun"), () => (get($second, "body") == "Jupiter")),
      () => (get($b, "aspectType") == "conjunction"),
    );
    dynamic $checksBothNatalAfflictions = either(
      either($lunarSolarSemisextile, () => $marsUranusSesquiquadrate),
      () => both(
        both(both($natalTarget, () => (get($first, "body") == "Mercury")), () => (get($second, "body") == "Neptune")),
        () => (get($b, "aspectType") == "trine"),
      ),
    );
    dynamic $screenedBodies =
        ((((truth($solarNeptune) && truth((get($b, "aspectType") == "square"))) || truth($checksSolarNeptuneNatal)) ||
            truth($jupiterConjunction))
        ? <dynamic>[get($second, "body")]
        : (truth($checksBothNatalAfflictions) ? $endpoints : absent));
    dynamic $natalAfflictionContacts = (truth($jupiterConjunction)
        ? $natalJupiterAfflictionContacts
        : both(
            $screenedBodies,
            () => invoke(
              (truth($marsUranusSesquiquadrate) ? $afflictionsWithQuincunxes : $afflictions),
              "filter",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return either(
                    invoke($screenedBodies, "includes", <dynamic>[get($row, "first")]),
                    () => invoke($screenedBodies, "includes", <dynamic>[get($row, "second")]),
                  );
                },
              ],
            ),
          ));
    dynamic $natalAfflictedBodies = both(
      $natalAfflictionContacts,
      () => maybeInvoke($screenedBodies, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $body = arg(argv, 0);
          return invoke($natalAfflictionContacts, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return either((get($row, "first") == $body), () => (get($row, "second") == $body));
            },
          ]);
        },
      ]),
    );
    dynamic $natalMarsUranusAfflictionFocus = (truth($marsUranusSesquiquadrate)
        ? (truth(maybeInvoke($natalAfflictedBodies, "includes", <dynamic>["Uranus"]))
              ? "Uranus"
              : (truth(maybeInvoke($natalAfflictedBodies, "includes", <dynamic>["Mars"])) ? "Mars" : absent))
        : absent);
    dynamic $natalTargetAspectContacts = (truth($checksSolarNeptuneNatal) ? $natalNeptuneContacts : absent);
    dynamic $mercuryNeptuneOffset =
        (((((truth((get($b, "progressedBody") == "Mercury")) && truth((get($b, "natalTargetId") == "Neptune"))) &&
                    truth((get($b, "aspectType") == "semisextile"))) &&
                truth((get($b, "targetKind") != "progressed"))) &&
            truth((get($b, "progressedLongitude") != absent)))
        ? callFn(v67_leo_source_context_arc, <dynamic>[(get($b, "progressedLongitude") - get($second, "longitude"))])
        : absent);
    dynamic $checksNeptuneProminence = either(
      ($natalTargetAspectContacts != absent),
      () => ($mercuryNeptuneOffset != absent),
    );
    dynamic $neptuneElevation = (truth($checksNeptuneProminence) ? $natalNeptuneElevation : absent);
    dynamic $mercuryAngularRank = (truth(($mercuryNeptuneOffset == absent)) ? absent : $natalAngularStrength);
    dynamic $mercuryAngularWitness = maybeGet($mercuryAngularRank, "witness");
    dynamic $natalMercuryAngularDominance =
        ((truth($mercuryAngularRank) && truth((maybeGet($mercuryAngularWitness, "body") == "Mercury")))
        ? <String, dynamic>{...fields($mercuryAngularWitness), "basis": get($mercuryAngularRank, "basis")}
        : absent);
    dynamic $natalMercurySensitivity = callFn(booleanFn, <dynamic>[
      either($mercuryDomicileAngular, () => $natalMercuryAngularDominance),
    ]);
    dynamic $mercuryNeptuneNatalSensitivityState = (truth(($mercuryNeptuneOffset == absent))
        ? absent
        : (truth($natalMercurySensitivity)
              ? (truth($natalNeptuneProminenceKnown) ? "mercury-and-neptune" : "mercury")
              : (truth($natalNeptuneProminenceKnown) ? "neptune" : "unreviewed")));
    dynamic $rulership = callFn(v68_leo_rulership_readLeoPairRulership, <dynamic>[
      $first,
      $second,
      (truth((maybeGet($houses, "status") == "ready")) ? get($houses, "cusps") : absent),
    ]);
    dynamic $observesMarsSaturnParallel = both(
      both(
        both(
          both((get($first, "body") == "Mars"), () => (get($second, "body") == "Saturn")),
          () => (get($b, "aspectType") == "parallel"),
        ),
        () => (get($b, "coordinate") == "equatorial_declination_of_date"),
      ),
      () => (get($b, "allowedOrb") == get(v67_leo_source_context_leoSourcePolicy, "parallelOrb")),
    );
    dynamic $natalMutualDomicileExchange = (truth($observesMarsSaturnParallel)
        ? get($rulership, "mutualDomicileExchange")
        : absent);
    dynamic $harmoniousMarsSaturn = both(
      $observesMarsSaturnParallel,
      () => invoke($natalPairAspects, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return invoke(<dynamic>["semisextile", "sextile", "trine"], "includes", <dynamic>[get($row, "aspect")]);
        },
      ]),
    );
    dynamic $marsSaturnNatalBalanceBasis = (truth($observesMarsSaturnParallel)
        ? (truth($harmoniousMarsSaturn)
              ? (truth($natalMutualDomicileExchange) ? "both" : "harmonious-aspect")
              : (truth(($natalMutualDomicileExchange == true))
                    ? "domicile-exchange"
                    : (truth(($natalMutualDomicileExchange == false)) ? "no-reviewed-mitigation" : "unreviewed")))
        : absent);
    dynamic $natalFirstRuledHouseNumbers = ((truth($mercuryNeptune) && truth((get($b, "aspectType") == "opposition")))
        ? maybeInvoke(get(get($rulership, "first"), "ruledHouses"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "house");
            },
          ])
        : absent);
    dynamic $natalPairRuledHouseNumbers =
        (((((truth((get($first, "body") == "Venus")) && truth((get($second, "body") == "Jupiter"))) &&
                    truth((get($b, "aspectType") == "quincunx"))) &&
                truth(get(get($rulership, "first"), "ruledHouses"))) &&
            truth(get(get($rulership, "second"), "ruledHouses")))
        ? invoke(
            invoke(
              <dynamic>[
                ...valuesOf(get(get($rulership, "first"), "ruledHouses")),
                ...valuesOf(get(get($rulership, "second"), "ruledHouses")),
              ],
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return get($row, "house");
                },
              ],
            ),
            "sort",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $a = arg(argv, 0);
                dynamic $b = arg(argv, 1);
                return ($a - $b);
              },
            ],
          )
        : absent);
    return <String, dynamic>{
      ...fields($b),
      "profile": get(v67_leo_source_context_leoSourcePolicy, "profile"),
      "kind": "secondary",
      "targetKind": fallback(get($b, "targetKind"), () => "natal"),
      "zodiac": "tropical",
      "progressionPolicy": get(v26_western_progressions_progressionPolicy, "version"),
      "natalBodySign": get($first, "sign"),
      "natalTargetSign": get($second, "sign"),
      "directionSignProfile": (truth((get($b, "progressedBodySign") == absent))
          ? absent
          : get(v67_leo_source_context_leoSourcePolicy, "directionSignProfile")),
      "natalBodyHouse": get($first, "house"),
      "natalTargetHouse": get($second, "house"),
      "natalSunSign": get($sun, "sign"),
      "natalSunHouse": get($sun, "house"),
      "natalLongitudeSeparation": invoke(mathClass, "abs", <dynamic>[
        callFn(v67_leo_source_context_arc, <dynamic>[(get($first, "longitude") - get($second, "longitude"))]),
      ]),
      "natalAbsoluteDeclinationDifference": callFn(v67_leo_source_context_leoParallelDifference, <dynamic>[
        get($first, "declination"),
        get($second, "declination"),
      ]),
      "natalAspectProfile": get(v69_leo_natal_aspects_leoNatalAspectPolicy, "profile"),
      "natalPairAspects": $natalPairAspects,
      "natalPairAspectTypes": invoke($natalPairAspects, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "aspect");
        },
      ]),
      "hasNatalUranusAffliction":
          (((truth((get($b, "progressedBody") == "Sun")) && truth((get($b, "natalTargetId") == "Uranus"))) &&
              truth((get($b, "aspectType") == "quincunx")))
          ? $hasNatalUranusAffliction
          : absent),
      "natalPairAspectsChecked": (truth($venusNeptuneSemisextile) ? true : absent),
      "natalVenusNeptuneAfflictionState": maybeGet($venusNeptuneAffliction, "state"),
      "natalVenusNeptuneVariableContact": maybeGet($venusNeptuneAffliction, "variableContact"),
      "natalVenusNeptuneLiteraryConjunction": $natalVenusNeptuneLiteraryConjunction,
      "natalMoonJupiterInvestment": $natalMoonJupiterInvestment,
      "hasNatalMoonJupiterInvestment": both(
        $natalMoonJupiterInvestment,
        () => relation(get($natalMoonJupiterInvestment, "length"), ">", 0),
      ),
      "natalMoonJupiterDevotion": $natalMoonJupiterDevotion,
      "hasNatalMoonJupiterDevotion": both(
        $natalMoonJupiterDevotion,
        () => relation(get($natalMoonJupiterDevotion, "length"), ">", 0),
      ),
      "natalMoonJupiterPromise": $natalMoonJupiterPromise,
      "hasNatalMoonJupiterPromise": both(
        $natalMoonJupiterPromise,
        () => relation(get($natalMoonJupiterPromise, "length"), ">", 0),
      ),
      "natalMercuryNeptuneTestimonies": $neptuneReceptivity,
      "hasNatalMercuryNeptuneTestimony": both(
        $neptuneReceptivity,
        () => relation(get($neptuneReceptivity, "length"), ">", 0),
      ),
      "natalMercuryContactBodies": $mercuryNeptuneComparison,
      "hasSoleNatalMercuryNeptuneContact": both(
        both(
          both($mercuryNeptuneComparison, () => relation(get($natalMercuryNeptuneTestimonies, "length"), ">", 0)),
          () => (get($mercuryNeptuneComparison, "length") == 1),
        ),
        () => (get($mercuryNeptuneComparison, keyOf(0)) == "Neptune"),
      ),
      "lunarNeptuneTestimonies": $lunarNeptuneTestimonies,
      "lunarNeptuneDevotionalContacts": (truth($lunarNeptuneQuincunx) ? $devotionalContacts : absent),
      "natalSunNeptuneCreativeContacts": (truth($lunarNeptuneQuincunx) ? $natalSunNeptuneCreativeContacts : absent),
      "natalNeptuneAscendantApproach": $natalNeptuneAscendantApproach,
      "natalNeptuneApproachingAscendant": ((truth($lunarNeptuneQuincunx) && truth($natalNeptuneElevation))
          ? callFn(booleanFn, <dynamic>[$natalNeptuneAscendantApproach])
          : absent),
      "natalNeptuneArtContacts": $neptuneArts,
      "hasNatalNeptuneArtContact": both($neptuneArts, () => relation(get($neptuneArts, "length"), ">", 0)),
      "natalMercuryVenusArtisticContacts": $mercuryNeptuneArtistry,
      "hasNatalMercuryVenusArtisticContact": both(
        $mercuryNeptuneArtistry,
        () => relation(get($mercuryNeptuneArtistry, "length"), ">", 0),
      ),
      "natalNeptuneMinorAfflictionContacts": $natalNeptuneMinorAfflictionContacts,
      "hasNatalNeptuneMinorAffliction": both(
        $natalNeptuneMinorAfflictionContacts,
        () => relation(get($natalNeptuneMinorAfflictionContacts, "length"), ">", 0),
      ),
      "mercuryNeptuneParallelBandObserved":
          (((truth($mercuryNeptuneParallel) && truth((get($b, "coordinate") == "equatorial_declination_of_date"))) &&
              truth((get($b, "allowedOrb") == get(v67_leo_source_context_leoSourcePolicy, "parallelOrb"))))
          ? true
          : absent),
      "natalNeptuneParallelAfflictionContacts": (truth($mercuryNeptuneParallel)
          ? $natalNeptuneAfflictionContacts
          : absent),
      "natalNeptuneParallelOverindulgenceContacts": (truth($mercuryNeptuneParallel)
          ? $natalNeptuneParallelOverindulgenceContacts
          : absent),
      "hasNatalNeptuneParallelOverindulgenceContact": (truth($mercuryNeptuneParallel)
          ? relation(get($natalNeptuneParallelOverindulgenceContacts, "length"), ">", 0)
          : absent),
      "natalNeptuneParallelVenusJupiterAdverseContacts": (truth($mercuryNeptuneParallel)
          ? $natalNeptuneParallelVenusJupiterAdverseContacts
          : absent),
      "hasNatalNeptuneParallelVenusJupiterAdverseContact": (truth($mercuryNeptuneParallel)
          ? relation(get($natalNeptuneParallelVenusJupiterAdverseContacts, "length"), ">", 0)
          : absent),
      "natalNeptuneParallelAdditionalAfflictionContacts": (truth($mercuryNeptuneParallel)
          ? $natalNeptuneParallelAdditionalAfflictionContacts
          : absent),
      "hasNatalNeptuneParallelAdditionalAfflictionContact": (truth($mercuryNeptuneParallel)
          ? relation(get($natalNeptuneParallelAdditionalAfflictionContacts, "length"), ">", 0)
          : absent),
      "natalNeptuneParallelFavourableConjunctions": (truth($mercuryNeptuneParallel)
          ? invoke($natalNeptuneParallelReviews, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                final temp35 = arg(argv, 0);
                dynamic $favourableConjunction = get(temp35, "favourableConjunction");
                return (truth($favourableConjunction) ? <dynamic>[$favourableConjunction] : <dynamic>[]);
              },
            ])
          : absent),
      "natalNeptuneParallelSupersededContacts": (truth($mercuryNeptuneParallel)
          ? invoke($natalNeptuneParallelReviews, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                final temp36 = arg(argv, 0);
                dynamic $superseded = get(temp36, "superseded");
                return (truth($superseded) ? <dynamic>[$superseded] : <dynamic>[]);
              },
            ])
          : absent),
      "natalNeptuneParallelWeakAdverseContacts": (truth($mercuryNeptuneParallel)
          ? invoke($natalNeptuneParallelReviews, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                final temp37 = arg(argv, 0);
                dynamic $weakAdverse = get(temp37, "weakAdverse");
                return (truth($weakAdverse) ? <dynamic>[$weakAdverse] : <dynamic>[]);
              },
            ])
          : absent),
      "natalNeptuneParallelWeakFavourableContacts": (truth($mercuryNeptuneParallel)
          ? invoke($natalNeptuneParallelReviews, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                final temp38 = arg(argv, 0);
                dynamic $weakFavourable = get(temp38, "weakFavourable");
                return (truth($weakFavourable) ? <dynamic>[$weakFavourable] : <dynamic>[]);
              },
            ])
          : absent),
      "natalNeptuneParallelUnclassifiedContacts": (truth($mercuryNeptuneParallel)
          ? invoke($natalNeptuneParallelReviews, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "unclassified");
              },
            ])
          : absent),
      "natalNeptuneCreativeTestimonies": $neptuneCreative,
      "hasNatalNeptuneCreativeTestimony": both(
        $neptuneCreative,
        () => relation(get($neptuneCreative, "length"), ">", 0),
      ),
      "natalNeptuneJupiterArtisticContacts": (truth($checksJupiterNeptuneArt)
          ? $natalNeptuneJupiterArtisticContacts
          : absent),
      "hasNatalNeptuneJupiterArtisticContact": (truth($checksJupiterNeptuneArt)
          ? relation(get($natalNeptuneJupiterArtisticContacts, "length"), ">", 0)
          : absent),
      "marsNeptuneCuspApproach": $marsNeptuneCuspApproach,
      "natalMarsNeptuneApproachedHouse": maybeGet($marsNeptuneCuspApproach, "nextHouse"),
      "natalMarsNeptuneWritingContacts": (truth($marsNeptuneConjunction)
          ? $natalMercuryNeptuneWritingContacts
          : absent),
      "hasNatalMarsNeptuneWritingContact": (truth($marsNeptuneConjunction)
          ? relation(get($natalMercuryNeptuneWritingContacts, "length"), ">", 0)
          : absent),
      "hasNatalMarsNeptuneWritingAffliction": (truth($marsNeptuneConjunction)
          ? $natalMercuryNeptuneWritingAffliction
          : absent),
      "natalMarsNeptuneCreativeAfflictionContacts": $marsNeptuneCreativeAfflictions,
      "hasNatalMarsNeptuneCreativeAffliction": both(
        $marsNeptuneCreativeAfflictions,
        () => relation(get($marsNeptuneCreativeAfflictions, "length"), ">", 0),
      ),
      "natalVenusArtTestimonies": $natalVenusArtTestimonies,
      "hasNatalVenusArtTestimony": both(
        $natalVenusArtTestimonies,
        () => relation(get($natalVenusArtTestimonies, "length"), ">", 0),
      ),
      "natalMercuryMentalTestimonies": $natalMercuryMentalTestimonies,
      "hasNatalMercuryMentalTestimony": both(
        $natalMercuryMentalTestimonies,
        () => relation(get($natalMercuryMentalTestimonies, "length"), ">", 0),
      ),
      "natalDevotionalTestimonies": $natalDevotionalTestimonies,
      "hasNatalDevotionalTestimony": both(
        $natalDevotionalTestimonies,
        () => relation(get($natalDevotionalTestimonies, "length"), ">", 0),
      ),
      "natalMercuryImpulsivenessContacts": $mercuryImpulsiveness,
      "hasNatalMercuryImpulsivenessTestimony": both(
        $mercuryImpulsiveness,
        () => relation(get($mercuryImpulsiveness, "length"), ">", 0),
      ),
      "natalMercuryBroadStudyContacts": $natalMercuryBroadStudyContacts,
      "hasNatalMercuryBroadStudyTestimony": both(
        $natalMercuryBroadStudyContacts,
        () => relation(get($natalMercuryBroadStudyContacts, "length"), ">", 0),
      ),
      "natalMarsJupiterProminence": (truth($checksNatalMarsJupiter) ? $natalMarsJupiterProminence : absent),
      "natalMarsNeptuneStrong": (truth($marsNeptuneStrength)
          ? callFn(booleanFn, <dynamic>[$strongMarsNeptune])
          : absent),
      "natalMarsNeptuneStrength": (truth($strongMarsNeptune)
          ? <String, dynamic>{
              ...fields(get($marsNeptuneStrength, "witness")),
              "basis": get($marsNeptuneStrength, "basis"),
            }
          : absent),
      "natalMutualDomicileExchange": $natalMutualDomicileExchange,
      "natalMutualDomicileSigns": (truth($natalMutualDomicileExchange)
          ? <dynamic>[get($first, "sign"), get($second, "sign")]
          : absent),
      "marsSaturnParallelBandObserved": (truth($observesMarsSaturnParallel) ? true : absent),
      "marsSaturnNatalBalanceBasis": $marsSaturnNatalBalanceBasis,
      "mercuryNeptuneOffset": $mercuryNeptuneOffset,
      "mercuryBehindNeptune": (truth(($mercuryNeptuneOffset == absent))
          ? absent
          : relation($mercuryNeptuneOffset, "<", 0)),
      "mercuryNeptuneNatalSensitivityState": $mercuryNeptuneNatalSensitivityState,
      "natalNeptuneElevation": $neptuneElevation,
      "natalNeptuneClosestToMidheaven": maybeGet($neptuneElevation, "isClosest"),
      "natalNeptuneBeforeAngularCusp": both(
        $neptuneElevation,
        () => callFn(booleanFn, <dynamic>[get($neptuneElevation, "angularCuspApproach")]),
      ),
      "natalNeptuneSoleLuminaryContacts": (truth($checksNeptuneProminence)
          ? $natalNeptuneSoleLuminaryContacts
          : absent),
      "hasNatalNeptuneSoleLuminaryContact": (truth($checksNeptuneProminence)
          ? relation(get($natalNeptuneSoleLuminaryContacts, "length"), ">", 0)
          : absent),
      "natalNeptuneClosestComparableLuminaryContacts": (truth($checksNeptuneProminence)
          ? $natalNeptuneClosestComparableLuminaryContacts
          : absent),
      "hasNatalNeptuneClosestComparableLuminaryContact": (truth($checksNeptuneProminence)
          ? relation(get($natalNeptuneClosestComparableLuminaryContacts, "length"), ">", 0)
          : absent),
      "natalMercuryDomicileAngular": (truth(($mercuryNeptuneOffset == absent)) ? absent : $mercuryDomicileAngular),
      "natalMercuryAngularDominance": $natalMercuryAngularDominance,
      "natalMercuryDominantAngular": both(
        $mercuryAngularRank,
        () => callFn(booleanFn, <dynamic>[$natalMercuryAngularDominance]),
      ),
      "natalSextileTrineBodies": callFn($linkedBodies, <dynamic>[$supportive]),
      "natalSquareOppositionBodies": callFn($linkedBodies, <dynamic>[$hard]),
      "natalMajorAspectContacts": $contacts,
      "natalFavourableContacts": $natalFavourableContacts,
      "natalFavourableBodies": both(
        $natalFavourableContacts,
        () => callFn($linkedBodies, <dynamic>[$natalFavourableContacts]),
      ),
      "natalAbilityContacts": $natalAbilityContacts,
      "natalAbilityTypes": both(
        $natalAbilityContacts,
        () => <dynamic>[
          ...valuesOf(
            construct(setFn, <dynamic>[
              invoke($natalAbilityContacts, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return get($row, "ability");
                },
              ]),
            ]),
          ),
        ],
      ),
      "natalTargetAspectContacts": $natalTargetAspectContacts,
      "hasNatalTargetAspect": both(
        $natalTargetAspectContacts,
        () => relation(get($natalTargetAspectContacts, "length"), ">", 0),
      ),
      "hasSolarNeptuneExact": (truth($checksSolarNeptuneNatal)
          ? relation(get(get($b, "exactTimes"), "length"), ">", 0)
          : absent),
      "solarNeptuneNatalEvidenceState": (truth($checksSolarNeptuneNatal) ? $solarNeptuneNatalEvidenceState : absent),
      "natalAfflictionContacts": $natalAfflictionContacts,
      "natalAfflictedBodies": $natalAfflictedBodies,
      "natalMarsUranusAfflictionFocus": $natalMarsUranusAfflictionFocus,
      "pairRulershipProfile": get(v68_leo_rulership_leoRulershipPolicy, "profile"),
      "rulership": $rulership,
      "natalFirstRuledHouseNumbers": $natalFirstRuledHouseNumbers,
      "natalFirstRuledHouseCount": maybeGet($natalFirstRuledHouseNumbers, "length"),
      "natalPairRuledHouseNumbers": $natalPairRuledHouseNumbers,
      "dayChart": get($natalContext, "dayChart"),
      "houseStatus": get($natalContext, "houseStatus"),
      "parallelComparison": (truth((get($b, "aspectType") == "parallel"))
          ? get(v67_leo_source_context_leoSourcePolicy, "parallelComparison")
          : absent),
    };
    return absent;
  };
  dynamic $bands = invoke(
    invoke(get($progression, "intervals"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $b = arg(argv, 0);
        return both(
          (get($b, "aspectType") != "parallel"),
          () => either(
            maybeInvoke(get(v67_leo_source_context_targets, keyOf(get($b, "progressedBody"))), "includes", <dynamic>[
              get($b, "natalTargetId"),
            ]),
            () => both(
              both(
                both($includeProgressedPairs, () => (get($b, "aspectType") == "square")),
                () => (get($b, "progressedBody") == "Venus"),
              ),
              () => (get($b, "natalTargetId") == "Mercury"),
            ),
          ),
        );
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $b = arg(argv, 0);
        return <String, dynamic>{...fields($b), "natalTargetId": get($b, "natalTargetId")};
      },
    ],
  );
  dynamic $cache = construct(mapFn, <dynamic>[]);
  dynamic $decAt = (dynamic self, List argv) {
    dynamic $body = arg(argv, 0);
    dynamic $at = arg(argv, 1);
    dynamic $epoch = invoke(mathClass, "round", <dynamic>[
      callFn(v26_western_progressions_progressionEpoch, <dynamic>[$birthAt, $at]),
    ]);
    dynamic $key = plus(plus($body, ":"), $epoch);
    if (!truth(invoke($cache, "has", <dynamic>[$key]))) {
      invoke($cache, "set", <dynamic>[
        $key,
        get(callFn(v67_leo_source_context_readLeoEquatorial, <dynamic>[$body, $epoch]), "dec"),
      ]);
    }
    return invoke($cache, "get", <dynamic>[$key]);
    return absent;
  };
  dynamic $natalParallelBands = (dynamic self, List argv) {
    dynamic $search = arg(argv, 0);
    dynamic $body = arg(argv, 1);
    dynamic $partner = arg(argv, 2);
    dynamic $natalDec = get(
      invoke($natal, "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $n = arg(argv, 0);
          return (get($n, "body") == $partner);
        },
      ]),
      "declination",
    );
    return invoke(
      callFn(v67_leo_source_context_scanLeoParallel, <dynamic>[
        $search,
        (dynamic self, List argv) {
          dynamic $at = arg(argv, 0);
          return callFn($decAt, <dynamic>[$body, $at]);
        },
        $natalDec,
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $band = arg(argv, 0);
          dynamic $progressedDec = callFn($decAt, <dynamic>[$body, (plus(get($band, "start"), get($band, "end")) / 2)]);
          return <String, dynamic>{
            ...fields($band),
            "progressedBody": $body,
            "natalTargetId": $partner,
            "aspectType": "parallel",
            "allowedOrb": get(v67_leo_source_context_leoSourcePolicy, "parallelOrb"),
            "coordinate": "equatorial_declination_of_date",
            "progressedDeclination": $progressedDec,
            "natalDeclination": $natalDec,
            "separation": callFn(v67_leo_source_context_leoParallelDifference, <dynamic>[$progressedDec, $natalDec]),
            "sameHemisphere": (truth(($natalDec == 0))
                ? absent
                : (invoke(mathClass, "sign", <dynamic>[$progressedDec]) ==
                      invoke(mathClass, "sign", <dynamic>[$natalDec]))),
          };
          return absent;
        },
      ],
    );
    return absent;
  };
  for (final loop39 in valuesOf(invoke(objectClass, "entries", <dynamic>[v67_leo_source_context_targets]))) {
    final temp40 = valuesOf(loop39).toList();
    dynamic $body = arg(temp40, 0);
    dynamic $partners = arg(temp40, 1);
    {
      for (final loop41 in valuesOf($partners)) {
        dynamic $partner = loop41;
        {
          invoke($bands, "push", <dynamic>[
            ...valuesOf(callFn($natalParallelBands, <dynamic>[$window, $body, $partner])),
          ]);
        }
      }
    }
  }
  dynamic $byStart = (dynamic self, List argv) {
    dynamic $a = arg(argv, 0);
    dynamic $b = arg(argv, 1);
    return either(
      (get($a, "start") - get($b, "start")),
      () => invoke(get($a, "progressedBody"), "localeCompare", <dynamic>[get($b, "progressedBody")]),
    );
  };
  dynamic $intervals = invoke(
    invoke(
      invoke($bands, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $band = arg(argv, 0);
          dynamic $longitudeAt = (dynamic self, List argv) {
            dynamic $at = arg(argv, 0);
            return get(
              callFn(v67_leo_source_context_readLeoMovingPosition, <dynamic>[
                get($band, "progressedBody"),
                invoke(mathClass, "round", <dynamic>[
                  callFn(v26_western_progressions_progressionEpoch, <dynamic>[
                    $birthAt,
                    invoke(mathClass, "max", <dynamic>[$at, $birthAt]),
                  ]),
                ]),
              ]),
              "longitude",
            );
          };
          return (((truth((get($band, "progressedBody") == "Mars")) &&
                      truth((get($band, "natalTargetId") == "Neptune"))) &&
                  truth((get($band, "aspectType") == "conjunction")))
              ? callFn(v67_leo_source_context_splitLeoConjunctionAtSigns, <dynamic>[$band, $longitudeAt])
              : callFn(v67_leo_source_context_splitLeoRulershipDirectionAtSigns, <dynamic>[$band, $longitudeAt]));
          return absent;
        },
      ]),
      "sort",
      <dynamic>[$byStart],
    ),
    "map",
    <dynamic>[$enrich],
  );
  dynamic $progressedPairs = (truth($includeProgressedPairs)
      ? invoke(
          invoke(
            callFn(v67_leo_source_context_buildLeoProgressedPairs, <dynamic>[$window, $birthAt]),
            "sort",
            <dynamic>[$byStart],
          ),
          "map",
          <dynamic>[$enrich],
        )
      : <dynamic>[]);
  dynamic $venusNeptuneBands = (truth($includeProgressedPairs)
      ? invoke($intervals, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $band = arg(argv, 0);
            return both(
              both((get($band, "progressedBody") == "Venus"), () => (get($band, "natalTargetId") == "Neptune")),
              () => either((get($band, "aspectType") == "sextile"), () => (get($band, "aspectType") == "trine")),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $venusJupiterBands = (truth($includeProgressedPairs)
      ? invoke($intervals, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $band = arg(argv, 0);
            return both(
              both((get($band, "progressedBody") == "Venus"), () => (get($band, "natalTargetId") == "Jupiter")),
              () => (get($band, "aspectType") == "conjunction"),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $concurrentReviewBands = <dynamic>[...valuesOf($venusNeptuneBands), ...valuesOf($venusJupiterBands)];
  dynamic $slowContraryPairs = (truth(get($concurrentReviewBands, "length"))
      ? callFn(v67_leo_source_context_buildLeoProgressedPairs, <dynamic>[
          <String, dynamic>{
            "start": invoke(mathClass, "min", <dynamic>[
              ...valuesOf(
                invoke($concurrentReviewBands, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $band = arg(argv, 0);
                    return get($band, "start");
                  },
                ]),
              ),
            ]),
            "end": invoke(mathClass, "max", <dynamic>[
              ...valuesOf(
                invoke($concurrentReviewBands, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $band = arg(argv, 0);
                    return get($band, "end");
                  },
                ]),
              ),
            ]),
          },
          $birthAt,
          v67_leo_source_context_slowPlanetPairs,
        ])
      : absent);
  dynamic $scanAdditionalNatalContraryPairs = (dynamic self, List argv) {
    dynamic $observations = arg(argv, 0);
    dynamic $otherBodies = arg(argv, 1);
    if (!truth(get($observations, "length"))) {
      return absent;
    }
    dynamic $start = invoke(mathClass, "min", <dynamic>[
      ...valuesOf(
        invoke($observations, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $band = arg(argv, 0);
            return get($band, "start");
          },
        ]),
      ),
    ]);
    dynamic $end = invoke(mathClass, "max", <dynamic>[
      ...valuesOf(
        invoke($observations, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $band = arg(argv, 0);
            return get($band, "end");
          },
        ]),
      ),
    ]);
    dynamic $isAdditionalPair = (dynamic self, List argv) {
      dynamic $moving = arg(argv, 0);
      dynamic $fixed = arg(argv, 1);
      return both(
        both(
          both(($moving != $fixed), () => invoke($otherBodies, "includes", <dynamic>[$moving])),
          () => invoke($otherBodies, "includes", <dynamic>[$fixed]),
        ),
        () => (!truth(maybeInvoke(get(v67_leo_source_context_targets, keyOf($moving)), "includes", <dynamic>[$fixed]))),
      );
    };
    dynamic $longitude = invoke(get($progression, "intervals"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $band = arg(argv, 0);
        return both(
          both(
            both(
              both((get($band, "aspectType") != "parallel"), () => relation(get($band, "start"), "<", $end)),
              () => relation($start, "<", get($band, "end")),
            ),
            () =>
                (!((truth((get($band, "progressedBody") == "Venus")) &&
                        truth((get($band, "natalTargetId") == "Mercury"))) &&
                    truth((get($band, "aspectType") == "square")))),
          ),
          () => callFn($isAdditionalPair, <dynamic>[get($band, "progressedBody"), get($band, "natalTargetId")]),
        );
      },
    ]);
    dynamic $parallels = invoke($otherBodies, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $moving = arg(argv, 0);
        return invoke(
          invoke($otherBodies, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $fixed = arg(argv, 0);
              return callFn($isAdditionalPair, <dynamic>[$moving, $fixed]);
            },
          ]),
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $fixed = arg(argv, 0);
              return callFn($natalParallelBands, <dynamic>[
                <String, dynamic>{"start": $start, "end": $end},
                $moving,
                $fixed,
              ]);
            },
          ],
        );
      },
    ]);
    return invoke(
      <dynamic>[...valuesOf($longitude), ...valuesOf($parallels)],
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $band = arg(argv, 0);
          return <String, dynamic>{...fields($band), "targetKind": "natal"};
        },
      ],
    );
    return absent;
  };
  dynamic $additionalNatalContraryPairs = <String, dynamic>{
    "sextile": callFn($scanAdditionalNatalContraryPairs, <dynamic>[
      invoke($venusNeptuneBands, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $band = arg(argv, 0);
          return (get($band, "aspectType") == "sextile");
        },
      ]),
      v67_leo_source_context_leoNatalBodies,
    ]),
    "trine": callFn($scanAdditionalNatalContraryPairs, <dynamic>[
      invoke($venusNeptuneBands, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $band = arg(argv, 0);
          return (get($band, "aspectType") == "trine");
        },
      ]),
      <dynamic>[...valuesOf(v67_leo_source_context_leoVenusNeptuneOtherBodies)],
    ]),
    "venusJupiter": callFn($scanAdditionalNatalContraryPairs, <dynamic>[
      $venusJupiterBands,
      v67_leo_source_context_leoNatalBodies,
    ]),
  };
  dynamic $natalBridgeBands = (truth($includeProgressedPairs)
      ? <dynamic>[
          ...valuesOf(
            invoke(get($progression, "intervals"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $band = arg(argv, 0);
                return both(
                  both(
                    (get($band, "coordinate") == "ecliptic_longitude"),
                    () => invoke(v67_leo_source_context_lunarBridgeNatalTargets, "includes", <dynamic>[
                      get($band, "natalTargetId"),
                    ]),
                  ),
                  () => invoke(v67_leo_source_context_leoNatalBodies, "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $body = arg(argv, 0);
                      return ($body == get($band, "progressedBody"));
                    },
                  ]),
                );
              },
            ]),
          ),
          ...valuesOf(
            invoke(v67_leo_source_context_lunarBridgeNatalTargets, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $body = arg(argv, 0);
                dynamic $natalLongitude = get(
                  invoke($natal, "find", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get($row, "body") == $body);
                    },
                  ]),
                  "longitude",
                );
                dynamic $longitudes = construct(mapFn, <dynamic>[]);
                dynamic $longitudeAt = (dynamic self, List argv) {
                  dynamic $at = arg(argv, 0);
                  dynamic $ephemerisAt = invoke(mathClass, "round", <dynamic>[
                    callFn(v26_western_progressions_progressionEpoch, <dynamic>[$birthAt, $at]),
                  ]);
                  if (!truth(invoke($longitudes, "has", <dynamic>[$ephemerisAt]))) {
                    invoke($longitudes, "set", <dynamic>[
                      $ephemerisAt,
                      get(
                        callFn(v67_leo_source_context_readLeoMovingPosition, <dynamic>[$body, $ephemerisAt]),
                        "longitude",
                      ),
                    ]);
                  }
                  return invoke($longitudes, "get", <dynamic>[$ephemerisAt]);
                  return absent;
                };
                return invoke(
                  callFn(v26_western_progressions_scanProgressionLongitudePair, <dynamic>[
                    $window,
                    $longitudeAt,
                    $natalLongitude,
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $band = arg(argv, 0);
                      return <String, dynamic>{...fields($band), "progressedBody": $body, "natalTargetId": $body};
                    },
                  ],
                );
                return absent;
              },
            ]),
          ),
        ]
      : <dynamic>[]);
  dynamic $needsSolarDignities = both(
    $includeProgressedPairs,
    () => invoke(
      <dynamic>[...valuesOf($intervals), ...valuesOf($progressedPairs)],
      "some",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $band = arg(argv, 0);
          return both(
            both((get($band, "progressedBody") == "Moon"), () => (get($band, "natalTargetId") == "Sun")),
            () => (get($band, "aspectType") == "parallel"),
          );
        },
      ],
    ),
  );
  dynamic $progressedSolarDignities = (truth($needsSolarDignities)
      ? callFn(v67_leo_source_context_scanLeoSolarDignities, <dynamic>[
          $window,
          (dynamic self, List argv) {
            dynamic $at = arg(argv, 0);
            return get(
              callFn(v3_astronomy_SunPosition, <dynamic>[
                construct(dateFn, <dynamic>[
                  invoke(mathClass, "round", <dynamic>[
                    callFn(v26_western_progressions_progressionEpoch, <dynamic>[$birthAt, $at]),
                  ]),
                ]),
              ]),
              "elon",
            );
          },
        ])
      : <dynamic>[]);
  return <String, dynamic>{
    "status": "ready",
    "policy": v67_leo_source_context_leoSourcePolicy,
    "birthAt": $birthAt,
    "natalContext": $natalContext,
    "natalFinancialContext": $natalFinancialContext,
    "natalSolarContacts": $natalSolarContacts,
    "natalSolarDignity": callFn(v67_leo_source_context_leoSolarDignity, <dynamic>[get($sun, "sign")]),
    "natalJupiterAfflictionContacts": $natalJupiterAfflictionContacts,
    "natalNeptuneCreativeTestimonies": $natalNeptuneCreativeTestimonies,
    "natalNeptuneDevotionalContacts": $devotionalContacts,
    "natalAspectProfile": get(v69_leo_natal_aspects_leoNatalAspectPolicy, "profile"),
    "natalSunNeptuneCreativeContacts": $natalSunNeptuneCreativeContacts,
    "solarNeptuneNatalEvidence": $solarNeptuneNatalEvidence,
    "natalMercuryVenusArtisticContacts": $natalMercuryVenusArtisticContacts,
    "progressedSolarDignities": $progressedSolarDignities,
    "intervals": $intervals,
    "progressedPairs": $progressedPairs,
    "slowContraryPairs": $slowContraryPairs,
    "additionalNatalContraryPairs": $additionalNatalContraryPairs,
    "natalBridgeBands": $natalBridgeBands,
    "lunarContacts": callFn(v67_leo_source_context_linkLeoLunarContacts, <dynamic>[
      <dynamic>[...valuesOf($intervals), ...valuesOf($progressedPairs)],
    ]),
  };
  return absent;
}
