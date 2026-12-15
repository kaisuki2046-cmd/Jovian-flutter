// GENERATED from src/features/fortune/control/lilly-returns.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v86_lilly_returns_rad = (get(mathClass, "PI") / 180);
dynamic v86_lilly_returns_day = 86400000;
dynamic v86_lilly_returns_lillyCuspVirtueDegrees = 5;
dynamic v86_lilly_returns_pairs = <dynamic>[
  <String, dynamic>{"pair": "saturn-self", "returning": "Saturn", "target": "Saturn"},
  <String, dynamic>{"pair": "jupiter-mercury", "returning": "Jupiter", "target": "Mercury"},
  <String, dynamic>{"pair": "venus-mercury", "returning": "Venus", "target": "Mercury"},
  <String, dynamic>{"pair": "moon-self", "returning": "Moon", "target": "Moon"},
];
dynamic v86_lilly_returns_lillyReturnPolicy = <String, dynamic>{
  "profile": "lilly-return-source-pairs-v3-radical-place",
  "essential": v87_lilly_essential_lillyEssentialPolicy,
  "accidental": v88_lilly_accidental_lillyAccidentalPolicy,
  "pairPolicy": "same-natal-snapshot-same-actual-solar-return-epoch",
  "coincidence": "same-sign-or-printed-orb-candidate-cross-chart-threshold-unresolved",
  "returnLocation": "explicit-unique-return-location-no-birth-location-default",
  "localFrame": "lilly-revolution-local-regiomontanus-v1",
  "midheavenApproachDegrees": v86_lilly_returns_lillyCuspVirtueDegrees,
  "epochCheck": "source-sun-return-root-tolerance-is-not-a-conjunction-orb",
  "exactEpochBasis": "natal-sun-ephemeris",
  "horizonContrast": "lilly-book-three-p737-radical-below-revolution-above",
  "returnSignification": "lilly-book-three-p737-radical-lord-return-house-v1",
  "revolutionFortune": "lilly-book-three-p736-radical-luminaries-return-fortune-v1",
  "ascendantDomicile": "lilly-book-three-p736-same-rising-minute-domicile-v1",
  "hardRisingAspect": "lilly-book-three-p736-737-rising-square-opposition-v1",
};
dynamic v86_lilly_returns_lillySeventhReturnPolicy = <String, dynamic>{
  "profile": "lilly-revolution-rising-and-radical-seventh-v1",
  "zodiac": "tropical",
  "houseSystem": "regiomontanus",
  "location": "explicit-for-the-unique-return-in-the-display-year",
  "boundary": "same-sign-within-return-root-tolerance-no-aspect-orb",
};
dynamic v86_lilly_returns_uniqueReturnInWindow(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $returns = arg(argv, 1);
  dynamic $events = invoke($returns, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $item = arg(argv, 0);
      return both(
        relation(get($window, "start"), "<=", get($item, "returnAt")),
        () => relation(get($item, "returnAt"), "<", get($window, "end")),
      );
    },
  ]);
  return (truth((get($events, "length") == 1)) ? get($events, keyOf(0)) : absent);
  return absent;
}

dynamic v86_lilly_returns_containsSolarReturnRoot(dynamic self, List argv) {
  dynamic $returnAt = arg(argv, 0);
  dynamic $natalSunLongitude = arg(argv, 1);
  dynamic $tolerance = get(v24_solar_transits_westernSearchPolicy, "aspectToleranceMs");
  dynamic $offset = (dynamic self, List argv) {
    dynamic $instant = arg(argv, 0);
    return (remainder(
          plus((callFn(v24_solar_transits_readTransitLongitude, <dynamic>["Sun", $instant]) - $natalSunLongitude), 540),
          360,
        ) -
        180);
  };
  dynamic $longitudeToleranceDegrees = 1e-9;
  return both(
    relation(callFn($offset, <dynamic>[($returnAt - $tolerance)]), "<=", $longitudeToleranceDegrees),
    () => relation(callFn($offset, <dynamic>[plus($returnAt, $tolerance)]), ">=", (-$longitudeToleranceDegrees)),
  );
  return absent;
}

dynamic v86_lilly_returns_buildLillySolarReturnPositions(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $chart = arg(argv, 1);
  dynamic $western = maybeGet($chart, "western");
  dynamic $birth = callFn(v26_western_progressions_readProgressionBirth, <dynamic>[$chart]);
  if ((!truth($western) || truth((get($birth, "status") != "ready")))) {
    return callFn(v24_solar_transits_buildSolarReturnPositions, <dynamic>[$window, $western]);
  }
  dynamic $longitude = callFn(v24_solar_transits_readTransitLongitude, <dynamic>["Sun", get($birth, "birthAt")]);
  final temp1 = valuesOf(get($western, "rawResult")).toList();
  dynamic $natal = arg(temp1, 0);
  dynamic $positions = invoke(get($natal, "positions"), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (truth((get($row, "planet") == "Sun"))
          ? <String, dynamic>{...fields($row), "longitude": $longitude}
          : $row);
    },
  ]);
  return callFn(v24_solar_transits_buildSolarReturnPositions, <dynamic>[
    $window,
    <String, dynamic>{
      ...fields($western),
      "rawResult": <dynamic>[
        <String, dynamic>{...fields($natal), "positions": $positions},
      ],
    },
  ]);
  return absent;
}

dynamic v86_lilly_returns_lillyReturnLocationTarget(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $chart = arg(argv, 1);
  dynamic $natal = callFn(v36_western_houses_readWesternHouseFrame, <dynamic>[$chart]);
  if (truth((get($natal, "status") != "ready"))) {
    return absent;
  }
  dynamic $returnAt = maybeGet(
    callFn(v86_lilly_returns_uniqueReturnInWindow, <dynamic>[
      $window,
      callFn(v86_lilly_returns_buildLillySolarReturnPositions, <dynamic>[$window, $chart]),
    ]),
    "returnAt",
  );
  return ((truth(($returnAt != absent)) && truth(relation($returnAt, ">", plus(get($natal, "birthAt"), 60000))))
      ? $returnAt
      : absent);
  return absent;
}

dynamic v86_lilly_returns_readFortuneReturnLocation(dynamic self, List argv) {
  dynamic $returnAt = arg(argv, 0);
  dynamic $latitudeText = arg(argv, 1);
  dynamic $longitudeText = arg(argv, 2);
  dynamic $decimal = RegExp("^[+-]?(?:\\d+(?:\\.\\d*)?|\\.\\d+)\$", caseSensitive: true, unicode: true);
  if ((!truth(invoke($decimal, "test", <dynamic>[invoke($latitudeText, "trim", <dynamic>[])])) ||
      !truth(invoke($decimal, "test", <dynamic>[invoke($longitudeText, "trim", <dynamic>[])])))) {
    return absent;
  }
  dynamic $location = <String, dynamic>{
    "returnAt": $returnAt,
    "latitude": callFn(numberFn, <dynamic>[$latitudeText]),
    "longitude": callFn(numberFn, <dynamic>[$longitudeText]),
  };
  return (truth(callFn(v86_lilly_returns_validReturnLocation, <dynamic>[$location])) ? $location : absent);
  return absent;
}

dynamic v86_lilly_returns_validReturnLocation(dynamic self, List argv) {
  dynamic $location = arg(argv, 0);
  return both(
    both(
      both(
        both(
          invoke(numberFn, "isSafeInteger", <dynamic>[get($location, "returnAt")]),
          () => invoke(numberFn, "isFinite", <dynamic>[get($location, "latitude")]),
        ),
        () => relation(invoke(mathClass, "abs", <dynamic>[get($location, "latitude")]), "<", 90),
      ),
      () => invoke(numberFn, "isFinite", <dynamic>[get($location, "longitude")]),
    ),
    () => relation(invoke(mathClass, "abs", <dynamic>[get($location, "longitude")]), "<=", 180),
  );
  return absent;
}

dynamic v86_lilly_returns_planetAltitude(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $at = arg(argv, 1);
  dynamic $armc = arg(argv, 2);
  dynamic $latitude = arg(argv, 3);
  dynamic $time = construct(dateFn, <dynamic>[$at]);
  final temp2 = callFn(v3_astronomy_EquatorFromVector, <dynamic>[
    callFn(v3_astronomy_RotateVector, <dynamic>[
      callFn(v3_astronomy_Rotation_EQJ_EQD, <dynamic>[$time]),
      callFn(v3_astronomy_GeoVector, <dynamic>[get(v3_astronomy_Body, keyOf($body)), $time, true]),
    ]),
  ]);
  dynamic $ra = get(temp2, "ra");
  dynamic $dec = get(temp2, "dec");
  dynamic $sine = plus(
    (orbitSin(($latitude * v86_lilly_returns_rad)) * orbitSin(($dec * v86_lilly_returns_rad))),
    ((orbitCos(($latitude * v86_lilly_returns_rad)) * orbitCos(($dec * v86_lilly_returns_rad))) *
        orbitCos((($armc - ($ra * 15)) * v86_lilly_returns_rad))),
  );
  return (math.asin(
        invoke(mathClass, "max", <dynamic>[
          (-1),
          invoke(mathClass, "min", <dynamic>[1, $sine]),
        ]),
      ) /
      v86_lilly_returns_rad);
  return absent;
}

dynamic v86_lilly_returns_toSect = (dynamic self, List argv) {
  dynamic $altitude = arg(argv, 0);
  return (truth(relation(invoke(mathClass, "abs", <dynamic>[$altitude]), "<", 1e-8))
      ? absent
      : (truth(relation($altitude, ">", 0)) ? "day" : "night"));
};
dynamic v86_lilly_returns_lillyPlanetHorizon(dynamic self, List argv) {
  dynamic $samples = arg(argv, 0);
  dynamic $latitude = arg(argv, 1);
  return invoke(get(v87_lilly_essential_lillyEssentialPolicy, "planets"), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $body = arg(argv, 0);
      dynamic $sides = invoke($samples, "map", <dynamic>[
        (dynamic self, List argv) {
          final temp3 = arg(argv, 0);
          dynamic $instant = get(temp3, "instant");
          dynamic $armc = get(temp3, "armc");
          return callFn(v86_lilly_returns_toSect, <dynamic>[
            callFn(v86_lilly_returns_planetAltitude, <dynamic>[$body, $instant, $armc, $latitude]),
          ]);
        },
      ]);
      final temp4 = valuesOf($sides).toList();
      dynamic $first = arg(temp4, 0);
      dynamic $side =
          ((truth($first) &&
              truth(
                invoke($sides, "every", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $current = arg(argv, 0);
                    return ($current == $first);
                  },
                ]),
              ))
          ? (truth(($first == "day")) ? "above" : "below")
          : absent);
      return <String, dynamic>{"body": $body, "side": $side};
      return absent;
    },
  ]);
  return absent;
}

dynamic v86_lilly_returns_lillyScoringHouse(dynamic self, List argv) {
  dynamic $longitude = arg(argv, 0);
  dynamic $cusps = arg(argv, 1);
  dynamic $fromHouse = callFn(v36_western_houses_zodiacalHouse, <dynamic>[$longitude, $cusps]);
  dynamic $cuspHouse = plus(remainder($fromHouse, 12), 1);
  dynamic $distance = remainder(plus((get($cusps, keyOf(($cuspHouse - 1))) - $longitude), 360), 360);
  dynamic $distanceFromCurrent = remainder(plus(($longitude - get($cusps, keyOf(($fromHouse - 1)))), 360), 360);
  if ((truth(relation($distance, ">", v86_lilly_returns_lillyCuspVirtueDegrees)) ||
      truth(
        relation(
          plus($distanceFromCurrent, get(v36_western_houses_westernHousePolicy, "angleResidualTolerance")),
          "<",
          $distance,
        ),
      ))) {
    return <String, dynamic>{"house": $fromHouse};
  }
  if (truth(
    relation(
      plus($distance, get(v36_western_houses_westernHousePolicy, "angleResidualTolerance")),
      "<",
      $distanceFromCurrent,
    ),
  )) {
    return <String, dynamic>{
      "house": $cuspHouse,
      "approach": <String, dynamic>{"fromHouse": $fromHouse, "cuspHouse": $cuspHouse, "distance": $distance},
    };
  }
  return absent;
}

dynamic v86_lilly_returns_lillyRevolutionFortune(dynamic self, List argv) {
  dynamic $natalSun = arg(argv, 0);
  dynamic $natalMoon = arg(argv, 1);
  dynamic $returnAscendant = arg(argv, 2);
  return remainder(plus((plus($returnAscendant, $natalMoon) - $natalSun), 360), 360);
  return absent;
}

dynamic v86_lilly_returns_buildLillyLocatedReturn(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $chart = arg(argv, 1);
  dynamic $returns = arg(argv, 2);
  dynamic $location = arg(argv, 3);
  if ((!truth($location) || !truth(callFn(v86_lilly_returns_validReturnLocation, <dynamic>[$location])))) {
    return absent;
  }
  dynamic $item = callFn(v86_lilly_returns_uniqueReturnInWindow, <dynamic>[$window, $returns]);
  if ((((((!truth($item) || truth((get($item, "returnAt") != get($location, "returnAt")))) ||
                  !truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($item, "returnEnd")]))) ||
              truth((get($item, "start") != get($item, "returnAt")))) ||
          truth(
            (get($item, "end") != invoke(mathClass, "min", <dynamic>[get($window, "end"), get($item, "returnEnd")])),
          )) ||
      !truth(relation(get($item, "start"), "<", get($item, "end"))))) {
    return absent;
  }
  dynamic $natal = callFn(v36_western_houses_readWesternHouseFrame, <dynamic>[$chart]);
  if ((truth((get($natal, "status") != "ready")) ||
      truth(relation(get($item, "returnAt"), "<=", plus(get($natal, "birthAt"), 60000))))) {
    return absent;
  }
  dynamic $natalSunLongitude = callFn(v24_solar_transits_readTransitLongitude, <dynamic>[
    "Sun",
    get($natal, "birthAt"),
  ]);
  dynamic $rootTolerance = get(v24_solar_transits_westernSearchPolicy, "aspectToleranceMs");
  if ((truth(($natalSunLongitude != get($item, "natalSunLongitude"))) ||
      !truth(
        callFn(v86_lilly_returns_containsSolarReturnRoot, <dynamic>[
          get($item, "returnAt"),
          get($item, "natalSunLongitude"),
        ]),
      ))) {
    return absent;
  }
  dynamic $natalHouses = callFn(v36_western_houses_calculateHouseCusps, <dynamic>[
    get($natal, "armc"),
    get($natal, "latitude"),
    get($natal, "obliquity"),
    "regiomontanus",
  ]);
  if (truth((get($natalHouses, "status") != "ready"))) {
    return absent;
  }
  dynamic $natalSeventhLongitude = get(get($natalHouses, "cusps"), keyOf(6));
  dynamic $samples = invoke(
    <dynamic>[
      get($item, "returnAt"),
      (get($item, "returnAt") - $rootTolerance),
      plus(get($item, "returnAt"), $rootTolerance),
    ],
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $instant = arg(argv, 0);
        dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[
          construct(dateFn, <dynamic>[$instant]),
        ]);
        dynamic $armc = plus((callFn(v3_astronomy_SiderealTime, <dynamic>[$time]) * 15), get($location, "longitude"));
        dynamic $houses = callFn(v36_western_houses_calculateHouseCusps, <dynamic>[
          $armc,
          get($location, "latitude"),
          get(callFn(v3_astronomy_e_tilt, <dynamic>[$time]), "tobl"),
          "regiomontanus",
        ]);
        return (truth((get($houses, "status") == "ready"))
            ? <dynamic>[
                <String, dynamic>{"instant": $instant, "armc": $armc, "cusps": get($houses, "cusps")},
              ]
            : <dynamic>[]);
        return absent;
      },
    ],
  );
  if (truth((get($samples, "length") != 3))) {
    return absent;
  }
  final temp5 = valuesOf($samples).toList();
  dynamic $central = arg(temp5, 0);
  dynamic $returnAscendant = get(get($central, "cusps"), keyOf(0));
  dynamic $natalMoonLongitude = callFn(v24_solar_transits_readTransitLongitude, <dynamic>[
    "Moon",
    get($natal, "birthAt"),
  ]);
  dynamic $fortuneHouses = invoke($samples, "map", <dynamic>[
    (dynamic self, List argv) {
      final temp6 = arg(argv, 0);
      dynamic $cusps = get(temp6, "cusps");
      return callFn(v36_western_houses_zodiacalHouse, <dynamic>[
        callFn(v86_lilly_returns_lillyRevolutionFortune, <dynamic>[
          $natalSunLongitude,
          $natalMoonLongitude,
          get($cusps, keyOf(0)),
        ]),
        $cusps,
      ]);
    },
  ]);
  final temp7 = valuesOf($fortuneHouses).toList();
  dynamic $centralFortuneHouse = arg(temp7, 0);
  dynamic $returnFortune =
      (truth(
        invoke($fortuneHouses, "every", <dynamic>[
          (dynamic self, List argv) {
            dynamic $house = arg(argv, 0);
            return ($house == $centralFortuneHouse);
          },
        ]),
      )
      ? <String, dynamic>{
          "profile": get(v86_lilly_returns_lillyReturnPolicy, "revolutionFortune"),
          "house": $centralFortuneHouse,
        }
      : absent);
  dynamic $zodiacSign = (dynamic self, List argv) {
    dynamic $longitude = arg(argv, 0);
    return invoke(mathClass, "floor", <dynamic>[($longitude / 30)]);
  };
  dynamic $returnSign = callFn($zodiacSign, <dynamic>[$returnAscendant]);
  dynamic $ascendingSamples = invoke($samples, "map", <dynamic>[
    (dynamic self, List argv) {
      final temp8 = arg(argv, 0);
      dynamic $cusps = get(temp8, "cusps");
      return get($cusps, keyOf(0));
    },
  ]);
  dynamic $returnSignStable = invoke($ascendingSamples, "every", <dynamic>[
    (dynamic self, List argv) {
      dynamic $longitude = arg(argv, 0);
      return (callFn($zodiacSign, <dynamic>[$longitude]) == $returnSign);
    },
  ]);
  dynamic $natalCuspSign = (dynamic self, List argv) {
    dynamic $longitude = arg(argv, 0);
    return (truth(
          relation(
            invoke(mathClass, "abs", <dynamic>[
              ($longitude - (invoke(mathClass, "round", <dynamic>[($longitude / 30)]) * 30)),
            ]),
            ">",
            get(v36_western_houses_westernHousePolicy, "angleResidualTolerance"),
          ),
        )
        ? callFn($zodiacSign, <dynamic>[$longitude])
        : absent);
  };
  dynamic $comparedNatalCusps = invoke(
    <dynamic>[6, 12],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $house = arg(argv, 0);
        return <String, dynamic>{
          "house": $house,
          "sign": callFn($natalCuspSign, <dynamic>[get(get($natalHouses, "cusps"), keyOf(($house - 1)))]),
        };
      },
    ],
  );
  dynamic $returnRisingSignMatchesNatalCuspHouse =
      ((truth($returnSignStable) &&
          truth(
            invoke($comparedNatalCusps, "every", <dynamic>[
              (dynamic self, List argv) {
                final temp9 = arg(argv, 0);
                dynamic $sign = get(temp9, "sign");
                return ($sign != absent);
              },
            ]),
          ))
      ? fallback(
          maybeGet(
            invoke($comparedNatalCusps, "find", <dynamic>[
              (dynamic self, List argv) {
                final temp10 = arg(argv, 0);
                dynamic $sign = get(temp10, "sign");
                return ($sign == $returnSign);
              },
            ]),
            "house",
          ),
          () => "different-sign",
        )
      : absent);
  dynamic $natalAscendant = get(get($natalHouses, "cusps"), keyOf(0));
  dynamic $matchesRisingMinute = (dynamic self, List argv) {
    dynamic $target = arg(argv, 0);
    return both(
      invoke($ascendingSamples, "every", <dynamic>[
        (dynamic self, List argv) {
          dynamic $longitude = arg(argv, 0);
          return (callFn($zodiacSign, <dynamic>[$longitude]) == callFn($zodiacSign, <dynamic>[$target]));
        },
      ]),
      () =>
          (callFn(v86_lilly_returns_lillyRadicalPlaceMinute, <dynamic>[$target, $ascendingSamples]) ==
          "same_printed_minute"),
    );
  };
  dynamic $commonRisingRuler = (truth(callFn($matchesRisingMinute, <dynamic>[$natalAscendant]))
      ? get(callFn(v87_lilly_essential_lillyEssentialDignities, <dynamic>["Sun", $returnAscendant]), "signLord")
      : absent);
  dynamic $hardAngle = invoke(
    <dynamic>[90, 180, 270],
    "find",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $angle = arg(argv, 0);
        return callFn($matchesRisingMinute, <dynamic>[remainder(plus($natalAscendant, $angle), 360)]);
      },
    ],
  );
  dynamic $returnAscendantHardAspect = (truth(($hardAngle == absent))
      ? absent
      : (truth(($hardAngle == 180)) ? "opposition" : "square"));
  dynamic $natalHousesAtReturnAscendant = (truth(($hardAngle == absent))
      ? <dynamic>[]
      : invoke($ascendingSamples, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $longitude = arg(argv, 0);
            return callFn(v36_western_houses_zodiacalHouse, <dynamic>[$longitude, get($natalHouses, "cusps")]);
          },
        ]));
  final temp11 = valuesOf($natalHousesAtReturnAscendant).toList();
  dynamic $natalHouseAtReturnAscendant = arg(temp11, 0);
  dynamic $returnAscendantNatalHouse =
      (truth(
        invoke($natalHousesAtReturnAscendant, "every", <dynamic>[
          (dynamic self, List argv) {
            dynamic $house = arg(argv, 0);
            return ($house == $natalHouseAtReturnAscendant);
          },
        ]),
      )
      ? $natalHouseAtReturnAscendant
      : absent);
  dynamic $houseByPlanet = construct(mapFn, <dynamic>[
    invoke(get(v87_lilly_essential_lillyEssentialPolicy, "planets"), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $body = arg(argv, 0);
        dynamic $houses = invoke($samples, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $sample = arg(argv, 0);
            return callFn(v36_western_houses_zodiacalHouse, <dynamic>[
              callFn(v24_solar_transits_readTransitLongitude, <dynamic>[$body, get($sample, "instant")]),
              get($sample, "cusps"),
            ]);
          },
        ]);
        return <dynamic>[
          $body,
          (truth(
                invoke($houses, "every", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $house = arg(argv, 0);
                    return ($house == get($houses, keyOf(0)));
                  },
                ]),
              )
              ? get($houses, keyOf(0))
              : absent),
        ];
        return absent;
      },
    ]),
  ]);
  dynamic $scoringSamples = (dynamic self, List argv) {
    dynamic $body = arg(argv, 0);
    return invoke($samples, "map", <dynamic>[
      (dynamic self, List argv) {
        final temp12 = arg(argv, 0);
        dynamic $instant = get(temp12, "instant");
        dynamic $cusps = get(temp12, "cusps");
        return callFn(v86_lilly_returns_lillyScoringHouse, <dynamic>[
          callFn(v24_solar_transits_readTransitLongitude, <dynamic>[$body, $instant]),
          $cusps,
        ]);
      },
    ]);
  };
  dynamic $venusScoring = callFn($scoringSamples, <dynamic>["Venus"]);
  dynamic $saturnScoring = callFn($scoringSamples, <dynamic>["Saturn"]);
  dynamic $retainsActualHouse = (dynamic self, List argv) {
    dynamic $body = arg(argv, 0);
    dynamic $scores = arg(argv, 1);
    dynamic $actual = invoke($houseByPlanet, "get", <dynamic>[$body]);
    return both(
      ($actual != absent),
      () => invoke($scores, "every", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (maybeGet($row, "house") == $actual);
        },
      ]),
    );
    return absent;
  };
  dynamic $venusRetainsActualHouse = callFn($retainsActualHouse, <dynamic>["Venus", $venusScoring]);
  dynamic $saturnRetainsActualHouse = callFn($retainsActualHouse, <dynamic>["Saturn", $saturnScoring]);
  dynamic $stableCuspApproach = (dynamic self, List argv) {
    dynamic $scores = arg(argv, 0);
    dynamic $approaches = invoke($scores, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return fallback(maybeGet($row, "approach"), () => <dynamic>[]);
      },
    ]);
    final temp13 = valuesOf($approaches).toList();
    dynamic $central = arg(temp13, 0);
    return (((truth($central) && truth((get($approaches, "length") == get($samples, "length")))) &&
            truth(
              invoke($approaches, "every", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both(
                    (get($row, "fromHouse") == get($central, "fromHouse")),
                    () => (get($row, "cuspHouse") == get($central, "cuspHouse")),
                  );
                },
              ]),
            ))
        ? <String, dynamic>{
            ...fields($central),
            "distanceRange": <dynamic>[
              invoke(mathClass, "min", <dynamic>[
                ...valuesOf(
                  invoke($approaches, "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return get($row, "distance");
                    },
                  ]),
                ),
              ]),
              invoke(mathClass, "max", <dynamic>[
                ...valuesOf(
                  invoke($approaches, "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return get($row, "distance");
                    },
                  ]),
                ),
              ]),
            ],
          }
        : absent);
    return absent;
  };
  dynamic $venusCuspVirtue = callFn($stableCuspApproach, <dynamic>[$venusScoring]);
  dynamic $saturnCuspVirtue = callFn($stableCuspApproach, <dynamic>[$saturnScoring]);
  dynamic $planetHorizon = callFn(v86_lilly_returns_lillyPlanetHorizon, <dynamic>[
    $samples,
    get($location, "latitude"),
  ]);
  dynamic $sunHorizon = maybeGet(
    invoke($planetHorizon, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "body") == "Sun");
      },
    ]),
    "side",
  );
  dynamic $sect = (truth(($sunHorizon == "above")) ? "day" : (truth(($sunHorizon == "below")) ? "night" : absent));
  dynamic $saturnApproachSamples = invoke($samples, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $sample = arg(argv, 0);
      dynamic $index = arg(argv, 1);
      dynamic $longitude = callFn(v24_solar_transits_readTransitLongitude, <dynamic>[
        "Saturn",
        get($sample, "instant"),
      ]);
      dynamic $distance = (remainder(plus((get(get($sample, "cusps"), keyOf(9)) - $longitude), 540), 360) - 180);
      return <String, dynamic>{
        "distance": $distance,
        "within": (maybeGet(maybeGet(get($saturnScoring, keyOf($index)), "approach"), "cuspHouse") == 10),
      };
      return absent;
    },
  ]);
  dynamic $saturnMidheavenApproachStatus =
      (truth(
        invoke($saturnApproachSamples, "every", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get($row, "within");
          },
        ]),
      )
      ? "within-five-before"
      : (truth(
              invoke($saturnApproachSamples, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return get($row, "within");
                },
              ]),
            )
            ? "boundary"
            : "outside-five-before"));
  dynamic $saturnDistances = invoke($saturnApproachSamples, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return get($row, "distance");
    },
  ]);
  dynamic $saturnMidheavenDistanceRange = <dynamic>[
    invoke(mathClass, "min", <dynamic>[...valuesOf($saturnDistances)]),
    invoke(mathClass, "max", <dynamic>[...valuesOf($saturnDistances)]),
  ];
  dynamic $seventhReady = both(
    (callFn($natalCuspSign, <dynamic>[$natalSeventhLongitude]) != absent),
    () => $returnSignStable,
  );
  dynamic $epoch = <String, dynamic>{
    "start": get($item, "start"),
    "end": get($item, "end"),
    "returnAt": get($item, "returnAt"),
    "returnEnd": get($item, "returnEnd"),
  };
  dynamic $seventh = (truth($seventhReady)
      ? <String, dynamic>{
          ...fields($epoch),
          "profile": get(v86_lilly_returns_lillySeventhReturnPolicy, "profile"),
          "zodiac": get(v86_lilly_returns_lillySeventhReturnPolicy, "zodiac"),
          "houseSystem": get(v86_lilly_returns_lillySeventhReturnPolicy, "houseSystem"),
          "natalSeventhLongitude": $natalSeventhLongitude,
          "returnAscendant": $returnAscendant,
          "sameSign": ($returnSign == callFn($zodiacSign, <dynamic>[$natalSeventhLongitude])),
        }
      : absent);
  return <String, dynamic>{
    ...fields($epoch),
    "birthAt": get($natal, "birthAt"),
    "sect": $sect,
    "houseByPlanet": $houseByPlanet,
    "venusRetainsActualHouse": $venusRetainsActualHouse,
    "saturnRetainsActualHouse": $saturnRetainsActualHouse,
    "venusCuspVirtue": $venusCuspVirtue,
    "saturnCuspVirtue": $saturnCuspVirtue,
    "seventh": $seventh,
    "returnFortune": $returnFortune,
    "commonRisingRuler": $commonRisingRuler,
    "returnAscendantHardAspect": $returnAscendantHardAspect,
    "returnAscendantNatalHouse": $returnAscendantNatalHouse,
    "returnRisingSignMatchesNatalCuspHouse": $returnRisingSignMatchesNatalCuspHouse,
    "saturnMidheavenApproachStatus": $saturnMidheavenApproachStatus,
    "saturnMidheavenDistanceRange": $saturnMidheavenDistanceRange,
    "planetHorizon": $planetHorizon,
  };
  return absent;
}

dynamic v86_lilly_returns_buildLillySeventhReturn(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $chart = arg(argv, 1);
  dynamic $returns = arg(argv, 2);
  dynamic $location = arg(argv, 3);
  return maybeGet(
    callFn(v86_lilly_returns_buildLillyLocatedReturn, <dynamic>[$window, $chart, $returns, $location]),
    "seventh",
  );
  return absent;
}

dynamic v86_lilly_returns_lillyRadicalPlaceContact(dynamic self, List argv) {
  dynamic $returnBody = arg(argv, 0);
  dynamic $returningLongitude = arg(argv, 1);
  dynamic $natalBody = arg(argv, 2);
  dynamic $natalLongitude = arg(argv, 3);
  dynamic $longitudeSeparation = invoke(mathClass, "abs", <dynamic>[
    (remainder(plus(remainder(plus(($returningLongitude - $natalLongitude), 540), 360), 360), 360) - 180),
  ]);
  dynamic $sameSign =
      (invoke(mathClass, "floor", <dynamic>[($returningLongitude / 30)]) ==
      invoke(mathClass, "floor", <dynamic>[($natalLongitude / 30)]));
  final temp14 = callFn(v88_lilly_accidental_lillyAspectOrbs, <dynamic>[$returnBody, $natalBody]);
  dynamic $mainOrb = get(temp14, "mainOrb");
  dynamic $alternateOrb = get(temp14, "alternateOrb");
  dynamic $inMainOrb = relation($longitudeSeparation, "<=", $mainOrb);
  dynamic $inAlternateOrb = relation($longitudeSeparation, "<=", $alternateOrb);
  dynamic $placeComparison = ((truth($inMainOrb) && truth($inAlternateOrb))
      ? "both_columns"
      : ((truth($inMainOrb) || truth($inAlternateOrb))
            ? "one_column"
            : (truth($sameSign) ? "same_sign_only" : "outside_sign_and_columns")));
  return <String, dynamic>{
    "longitudeSeparation": $longitudeSeparation,
    "sameSign": $sameSign,
    "sameDegreeCell":
        (invoke(mathClass, "floor", <dynamic>[$returningLongitude]) ==
        invoke(mathClass, "floor", <dynamic>[$natalLongitude])),
    "mainOrb": $mainOrb,
    "alternateOrb": $alternateOrb,
    "placeComparison": $placeComparison,
    "radicalPlaceCandidate": ($placeComparison != "outside_sign_and_columns"),
  };
  return absent;
}

dynamic v86_lilly_returns_lillyRadicalPlaceMinute(dynamic self, List argv) {
  dynamic $natalLongitude = arg(argv, 0);
  dynamic $returnLongitudes = arg(argv, 1);
  dynamic $minutes = invoke(arrayFn, "from", <dynamic>[
    construct(setFn, <dynamic>[
      invoke($returnLongitudes, "map", <dynamic>[v88_lilly_accidental_lillyPrintedLongitudeMinute]),
    ]),
  ]);
  if (truth((get($minutes, "length") != 1))) {
    return "minute_boundary";
  }
  return (truth(
        (get($minutes, keyOf(0)) ==
            callFn(v88_lilly_accidental_lillyPrintedLongitudeMinute, <dynamic>[$natalLongitude])),
      )
      ? "same_printed_minute"
      : "different_printed_minutes");
  return absent;
}

dynamic v86_lilly_returns_buildLillyReturnContext(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $chart = arg(argv, 1);
  dynamic $returns = arg(argv, 2);
  dynamic $locatedReturn = arg(argv, 3);
  dynamic $birth = callFn(v26_western_progressions_readProgressionBirth, <dynamic>[$chart]);
  if ((!truth($chart) || truth((get($birth, "status") != "ready")))) {
    return <String, dynamic>{
      "status": get($birth, "status"),
      "policy": v86_lilly_returns_lillyReturnPolicy,
      "contexts": <dynamic>[],
    };
  }
  if (((((!truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "start")])) ||
                  !truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "end")]))) ||
              truth(relation(get($window, "end"), "<=", get($window, "start")))) ||
          truth(relation((get($window, "end") - get($window, "start")), ">", (368 * v86_lilly_returns_day)))) ||
      truth(relation(get($window, "start"), "<=", get($birth, "birthAt"))))) {
    return <String, dynamic>{
      "status": "invalid_window",
      "policy": v86_lilly_returns_lillyReturnPolicy,
      "contexts": <dynamic>[],
    };
  }
  dynamic $positions = get(get(get(get($chart, "western"), "rawResult"), keyOf(0)), "positions");
  if (truth(
    invoke(get(v87_lilly_essential_lillyEssentialPolicy, "planets"), "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $body = arg(argv, 0);
        return (get(
              invoke($positions, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $p = arg(argv, 0);
                  return (get($p, "planet") == $body);
                },
              ]),
              "length",
            ) !=
            1);
      },
    ]),
  )) {
    return <String, dynamic>{
      "status": "incomplete_natal",
      "policy": v86_lilly_returns_lillyReturnPolicy,
      "contexts": <dynamic>[],
    };
  }
  dynamic $natalSunLongitude = callFn(v24_solar_transits_readTransitLongitude, <dynamic>[
    "Sun",
    get($birth, "birthAt"),
  ]);
  dynamic $frame = callFn(v36_western_houses_readWesternHouseFrame, <dynamic>[$chart]);
  dynamic $houses = (truth((get($frame, "status") == "ready"))
      ? callFn(v36_western_houses_calculateHouseCusps, <dynamic>[
          get($frame, "armc"),
          get($frame, "latitude"),
          get($frame, "obliquity"),
          "regiomontanus",
        ])
      : absent);
  dynamic $natalSixthCusp = (truth((maybeGet($houses, "status") == "ready"))
      ? get(get($houses, "cusps"), keyOf(5))
      : absent);
  dynamic $natalSixthSign =
      ((truth(($natalSixthCusp == absent)) ||
          truth(
            relation(
              invoke(mathClass, "abs", <dynamic>[
                ($natalSixthCusp - (invoke(mathClass, "round", <dynamic>[($natalSixthCusp / 30)]) * 30)),
              ]),
              "<=",
              get(v36_western_houses_westernHousePolicy, "angleResidualTolerance"),
            ),
          ))
      ? absent
      : invoke(mathClass, "floor", <dynamic>[($natalSixthCusp / 30)]));
  dynamic $altitude = (truth((get($frame, "status") == "ready"))
      ? callFn(v86_lilly_returns_planetAltitude, <dynamic>[
          "Sun",
          get($birth, "birthAt"),
          get($frame, "armc"),
          get($frame, "latitude"),
        ])
      : absent);
  dynamic $natalSect = (truth(($altitude == absent)) ? absent : callFn(v86_lilly_returns_toSect, <dynamic>[$altitude]));
  dynamic $natalPlanetHorizon = (truth((get($frame, "status") == "ready"))
      ? callFn(v86_lilly_returns_lillyPlanetHorizon, <dynamic>[
          <dynamic>[
            <String, dynamic>{"instant": get($birth, "birthAt"), "armc": get($frame, "armc")},
          ],
          get($frame, "latitude"),
        ])
      : absent);
  dynamic $sampled = construct(mapFn, <dynamic>[]);
  dynamic $read = (dynamic self, List argv) {
    dynamic $body = arg(argv, 0);
    dynamic $at = arg(argv, 1);
    dynamic $cache = fallback(invoke($sampled, "get", <dynamic>[$body]), () => construct(mapFn, <dynamic>[]));
    if (!truth(invoke($sampled, "has", <dynamic>[$body]))) {
      invoke($sampled, "set", <dynamic>[$body, $cache]);
    }
    dynamic $existing = invoke($cache, "get", <dynamic>[$at]);
    if (truth($existing)) {
      return $existing;
    }
    dynamic $position = <String, dynamic>{
      "body": $body,
      "longitude": callFn(v24_solar_transits_readTransitLongitude, <dynamic>[$body, $at]),
      "speed":
          ((remainder(
                plus(
                  (callFn(v24_solar_transits_readTransitLongitude, <dynamic>[$body, plus($at, 600000)]) -
                      callFn(v24_solar_transits_readTransitLongitude, <dynamic>[$body, ($at - 600000)])),
                  540,
                ),
                360,
              ) -
              180) *
          72),
    };
    invoke($cache, "set", <dynamic>[$at, $position]);
    return $position;
    return absent;
  };
  dynamic $epochPositions = (dynamic self, List argv) {
    dynamic $at = arg(argv, 0);
    return invoke(get(v87_lilly_essential_lillyEssentialPolicy, "planets"), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $body = arg(argv, 0);
        return callFn($read, <dynamic>[$body, $at]);
      },
    ]);
  };
  dynamic $natalEpoch = callFn($epochPositions, <dynamic>[get($birth, "birthAt")]);
  dynamic $natalNodes = callFn(v88_lilly_accidental_lillyLunarNodes, <dynamic>[get($birth, "birthAt")]);
  dynamic $natalFixedStars = callFn(v88_lilly_accidental_lillyFixedStarPositions, <dynamic>[get($birth, "birthAt")]);
  dynamic $contexts = invoke($returns, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $item = arg(argv, 0);
      if (((((!truth(
                        invoke(
                          <dynamic>[
                            get($item, "start"),
                            get($item, "end"),
                            get($item, "returnAt"),
                            get($item, "returnEnd"),
                          ],
                          "every",
                          <dynamic>[get(numberFn, "isSafeInteger")],
                        ),
                      ) ||
                      !((truth(relation(get($item, "returnAt"), "<", get($item, "returnEnd"))) &&
                              truth(relation(get($item, "returnAt"), ">", plus(get($birth, "birthAt"), 60000)))) &&
                          truth(relation(get($item, "start"), "<", get($item, "end"))))) ||
                  truth(
                    (get($item, "start") !=
                        invoke(mathClass, "max", <dynamic>[get($window, "start"), get($item, "returnAt")])),
                  )) ||
              truth(
                (get($item, "end") !=
                    invoke(mathClass, "min", <dynamic>[get($window, "end"), get($item, "returnEnd")])),
              )) ||
          truth(
            invoke(get(v87_lilly_essential_lillyEssentialPolicy, "planets"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $body = arg(argv, 0);
                return (get(
                      invoke(get($item, "bodies"), "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $p = arg(argv, 0);
                          return both(
                            both(
                              both(
                                both(
                                  (get($p, "planet") == $body),
                                  () => invoke(numberFn, "isFinite", <dynamic>[get($p, "longitude")]),
                                ),
                                () => relation(get($p, "longitude"), ">=", 0),
                              ),
                              () => relation(get($p, "longitude"), "<", 360),
                            ),
                            () => invoke(numberFn, "isFinite", <dynamic>[get($p, "speed")]),
                          );
                        },
                      ]),
                      "length",
                    ) !=
                    1);
              },
            ]),
          ))) {
        return <dynamic>[];
      }
      if (((truth((get($item, "natalSunLongitude") != $natalSunLongitude)) ||
              !truth(
                callFn(v86_lilly_returns_containsSolarReturnRoot, <dynamic>[
                  get($item, "returnAt"),
                  $natalSunLongitude,
                ]),
              )) ||
          !truth(
            callFn(v86_lilly_returns_containsSolarReturnRoot, <dynamic>[get($item, "returnEnd"), $natalSunLongitude]),
          ))) {
        return <dynamic>[];
      }
      dynamic $arc = (dynamic self, List argv) {
        dynamic $n = arg(argv, 0);
        return (remainder(plus(remainder(plus($n, 540), 360), 360), 360) - 180);
      };
      dynamic $returnEpoch = callFn($epochPositions, <dynamic>[get($item, "returnAt")]);
      if (truth(
        invoke(get(v87_lilly_essential_lillyEssentialPolicy, "planets"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $body = arg(argv, 0);
            dynamic $p = invoke(get($item, "bodies"), "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $p = arg(argv, 0);
                return (get($p, "planet") == $body);
              },
            ]);
            dynamic $calculated = invoke($returnEpoch, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "body") == $body);
              },
            ]);
            return either(
              either(
                relation(
                  invoke(mathClass, "abs", <dynamic>[
                    callFn($arc, <dynamic>[(get($p, "longitude") - get($calculated, "longitude"))]),
                  ]),
                  ">",
                  1e-9,
                ),
                () => relation(
                  invoke(mathClass, "abs", <dynamic>[(get($p, "speed") - get($calculated, "speed"))]),
                  ">",
                  1e-9,
                ),
              ),
              () => (get($p, "direction") != (truth(relation(get($p, "speed"), "<", 0)) ? "retrograde" : "direct")),
            );
            return absent;
          },
        ]),
      )) {
        return <dynamic>[];
      }
      dynamic $local =
          (((((truth((maybeGet($locatedReturn, "birthAt") == get($birth, "birthAt"))) &&
                          truth((get($locatedReturn, "returnAt") == get($item, "returnAt")))) &&
                      truth((get($locatedReturn, "returnEnd") == get($item, "returnEnd")))) &&
                  truth((get($locatedReturn, "start") == get($item, "start")))) &&
              truth((get($locatedReturn, "end") == get($item, "end"))))
          ? $locatedReturn
          : absent);
      dynamic $returnPlanetHorizon = maybeGet($local, "planetHorizon");
      dynamic $returnHorizonContrast =
          ((!truth(
                maybeInvoke($natalPlanetHorizon, "every", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return get($row, "side");
                  },
                ]),
              ) ||
              !truth(
                maybeInvoke($returnPlanetHorizon, "every", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return get($row, "side");
                  },
                ]),
              ))
          ? "unverified"
          : ((truth(
                      invoke($natalPlanetHorizon, "every", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return (get($row, "side") == "below");
                        },
                      ]),
                    ) &&
                    truth(
                      invoke($returnPlanetHorizon, "every", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return (get($row, "side") == "above");
                        },
                      ]),
                    ))
                ? "radix-below-return-above"
                : "different-configuration"));
      dynamic $returningNodes = callFn(v88_lilly_accidental_lillyLunarNodes, <dynamic>[get($item, "returnAt")]);
      dynamic $returningFixedStars = callFn(v88_lilly_accidental_lillyFixedStarPositions, <dynamic>[
        get($item, "returnAt"),
      ]);
      return invoke(v86_lilly_returns_pairs, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $pair = arg(argv, 0);
          dynamic $returning = invoke(get($item, "bodies"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $p = arg(argv, 0);
              return (get($p, "planet") == get($pair, "returning"));
            },
          ]);
          dynamic $natal = invoke($natalEpoch, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $p = arg(argv, 0);
              return (get($p, "body") == get($pair, "target"));
            },
          ]);
          dynamic $contact = callFn(v86_lilly_returns_lillyRadicalPlaceContact, <dynamic>[
            get($pair, "returning"),
            get($returning, "longitude"),
            get($pair, "target"),
            get($natal, "longitude"),
          ]);
          dynamic $rootTolerance = get(v24_solar_transits_westernSearchPolicy, "aspectToleranceMs");
          dynamic $returnLongitudes = <dynamic>[
            callFn(v24_solar_transits_readTransitLongitude, <dynamic>[
              get($pair, "returning"),
              (get($item, "returnAt") - $rootTolerance),
            ]),
            get($returning, "longitude"),
            callFn(v24_solar_transits_readTransitLongitude, <dynamic>[
              get($pair, "returning"),
              plus(get($item, "returnAt"), $rootTolerance),
            ]),
          ];
          dynamic $radicalPlaceMinuteState = callFn(v86_lilly_returns_lillyRadicalPlaceMinute, <dynamic>[
            get($natal, "longitude"),
            $returnLongitudes,
          ]);
          dynamic $returnHouse = maybeInvoke(maybeGet($local, "houseByPlanet"), "get", <dynamic>[
            get($pair, "returning"),
          ]);
          dynamic $natalTargetHouse = (truth((maybeGet($houses, "status") == "ready"))
              ? callFn(v36_western_houses_zodiacalHouse, <dynamic>[get($natal, "longitude"), get($houses, "cusps")])
              : absent);
          dynamic $returnSign = invoke(mathClass, "floor", <dynamic>[(get($returning, "longitude") / 30)]);
          dynamic $returnMoonRadicalSixthInTwelfth =
              ((((truth((get($pair, "returning") == "Moon")) && truth(($returnHouse != absent))) &&
                      truth(($natalSixthSign != absent))) &&
                  truth(
                    invoke($returnLongitudes, "every", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $longitude = arg(argv, 0);
                        return (invoke(mathClass, "floor", <dynamic>[($longitude / 30)]) == $returnSign);
                      },
                    ]),
                  ))
              ? both(($returnHouse == 12), () => ($returnSign == $natalSixthSign))
              : absent);
          dynamic $returnSignification =
              (((truth((get($pair, "returning") != "Jupiter")) && truth((maybeGet($houses, "status") == "ready"))) &&
                  truth(($returnHouse != absent)))
              ? <String, dynamic>{
                  "profile": get(v86_lilly_returns_lillyReturnPolicy, "returnSignification"),
                  "body": get($pair, "returning"),
                  "returnHouse": $returnHouse,
                  "natalRuledHouses": invoke(get($houses, "cusps"), "flatMap", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $cusp = arg(argv, 0);
                      dynamic $index = arg(argv, 1);
                      return (truth(
                            get(
                              callFn(v87_lilly_essential_lillyEssentialDignities, <dynamic>[
                                get($pair, "returning"),
                                $cusp,
                              ]),
                              "domicile",
                            ),
                          )
                          ? <dynamic>[plus($index, 1)]
                          : <dynamic>[]);
                    },
                  ]),
                }
              : absent);
          dynamic $returningEssential = callFn(v87_lilly_essential_lillyEssentialDignities, <dynamic>[
            get($pair, "returning"),
            get($returning, "longitude"),
            maybeGet($local, "sect"),
          ]);
          dynamic $natalTargetEssential = callFn(v87_lilly_essential_lillyEssentialDignities, <dynamic>[
            get($pair, "target"),
            get($natal, "longitude"),
            $natalSect,
          ]);
          dynamic $returnAscendantDomicileProfile =
              ((((truth((get($pair, "returning") == "Venus")) || truth((get($pair, "returning") == "Moon"))) &&
                      truth((maybeGet($local, "commonRisingRuler") == get($pair, "returning")))) &&
                  truth(
                    invoke(
                      <dynamic>[
                        (get($item, "returnAt") - $rootTolerance),
                        get($item, "returnAt"),
                        plus(get($item, "returnAt"), $rootTolerance),
                      ],
                      "every",
                      <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $at = arg(argv, 0);
                          dynamic $ruler = callFn($read, <dynamic>[get($pair, "returning"), $at]);
                          return both(
                            get(
                              callFn(v87_lilly_essential_lillyEssentialDignities, <dynamic>[
                                get($pair, "returning"),
                                get($ruler, "longitude"),
                                get($local, "sect"),
                              ]),
                              "domicile",
                            ),
                            () =>
                                (get(
                                  callFn(v88_lilly_accidental_lillySolarCondition, <dynamic>[
                                    $ruler,
                                    callFn($read, <dynamic>["Sun", $at]),
                                  ]),
                                  "condition",
                                ) ==
                                "free_of_beams"),
                          );
                          return absent;
                        },
                      ],
                    ),
                  ))
              ? get(v86_lilly_returns_lillyReturnPolicy, "ascendantDomicile")
              : absent);
          dynamic $returningConditions = callFn(v88_lilly_accidental_lillyPlanetConditions, <dynamic>[
            get($pair, "returning"),
            $returnEpoch,
            $returnHouse,
            ((truth(get($contact, "radicalPlaceCandidate")) &&
                    (truth((get($pair, "returning") == "Saturn")) || truth((get($pair, "returning") == "Venus"))))
                ? <String, dynamic>{"at": get($item, "returnAt"), "read": $read}
                : absent),
            maybeGet($local, "sect"),
          ]);
          dynamic $returningP115 =
              ((truth((get($pair, "returning") == "Saturn")) || truth((get($pair, "returning") == "Venus")))
              ? callFn(v88_lilly_accidental_lillyP115Points, <dynamic>[
                  $returningEssential,
                  $returningConditions,
                  $returningNodes,
                  $returningFixedStars,
                ])
              : absent);
          dynamic $scoreVenusFortitude = (dynamic self, List argv) {
            dynamic $house = arg(argv, 0);
            dynamic $useWorkedEighthHouse = defaultValue(arg(argv, 1), () => false);
            if (((((!truth($local) || truth(($house == absent))) || truth((get($pair, "returning") != "Venus"))) ||
                    truth(($radicalPlaceMinuteState != "same_printed_minute"))) ||
                truth(($returnHorizonContrast != "different-configuration")))) {
              return absent;
            }
            dynamic $scores = invoke(
              <dynamic>[
                get($item, "returnAt"),
                (get($item, "returnAt") - $rootTolerance),
                plus(get($item, "returnAt"), $rootTolerance),
              ],
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $at = arg(argv, 0);
                  dynamic $eighthHouseWitness = (truth($useWorkedEighthHouse)
                      ? <String, dynamic>{
                          "marsLongitude": get(callFn($read, <dynamic>["Mars", $at]), "longitude"),
                          "saturnLongitude": get(callFn($read, <dynamic>["Saturn", $at]), "longitude"),
                        }
                      : absent);
                  if (((truth(($at == get($item, "returnAt"))) && truth(($house == $returnHouse))) &&
                      truth($returningP115))) {
                    return callFn(v88_lilly_accidental_lillyVenusFortitudeAtReturn, <dynamic>[
                      $returningEssential,
                      $returningConditions,
                      $returningP115,
                      $eighthHouseWitness,
                    ]);
                  }
                  dynamic $essential = callFn(v87_lilly_essential_lillyEssentialDignities, <dynamic>[
                    "Venus",
                    get(callFn($read, <dynamic>["Venus", $at]), "longitude"),
                    get($local, "sect"),
                  ]);
                  dynamic $conditions = callFn(v88_lilly_accidental_lillyPlanetConditions, <dynamic>[
                    "Venus",
                    callFn($epochPositions, <dynamic>[$at]),
                    $house,
                    absent,
                    get($local, "sect"),
                  ]);
                  dynamic $score = callFn(v88_lilly_accidental_lillyP115Points, <dynamic>[
                    $essential,
                    $conditions,
                    callFn(v88_lilly_accidental_lillyLunarNodes, <dynamic>[$at]),
                    callFn(v88_lilly_accidental_lillyFixedStarPositions, <dynamic>[$at]),
                  ]);
                  return callFn(v88_lilly_accidental_lillyVenusFortitudeAtReturn, <dynamic>[
                    $essential,
                    $conditions,
                    $score,
                    $eighthHouseWitness,
                  ]);
                  return absent;
                },
              ],
            );
            final temp15 = valuesOf($scores).toList();
            dynamic $center = arg(temp15, 0);
            dynamic $before = arg(temp15, 1);
            dynamic $after = arg(temp15, 2);
            if (((!truth($center) || !truth($before)) || !truth($after))) {
              return absent;
            }
            return <String, dynamic>{
              "lowerNet": invoke(mathClass, "min", <dynamic>[
                get($center, "lowerNet"),
                get($before, "lowerNet"),
                get($after, "lowerNet"),
              ]),
              "atLeastWorkedExample": both(
                both(get($center, "atLeastWorkedExample"), () => get($before, "atLeastWorkedExample")),
                () => get($after, "atLeastWorkedExample"),
              ),
            };
            return absent;
          };
          dynamic $venusFortitude = (truth(maybeGet($local, "venusRetainsActualHouse"))
              ? callFn($scoreVenusFortitude, <dynamic>[$returnHouse])
              : absent);
          dynamic $venusCuspVirtue = (truth((get($pair, "returning") == "Venus"))
              ? maybeGet($local, "venusCuspVirtue")
              : absent);
          dynamic $cuspVenusFortitude = both(
            $venusCuspVirtue,
            () => callFn($scoreVenusFortitude, <dynamic>[get($venusCuspVirtue, "cuspHouse")]),
          );
          dynamic $venusSolarCondition = get(get($returningConditions, "solar"), "condition");
          dynamic $returnVenusFortitude = (truth(($venusSolarCondition == "free_of_beams")) ? $venusFortitude : absent);
          dynamic $stableCazimi = both(
            ($venusSolarCondition == "cazimi"),
            () => invoke(
              <dynamic>[(get($item, "returnAt") - $rootTolerance), plus(get($item, "returnAt"), $rootTolerance)],
              "every",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $at = arg(argv, 0);
                  return (get(
                        callFn(v88_lilly_accidental_lillySolarCondition, <dynamic>[
                          callFn($read, <dynamic>["Venus", $at]),
                          callFn($read, <dynamic>["Sun", $at]),
                        ]),
                        "condition",
                      ) ==
                      "cazimi");
                },
              ],
            ),
          );
          dynamic $returnVenusCazimiFortitude = (truth($stableCazimi) ? $venusFortitude : absent);
          dynamic $eighthFortitude =
              (((truth(($returnHouse == 8)) && truth(maybeGet($local, "venusRetainsActualHouse"))) &&
                  truth($stableCazimi))
              ? callFn($scoreVenusFortitude, <dynamic>[$returnHouse, true])
              : absent);
          dynamic $returnVenusEighthFortitude = both(
            $eighthFortitude,
            () => <String, dynamic>{
              ...fields($eighthFortitude),
              "bookThreeHousePenalty": (-4),
              "bodyBesiegement": "both-malefics-on-one-side",
            },
          );
          dynamic $returnVenusCuspFortitude =
              ((truth(($venusSolarCondition == "free_of_beams")) || truth($stableCazimi))
              ? $cuspVenusFortitude
              : absent);
          dynamic $natalTargetConditions = callFn(v88_lilly_accidental_lillyPlanetConditions, <dynamic>[
            get($pair, "target"),
            $natalEpoch,
            $natalTargetHouse,
            ((truth(get($contact, "radicalPlaceCandidate")) && truth((get($pair, "target") == "Moon")))
                ? <String, dynamic>{"at": get($birth, "birthAt"), "read": $read}
                : absent),
            $natalSect,
          ]);
          dynamic $natalTargetP115 = (truth((get($pair, "target") == "Moon"))
              ? callFn(v88_lilly_accidental_lillyP115Points, <dynamic>[
                  $natalTargetEssential,
                  $natalTargetConditions,
                  $natalNodes,
                  $natalFixedStars,
                ])
              : absent);
          dynamic $natalMoonScoring =
              ((truth((get($pair, "target") == "Moon")) && truth((maybeGet($houses, "status") == "ready")))
              ? callFn(v86_lilly_returns_lillyScoringHouse, <dynamic>[get($natal, "longitude"), get($houses, "cusps")])
              : absent);
          dynamic $natalMoonRetainsActualHouse = both(
            ($natalMoonScoring != absent),
            () => (get($natalMoonScoring, "house") == $natalTargetHouse),
          );
          dynamic $natalMoonP745Balance = ((truth($natalTargetP115) && truth(($natalTargetHouse != absent)))
              ? callFn(v88_lilly_accidental_lillyP745NatalMoonBalance, <dynamic>[$natalTargetP115, $natalTargetHouse])
              : absent);
          dynamic $natalMoonDebility =
              (((truth(($radicalPlaceMinuteState == "same_printed_minute")) && truth($natalTargetP115)) &&
                  truth($natalMoonRetainsActualHouse))
              ? callFn(v88_lilly_accidental_lillyNatalMoonDebility, <dynamic>[$natalTargetConditions, $natalTargetP115])
              : absent);
          dynamic $natalMoonWorkedDebility =
              (((truth(($radicalPlaceMinuteState == "same_printed_minute")) && truth($natalTargetP115)) &&
                  truth($natalMoonRetainsActualHouse))
              ? callFn(v88_lilly_accidental_lillyNatalMoonWorkedDebility, <dynamic>[
                  $natalTargetConditions,
                  $natalTargetP115,
                ])
              : absent);
          dynamic $natalMoonCuspVirtue = maybeGet($natalMoonScoring, "approach");
          dynamic $natalMoonCuspConditions =
              ((truth($natalMoonCuspVirtue) && truth(($radicalPlaceMinuteState == "same_printed_minute")))
              ? callFn(v88_lilly_accidental_lillyPlanetConditions, <dynamic>[
                  "Moon",
                  $natalEpoch,
                  get($natalMoonCuspVirtue, "cuspHouse"),
                  absent,
                  $natalSect,
                ])
              : absent);
          dynamic $natalMoonCuspPoints = (truth($natalMoonCuspConditions)
              ? callFn(v88_lilly_accidental_lillyP115Points, <dynamic>[
                  $natalTargetEssential,
                  $natalMoonCuspConditions,
                  $natalNodes,
                  $natalFixedStars,
                ])
              : absent);
          dynamic $natalMoonCuspDebility = ((truth($natalMoonCuspConditions) && truth($natalMoonCuspPoints))
              ? callFn(v88_lilly_accidental_lillyNatalMoonWorkedDebility, <dynamic>[
                  $natalMoonCuspConditions,
                  $natalMoonCuspPoints,
                ])
              : absent);
          dynamic $natalMoonCuspFortitude = ((truth($natalMoonCuspConditions) && truth($natalMoonCuspPoints))
              ? callFn(v88_lilly_accidental_lillyNatalMoonWorkedFortitude, <dynamic>[
                  $natalMoonCuspConditions,
                  $natalMoonCuspPoints,
                ])
              : absent);
          dynamic $natalMoonHasNocturnalSupport = ((truth($natalSect) && truth($natalMoonScoring))
              ? both(
                  both(
                    both(
                      both(
                        both(($natalSect == "night"), () => $natalMoonRetainsActualHouse),
                        () =>
                            (maybeInvoke($natalPlanetHorizon, "some", <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $row = arg(argv, 0);
                                return both((get($row, "body") == "Moon"), () => (get($row, "side") == "above"));
                              },
                            ]) ==
                            true),
                      ),
                      () => (get($natalTargetConditions, "moonLight") == "increasing"),
                    ),
                    () => (get(get($natalTargetConditions, "solar"), "condition") == "free_of_beams"),
                  ),
                  () => (!truth(
                    invoke(get($natalTargetConditions, "contacts"), "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return either(
                          invoke(<dynamic>["square", "opposition"], "includes", <dynamic>[get($row, "aspectType")]),
                          () => both(
                            (get($row, "aspectType") == "conjunction"),
                            () => invoke(<dynamic>["Mars", "Saturn"], "includes", <dynamic>[get($row, "otherBody")]),
                          ),
                        );
                      },
                    ]),
                  )),
                )
              : absent);
          dynamic $natalMoonNocturnalDomicileFortitude = (truth(($natalMoonHasNocturnalSupport == absent))
              ? absent
              : both(
                  both($natalMoonHasNocturnalSupport, () => get($natalTargetEssential, "domicile")),
                  () => (get($natalTargetConditions, "houseKind") == "angular"),
                ));
          dynamic $natalMoonWorkedFortitude =
              ((((truth(($radicalPlaceMinuteState == "same_printed_minute")) &&
                          truth(($natalMoonNocturnalDomicileFortitude == false))) &&
                      truth($natalTargetP115)) &&
                  truth($natalMoonRetainsActualHouse))
              ? callFn(v88_lilly_accidental_lillyNatalMoonWorkedFortitude, <dynamic>[
                  $natalTargetConditions,
                  $natalTargetP115,
                ])
              : absent);
          dynamic $natalMoonEssentialDignities = <dynamic>[
            ...valuesOf((truth(get($natalTargetEssential, "exalted")) ? <dynamic>["exaltation"] : <dynamic>[])),
            ...valuesOf((truth(get($natalTargetEssential, "inTriplicity")) ? <dynamic>["triplicity"] : <dynamic>[])),
            ...valuesOf((truth(get($natalTargetEssential, "inOwnTerm")) ? <dynamic>["term"] : <dynamic>[])),
            ...valuesOf((truth(get($natalTargetEssential, "inOwnFace")) ? <dynamic>["face"] : <dynamic>[])),
          ];
          dynamic $natalMoonNonAngularDomicile = both(
            get($natalTargetEssential, "domicile"),
            () => either(
              (get($natalTargetConditions, "houseKind") == "succedent"),
              () => (get($natalTargetConditions, "houseKind") == "cadent"),
            ),
          );
          dynamic $natalMoonOtherDignities = both(
            both(
              both(
                both(
                  (!truth(get($natalTargetEssential, "domicile"))),
                  () => (!truth(get($natalTargetEssential, "detriment"))),
                ),
                () => (!truth(get($natalTargetEssential, "fall"))),
              ),
              () => relation(get($natalMoonEssentialDignities, "length"), ">", 0),
            ),
            () => (maybeGet($natalMoonWorkedFortitude, "atLeastWorkedExample") != true),
          );
          dynamic $natalMoonSupportContact =
              (((((truth(($radicalPlaceMinuteState == "same_printed_minute")) &&
                              truth(($natalMoonHasNocturnalSupport == true))) &&
                          truth($natalTargetP115)) &&
                      (truth($natalMoonNonAngularDomicile) || truth($natalMoonOtherDignities))) &&
                  truth(
                    (maybeGet(
                          maybeInvoke(get($natalTargetP115, "fixedStarContacts"), "find", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $row = arg(argv, 0);
                              return (get($row, "star") == "Algol");
                            },
                          ]),
                          "points",
                        ) ==
                        0),
                  ))
              ? invoke(get($natalTargetConditions, "contacts"), "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return both(
                      both(
                        both(
                          both(
                            both(
                              both(
                                invoke(<dynamic>["Jupiter", "Venus"], "includes", <dynamic>[get($row, "otherBody")]),
                                () => invoke(
                                  <dynamic>["conjunction", "sextile", "trine"],
                                  "includes",
                                  <dynamic>[get($row, "aspectType")],
                                ),
                              ),
                              () => (get($row, "orbAgreement") == "both_columns"),
                            ),
                            () => (maybeGet(get($row, "application"), "status") == "exact"),
                          ),
                          () => (!truth(get(get($row, "application"), "lossOfApproachAt"))),
                        ),
                        () => (!truth(get(get($row, "application"), "applyingRetrogradeStation"))),
                      ),
                      () => (!truth(maybeGet(get($row, "interpositions"), "length"))),
                    );
                  },
                ])
              : absent);
          dynamic $natalMoonNocturnalWitness = both(
            $natalMoonSupportContact,
            () => <String, dynamic>{
              "supporter": get($natalMoonSupportContact, "otherBody"),
              "aspect": get($natalMoonSupportContact, "aspectType"),
              "exactAt": maybeGet(get($natalMoonSupportContact, "application"), "eventAt"),
            },
          );
          dynamic $natalMoonNocturnalEssentialWitness =
              ((truth($natalMoonOtherDignities) && truth($natalMoonNocturnalWitness))
              ? <String, dynamic>{...fields($natalMoonNocturnalWitness), "dignities": $natalMoonEssentialDignities}
              : absent);
          dynamic $natalMoonNocturnalNonAngularDomicileWitness = (truth($natalMoonNonAngularDomicile)
              ? $natalMoonNocturnalWitness
              : absent);
          dynamic $saturnMoonDispositionAtReturn = (truth((get($pair, "returning") == "Saturn"))
              ? invoke(
                  <dynamic>[
                    (get($item, "returnAt") - $rootTolerance),
                    get($item, "returnAt"),
                    plus(get($item, "returnAt"), $rootTolerance),
                  ],
                  "every",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $at = arg(argv, 0);
                      dynamic $saturn = callFn($read, <dynamic>["Saturn", $at]);
                      dynamic $moon = callFn($read, <dynamic>["Moon", $at]);
                      return both(
                        both(
                          (invoke(mathClass, "floor", <dynamic>[(get($saturn, "longitude") / 30)]) ==
                              invoke(mathClass, "floor", <dynamic>[(get($natal, "longitude") / 30)])),
                          () => get(
                            callFn(v87_lilly_essential_lillyEssentialDignities, <dynamic>[
                              "Saturn",
                              get($moon, "longitude"),
                            ]),
                            "domicile",
                          ),
                        ),
                        () => get(
                          callFn(v87_lilly_essential_lillyEssentialDignities, <dynamic>[
                            "Moon",
                            get($saturn, "longitude"),
                          ]),
                          "exalted",
                        ),
                      );
                      return absent;
                    },
                  ],
                )
              : absent);
          dynamic $saturnMidheavenState = ((truth($local) && truth((get($pair, "returning") == "Saturn")))
              ? (truth(($returnHouse == 10))
                    ? "tenth-house"
                    : (truth(($returnHouse == absent)) ? "house-boundary" : "other-house"))
              : absent);
          dynamic $saturnCuspVirtue = (truth((get($pair, "returning") == "Saturn"))
              ? maybeGet($local, "saturnCuspVirtue")
              : absent);
          dynamic $saturnHouseVerified = both(
            both($local, () => ($returnHouse != absent)),
            () => either(
              get($local, "saturnRetainsActualHouse"),
              () => both(($returnHouse != 10), () => ($saturnCuspVirtue != absent)),
            ),
          );
          dynamic $hasSaturnReturnBasis = both(
            both(
              both(
                both((get($pair, "returning") == "Saturn"), () => get($contact, "sameSign")),
                () => (get($contact, "placeComparison") == "both_columns"),
              ),
              () => ($returnHorizonContrast == "different-configuration"),
            ),
            () => $saturnHouseVerified,
          );
          dynamic $stableSaturnSupport = (dynamic self, List argv) {
            dynamic $otherBody = arg(argv, 0);
            dynamic $aspect = arg(argv, 1);
            dynamic $applying = arg(argv, 2);
            return both(
              both($local, () => $hasSaturnReturnBasis),
              () => invoke(
                <dynamic>[
                  (get($item, "returnAt") - $rootTolerance),
                  get($item, "returnAt"),
                  plus(get($item, "returnAt"), $rootTolerance),
                ],
                "every",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $at = arg(argv, 0);
                    dynamic $stamp = callFn($epochPositions, <dynamic>[$at]);
                    dynamic $saturn = invoke($stamp, "find", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $p = arg(argv, 0);
                        return (get($p, "body") == "Saturn");
                      },
                    ]);
                    dynamic $planet = invoke($stamp, "find", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $p = arg(argv, 0);
                        return (get($p, "body") == $otherBody);
                      },
                    ]);
                    dynamic $radical = callFn(v86_lilly_returns_lillyRadicalPlaceContact, <dynamic>[
                      "Saturn",
                      get($saturn, "longitude"),
                      "Saturn",
                      get($natal, "longitude"),
                    ]);
                    dynamic $essential = callFn(v87_lilly_essential_lillyEssentialDignities, <dynamic>[
                      "Saturn",
                      get($saturn, "longitude"),
                      get($local, "sect"),
                    ]);
                    dynamic $conditions = callFn(v88_lilly_accidental_lillyPlanetConditions, <dynamic>[
                      "Saturn",
                      $stamp,
                      $returnHouse,
                    ]);
                    dynamic $strongDignity = either(
                      either(get($essential, "domicile"), () => get($essential, "exalted")),
                      () => invoke(get($conditions, "receptions"), "some", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return either(get($row, "mutualHouse"), () => get($row, "mutualExaltation"));
                        },
                      ]),
                    );
                    return both(
                      both(
                        both(
                          both(
                            both(
                              both(
                                both(
                                  both(
                                    both(
                                      get($radical, "sameSign"),
                                      () => (get($radical, "placeComparison") == "both_columns"),
                                    ),
                                    () => $strongDignity,
                                  ),
                                  () => (!truth(get($essential, "detriment"))),
                                ),
                                () => (!truth(get($essential, "fall"))),
                              ),
                              () => (get($conditions, "motion") == "direct"),
                            ),
                            () => (get(get($conditions, "solar"), "condition") == "free_of_beams"),
                          ),
                          () => either(
                            either((!truth($applying)), () => ($aspect != "sextile")),
                            () => (get($conditions, "magnitudeComparedToMean") == "faster"),
                          ),
                        ),
                        () => (!truth(
                          invoke(get($conditions, "contacts"), "some", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $row = arg(argv, 0);
                              return both(
                                (get($row, "otherBody") == "Mars"),
                                () => invoke(
                                  <dynamic>["conjunction", "square", "opposition"],
                                  "includes",
                                  <dynamic>[get($row, "aspectType")],
                                ),
                              );
                            },
                          ]),
                        )),
                      ),
                      () => invoke(get($conditions, "contacts"), "some", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return both(
                            both(
                              both((get($row, "otherBody") == $otherBody), () => (get($row, "aspectType") == $aspect)),
                              () => get($row, "signAspectMatches"),
                            ),
                            () => (truth($applying)
                                ? both(
                                    both(get($row, "sameDegreeOfSign"), () => (get($row, "phase") == "closing")),
                                    () => relation(get($planet, "speed"), ">", get($saturn, "speed")),
                                  )
                                : (callFn(v88_lilly_accidental_lillyPrintedLongitudeMinute, <dynamic>[
                                        remainder(get($saturn, "longitude"), 30),
                                      ]) ==
                                      callFn(v88_lilly_accidental_lillyPrintedLongitudeMinute, <dynamic>[
                                        remainder(get($planet, "longitude"), 30),
                                      ]))),
                          );
                        },
                      ]),
                    );
                    return absent;
                  },
                ],
              ),
            );
          };
          dynamic $saturnSupport = (truth($hasSaturnReturnBasis)
              ? maybeInvoke(maybeGet($returningP115, "partileContacts"), "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $other = arg(argv, 0);
                    return both(
                      relation(get($other, "points"), ">", 0),
                      () => callFn($stableSaturnSupport, <dynamic>[get($other, "body"), get($other, "aspect"), false]),
                    );
                  },
                ])
              : absent);
          dynamic $saturnApplyingContacts =
              (((truth($hasSaturnReturnBasis) && truth(($saturnMidheavenState == "tenth-house"))) &&
                  !truth($saturnSupport))
              ? invoke(get($returningConditions, "contacts"), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return both(
                      both(
                        both(
                          both(
                            both(
                              both(
                                invoke(<dynamic>["Jupiter", "Venus"], "includes", <dynamic>[get($row, "otherBody")]),
                                () => invoke(
                                  <dynamic>["conjunction", "trine", "sextile"],
                                  "includes",
                                  <dynamic>[get($row, "aspectType")],
                                ),
                              ),
                              () => (maybeGet(get($row, "application"), "status") == "exact"),
                            ),
                            () => (!truth(get(get($row, "application"), "lossOfApproachAt"))),
                          ),
                          () => (!truth(get(get($row, "application"), "applyingRetrogradeStation"))),
                        ),
                        () => (!truth(maybeGet(get($row, "interpositions"), "length"))),
                      ),
                      () => callFn($stableSaturnSupport, <dynamic>[
                        get($row, "otherBody"),
                        get($row, "aspectType"),
                        true,
                      ]),
                    );
                  },
                ])
              : <dynamic>[]);
          dynamic $saturnApplyingContact = fallback(
            fallback(
              invoke($saturnApplyingContacts, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "aspectType") == "conjunction");
                },
              ]),
              () => invoke($saturnApplyingContacts, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "aspectType") == "trine");
                },
              ]),
            ),
            () => invoke($saturnApplyingContacts, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "aspectType") == "sextile");
              },
            ]),
          );
          dynamic $saturnApplyingReturnWitness = both(
            $saturnApplyingContact,
            () => <String, dynamic>{
              "supporter": get($saturnApplyingContact, "otherBody"),
              "aspect": get($saturnApplyingContact, "aspectType"),
              "separation": get($saturnApplyingContact, "separation"),
              "exactAt": maybeGet(get($saturnApplyingContact, "application"), "eventAt"),
            },
          );
          return <String, dynamic>{
            "start": get($item, "start"),
            "end": get($item, "end"),
            "profile": get(v86_lilly_returns_lillyReturnPolicy, "profile"),
            "pair": get($pair, "pair"),
            "birthAt": get($birth, "birthAt"),
            "returnAt": get($item, "returnAt"),
            "returnEnd": get($item, "returnEnd"),
            "zodiac": "tropical",
            "returnEpochBasis": get(v86_lilly_returns_lillyReturnPolicy, "exactEpochBasis"),
            "returnBody": get($pair, "returning"),
            "natalTargetId": get($pair, "target"),
            "returningLongitude": get($returning, "longitude"),
            "natalLongitude": get($natal, "longitude"),
            ...fields($contact),
            "radicalPlaceMinuteState": $radicalPlaceMinuteState,
            "radicalPlaceMinuteMatch": (truth(($radicalPlaceMinuteState == "minute_boundary"))
                ? absent
                : ($radicalPlaceMinuteState == "same_printed_minute")),
            "sourceOrbStatus": "unresolved",
            "natalSect": $natalSect,
            "natalSunAltitude": $altitude,
            "natalHouseSystem": (truth((maybeGet($houses, "status") == "ready")) ? "regiomontanus" : absent),
            "natalTargetHouse": $natalTargetHouse,
            "returnDirection": get($returning, "direction"),
            "returnSpeed": get($returning, "speed"),
            "returningEssential": $returningEssential,
            "natalTargetEssential": $natalTargetEssential,
            "returningConditions": $returningConditions,
            "natalTargetConditions": $natalTargetConditions,
            "returningP115": $returningP115,
            "returnVenusFortitude": $returnVenusFortitude,
            "returnVenusAtLeastWorkedFortitude": maybeGet($returnVenusFortitude, "atLeastWorkedExample"),
            "returnVenusCazimiFortitude": $returnVenusCazimiFortitude,
            "returnVenusAtLeastCazimiFortitude": maybeGet($returnVenusCazimiFortitude, "atLeastWorkedExample"),
            "returnVenusEighthFortitude": $returnVenusEighthFortitude,
            "returnVenusAtLeastWorkedEighthFortitude": maybeGet($returnVenusEighthFortitude, "atLeastWorkedExample"),
            "venusCuspVirtue": $venusCuspVirtue,
            "returnVenusCuspFortitude": $returnVenusCuspFortitude,
            "returnVenusAtLeastCuspFortitude": maybeGet($returnVenusCuspFortitude, "atLeastWorkedExample"),
            "returnVenusCuspHouse": maybeGet($venusCuspVirtue, "cuspHouse"),
            "natalTargetP115": $natalTargetP115,
            "natalMoonP745Balance": $natalMoonP745Balance,
            "natalMoonDebility": $natalMoonDebility,
            "natalMoonWeakInBothTables": maybeGet($natalMoonDebility, "weakInBoth"),
            "natalMoonWorkedDebility": $natalMoonWorkedDebility,
            "natalMoonAtMostWorkedDebility": maybeGet($natalMoonWorkedDebility, "atMostWorkedExample"),
            "natalMoonCuspVirtue": $natalMoonCuspVirtue,
            "natalMoonCuspHouse": maybeGet($natalMoonCuspVirtue, "cuspHouse"),
            "natalMoonCuspDebility": $natalMoonCuspDebility,
            "natalMoonAtMostCuspDebility": maybeGet($natalMoonCuspDebility, "atMostWorkedExample"),
            "natalMoonCuspFortitude": $natalMoonCuspFortitude,
            "natalMoonAtLeastCuspFortitude": maybeGet($natalMoonCuspFortitude, "atLeastWorkedExample"),
            "natalMoonNocturnalDomicileFortitude": $natalMoonNocturnalDomicileFortitude,
            "natalMoonNocturnalNonAngularDomicileSupport": callFn(booleanFn, <dynamic>[
              $natalMoonNocturnalNonAngularDomicileWitness,
            ]),
            "natalMoonNocturnalNonAngularDomicileWitness": $natalMoonNocturnalNonAngularDomicileWitness,
            "natalMoonNocturnalEssentialSupport": callFn(booleanFn, <dynamic>[$natalMoonNocturnalEssentialWitness]),
            "natalMoonNocturnalEssentialWitness": $natalMoonNocturnalEssentialWitness,
            "natalMoonWorkedFortitude": $natalMoonWorkedFortitude,
            "natalMoonAtLeastWorkedFortitude": maybeGet($natalMoonWorkedFortitude, "atLeastWorkedExample"),
            "saturnMoonDispositionAtReturn": $saturnMoonDispositionAtReturn,
            "returnSect": fallback(maybeGet($local, "sect"), () => "unavailable"),
            "returnAngles": (truth($local) ? "regiomontanus_verified" : "unavailable"),
            "returnLocation": (truth($local) ? "provided" : "unprovided"),
            "returnLocalFrame": (truth($local) ? get(v86_lilly_returns_lillyReturnPolicy, "localFrame") : absent),
            "returnHorizonContrast": $returnHorizonContrast,
            "natalPlanetHorizon": $natalPlanetHorizon,
            "returnPlanetHorizon": $returnPlanetHorizon,
            "returnHouse": $returnHouse,
            "returnSignification": $returnSignification,
            "returnMoonRadicalSixthInTwelfth": $returnMoonRadicalSixthInTwelfth,
            "returnFortuneProfile": maybeGet(maybeGet($local, "returnFortune"), "profile"),
            "returnFortuneHouse": maybeGet(maybeGet($local, "returnFortune"), "house"),
            "returnAscendantDomicileProfile": $returnAscendantDomicileProfile,
            "returnAscendantHardAspect": maybeGet($local, "returnAscendantHardAspect"),
            "returnAscendantNatalHouse": maybeGet($local, "returnAscendantNatalHouse"),
            "returnRisingSignMatchesNatalCuspHouse": (truth((get($pair, "returning") != "Jupiter"))
                ? maybeGet($local, "returnRisingSignMatchesNatalCuspHouse")
                : absent),
            "saturnMidheavenState": $saturnMidheavenState,
            "saturnCuspVirtue": $saturnCuspVirtue,
            "saturnSupportedReturnContact": $saturnSupport,
            "saturnSupportedReturn": (truth(($saturnSupport != absent)) ? true : absent),
            "saturnApplyingReturnSupport": (maybeGet($saturnApplyingReturnWitness, "aspect") == "conjunction"),
            "saturnApplyingReturnTrineSupport": (maybeGet($saturnApplyingReturnWitness, "aspect") == "trine"),
            "saturnApplyingReturnSextileSupport": (maybeGet($saturnApplyingReturnWitness, "aspect") == "sextile"),
            "saturnApplyingReturnWitness": $saturnApplyingReturnWitness,
            "saturnMidheavenApproachStatus": (truth((get($pair, "returning") == "Saturn"))
                ? maybeGet($local, "saturnMidheavenApproachStatus")
                : absent),
            "saturnMidheavenDistanceRange": (truth((get($pair, "returning") == "Saturn"))
                ? maybeGet($local, "saturnMidheavenDistanceRange")
                : absent),
            "judgement": "unresolved-coincidence-well-affected-and-radical-fortune",
          };
          return absent;
        },
      ]);
      return absent;
    },
  ]);
  return <String, dynamic>{"status": "ready", "policy": v86_lilly_returns_lillyReturnPolicy, "contexts": $contexts};
  return absent;
}
