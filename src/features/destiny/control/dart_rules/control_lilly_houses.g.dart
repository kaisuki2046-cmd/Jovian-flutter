// GENERATED from src/features/destiny/control/lilly-houses.mjs by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v5_lilly_houses_lillyHouseRuleset = "lilly-1647-longitude-five-degree-v1";
dynamic v5_lilly_houses_signs = invoke("白羊座 金牛座 双子座 巨蟹座 狮子座 处女座 天秤座 天蝎座 射手座 摩羯座 水瓶座 双鱼座", "split", <dynamic>[" "]);
dynamic v5_lilly_houses_domicileLords = invoke(
  "Mars Venus Mercury Moon Sun Mercury Venus Mars Jupiter Saturn Saturn Jupiter",
  "split",
  <dynamic>[" "],
);
dynamic v5_lilly_houses_classicalPlanets = construct(setFn, <dynamic>[v5_lilly_houses_domicileLords]);
dynamic v5_lilly_houses_normalize = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return remainder(plus(remainder($value, 360), 360), 360);
};
dynamic v5_lilly_houses_lillyHouse(dynamic self, List argv) {
  dynamic $longitude = arg(argv, 0);
  dynamic $cusps = arg(argv, 1);
  return callFn(v4_regiomontanus_longitudeHouse, <dynamic>[plus($longitude, 5), $cusps]);
  return absent;
}

dynamic v5_lilly_houses_lillyDomicileRuler(dynamic self, List argv) {
  dynamic $longitude = arg(argv, 0);
  return get(
    v5_lilly_houses_domicileLords,
    keyOf(
      invoke(mathClass, "floor", <dynamic>[
        (callFn(v5_lilly_houses_normalize, <dynamic>[$longitude]) / 30),
      ]),
    ),
  );
  return absent;
}

dynamic v5_lilly_houses_lillyInterceptedSigns(dynamic self, List argv) {
  dynamic $cusps = arg(argv, 0);
  dynamic $house = arg(argv, 1);
  dynamic $cusp = get($cusps, keyOf(($house - 1)));
  dynamic $next = get($cusps, keyOf(remainder($house, 12)));
  dynamic $width = callFn(v5_lilly_houses_normalize, <dynamic>[($next - $cusp)]);
  dynamic $intercepted = <dynamic>[];
  {
    dynamic $signStart = 0;
    for (; truth(relation($signStart, "<", 360)); ($signStart = plus($signStart, 30))) {
      dynamic $offset = callFn(v5_lilly_houses_normalize, <dynamic>[($signStart - $cusp)]);
      if ((truth(relation($offset, ">", 0)) && truth(relation(plus($offset, 30), "<=", $width)))) {
        invoke($intercepted, "push", <dynamic>[($signStart / 30)]);
      }
    }
  }
  return $intercepted;
  return absent;
}

dynamic v5_lilly_houses_lillyInterceptedSignRulers(dynamic self, List argv) {
  dynamic $cusps = arg(argv, 0);
  dynamic $house = arg(argv, 1);
  return <dynamic>[
    ...valuesOf(
      construct(setFn, <dynamic>[
        invoke(callFn(v5_lilly_houses_lillyInterceptedSigns, <dynamic>[$cusps, $house]), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $index = arg(argv, 0);
            return callFn(v5_lilly_houses_lillyDomicileRuler, <dynamic>[($index * 30)]);
          },
        ]),
      ]),
    ),
  ];
  return absent;
}

dynamic v5_lilly_houses_uniqueRows(dynamic self, List argv) {
  dynamic $facts = arg(argv, 0);
  dynamic $kind = arg(argv, 1);
  dynamic $key = arg(argv, 2);
  dynamic $value = arg(argv, 3);
  dynamic $rows = construct(mapFn, <dynamic>[]);
  for (final loop1 in valuesOf(
    invoke($facts, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $fact = arg(argv, 0);
        return (get($fact, "kind") == $kind);
      },
    ]),
  )) {
    dynamic $fact = loop1;
    {
      dynamic $selector = get($fact, keyOf($key));
      if (!truth(invoke($rows, "has", <dynamic>[$selector]))) {
        invoke($rows, "set", <dynamic>[$selector, construct(setFn, <dynamic>[])]);
      }
      invoke(invoke($rows, "get", <dynamic>[$selector]), "add", <dynamic>[get($fact, keyOf($value))]);
    }
  }
  return construct(mapFn, <dynamic>[
    invoke(
      invoke(
        <dynamic>[...valuesOf($rows)],
        "filter",
        <dynamic>[
          (dynamic self, List argv) {
            final temp3 = valuesOf(arg(argv, 0)).toList();
            dynamic $values = arg(temp3, 1);
            return (get($values, "size") == 1);
          },
        ],
      ),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          final temp2 = valuesOf(arg(argv, 0)).toList();
          dynamic $selector = arg(temp2, 0);
          dynamic $values = arg(temp2, 1);
          return <dynamic>[
            $selector,
            get(<dynamic>[...valuesOf($values)], keyOf(0)),
          ];
        },
      ],
    ),
  ]);
  return absent;
}

dynamic v5_lilly_houses_lillyCusps(dynamic self, List argv) {
  dynamic $facts = arg(argv, 0);
  if ((!truth(
        invoke($facts, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $fact = arg(argv, 0);
            return both((get($fact, "kind") == "western_zodiac"), () => (get($fact, "zodiac") == "tropical"));
          },
        ]),
      ) ||
      !truth(
        invoke($facts, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $fact = arg(argv, 0);
            return both(
              (get($fact, "kind") == "western_profile_system"),
              () => (get($fact, "profile") == "regiomontanus"),
            );
          },
        ]),
      ))) {
    return null;
  }
  dynamic $rawCusps = invoke($facts, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $fact = arg(argv, 0);
      return both(
        (get($fact, "kind") == "western_profile_cusp_longitude"),
        () => (get($fact, "profile") == "regiomontanus"),
      );
    },
  ]);
  dynamic $cuspMap = callFn(v5_lilly_houses_uniqueRows, <dynamic>[
    $rawCusps,
    "western_profile_cusp_longitude",
    "house",
    "longitude",
  ]);
  if (truth((get($cuspMap, "size") != 12))) {
    return null;
  }
  dynamic $cusps = invoke(arrayFn, "from", <dynamic>[
    <String, dynamic>{"length": 12},
    (dynamic self, List argv) {
      dynamic $_ = arg(argv, 0);
      dynamic $index = arg(argv, 1);
      return invoke($cuspMap, "get", <dynamic>[plus($index, 1)]);
    },
  ]);
  if ((truth(
        invoke($cusps, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $value = arg(argv, 0);
            return either(
              either((!truth(invoke(numberFn, "isFinite", <dynamic>[$value]))), () => relation($value, "<", 0)),
              () => relation($value, ">=", 360),
            );
          },
        ]),
      ) ||
      truth((callFn(v5_lilly_houses_lillyHouse, <dynamic>[0, $cusps]) == null)))) {
    return null;
  }
  if (truth(
    invoke($facts, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $fact = arg(argv, 0);
        return both(
          both((get($fact, "kind") == "western_profile_house_sign"), () => (get($fact, "profile") == "regiomontanus")),
          () =>
              (get(
                v5_lilly_houses_signs,
                keyOf(invoke(mathClass, "floor", <dynamic>[(get($cusps, keyOf((get($fact, "house") - 1))) / 30)])),
              ) !=
              get($fact, "sign")),
        );
      },
    ]),
  )) {
    return null;
  }
  return $cusps;
  return absent;
}

dynamic v5_lilly_houses_lillyHouseFacts(dynamic self, List argv) {
  dynamic $facts = arg(argv, 0);
  dynamic $cusps = callFn(v5_lilly_houses_lillyCusps, <dynamic>[$facts]);
  if (!truth($cusps)) {
    return <dynamic>[];
  }
  dynamic $longitudes = callFn(v5_lilly_houses_uniqueRows, <dynamic>[
    $facts,
    "planet_longitude",
    "planet",
    "longitude",
  ]);
  dynamic $positions = construct(mapFn, <dynamic>[
    invoke(
      invoke(
        <dynamic>[...valuesOf($longitudes)],
        "filter",
        <dynamic>[
          (dynamic self, List argv) {
            final temp5 = valuesOf(arg(argv, 0)).toList();
            dynamic $planet = arg(temp5, 0);
            dynamic $longitude = arg(temp5, 1);
            return both(
              both(
                both(
                  invoke(v5_lilly_houses_classicalPlanets, "has", <dynamic>[$planet]),
                  () => invoke(numberFn, "isFinite", <dynamic>[$longitude]),
                ),
                () => relation($longitude, ">=", 0),
              ),
              () => relation($longitude, "<", 360),
            );
          },
        ],
      ),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          final temp4 = valuesOf(arg(argv, 0)).toList();
          dynamic $planet = arg(temp4, 0);
          dynamic $longitude = arg(temp4, 1);
          return <dynamic>[
            $planet,
            callFn(v5_lilly_houses_lillyHouse, <dynamic>[$longitude, $cusps]),
          ];
        },
      ],
    ),
  ]);
  dynamic $lords = invoke($cusps, "map", <dynamic>[v5_lilly_houses_lillyDomicileRuler]);
  return <dynamic>[
    <String, dynamic>{"kind": "western_lilly_ruleset", "ruleset": v5_lilly_houses_lillyHouseRuleset},
    ...valuesOf(
      invoke($lords, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $planet = arg(argv, 0);
          dynamic $index = arg(argv, 1);
          return <String, dynamic>{"kind": "western_lilly_house_ruler", "house": plus($index, 1), "planet": $planet};
        },
      ]),
    ),
    ...valuesOf(
      invoke(
        <dynamic>[...valuesOf($positions)],
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            final temp6 = valuesOf(arg(argv, 0)).toList();
            dynamic $planet = arg(temp6, 0);
            dynamic $house = arg(temp6, 1);
            return <String, dynamic>{"kind": "western_lilly_planet_house", "planet": $planet, "house": $house};
          },
        ],
      ),
    ),
    ...valuesOf(
      invoke($lords, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $planet = arg(argv, 0);
          dynamic $index = arg(argv, 1);
          return (truth(invoke($positions, "has", <dynamic>[$planet]))
              ? <dynamic>[
                  <String, dynamic>{
                    "kind": "western_lilly_ruler_house",
                    "house": plus($index, 1),
                    "placedIn": invoke($positions, "get", <dynamic>[$planet]),
                  },
                ]
              : <dynamic>[]);
        },
      ]),
    ),
  ];
  return absent;
}
