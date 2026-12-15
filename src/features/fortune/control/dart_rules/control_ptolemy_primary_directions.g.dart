// GENERATED from src/features/fortune/control/ptolemy-primary-directions.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v62_ptolemy_primary_directions_rad = (get(mathClass, "PI") / 180);
dynamic v62_ptolemy_primary_directions_tolerance = 1e-8;
dynamic v62_ptolemy_primary_directions_normalize = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return remainder(plus(remainder($value, 360), 360), 360);
};
dynamic v62_ptolemy_primary_directions_signed = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return (callFn(v62_ptolemy_primary_directions_normalize, <dynamic>[plus($value, 180)]) - 180);
};
dynamic v62_ptolemy_primary_directions_sourceBodies = <dynamic>[
  "Sun",
  "Moon",
  "Mercury",
  "Venus",
  "Mars",
  "Jupiter",
  "Saturn",
];
dynamic v62_ptolemy_primary_directions_aspects = <dynamic>[
  <dynamic>[0, "conjunction"],
  <dynamic>[60, "sextile"],
  <dynamic>[90, "square"],
  <dynamic>[120, "trine"],
  <dynamic>[180, "opposition"],
  <dynamic>[240, "trine"],
  <dynamic>[270, "square"],
  <dynamic>[300, "sextile"],
];
dynamic v62_ptolemy_primary_directions_ptolemyPrimaryDirectionProfile =
    "ptolemy-iv10-projected-primary-chronocrators-v2";
dynamic v62_ptolemy_primary_directions_temporalPosition(dynamic self, List argv) {
  dynamic $frame = arg(argv, 0);
  dynamic $longitude = arg(argv, 1);
  final temp1 = callFn(v36_western_houses_eclipticEquator, <dynamic>[$longitude, get($frame, "obliquity")]);
  dynamic $rightAscension = get(temp1, "rightAscension");
  dynamic $declination = get(temp1, "declination");
  dynamic $diurnal =
      (math.acos(
        ((-math.tan((get($frame, "latitude") * v62_ptolemy_primary_directions_rad))) *
            math.tan(($declination * v62_ptolemy_primary_directions_rad))),
      ) /
      v62_ptolemy_primary_directions_rad);
  dynamic $upperAngle = callFn(v62_ptolemy_primary_directions_signed, <dynamic>[
    (get($frame, "armc") - $rightAscension),
  ]);
  dynamic $upper = relation(invoke(mathClass, "abs", <dynamic>[$upperAngle]), "<=", $diurnal);
  dynamic $fraction = (truth($upper)
      ? ($upperAngle / $diurnal)
      : (callFn(v62_ptolemy_primary_directions_signed, <dynamic>[plus($upperAngle, 180)]) / (180 - $diurnal)));
  return <String, dynamic>{"meridian": (truth($upper) ? "upper" : "lower"), "fraction": $fraction};
  return absent;
}

dynamic v62_ptolemy_primary_directions_ptolemyPrimaryDirections(dynamic self, List argv) {
  dynamic $frame = arg(argv, 0);
  dynamic $natal = arg(argv, 1);
  dynamic $origins = arg(argv, 2);
  dynamic $table = defaultValue(arg(argv, 3), () => "egyptian");
  dynamic $bodies = invoke(v62_ptolemy_primary_directions_sourceBodies, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $body = arg(argv, 0);
      dynamic $rows = invoke($natal, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "planet") == $body);
        },
      ]);
      dynamic $longitude = maybeGet(get($rows, keyOf(0)), "longitude");
      return ((truth((get($rows, "length") == 1)) && truth(invoke(numberFn, "isFinite", <dynamic>[$longitude])))
          ? <dynamic>[
              <String, dynamic>{
                "body": $body,
                "longitude": callFn(v62_ptolemy_primary_directions_normalize, <dynamic>[
                  callFn(numberFn, <dynamic>[
                    invoke(
                      callFn(v62_ptolemy_primary_directions_normalize, <dynamic>[$longitude]),
                      "toFixed",
                      <dynamic>[10],
                    ),
                  ]),
                ]),
              },
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  if (truth((get($bodies, "length") != get(v62_ptolemy_primary_directions_sourceBodies, "length")))) {
    return <dynamic>[];
  }
  dynamic $termStarts = callFn(v61_ptolemy_natal_rulers_ptolemyTermStarts, <dynamic>[$table]);
  return invoke($origins, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp2 = arg(argv, 0);
      dynamic $origin = get(temp2, "origin");
      dynamic $originLongitude = get(temp2, "longitude");
      if ((truth(($origin != "MC")) &&
          truth(
            relation(
              invoke(mathClass, "abs", <dynamic>[get($frame, "latitude")]),
              ">=",
              ((90 - get($frame, "obliquity")) - v62_ptolemy_primary_directions_tolerance),
            ),
          ))) {
        return <dynamic>[];
      }
      dynamic $temporal = ((truth(($origin == "ASC")) || truth(($origin == "MC")))
          ? absent
          : callFn(v62_ptolemy_primary_directions_temporalPosition, <dynamic>[$frame, $originLongitude]));
      dynamic $polar = (dynamic self, List argv) {
        dynamic $longitude = arg(argv, 0);
        final temp3 = callFn(v36_western_houses_eclipticEquator, <dynamic>[$longitude, get($frame, "obliquity")]);
        dynamic $rightAscension = get(temp3, "rightAscension");
        dynamic $declination = get(temp3, "declination");
        if (truth(($origin == "MC"))) {
          return $rightAscension;
        }
        dynamic $ascensionalDifference =
            (math.asin(
              (math.tan((get($frame, "latitude") * v62_ptolemy_primary_directions_rad)) *
                  math.tan(($declination * v62_ptolemy_primary_directions_rad))),
            ) /
            v62_ptolemy_primary_directions_rad);
        if (!truth($temporal)) {
          return ($rightAscension - $ascensionalDifference);
        }
        return (truth((get($temporal, "meridian") == "upper"))
            ? plus($rightAscension, (get($temporal, "fraction") * plus(90, $ascensionalDifference)))
            : plus(($rightAscension - 180), (get($temporal, "fraction") * (90 - $ascensionalDifference))));
        return absent;
      };
      dynamic $initial = callFn($polar, <dynamic>[$originLongitude]);
      dynamic $arcAt = (dynamic self, List argv) {
        dynamic $longitude = arg(argv, 0);
        dynamic $arc = callFn(v62_ptolemy_primary_directions_normalize, <dynamic>[
          (callFn($polar, <dynamic>[$longitude]) - $initial),
        ]);
        return ((truth(relation($arc, "<", v62_ptolemy_primary_directions_tolerance)) ||
                truth(relation($arc, ">", (360 - v62_ptolemy_primary_directions_tolerance))))
            ? 0
            : $arc);
        return absent;
      };
      dynamic $rays = invoke(
        invoke($bodies, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp4 = arg(argv, 0);
            dynamic $body = get(temp4, "body");
            dynamic $longitude = get(temp4, "longitude");
            return invoke(v62_ptolemy_primary_directions_aspects, "map", <dynamic>[
              (dynamic self, List argv) {
                final temp5 = valuesOf(arg(argv, 0)).toList();
                dynamic $offset = arg(temp5, 0);
                dynamic $aspect = arg(temp5, 1);
                dynamic $rayLongitude = callFn(v62_ptolemy_primary_directions_normalize, <dynamic>[
                  plus($longitude, $offset),
                ]);
                return <String, dynamic>{
                  "body": $body,
                  "aspect": $aspect,
                  "longitude": $rayLongitude,
                  "arc": callFn($arcAt, <dynamic>[$rayLongitude]),
                };
                return absent;
              },
            ]);
          },
        ]),
        "sort",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $a = arg(argv, 0);
            dynamic $b = arg(argv, 1);
            return (get($a, "arc") - get($b, "arc"));
          },
        ],
      );
      dynamic $rayGroups = <dynamic>[];
      for (final loop6 in valuesOf($rays)) {
        dynamic $ray = loop6;
        {
          dynamic $previous = invoke($rayGroups, "at", <dynamic>[(-1)]);
          if ((truth($previous) &&
              truth(
                relation(
                  (get($ray, "arc") - get(get($previous, keyOf(0)), "arc")),
                  "<=",
                  v62_ptolemy_primary_directions_tolerance,
                ),
              ))) {
            invoke($previous, "push", <dynamic>[$ray]);
          } else {
            invoke($rayGroups, "push", <dynamic>[
              <dynamic>[$ray],
            ]);
          }
        }
      }
      dynamic $bounds = invoke(
        invoke($termStarts, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $longitude = arg(argv, 0);
            return <String, dynamic>{
              "longitude": $longitude,
              "arc": callFn($arcAt, <dynamic>[$longitude]),
            };
          },
        ]),
        "sort",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $a = arg(argv, 0);
            dynamic $b = arg(argv, 1);
            return (get($a, "arc") - get($b, "arc"));
          },
        ],
      );
      dynamic $cuts = invoke(
        invoke(
          <dynamic>[
            0,
            ...valuesOf(
              invoke($rayGroups, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $group = arg(argv, 0);
                  return get(get($group, keyOf(0)), "arc");
                },
              ]),
            ),
            ...valuesOf(
              invoke($bounds, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return get($row, "arc");
                },
              ]),
            ),
            360,
          ],
          "sort",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $a = arg(argv, 0);
              dynamic $b = arg(argv, 1);
              return ($a - $b);
            },
          ],
        ),
        "reduce",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $unique = arg(argv, 0);
            dynamic $value = arg(argv, 1);
            if ((!truth(get($unique, "length")) ||
                truth(
                  relation(
                    ($value - invoke($unique, "at", <dynamic>[(-1)])),
                    ">",
                    v62_ptolemy_primary_directions_tolerance,
                  ),
                ))) {
              invoke($unique, "push", <dynamic>[$value]);
            }
            return $unique;
            return absent;
          },
          <dynamic>[],
        ],
      );
      return invoke(invoke($cuts, "slice", <dynamic>[0, (-1)]), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $startArc = arg(argv, 0);
          dynamic $i = arg(argv, 1);
          dynamic $endArc = get($cuts, keyOf(plus($i, 1)));
          dynamic $bound = fallback(
            invoke($bounds, "findLast", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return relation(get($row, "arc"), "<=", plus($startArc, v62_ptolemy_primary_directions_tolerance));
              },
            ]),
            () => invoke($bounds, "at", <dynamic>[(-1)]),
          );
          dynamic $place = callFn(v61_ptolemy_natal_rulers_ptolemyTermAt, <dynamic>[get($bound, "longitude"), $table]);
          dynamic $group = fallback(
            invoke($rayGroups, "findLast", <dynamic>[
              (dynamic self, List argv) {
                dynamic $rays = arg(argv, 0);
                return relation(
                  get(get($rays, keyOf(0)), "arc"),
                  "<=",
                  plus($startArc, v62_ptolemy_primary_directions_tolerance),
                );
              },
            ]),
            () => invoke($rayGroups, "at", <dynamic>[(-1)]),
          );
          dynamic $rulers = <dynamic>[
            ...valuesOf(
              construct(setFn, <dynamic>[
                invoke($group, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $ray = arg(argv, 0);
                    return get($ray, "body");
                  },
                ]),
              ]),
            ),
          ];
          return <String, dynamic>{
            "origin": $origin,
            "startArc": $startArc,
            "endArc": $endArc,
            "temporalMeridian": maybeGet($temporal, "meridian"),
            "temporalHours": both($temporal, () => (6 * get($temporal, "fraction"))),
            "sign": get($place, "sign"),
            "term": get($place, "term"),
            "witnesses": $group,
            "ruler": (truth((get($rulers, "length") == 1)) ? get($rulers, keyOf(0)) : absent),
          };
          return absent;
        },
      ]);
      return absent;
    },
  ]);
  return absent;
}
