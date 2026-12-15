// GENERATED from src/features/fortune/control/leo-natal-aspects.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v69_leo_natal_aspects_leoNatalAspectPolicy = <String, dynamic>{
  "profile": "leo-natal-aspects-1928-support-v1",
  "edition": "leo-1928-fourth-edition-chapter-iv-outer-limits",
  "parallel": "absolute-declination-distance-either-hemisphere",
};
dynamic v69_leo_natal_aspects_leoGreenNatalAspectProfile = "leo-green-1906-natal-aspects-v1";
dynamic v69_leo_natal_aspects_limits = <String, dynamic>{
  "semisextile": 2,
  "semisquare": 4,
  "sextile": 7,
  "square": 8,
  "trine": 8,
  "sesquiquadrate": 4,
  "quincunx": 2,
};
dynamic v69_leo_natal_aspects_readLeoNatalAngularSignGroup(dynamic self, List argv) {
  dynamic $targetId = arg(argv, 0);
  dynamic $positions = arg(argv, 1);
  dynamic $target = invoke($positions, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $position = arg(argv, 0);
      return (get($position, "body") == $targetId);
    },
  ]);
  if (((!truth($target) || truth((get($target, "house") == absent))) ||
      !truth(invoke(<dynamic>[1, 4, 7, 10], "includes", <dynamic>[get($target, "house")])))) {
    return absent;
  }
  dynamic $sign = invoke(mathClass, "floor", <dynamic>[(get($target, "longitude") / 30)]);
  dynamic $bodies = invoke(
    invoke($positions, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $position = arg(argv, 0);
        return both(
          (get($position, "house") == get($target, "house")),
          () => (invoke(mathClass, "floor", <dynamic>[(get($position, "longitude") / 30)]) == $sign),
        );
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $position = arg(argv, 0);
        return get($position, "body");
      },
    ],
  );
  if (truth(relation(get($bodies, "length"), ">=", 4))) {
    return <String, dynamic>{"house": get($target, "house"), "sign": $sign, "bodies": $bodies};
  }
  return absent;
}

dynamic v69_leo_natal_aspects_readLeoCuspApproach(dynamic self, List argv) {
  dynamic $position = arg(argv, 0);
  dynamic $cusps = arg(argv, 1);
  dynamic $fromHouse = get($position, "house");
  if (truth(($fromHouse == absent))) {
    return absent;
  }
  dynamic $nextHouse = plus(remainder($fromHouse, 12), 1);
  dynamic $cuspLongitude = get($cusps, keyOf(($nextHouse - 1)));
  dynamic $distance = remainder(plus(($cuspLongitude - get($position, "longitude")), 360), 360);
  if ((truth(relation($distance, ">", 0)) && truth(relation($distance, "<=", 5)))) {
    return <String, dynamic>{
      "fromHouse": $fromHouse,
      "nextHouse": $nextHouse,
      "cuspLongitude": $cuspLongitude,
      "distance": $distance,
    };
  }
  return absent;
}

dynamic v69_leo_natal_aspects_readLeoAngularCuspApproach(dynamic self, List argv) {
  dynamic $position = arg(argv, 0);
  dynamic $cusps = arg(argv, 1);
  dynamic $approach = callFn(v69_leo_natal_aspects_readLeoCuspApproach, <dynamic>[$position, $cusps]);
  return ((truth($approach) &&
          truth(invoke(<dynamic>[1, 4, 7, 10], "includes", <dynamic>[get($approach, "nextHouse")])))
      ? $approach
      : absent);
  return absent;
}

dynamic v69_leo_natal_aspects_readLeoNatalAspects(dynamic self, List argv) {
  dynamic $first = arg(argv, 0);
  dynamic $second = arg(argv, 1);
  if (truth((get($first, "body") == get($second, "body")))) {
    return <dynamic>[];
  }
  dynamic $luminaries = get(
    invoke(
      <dynamic>[$first, $second],
      "filter",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $p = arg(argv, 0);
          return either((get($p, "body") == "Sun"), () => (get($p, "body") == "Moon"));
        },
      ],
    ),
    "length",
  );
  dynamic $separation = invoke(mathClass, "abs", <dynamic>[
    (remainder(plus((get($first, "longitude") - get($second, "longitude")), 540), 360) - 180),
  ]);
  dynamic $longitude = invoke(v26_western_progressions_progressedAspects, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp1 = arg(argv, 0);
      dynamic $type = get(temp1, "type");
      dynamic $angle = get(temp1, "angle");
      dynamic $orb = ((truth(($type == "conjunction")) || truth(($type == "opposition")))
          ? plus(8, (2 * $luminaries))
          : get(v69_leo_natal_aspects_limits, keyOf($type)));
      dynamic $difference = invoke(mathClass, "abs", <dynamic>[($separation - $angle)]);
      return (truth(relation($difference, "<=", $orb))
          ? <dynamic>[
              <String, dynamic>{"aspect": $type, "difference": $difference, "orb": $orb, "coordinate": "longitude"},
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  dynamic $parallel = invoke(mathClass, "abs", <dynamic>[
    (invoke(mathClass, "abs", <dynamic>[get($first, "declination")]) -
        invoke(mathClass, "abs", <dynamic>[get($second, "declination")])),
  ]);
  return <dynamic>[
    ...valuesOf($longitude),
    ...valuesOf(
      (truth(relation($parallel, "<=", 1))
          ? <dynamic>[
              <String, dynamic>{"aspect": "parallel", "difference": $parallel, "orb": 1, "coordinate": "declination"},
            ]
          : <dynamic>[]),
    ),
  ];
  return absent;
}

dynamic v69_leo_natal_aspects_readLeoGreenNatalAspects(dynamic self, List argv) {
  dynamic $first = arg(argv, 0);
  dynamic $second = arg(argv, 1);
  dynamic $sameSign =
      (invoke(mathClass, "floor", <dynamic>[(get($first, "longitude") / 30)]) ==
      invoke(mathClass, "floor", <dynamic>[(get($second, "longitude") / 30)]));
  return invoke(callFn(v69_leo_natal_aspects_readLeoNatalAspects, <dynamic>[$first, $second]), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return either((get($row, "aspect") != "conjunction"), () => $sameSign);
    },
  ]);
  return absent;
}

dynamic v69_leo_natal_aspects_isLeoGreenStrongNatalLongitude(dynamic self, List argv) {
  dynamic $contact = arg(argv, 0);
  return invoke(
    <dynamic>["conjunction", "square", "trine", "opposition"],
    "includes",
    <dynamic>[get($contact, "aspect")],
  );
  return absent;
}

dynamic v69_leo_natal_aspects_readLeoNatalAspectContacts(dynamic self, List argv) {
  dynamic $positions = arg(argv, 0);
  return invoke($positions, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $first = arg(argv, 0);
      dynamic $index = arg(argv, 1);
      return invoke(invoke($positions, "slice", <dynamic>[plus($index, 1)]), "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $second = arg(argv, 0);
          return invoke(callFn(v69_leo_natal_aspects_readLeoNatalAspects, <dynamic>[$first, $second]), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $aspect = arg(argv, 0);
              return <String, dynamic>{
                ...fields($aspect),
                "first": get($first, "body"),
                "second": get($second, "body"),
              };
            },
          ]);
        },
      ]);
    },
  ]);
  return absent;
}

dynamic v69_leo_natal_aspects_isLeoNatalSquareOrOpposition(dynamic self, List argv) {
  dynamic $contact = arg(argv, 0);
  return either((get($contact, "aspect") == "square"), () => (get($contact, "aspect") == "opposition"));
  return absent;
}

dynamic v69_leo_natal_aspects_isLeoNatalAffliction(dynamic self, List argv) {
  dynamic $contact = arg(argv, 0);
  return either(
    either(
      callFn(v69_leo_natal_aspects_isLeoNatalSquareOrOpposition, <dynamic>[$contact]),
      () => (get($contact, "aspect") == "semisquare"),
    ),
    () => (get($contact, "aspect") == "sesquiquadrate"),
  );
  return absent;
}

dynamic v69_leo_natal_aspects_leoNatalFinancialProfile = "leo-second-house-financial-testimony-v1";
dynamic v69_leo_natal_aspects_isLeoNatalFinancialSupport(dynamic self, List argv) {
  dynamic $contact = arg(argv, 0);
  return either((get($contact, "aspect") == "sextile"), () => (get($contact, "aspect") == "trine"));
  return absent;
}

dynamic v69_leo_natal_aspects_readLeoNatalFinancialAnchors(dynamic self, List argv) {
  dynamic $bodies = arg(argv, 0);
  dynamic $cusps = arg(argv, 1);
  dynamic $secondRuler = callFn(v68_leo_rulership_readLeoSignRuler, <dynamic>[
    invoke(mathClass, "floor", <dynamic>[(get($cusps, keyOf(1)) / 30)]),
  ]);
  dynamic $tenthRuler = callFn(v68_leo_rulership_readLeoSignRuler, <dynamic>[
    invoke(mathClass, "floor", <dynamic>[(get($cusps, keyOf(9)) / 30)]),
  ]);
  dynamic $occupants = invoke($bodies, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $body = arg(argv, 0);
      return (get($body, "house") == 2);
    },
  ]);
  dynamic $financialBodies = (truth(get($occupants, "length"))
      ? $occupants
      : invoke($bodies, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $body = arg(argv, 0);
            return (get($body, "body") == $secondRuler);
          },
        ]));
  dynamic $contacts = (dynamic self, List argv) {
    dynamic $focus = arg(argv, 0);
    return invoke($bodies, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $other = arg(argv, 0);
        return invoke(callFn(v69_leo_natal_aspects_readLeoNatalAspects, <dynamic>[$focus, $other]), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $aspect = arg(argv, 0);
            return <String, dynamic>{"body": get($other, "body"), ...fields($aspect)};
          },
        ]);
      },
    ]);
  };
  dynamic $financialAnchors = invoke($financialBodies, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $body = arg(argv, 0);
      return <String, dynamic>{
        "body": get($body, "body"),
        "house": get($body, "house"),
        "sign": get($body, "sign"),
        "contacts": callFn($contacts, <dynamic>[$body]),
      };
    },
  ]);
  dynamic $generalFinancialPairs = invoke(
    invoke($bodies, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $body = arg(argv, 0);
        return either((get($body, "body") == "Jupiter"), () => (get($body, "body") == "Venus"));
      },
    ]),
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $first = arg(argv, 0);
        return invoke(
          invoke(
            invoke(callFn($contacts, <dynamic>[$first]), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $contact = arg(argv, 0);
                return either((get($contact, "body") == "Saturn"), () => (get($contact, "body") == "Moon"));
              },
            ]),
            "filter",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $contact = arg(argv, 0);
                return either(
                  callFn(v69_leo_natal_aspects_isLeoNatalFinancialSupport, <dynamic>[$contact]),
                  () => callFn(v69_leo_natal_aspects_isLeoNatalSquareOrOpposition, <dynamic>[$contact]),
                );
              },
            ],
          ),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              return <String, dynamic>{
                "first": get($first, "body"),
                ...fields($contact),
                "involvesSecondOrTenthRuler": invoke(
                  <dynamic>[$secondRuler, $tenthRuler],
                  "some",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $ruler = arg(argv, 0);
                      return either(($ruler == get($first, "body")), () => ($ruler == get($contact, "body")));
                    },
                  ],
                ),
              };
            },
          ],
        );
      },
    ],
  );
  return <String, dynamic>{
    "secondRuler": $secondRuler,
    "tenthRuler": $tenthRuler,
    "financialAnchors": $financialAnchors,
    "generalFinancialPairs": $generalFinancialPairs,
    "financeBasis": (truth(get($occupants, "length")) ? "second_house_occupants" : "empty_second_house_ruler"),
  };
  return absent;
}

dynamic v69_leo_natal_aspects_readLeoNatalFinancialTestimonies(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $anchors = invoke(get($natal, "financialAnchors"), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp2 = arg(argv, 0);
      dynamic $first = get(temp2, "body");
      dynamic $contacts = get(temp2, "contacts");
      return invoke($contacts, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $contact = arg(argv, 0);
          return <String, dynamic>{"first": $first, ...fields($contact)};
        },
      ]);
    },
  ]);
  dynamic $candidates = invoke(
    <dynamic>[
      ...valuesOf($anchors),
      ...valuesOf(
        invoke(get($natal, "generalFinancialPairs"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get($row, "involvesSecondOrTenthRuler");
          },
        ]),
      ),
    ],
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $contact = arg(argv, 0);
        return either(
          callFn(v69_leo_natal_aspects_isLeoNatalFinancialSupport, <dynamic>[$contact]),
          () => callFn(v69_leo_natal_aspects_isLeoNatalSquareOrOpposition, <dynamic>[$contact]),
        );
      },
    ],
  );
  dynamic $distinct = construct(mapFn, <dynamic>[]);
  for (final loop3 in valuesOf($candidates)) {
    dynamic $row = loop3;
    {
      dynamic $key = plus(
        plus(
          invoke(invoke(<dynamic>[get($row, "first"), get($row, "body")], "sort", <dynamic>[]), "join", <dynamic>[":"]),
          ":",
        ),
        get($row, "aspect"),
      );
      if (!truth(invoke($distinct, "has", <dynamic>[$key]))) {
        invoke($distinct, "set", <dynamic>[$key, $row]);
      }
    }
  }
  dynamic $financialTestimonies = <dynamic>[...valuesOf(invoke($distinct, "values", <dynamic>[]))];
  dynamic $support = invoke($financialTestimonies, "some", <dynamic>[v69_leo_natal_aspects_isLeoNatalFinancialSupport]);
  dynamic $pressure = invoke($financialTestimonies, "some", <dynamic>[
    v69_leo_natal_aspects_isLeoNatalSquareOrOpposition,
  ]);
  dynamic $natalFinancialState = (truth($support)
      ? (truth($pressure) ? "mixed" : "support")
      : (truth($pressure) ? "pressure" : "none"));
  return <String, dynamic>{"financialTestimonies": $financialTestimonies, "natalFinancialState": $natalFinancialState};
  return absent;
}

dynamic v69_leo_natal_aspects_leoNatalFinancialTargetRoles(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  return <dynamic>[
    ...valuesOf(
      (truth(
            invoke(get($natal, "financialAnchors"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "body") == $target);
              },
            ]),
          )
          ? <dynamic>[get($natal, "financeBasis")]
          : <dynamic>[]),
    ),
    ...valuesOf(
      (truth(
            invoke(get($natal, "generalFinancialPairs"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  get($row, "involvesSecondOrTenthRuler"),
                  () => invoke(<dynamic>[get($row, "first"), get($row, "body")], "includes", <dynamic>[$target]),
                );
              },
            ]),
          )
          ? <dynamic>["named_financial_pair"]
          : <dynamic>[]),
    ),
  ];
  return absent;
}
