// GENERATED from src/features/fortune/control/western-houses.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v36_western_houses_rad = (get(mathClass, "PI") / 180);
dynamic v36_western_houses_day = 86400000;
dynamic v36_western_houses_normalize = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return remainder(plus(remainder($value, 360), 360), 360);
};
dynamic v36_western_houses_arc = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return (callFn(v36_western_houses_normalize, <dynamic>[plus($value, 180)]) - 180);
};
dynamic v36_western_houses_westernHousePolicy = <String, dynamic>{
  "version": "fortune-source-houses-v2",
  "zodiac": "tropical",
  "mcTenthProfile": "leo-mc-tenth-linked-v1",
  "sepharialHouseProfile": "sepharial-1918-london-table-v1",
  "sepharialLunationTolerance": 0.00002,
  "natalFrame": "invert-compatible-natal-asc-mc-with-true-obliquity",
  "progressedAngles": "fixed-birth-clock-daily-sidereal-increment-interpolated-between-anniversaries",
  "leoHouseSystem": "placidus",
  "lillyHouseSystem": "regiomontanus",
  "angleResidualTolerance": 1e-7,
  "latitudeDegeneracyTolerance": 1e-8,
  "cuspToleranceDegrees": 1e-9,
  "rootToleranceMs": 1000,
};
dynamic v36_western_houses_eclipticEquator(dynamic self, List argv) {
  dynamic $longitude = arg(argv, 0);
  dynamic $obliquity = arg(argv, 1);
  dynamic $lambda = ($longitude * v36_western_houses_rad);
  dynamic $epsilon = ($obliquity * v36_western_houses_rad);
  return <String, dynamic>{
    "rightAscension": callFn(v36_western_houses_normalize, <dynamic>[
      (orbitAtan2((orbitSin($lambda) * orbitCos($epsilon)), orbitCos($lambda)) / v36_western_houses_rad),
    ]),
    "declination": (math.asin((orbitSin($lambda) * orbitSin($epsilon))) / v36_western_houses_rad),
  };
  return absent;
}

dynamic v36_western_houses_anglesFromFrame(dynamic self, List argv) {
  dynamic $armc = arg(argv, 0);
  dynamic $latitude = arg(argv, 1);
  dynamic $obliquity = arg(argv, 2);
  if ((((!truth(invoke(<dynamic>[$armc, $latitude, $obliquity], "every", <dynamic>[get(numberFn, "isFinite")])) ||
              truth(relation(invoke(mathClass, "abs", <dynamic>[$latitude]), ">=", 90))) ||
          truth(relation($obliquity, "<=", 0))) ||
      truth(relation($obliquity, ">=", 30)))) {
    throw construct(errorFn, <dynamic>["Invalid house frame"]);
  }
  dynamic $theta = ($armc * v36_western_houses_rad);
  dynamic $phi = ($latitude * v36_western_houses_rad);
  dynamic $epsilon = ($obliquity * v36_western_houses_rad);
  return <String, dynamic>{
    "ascendant": callFn(v36_western_houses_normalize, <dynamic>[
      (orbitAtan2(
            orbitCos($theta),
            (((-orbitSin($theta)) * orbitCos($epsilon)) - (math.tan($phi) * orbitSin($epsilon))),
          ) /
          v36_western_houses_rad),
    ]),
    "midheaven": callFn(v36_western_houses_normalize, <dynamic>[
      (orbitAtan2(orbitSin($theta), (orbitCos($theta) * orbitCos($epsilon))) / v36_western_houses_rad),
    ]),
  };
  return absent;
}

dynamic v36_western_houses_frameFromAngles(dynamic self, List argv) {
  dynamic $ascendant = arg(argv, 0);
  dynamic $midheaven = arg(argv, 1);
  dynamic $obliquity = arg(argv, 2);
  if (((((((!truth(
                            invoke(
                              <dynamic>[$ascendant, $midheaven, $obliquity],
                              "every",
                              <dynamic>[get(numberFn, "isFinite")],
                            ),
                          ) ||
                          truth(relation($ascendant, "<", 0))) ||
                      truth(relation($ascendant, ">=", 360))) ||
                  truth(relation($midheaven, "<", 0))) ||
              truth(relation($midheaven, ">=", 360))) ||
          truth(relation($obliquity, "<=", 0))) ||
      truth(relation($obliquity, ">=", 30)))) {
    return <String, dynamic>{"status": "invalid_angles"};
  }
  dynamic $armc = get(callFn(v36_western_houses_eclipticEquator, <dynamic>[$midheaven, $obliquity]), "rightAscension");
  dynamic $asc = callFn(v36_western_houses_eclipticEquator, <dynamic>[$ascendant, $obliquity]);
  if (truth(
    relation(
      invoke(mathClass, "abs", <dynamic>[orbitSin((get($asc, "declination") * v36_western_houses_rad))]),
      "<",
      get(v36_western_houses_westernHousePolicy, "latitudeDegeneracyTolerance"),
    ),
  )) {
    return <String, dynamic>{"status": "indeterminate_latitude"};
  }
  dynamic $latitude =
      (orbitAtan(
        ((-orbitCos(((get($asc, "rightAscension") - $armc) * v36_western_houses_rad))) /
            math.tan((get($asc, "declination") * v36_western_houses_rad))),
      ) /
      v36_western_houses_rad);
  dynamic $rebuilt = callFn(v36_western_houses_anglesFromFrame, <dynamic>[$armc, $latitude, $obliquity]);
  if ((truth(
        relation(
          invoke(mathClass, "abs", <dynamic>[
            callFn(v36_western_houses_arc, <dynamic>[(get($rebuilt, "ascendant") - $ascendant)]),
          ]),
          ">",
          get(v36_western_houses_westernHousePolicy, "angleResidualTolerance"),
        ),
      ) ||
      truth(
        relation(
          invoke(mathClass, "abs", <dynamic>[
            callFn(v36_western_houses_arc, <dynamic>[(get($rebuilt, "midheaven") - $midheaven)]),
          ]),
          ">",
          get(v36_western_houses_westernHousePolicy, "angleResidualTolerance"),
        ),
      ))) {
    return <String, dynamic>{"status": "inconsistent_angles"};
  }
  return <String, dynamic>{"status": "ready", "armc": $armc, "latitude": $latitude, "obliquity": $obliquity};
  return absent;
}

dynamic v36_western_houses_rootAngle(dynamic self, List argv) {
  dynamic $low = arg(argv, 0);
  dynamic $high = arg(argv, 1);
  dynamic $read = arg(argv, 2);
  dynamic $left = callFn($read, <dynamic>[$low]);
  dynamic $right = callFn($read, <dynamic>[$high]);
  if ((((!truth(invoke(numberFn, "isFinite", <dynamic>[$left])) ||
              !truth(invoke(numberFn, "isFinite", <dynamic>[$right]))) ||
          truth(relation($left, ">", 1e-7))) ||
      truth(relation($right, "<", (-1e-7))))) {
    throw construct(errorFn, <dynamic>["Unbracketed house cusp"]);
  }
  {
    dynamic $i = 0;
    for (
      ;
      (truth(relation($i, "<", 80)) &&
          truth(relation(($high - $low), ">", get(v36_western_houses_westernHousePolicy, "cuspToleranceDegrees"))));
      ($i++)
    ) {
      dynamic $mid = (plus($low, $high) / 2);
      if (truth(relation(callFn($read, <dynamic>[$mid]), ">", 0))) {
        ($high = $mid);
      } else {
        ($low = $mid);
      }
    }
  }
  return callFn(v36_western_houses_normalize, <dynamic>[(plus($low, $high) / 2)]);
  return absent;
}

dynamic v36_western_houses_calculateHouseCusps(dynamic self, List argv) {
  dynamic $armc = arg(argv, 0);
  dynamic $latitude = arg(argv, 1);
  dynamic $obliquity = arg(argv, 2);
  dynamic $system = arg(argv, 3);
  dynamic $angles = callFn(v36_western_houses_anglesFromFrame, <dynamic>[$armc, $latitude, $obliquity]);
  if (!truth(invoke(<dynamic>["placidus", "regiomontanus"], "includes", <dynamic>[$system]))) {
    throw construct(errorFn, <dynamic>["Unsupported house system"]);
  }
  if ((truth(($system == "placidus")) &&
      truth(relation(invoke(mathClass, "abs", <dynamic>[$latitude]), ">=", ((90 - $obliquity) - 1e-8))))) {
    return <String, dynamic>{"status": "circumpolar_unavailable", "system": $system};
  }
  dynamic $cusps = invoke(callFn(arrayFn, <dynamic>[12]), "fill", <dynamic>[0]);
  put($cusps, keyOf(0), get($angles, "ascendant"));
  put($cusps, keyOf(9), get($angles, "midheaven"));
  if (truth(($system == "regiomontanus"))) {
    {
      dynamic $house = 1;
      for (; truth(relation($house, "<=", 12)); ($house++)) {
        dynamic $distance = ((($house - 10) * 30) * v36_western_houses_rad);
        dynamic $q = plus(($armc * v36_western_houses_rad), $distance);
        put(
          $cusps,
          keyOf(($house - 1)),
          callFn(v36_western_houses_normalize, <dynamic>[
            (orbitAtan2(
                  orbitSin($q),
                  ((orbitCos($q) * orbitCos(($obliquity * v36_western_houses_rad))) -
                      ((math.tan(($latitude * v36_western_houses_rad)) * orbitSin($distance)) *
                          orbitSin(($obliquity * v36_western_houses_rad)))),
                ) /
                v36_western_houses_rad),
          ]),
        );
      }
    }
  } else {
    dynamic $semiArc = (dynamic self, List argv) {
      dynamic $lambda = arg(argv, 0);
      dynamic $delta =
          (get(callFn(v36_western_houses_eclipticEquator, <dynamic>[$lambda, $obliquity]), "declination") *
          v36_western_houses_rad);
      return (math.acos(((-math.tan(($latitude * v36_western_houses_rad))) * math.tan($delta))) /
          v36_western_houses_rad);
      return absent;
    };
    dynamic $mc = get($angles, "midheaven");
    dynamic $asc = plus($mc, callFn(v36_western_houses_normalize, <dynamic>[(get($angles, "ascendant") - $mc)]));
    dynamic $desc =
        ($mc -
        callFn(v36_western_houses_normalize, <dynamic>[
          ($mc - callFn(v36_western_houses_normalize, <dynamic>[plus(get($angles, "ascendant"), 180)])),
        ]));
    dynamic $east = (dynamic self, List argv) {
      dynamic $fraction = arg(argv, 0);
      return callFn(v36_western_houses_rootAngle, <dynamic>[
        $mc,
        $asc,
        (dynamic self, List argv) {
          dynamic $lambda = arg(argv, 0);
          return (callFn(v36_western_houses_arc, <dynamic>[
                (get(callFn(v36_western_houses_eclipticEquator, <dynamic>[$lambda, $obliquity]), "rightAscension") -
                    $armc),
              ]) -
              ($fraction * callFn($semiArc, <dynamic>[$lambda])));
        },
      ]);
    };
    dynamic $west = (dynamic self, List argv) {
      dynamic $fraction = arg(argv, 0);
      return callFn(v36_western_houses_rootAngle, <dynamic>[
        $desc,
        $mc,
        (dynamic self, List argv) {
          dynamic $lambda = arg(argv, 0);
          return plus(
            callFn(v36_western_houses_arc, <dynamic>[
              (get(callFn(v36_western_houses_eclipticEquator, <dynamic>[$lambda, $obliquity]), "rightAscension") -
                  $armc),
            ]),
            ($fraction * callFn($semiArc, <dynamic>[$lambda])),
          );
        },
      ]);
    };
    put($cusps, keyOf(10), callFn($east, <dynamic>[(1 / 3)]));
    put($cusps, keyOf(11), callFn($east, <dynamic>[(2 / 3)]));
    put(
      $cusps,
      keyOf(1),
      callFn(v36_western_houses_normalize, <dynamic>[
        plus(callFn($west, <dynamic>[(2 / 3)]), 180),
      ]),
    );
    put(
      $cusps,
      keyOf(2),
      callFn(v36_western_houses_normalize, <dynamic>[
        plus(callFn($west, <dynamic>[(1 / 3)]), 180),
      ]),
    );
    for (final loop1 in valuesOf(<dynamic>[0, 1, 2, 9, 10, 11])) {
      dynamic $index = loop1;
      {
        put(
          $cusps,
          keyOf(remainder(plus($index, 6), 12)),
          callFn(v36_western_houses_normalize, <dynamic>[plus(get($cusps, keyOf($index)), 180)]),
        );
      }
    }
  }
  dynamic $widths = invoke($cusps, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $cusp = arg(argv, 0);
      dynamic $i = arg(argv, 1);
      return callFn(v36_western_houses_normalize, <dynamic>[(get($cusps, keyOf(remainder(plus($i, 1), 12))) - $cusp)]);
    },
  ]);
  if ((truth(
        invoke($widths, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $width = arg(argv, 0);
            return either(relation($width, "<", 1e-7), () => relation($width, ">=", 180));
          },
        ]),
      ) ||
      truth(
        relation(
          invoke(mathClass, "abs", <dynamic>[
            (invoke($widths, "reduce", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $a = arg(argv, 0);
                    dynamic $b = arg(argv, 1);
                    return plus($a, $b);
                  },
                  0,
                ]) -
                360),
          ]),
          ">",
          0.000001,
        ),
      ))) {
    return <String, dynamic>{"status": "invalid_house_order", "system": $system};
  }
  return <String, dynamic>{"status": "ready", "system": $system, "cusps": $cusps, ...fields($angles)};
  return absent;
}

dynamic v36_western_houses_zodiacalHouse(dynamic self, List argv) {
  dynamic $longitude = arg(argv, 0);
  dynamic $cusps = arg(argv, 1);
  if ((!truth(invoke(numberFn, "isFinite", <dynamic>[$longitude])) || truth((get($cusps, "length") != 12)))) {
    throw construct(errorFn, <dynamic>["Invalid house position"]);
  }
  dynamic $index = invoke($cusps, "findIndex", <dynamic>[
    (dynamic self, List argv) {
      dynamic $cusp = arg(argv, 0);
      dynamic $i = arg(argv, 1);
      return relation(
        callFn(v36_western_houses_normalize, <dynamic>[($longitude - $cusp)]),
        "<",
        callFn(v36_western_houses_normalize, <dynamic>[(get($cusps, keyOf(remainder(plus($i, 1), 12))) - $cusp)]),
      );
    },
  ]);
  if (truth(relation($index, "<", 0))) {
    throw construct(errorFn, <dynamic>["No house position"]);
  }
  return plus($index, 1);
  return absent;
}

dynamic v36_western_houses_readWesternHouseFrame(dynamic self, List argv) {
  dynamic $chart = arg(argv, 0);
  dynamic $birth = callFn(v26_western_progressions_readProgressionBirth, <dynamic>[$chart]);
  if (truth((get($birth, "status") != "ready"))) {
    return $birth;
  }
  dynamic $natal = get(get(get($chart, "western"), "rawResult"), keyOf(0));
  dynamic $obliquity = get(
    callFn(v3_astronomy_e_tilt, <dynamic>[
      callFn(v3_astronomy_MakeTime, <dynamic>[
        construct(dateFn, <dynamic>[get($birth, "birthAt")]),
      ]),
    ]),
    "tobl",
  );
  dynamic $frame = callFn(v36_western_houses_frameFromAngles, <dynamic>[
    get($natal, "ascendant"),
    get($natal, "midheaven"),
    $obliquity,
  ]);
  if (truth((get($frame, "status") != "ready"))) {
    return $frame;
  }
  return <String, dynamic>{
    ...fields($frame),
    "birthAt": get($birth, "birthAt"),
    "geometrySource": get(v36_western_houses_westernHousePolicy, "natalFrame"),
  };
  return absent;
}

dynamic v36_western_houses_progressedHouseFrame(dynamic self, List argv) {
  dynamic $birthAt = arg(argv, 0);
  dynamic $realAt = arg(argv, 1);
  dynamic $natalArmc = arg(argv, 2);
  dynamic $latitude = arg(argv, 3);
  dynamic $symbolicDays =
      ((callFn(v26_western_progressions_progressionEpoch, <dynamic>[$birthAt, $realAt]) - $birthAt) /
      v36_western_houses_day);
  dynamic $whole = invoke(mathClass, "floor", <dynamic>[$symbolicDays]);
  dynamic $fraction = ($symbolicDays - $whole);
  dynamic $first = plus($birthAt, ($whole * v36_western_houses_day));
  dynamic $second = plus($first, v36_western_houses_day);
  dynamic $start =
      (callFn(v3_astronomy_SiderealTime, <dynamic>[
        construct(dateFn, <dynamic>[$first]),
      ]) *
      15);
  dynamic $increment = callFn(v36_western_houses_normalize, <dynamic>[
    ((callFn(v3_astronomy_SiderealTime, <dynamic>[
              construct(dateFn, <dynamic>[$second]),
            ]) *
            15) -
        $start),
  ]);
  if ((truth(relation($increment, "<", 0.8)) || truth(relation($increment, ">", 1.2)))) {
    throw construct(errorFn, <dynamic>["Invalid annual sidereal increment"]);
  }
  dynamic $armc = callFn(v36_western_houses_normalize, <dynamic>[
    plus(
      plus(
        $natalArmc,
        callFn(v36_western_houses_arc, <dynamic>[
          ($start -
              (callFn(v3_astronomy_SiderealTime, <dynamic>[
                    construct(dateFn, <dynamic>[$birthAt]),
                  ]) *
                  15)),
        ]),
      ),
      ($fraction * $increment),
    ),
  ]);
  dynamic $epsilonStart = get(
    callFn(v3_astronomy_e_tilt, <dynamic>[
      callFn(v3_astronomy_MakeTime, <dynamic>[
        construct(dateFn, <dynamic>[$first]),
      ]),
    ]),
    "tobl",
  );
  dynamic $epsilonEnd = get(
    callFn(v3_astronomy_e_tilt, <dynamic>[
      callFn(v3_astronomy_MakeTime, <dynamic>[
        construct(dateFn, <dynamic>[$second]),
      ]),
    ]),
    "tobl",
  );
  dynamic $obliquity = plus($epsilonStart, ($fraction * ($epsilonEnd - $epsilonStart)));
  return <String, dynamic>{
    "armc": $armc,
    "latitude": $latitude,
    "obliquity": $obliquity,
    ...fields(callFn(v36_western_houses_anglesFromFrame, <dynamic>[$armc, $latitude, $obliquity])),
  };
  return absent;
}

dynamic v36_western_houses_scanCircularRegions(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $read = arg(argv, 1);
  dynamic $boundaries = arg(argv, 2);
  dynamic $stepMs = arg(argv, 3);
  dynamic $stations = defaultValue(arg(argv, 4), () => <dynamic>[]);
  if ((((((((!truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "start")])) ||
                              !truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "end")]))) ||
                          truth(relation(get($window, "end"), "<=", get($window, "start")))) ||
                      truth(
                        relation((get($window, "end") - get($window, "start")), ">", (368 * v36_western_houses_day)),
                      )) ||
                  !truth(invoke(numberFn, "isFinite", <dynamic>[$stepMs]))) ||
              truth(relation($stepMs, "<=", 0))) ||
          !truth(get($boundaries, "length"))) ||
      truth(
        invoke($boundaries, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $value = arg(argv, 0);
            return (!truth(invoke(numberFn, "isFinite", <dynamic>[$value])));
          },
        ]),
      ))) {
    throw construct(errorFn, <dynamic>["Invalid cusp scan"]);
  }
  dynamic $points = construct(setFn, <dynamic>[
    <dynamic>[
      get($window, "start"),
      get($window, "end"),
      ...valuesOf(
        invoke($stations, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $at = arg(argv, 0);
            return both(relation(get($window, "start"), "<", $at), () => relation($at, "<", get($window, "end")));
          },
        ]),
      ),
    ],
  ]);
  {
    dynamic $at = plus(get($window, "start"), $stepMs);
    for (; truth(relation($at, "<", get($window, "end"))); ($at = plus($at, $stepMs))) {
      invoke($points, "add", <dynamic>[$at]);
    }
  }
  dynamic $knots = invoke(
    <dynamic>[...valuesOf($points)],
    "sort",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $a = arg(argv, 0);
        dynamic $b = arg(argv, 1);
        return ($a - $b);
      },
    ],
  );
  dynamic $crossings = <dynamic>[];
  {
    dynamic $i = 1;
    for (; truth(relation($i, "<", get($knots, "length"))); ($i++)) {
      dynamic $from = get($knots, keyOf(($i - 1)));
      dynamic $to = get($knots, keyOf($i));
      dynamic $origin = callFn($read, <dynamic>[$from]);
      dynamic $movement = callFn(v36_western_houses_arc, <dynamic>[
        (callFn($read, <dynamic>[$to]) - $origin),
      ]);
      if (truth(relation(invoke(mathClass, "abs", <dynamic>[$movement]), "<", 1e-12))) {
        continue;
      }
      for (final loop2 in valuesOf(invoke($boundaries, "entries", <dynamic>[]))) {
        final temp3 = valuesOf(loop2).toList();
        dynamic $boundaryIndex = arg(temp3, 0);
        dynamic $boundary = arg(temp3, 1);
        {
          dynamic $distance = (truth(relation($movement, ">", 0))
              ? callFn(v36_western_houses_normalize, <dynamic>[($boundary - $origin)])
              : (-callFn(v36_western_houses_normalize, <dynamic>[($origin - $boundary)])));
          if (((truth(relation($movement, ">", 0)) && truth(relation($distance, ">", plus($movement, 1e-9)))) ||
              (truth(relation($movement, "<", 0)) && truth(relation($distance, "<", ($movement - 1e-9)))))) {
            continue;
          }
          dynamic $low = $from;
          dynamic $high = $to;
          if (truth(relation(invoke(mathClass, "abs", <dynamic>[$distance]), ">", 1e-9))) {
            while (truth(
              relation(($high - $low), ">", get(v36_western_houses_westernHousePolicy, "rootToleranceMs")),
            )) {
              dynamic $mid = invoke(mathClass, "floor", <dynamic>[(plus($low, $high) / 2)]);
              dynamic $progress = callFn(v36_western_houses_arc, <dynamic>[
                (callFn($read, <dynamic>[$mid]) - $origin),
              ]);
              if (truth(
                (truth(relation($movement, ">", 0))
                    ? relation($progress, "<", $distance)
                    : relation($progress, ">", $distance)),
              )) {
                ($low = $mid);
              } else {
                ($high = $mid);
              }
            }
          }
          dynamic $at = (truth(relation(invoke(mathClass, "abs", <dynamic>[$distance]), "<=", 1e-9)) ? $from : $high);
          if ((truth(relation($at, "<", get($window, "end"))) &&
              !truth(
                invoke($crossings, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $hit = arg(argv, 0);
                    return both(
                      (get($hit, "boundaryIndex") == $boundaryIndex),
                      () => relation(invoke(mathClass, "abs", <dynamic>[(get($hit, "at") - $at)]), "<=", 1000),
                    );
                  },
                ]),
              ))) {
            invoke($crossings, "push", <dynamic>[
              <String, dynamic>{
                "at": $at,
                "boundaryIndex": $boundaryIndex,
                "direction": (truth(relation($movement, ">", 0)) ? "direct" : "retrograde"),
              },
            ]);
          }
        }
      }
    }
  }
  invoke($crossings, "sort", <dynamic>[
    (dynamic self, List argv) {
      dynamic $a = arg(argv, 0);
      dynamic $b = arg(argv, 1);
      return (get($a, "at") - get($b, "at"));
    },
  ]);
  dynamic $actualCrossings = invoke($crossings, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $hit = arg(argv, 0);
      dynamic $left = fallback(
        invoke($knots, "findLast", <dynamic>[
          (dynamic self, List argv) {
            dynamic $at = arg(argv, 0);
            return relation($at, "<", get($hit, "at"));
          },
        ]),
        () => (get($hit, "at") - 60000),
      );
      dynamic $right = fallback(
        invoke($knots, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $at = arg(argv, 0);
            return relation($at, ">", get($hit, "at"));
          },
        ]),
        () => plus(get($hit, "at"), 60000),
      );
      dynamic $boundary = get($boundaries, keyOf(get($hit, "boundaryIndex")));
      return relation(
        (callFn(v36_western_houses_arc, <dynamic>[
              (callFn($read, <dynamic>[(plus($left, get($hit, "at")) / 2)]) - $boundary),
            ]) *
            callFn(v36_western_houses_arc, <dynamic>[
              (callFn($read, <dynamic>[(plus($right, get($hit, "at")) / 2)]) - $boundary),
            ])),
        "<",
        0,
      );
      return absent;
    },
  ]);
  dynamic $cuts = invoke(
    <dynamic>[
      ...valuesOf(
        construct(setFn, <dynamic>[
          <dynamic>[
            get($window, "start"),
            get($window, "end"),
            ...valuesOf(
              invoke($actualCrossings, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $hit = arg(argv, 0);
                  return get($hit, "at");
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
  return <String, dynamic>{
    "crossings": $actualCrossings,
    "touches": invoke($crossings, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $hit = arg(argv, 0);
        return (!truth(invoke($actualCrossings, "includes", <dynamic>[$hit])));
      },
    ]),
    "intervals": invoke(invoke($cuts, "slice", <dynamic>[0, (-1)]), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $start = arg(argv, 0);
        dynamic $i = arg(argv, 1);
        dynamic $end = get($cuts, keyOf(plus($i, 1)));
        dynamic $longitude = callFn($read, <dynamic>[plus($start, (($end - $start) / 2))]);
        if (truth(
          invoke($boundaries, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $boundary = arg(argv, 0);
              return relation(
                invoke(mathClass, "abs", <dynamic>[
                  callFn(v36_western_houses_arc, <dynamic>[($longitude - $boundary)]),
                ]),
                "<=",
                1e-9,
              );
            },
          ]),
        )) {
          for (final loop4 in valuesOf(<dynamic>[0.25, 0.75])) {
            dynamic $fraction = loop4;
            {
              dynamic $candidate = callFn($read, <dynamic>[plus($start, (($end - $start) * $fraction))]);
              if (truth(
                invoke($boundaries, "every", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $boundary = arg(argv, 0);
                    return relation(
                      invoke(mathClass, "abs", <dynamic>[
                        callFn(v36_western_houses_arc, <dynamic>[($candidate - $boundary)]),
                      ]),
                      ">",
                      1e-9,
                    );
                  },
                ]),
              )) {
                ($longitude = $candidate);
                break;
              }
            }
          }
        }
        return <String, dynamic>{"start": $start, "end": $end, "longitude": $longitude};
        return absent;
      },
    ]),
  };
  return absent;
}

dynamic v36_western_houses_scanProgressedMoonHouses(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $birthAt = arg(argv, 1);
  dynamic $cusps = arg(argv, 2);
  dynamic $scan = callFn(v36_western_houses_scanCircularRegions, <dynamic>[
    $window,
    (dynamic self, List argv) {
      dynamic $at = arg(argv, 0);
      return get(
        callFn(v26_western_progressions_readProgressionPosition, <dynamic>[
          "Moon",
          callFn(v26_western_progressions_progressionEpoch, <dynamic>[$birthAt, $at]),
          $birthAt,
        ]),
        "longitude",
      );
    },
    $cusps,
    (2 * v36_western_houses_day),
  ]);
  dynamic $entries = construct(setFn, <dynamic>[
    invoke(
      invoke(get($scan, "crossings"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $hit = arg(argv, 0);
          return both((get($hit, "boundaryIndex") == 0), () => (get($hit, "direction") == "direct"));
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $hit = arg(argv, 0);
          return get($hit, "at");
        },
      ],
    ),
  ]);
  return invoke(get($scan, "intervals"), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $interval = arg(argv, 0);
      dynamic $house = callFn(v36_western_houses_zodiacalHouse, <dynamic>[get($interval, "longitude"), $cusps]);
      return <String, dynamic>{
        ...fields($interval),
        "house": $house,
        "enteredThroughAscendant": both(
          ($house == 1),
          () => invoke($entries, "has", <dynamic>[get($interval, "start")]),
        ),
      };
      return absent;
    },
  ]);
  return absent;
}

dynamic v36_western_houses_linkMcTenthIntervals(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $cusps = arg(argv, 1);
  dynamic $scan = arg(argv, 2);
  if (((truth((get($cusps, "length") != 12)) ||
          !truth(invoke($cusps, "every", <dynamic>[get(numberFn, "isFinite")]))) ||
      !truth(relation(get($window, "start"), "<", get($window, "end"))))) {
    throw construct(errorFn, <dynamic>["Invalid MC/tenth context"]);
  }
  dynamic $common = <String, dynamic>{
    "profile": get(v36_western_houses_westernHousePolicy, "mcTenthProfile"),
    "mcLongitude": get($cusps, keyOf(9)),
    "natalHouse": 10,
    "houseSystem": "placidus",
    "zodiac": "tropical",
  };
  dynamic $intervals = invoke(get($scan, "intervals"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $interval = arg(argv, 0);
      return (callFn(v36_western_houses_zodiacalHouse, <dynamic>[get($interval, "longitude"), $cusps]) == 10);
    },
  ]);
  if (!truth(get($intervals, "length"))) {
    return <dynamic>[
      <String, dynamic>{
        ...fields($window),
        ...fields($common),
        "inTenth": false,
        "linkedMcInWindow": false,
        "mcContacts": <dynamic>[],
        "clippedStart": true,
        "clippedEnd": true,
      },
    ];
  }
  return invoke($intervals, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $interval = arg(argv, 0);
      dynamic $mcContacts = invoke(
        <dynamic>[
          ...valuesOf(
            invoke(
              invoke(get($scan, "crossings"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $hit = arg(argv, 0);
                  return both(
                    both(
                      both(
                        (get($hit, "boundaryIndex") == 9),
                        () => relation(get($window, "start"), "<=", get($hit, "at")),
                      ),
                      () => relation(get($hit, "at"), "<", get($window, "end")),
                    ),
                    () => either(
                      (get($hit, "at") == get($interval, "start")),
                      () => (get($hit, "at") == get($interval, "end")),
                    ),
                  );
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $hit = arg(argv, 0);
                  return <String, dynamic>{
                    "at": get($hit, "at"),
                    "motion": get($hit, "direction"),
                    "role": (truth((get($hit, "at") == get($interval, "start"))) ? "entering" : "leaving"),
                  };
                },
              ],
            ),
          ),
          ...valuesOf(
            invoke(
              invoke(get($scan, "touches"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $hit = arg(argv, 0);
                  return both(
                    both(
                      (get($hit, "boundaryIndex") == 9),
                      () => relation(get($interval, "start"), "<=", get($hit, "at")),
                    ),
                    () => relation(get($hit, "at"), "<", get($interval, "end")),
                  );
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $hit = arg(argv, 0);
                  return <String, dynamic>{"at": get($hit, "at"), "motion": "stationary", "role": "touching"};
                },
              ],
            ),
          ),
        ],
        "sort",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $a = arg(argv, 0);
            dynamic $b = arg(argv, 1);
            return (get($a, "at") - get($b, "at"));
          },
        ],
      );
      return <String, dynamic>{
        "start": get($interval, "start"),
        "end": get($interval, "end"),
        ...fields($common),
        "inTenth": true,
        "linkedMcInWindow": relation(get($mcContacts, "length"), ">", 0),
        "mcContacts": $mcContacts,
        "clippedStart": both(
          (get($interval, "start") == get($window, "start")),
          () => (!truth(
            invoke(get($scan, "crossings"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $hit = arg(argv, 0);
                return (get($hit, "at") == get($interval, "start"));
              },
            ]),
          )),
        ),
        "clippedEnd": (get($interval, "end") == get($window, "end")),
      };
      return absent;
    },
  ]);
  return absent;
}

dynamic v36_western_houses_buildWesternSourceHouses(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $chart = arg(argv, 1);
  dynamic $motion = arg(argv, 2);
  dynamic $frame = callFn(v36_western_houses_readWesternHouseFrame, <dynamic>[$chart]);
  if (truth((get($frame, "status") != "ready"))) {
    return <String, dynamic>{...fields($frame), "policy": v36_western_houses_westernHousePolicy};
  }
  if (truth(relation(get($window, "start"), "<=", plus(get($frame, "birthAt"), 60000)))) {
    return <String, dynamic>{"status": "before_birth", "policy": v36_western_houses_westernHousePolicy};
  }
  dynamic $placidus = callFn(v36_western_houses_calculateHouseCusps, <dynamic>[
    get($frame, "armc"),
    get($frame, "latitude"),
    get($frame, "obliquity"),
    "placidus",
  ]);
  dynamic $regio = callFn(v36_western_houses_calculateHouseCusps, <dynamic>[
    get($frame, "armc"),
    get($frame, "latitude"),
    get($frame, "obliquity"),
    "regiomontanus",
  ]);
  dynamic $ascendant = (truth((get($placidus, "status") != "ready"))
      ? <dynamic>[]
      : invoke(
          get(
            callFn(v36_western_houses_scanCircularRegions, <dynamic>[
              $window,
              (dynamic self, List argv) {
                dynamic $at = arg(argv, 0);
                return get(
                  callFn(v36_western_houses_progressedHouseFrame, <dynamic>[
                    get($frame, "birthAt"),
                    $at,
                    get($frame, "armc"),
                    get($frame, "latitude"),
                  ]),
                  "ascendant",
                );
              },
              invoke(arrayFn, "from", <dynamic>[
                <String, dynamic>{"length": 36},
                (dynamic self, List argv) {
                  dynamic $_ = arg(argv, 0);
                  dynamic $i = arg(argv, 1);
                  return ($i * 10);
                },
              ]),
              (2 * v36_western_houses_day),
            ]),
            "intervals",
          ),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $item = arg(argv, 0);
              return <String, dynamic>{
                ...fields($item),
                "sign": invoke(mathClass, "floor", <dynamic>[
                  (callFn(v36_western_houses_normalize, <dynamic>[get($item, "longitude")]) / 30),
                ]),
                "decan": plus(
                  invoke(mathClass, "floor", <dynamic>[
                    (remainder(callFn(v36_western_houses_normalize, <dynamic>[get($item, "longitude")]), 30) / 10),
                  ]),
                  1,
                ),
              };
            },
          ],
        ));
  dynamic $moon = (truth((get($placidus, "status") != "ready"))
      ? <dynamic>[]
      : invoke(
          callFn(v36_western_houses_scanProgressedMoonHouses, <dynamic>[
            $window,
            get($frame, "birthAt"),
            get($placidus, "cusps"),
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              final temp5 = arg(argv, 0);
              dynamic $house = get(temp5, "house");
              dynamic $interval = omit(temp5, ["house"]);
              return <String, dynamic>{...fields($interval), "body": "Moon", "natalHouse": $house};
            },
          ],
        ));
  dynamic $transits = invoke(
    <dynamic>["Sun", "Moon", "Mercury", "Venus", "Mars", "Jupiter", "Saturn", "Uranus", "Neptune", "Pluto"],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $body = arg(argv, 0);
        dynamic $cache = construct(mapFn, <dynamic>[]);
        dynamic $read = (dynamic self, List argv) {
          dynamic $at = arg(argv, 0);
          if (!truth(invoke($cache, "has", <dynamic>[$at]))) {
            invoke($cache, "set", <dynamic>[
              $at,
              callFn(v24_solar_transits_readTransitLongitude, <dynamic>[$body, $at]),
            ]);
          }
          return invoke($cache, "get", <dynamic>[$at]);
          return absent;
        };
        dynamic $stations = fallback(
          maybeInvoke(
            maybeGet(
              invoke($motion, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $item = arg(argv, 0);
                  return (get($item, "planet") == $body);
                },
              ]),
              "stations",
            ),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $item = arg(argv, 0);
                return get($item, "at");
              },
            ],
          ),
          () => <dynamic>[],
        );
        dynamic $scan = (truth((get($placidus, "status") == "ready"))
            ? callFn(v36_western_houses_scanCircularRegions, <dynamic>[
                $window,
                $read,
                get($placidus, "cusps"),
                ((get(get(v24_solar_transits_westernSearchPolicy, "sampleHours"), keyOf($body)) *
                        v36_western_houses_day) /
                    24),
                $stations,
              ])
            : <String, dynamic>{"intervals": <dynamic>[], "crossings": <dynamic>[], "touches": <dynamic>[]});
        dynamic $regioHits =
            ((truth((get($regio, "status") == "ready")) &&
                truth(invoke(<dynamic>["Jupiter", "Venus"], "includes", <dynamic>[$body])))
            ? get(
                callFn(v36_western_houses_scanCircularRegions, <dynamic>[
                  $window,
                  $read,
                  <dynamic>[get(get($regio, "cusps"), keyOf(1))],
                  ((get(get(v24_solar_transits_westernSearchPolicy, "sampleHours"), keyOf($body)) *
                          v36_western_houses_day) /
                      24),
                  $stations,
                ]),
                "crossings",
              )
            : <dynamic>[]);
        dynamic $placidusIntervals = (truth((get($placidus, "status") == "ready"))
            ? invoke(get($scan, "intervals"), "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $item = arg(argv, 0);
                  return <String, dynamic>{
                    ...fields($item),
                    "natalHouse": callFn(v36_western_houses_zodiacalHouse, <dynamic>[
                      get($item, "longitude"),
                      get($placidus, "cusps"),
                    ]),
                  };
                },
              ])
            : <dynamic>[]);
        dynamic $sepharialSecondHouse = ((truth(($body == "Saturn")) && truth((get($placidus, "status") == "ready")))
            ? invoke(
                invoke($placidusIntervals, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $interval = arg(argv, 0);
                    return (get($interval, "natalHouse") == 2);
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    final temp6 = arg(argv, 0);
                    dynamic $start = get(temp6, "start");
                    dynamic $end = get(temp6, "end");
                    dynamic $entry = invoke(get($scan, "crossings"), "find", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $hit = arg(argv, 0);
                        return (get($hit, "at") == $start);
                      },
                    ]);
                    dynamic $exit = invoke(get($scan, "crossings"), "find", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $hit = arg(argv, 0);
                        return (get($hit, "at") == $end);
                      },
                    ]);
                    return <String, dynamic>{
                      "start": $start,
                      "end": $end,
                      "secondCuspLongitude": get(get($placidus, "cusps"), keyOf(1)),
                      "enteredThroughSecondCusp": both(
                        (maybeGet($entry, "boundaryIndex") == 1),
                        () => (get($entry, "direction") == "direct"),
                      ),
                      "entryMotion": maybeGet($entry, "direction"),
                      "entryCusp": both($entry, () => plus(get($entry, "boundaryIndex"), 1)),
                      "exitMotion": maybeGet($exit, "direction"),
                      "exitCusp": both($exit, () => plus(get($exit, "boundaryIndex"), 1)),
                    };
                    return absent;
                  },
                ],
              )
            : <dynamic>[]);
        return <String, dynamic>{
          "body": $body,
          "placidusIntervals": $placidusIntervals,
          "regioSecondCusp": $regioHits,
          "sepharialSecondHouse": $sepharialSecondHouse,
          "leoMcTenth": ((truth(($body == "Saturn")) && truth((get($placidus, "status") == "ready")))
              ? callFn(v36_western_houses_linkMcTenthIntervals, <dynamic>[$window, get($placidus, "cusps"), $scan])
              : <dynamic>[]),
        };
        return absent;
      },
    ],
  );
  return <String, dynamic>{
    "status": ((truth((get($placidus, "status") == "ready")) && truth((get($regio, "status") == "ready")))
        ? "ready"
        : "partial"),
    "frame": $frame,
    "placidus": $placidus,
    "regio": $regio,
    "ascendant": $ascendant,
    "moon": $moon,
    "transits": $transits,
    "policy": v36_western_houses_westernHousePolicy,
    "progressionPolicy": get(v26_western_progressions_progressionPolicy, "version"),
  };
  return absent;
}
