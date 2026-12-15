// GENERATED from src/features/fortune/control/ptolemy-natal-rulers.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v61_ptolemy_natal_rulers_radians = (get(mathClass, "PI") / 180);
dynamic v61_ptolemy_natal_rulers_domiciles = <dynamic>[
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
dynamic v61_ptolemy_natal_rulers_exaltations = <dynamic>[
  "Sun",
  "Moon",
  absent,
  "Jupiter",
  absent,
  "Mercury",
  "Saturn",
  absent,
  absent,
  "Mars",
  absent,
  "Venus",
];
dynamic v61_ptolemy_natal_rulers_triplicities = <dynamic>[
  <String, dynamic>{"day": "Sun", "night": "Jupiter"},
  <String, dynamic>{"day": "Venus", "night": "Moon"},
  <String, dynamic>{"day": "Saturn", "night": "Mercury"},
  <String, dynamic>{"day": "Venus", "night": "Moon"},
];
dynamic v61_ptolemy_natal_rulers_egyptianTerms = <dynamic>[
  <dynamic>[
    <dynamic>["Jupiter", 6],
    <dynamic>["Venus", 12],
    <dynamic>["Mercury", 20],
    <dynamic>["Mars", 25],
    <dynamic>["Saturn", 30],
  ],
  <dynamic>[
    <dynamic>["Venus", 8],
    <dynamic>["Mercury", 14],
    <dynamic>["Jupiter", 22],
    <dynamic>["Saturn", 27],
    <dynamic>["Mars", 30],
  ],
  <dynamic>[
    <dynamic>["Mercury", 6],
    <dynamic>["Jupiter", 12],
    <dynamic>["Venus", 17],
    <dynamic>["Mars", 24],
    <dynamic>["Saturn", 30],
  ],
  <dynamic>[
    <dynamic>["Mars", 7],
    <dynamic>["Venus", 13],
    <dynamic>["Mercury", 19],
    <dynamic>["Jupiter", 26],
    <dynamic>["Saturn", 30],
  ],
  <dynamic>[
    <dynamic>["Jupiter", 6],
    <dynamic>["Venus", 11],
    <dynamic>["Saturn", 18],
    <dynamic>["Mercury", 24],
    <dynamic>["Mars", 30],
  ],
  <dynamic>[
    <dynamic>["Mercury", 7],
    <dynamic>["Venus", 17],
    <dynamic>["Jupiter", 21],
    <dynamic>["Mars", 28],
    <dynamic>["Saturn", 30],
  ],
  <dynamic>[
    <dynamic>["Saturn", 6],
    <dynamic>["Mercury", 14],
    <dynamic>["Jupiter", 21],
    <dynamic>["Venus", 28],
    <dynamic>["Mars", 30],
  ],
  <dynamic>[
    <dynamic>["Mars", 7],
    <dynamic>["Venus", 11],
    <dynamic>["Mercury", 19],
    <dynamic>["Jupiter", 24],
    <dynamic>["Saturn", 30],
  ],
  <dynamic>[
    <dynamic>["Jupiter", 12],
    <dynamic>["Venus", 17],
    <dynamic>["Mercury", 21],
    <dynamic>["Saturn", 26],
    <dynamic>["Mars", 30],
  ],
  <dynamic>[
    <dynamic>["Mercury", 7],
    <dynamic>["Jupiter", 14],
    <dynamic>["Venus", 22],
    <dynamic>["Saturn", 26],
    <dynamic>["Mars", 30],
  ],
  <dynamic>[
    <dynamic>["Mercury", 7],
    <dynamic>["Venus", 13],
    <dynamic>["Jupiter", 20],
    <dynamic>["Mars", 25],
    <dynamic>["Saturn", 30],
  ],
  <dynamic>[
    <dynamic>["Venus", 12],
    <dynamic>["Jupiter", 16],
    <dynamic>["Mercury", 19],
    <dynamic>["Mars", 28],
    <dynamic>["Saturn", 30],
  ],
];
dynamic v61_ptolemy_natal_rulers_authorTerms = <dynamic>[
  <dynamic>[
    <dynamic>["Jupiter", 6],
    <dynamic>["Venus", 14],
    <dynamic>["Mercury", 21],
    <dynamic>["Mars", 26],
    <dynamic>["Saturn", 30],
  ],
  <dynamic>[
    <dynamic>["Venus", 8],
    <dynamic>["Mercury", 15],
    <dynamic>["Jupiter", 22],
    <dynamic>["Saturn", 24],
    <dynamic>["Mars", 30],
  ],
  <dynamic>[
    <dynamic>["Mercury", 7],
    <dynamic>["Jupiter", 13],
    <dynamic>["Venus", 20],
    <dynamic>["Mars", 26],
    <dynamic>["Saturn", 30],
  ],
  <dynamic>[
    <dynamic>["Mars", 6],
    <dynamic>["Jupiter", 13],
    <dynamic>["Mercury", 20],
    <dynamic>["Venus", 27],
    <dynamic>["Saturn", 30],
  ],
  <dynamic>[
    <dynamic>["Jupiter", 6],
    <dynamic>["Mercury", 13],
    <dynamic>["Saturn", 19],
    <dynamic>["Venus", 25],
    <dynamic>["Mars", 30],
  ],
  <dynamic>[
    <dynamic>["Mercury", 7],
    <dynamic>["Venus", 13],
    <dynamic>["Jupiter", 18],
    <dynamic>["Saturn", 24],
    <dynamic>["Mars", 30],
  ],
  <dynamic>[
    <dynamic>["Saturn", 6],
    <dynamic>["Venus", 11],
    <dynamic>["Mercury", 16],
    <dynamic>["Jupiter", 24],
    <dynamic>["Mars", 30],
  ],
  <dynamic>[
    <dynamic>["Mars", 6],
    <dynamic>["Venus", 13],
    <dynamic>["Jupiter", 21],
    <dynamic>["Mercury", 27],
    <dynamic>["Saturn", 30],
  ],
  <dynamic>[
    <dynamic>["Jupiter", 8],
    <dynamic>["Venus", 14],
    <dynamic>["Mercury", 19],
    <dynamic>["Saturn", 25],
    <dynamic>["Mars", 30],
  ],
  <dynamic>[
    <dynamic>["Venus", 6],
    <dynamic>["Mercury", 12],
    <dynamic>["Jupiter", 19],
    <dynamic>["Saturn", 25],
    <dynamic>["Mars", 30],
  ],
  <dynamic>[
    <dynamic>["Saturn", 6],
    <dynamic>["Mercury", 12],
    <dynamic>["Venus", 20],
    <dynamic>["Jupiter", 25],
    <dynamic>["Mars", 30],
  ],
  <dynamic>[
    <dynamic>["Venus", 8],
    <dynamic>["Jupiter", 14],
    <dynamic>["Mercury", 20],
    <dynamic>["Mars", 25],
    <dynamic>["Saturn", 30],
  ],
];
dynamic v61_ptolemy_natal_rulers_termTables = <String, dynamic>{
  "egyptian": v61_ptolemy_natal_rulers_egyptianTerms,
  "author": v61_ptolemy_natal_rulers_authorTerms,
};
dynamic v61_ptolemy_natal_rulers_ptolemyNatalRulerPolicy = <String, dynamic>{
  "profile": "ptolemy-robbins-natal-governors-v1",
  "terms": "robbins-I.20-egyptian-half-open-bounds",
  "triplicity": "robbins-I.18-by-natal-sect-with-mars-in-water-and-sect-coruler",
  "sect": "robbins-I.7-natal-geometric-solar-horizon-mercury-signed-longitude-candidate",
};
dynamic v61_ptolemy_natal_rulers_ptolemySignRuler(dynamic self, List argv) {
  dynamic $index = arg(argv, 0);
  if (((!truth(invoke(numberFn, "isInteger", <dynamic>[$index])) || truth(relation($index, "<", 0))) ||
      truth(relation($index, ">", 11)))) {
    throw construct(errorFn, <dynamic>["Invalid time sign"]);
  }
  return get(v61_ptolemy_natal_rulers_domiciles, keyOf($index));
  return absent;
}

dynamic v61_ptolemy_natal_rulers_ptolemyTermStarts(dynamic self, List argv) {
  dynamic $table = arg(argv, 0);
  return invoke(get(v61_ptolemy_natal_rulers_termTables, keyOf($table)), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $bounds = arg(argv, 0);
      dynamic $sign = arg(argv, 1);
      return invoke($bounds, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $_ = arg(argv, 0);
          dynamic $index = arg(argv, 1);
          return plus(($sign * 30), fallback(maybeGet(get($bounds, keyOf(($index - 1))), keyOf(1)), () => 0));
        },
      ]);
    },
  ]);
  return absent;
}

dynamic v61_ptolemy_natal_rulers_termInSign(dynamic self, List argv) {
  dynamic $table = arg(argv, 0);
  dynamic $sign = arg(argv, 1);
  dynamic $degree = arg(argv, 2);
  dynamic $bounds = get(get(v61_ptolemy_natal_rulers_termTables, keyOf($table)), keyOf($sign));
  dynamic $index = invoke($bounds, "findIndex", <dynamic>[
    (dynamic self, List argv) {
      final temp1 = valuesOf(arg(argv, 0)).toList();
      dynamic $end = arg(temp1, 1);
      return relation($degree, "<", $end);
    },
  ]);
  final temp2 = valuesOf(get($bounds, keyOf($index))).toList();
  dynamic $ruler = arg(temp2, 0);
  dynamic $end = arg(temp2, 1);
  return <String, dynamic>{
    "ruler": $ruler,
    "start": fallback(maybeGet(get($bounds, keyOf(($index - 1))), keyOf(1)), () => 0),
    "end": $end,
  };
  return absent;
}

dynamic v61_ptolemy_natal_rulers_ptolemyTermAt(dynamic self, List argv) {
  dynamic $longitude = arg(argv, 0);
  dynamic $table = arg(argv, 1);
  if (((!truth(invoke(numberFn, "isFinite", <dynamic>[$longitude])) || truth(relation($longitude, "<", 0))) ||
      truth(relation($longitude, ">=", 360)))) {
    throw construct(errorFn, <dynamic>["Invalid natal place"]);
  }
  dynamic $sign = invoke(mathClass, "floor", <dynamic>[($longitude / 30)]);
  return <String, dynamic>{
    "sign": $sign,
    "term": callFn(v61_ptolemy_natal_rulers_termInSign, <dynamic>[$table, $sign, ($longitude - ($sign * 30))]),
  };
  return absent;
}

dynamic v61_ptolemy_natal_rulers_ptolemyNatalGovernors(dynamic self, List argv) {
  dynamic $longitude = arg(argv, 0);
  dynamic $natalSect = arg(argv, 1);
  if (((!truth(invoke(numberFn, "isFinite", <dynamic>[$longitude])) || truth(relation($longitude, "<", 0))) ||
      truth(relation($longitude, ">=", 360)))) {
    throw construct(errorFn, <dynamic>["Invalid natal place"]);
  }
  dynamic $sign = invoke(mathClass, "floor", <dynamic>[($longitude / 30)]);
  dynamic $degree = ($longitude - ($sign * 30));
  dynamic $element = remainder($sign, 4);
  dynamic $triplicityRulers = (truth(($element == 3)) ? <dynamic>["Mars"] : <dynamic>[]);
  if (truth($natalSect)) {
    invoke($triplicityRulers, "push", <dynamic>[
      get(get(v61_ptolemy_natal_rulers_triplicities, keyOf($element)), keyOf($natalSect)),
    ]);
  }
  return <String, dynamic>{
    "sign": $sign,
    "degree": $degree,
    "natalSect": $natalSect,
    "domicileRuler": get(v61_ptolemy_natal_rulers_domiciles, keyOf($sign)),
    "exaltationRuler": get(v61_ptolemy_natal_rulers_exaltations, keyOf($sign)),
    "triplicityRulers": $triplicityRulers,
    "term": callFn(v61_ptolemy_natal_rulers_termInSign, <dynamic>["egyptian", $sign, $degree]),
    "authorTerm": callFn(v61_ptolemy_natal_rulers_termInSign, <dynamic>["author", $sign, $degree]),
  };
  return absent;
}

dynamic v61_ptolemy_natal_rulers_ptolemyNatalSect(dynamic self, List argv) {
  dynamic $frame = arg(argv, 0);
  dynamic $epoch = construct(dateFn, <dynamic>[get($frame, "birthAt")]);
  dynamic $sun = callFn(v3_astronomy_EquatorFromVector, <dynamic>[
    callFn(v3_astronomy_RotateVector, <dynamic>[
      callFn(v3_astronomy_Rotation_EQJ_EQD, <dynamic>[$epoch]),
      callFn(v3_astronomy_GeoVector, <dynamic>[get(v3_astronomy_Body, "Sun"), $epoch, true]),
    ]),
  ]);
  dynamic $latitude = (get($frame, "latitude") * v61_ptolemy_natal_rulers_radians);
  dynamic $declination = (get($sun, "dec") * v61_ptolemy_natal_rulers_radians);
  dynamic $sinAltitude = plus(
    (orbitSin($latitude) * orbitSin($declination)),
    ((orbitCos($latitude) * orbitCos($declination)) *
        orbitCos(((get($frame, "armc") - (get($sun, "ra") * 15)) * v61_ptolemy_natal_rulers_radians))),
  );
  return (truth(relation(invoke(mathClass, "abs", <dynamic>[$sinAltitude]), "<=", 1e-10))
      ? absent
      : (truth(relation($sinAltitude, ">", 0)) ? "day" : "night"));
  return absent;
}

dynamic v61_ptolemy_natal_rulers_ptolemyPlanetSect(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $natalLongitude = arg(argv, 1);
  dynamic $natalSun = arg(argv, 2);
  if (((truth(($body == "Sun")) || truth(($body == "Jupiter"))) || truth(($body == "Saturn")))) {
    return "day";
  }
  if (((truth(($body == "Moon")) || truth(($body == "Venus"))) || truth(($body == "Mars")))) {
    return "night";
  }
  if ((truth(($body != "Mercury")) || truth(($natalLongitude == absent)))) {
    return absent;
  }
  dynamic $elongation = (remainder(plus(($natalLongitude - $natalSun), 540), 360) - 180);
  return (truth(relation(invoke(mathClass, "abs", <dynamic>[$elongation]), "<=", 1e-8))
      ? absent
      : (truth(relation($elongation, "<", 0)) ? "day" : "night"));
  return absent;
}

dynamic v61_ptolemy_natal_rulers_ptolemyNatalMercuryHorizon(dynamic self, List argv) {
  dynamic $frame = arg(argv, 0);
  dynamic $epoch = construct(dateFn, <dynamic>[get($frame, "birthAt")]);
  dynamic $longitude =
      (remainder(plus((get($frame, "armc") - (callFn(v3_astronomy_SiderealTime, <dynamic>[$epoch]) * 15)), 540), 360) -
      180);
  dynamic $observer = construct(v3_astronomy_Observer, <dynamic>[get($frame, "latitude"), $longitude, 0]);
  dynamic $day = 86400000;
  dynamic $offset = (($longitude * $day) / 360);
  dynamic $localMidnight = construct(dateFn, <dynamic>[
    ((invoke(mathClass, "floor", <dynamic>[(plus(get($frame, "birthAt"), $offset) / $day)]) * $day) - $offset),
  ]);
  dynamic $sunrise = callFn(v3_astronomy_SearchAltitude, <dynamic>[
    get(v3_astronomy_Body, "Sun"),
    $observer,
    1,
    $localMidnight,
    1,
    0,
  ]);
  dynamic $sunset = callFn(v3_astronomy_SearchAltitude, <dynamic>[
    get(v3_astronomy_Body, "Sun"),
    $observer,
    (-1),
    $localMidnight,
    1,
    0,
  ]);
  if ((!truth($sunrise) || !truth($sunset))) {
    return absent;
  }
  dynamic $mercuryAltitude = (dynamic self, List argv) {
    dynamic $at = arg(argv, 0);
    dynamic $mercury = callFn(v3_astronomy_Equator, <dynamic>[
      get(v3_astronomy_Body, "Mercury"),
      $at,
      $observer,
      true,
      true,
    ]);
    return get(
      callFn(v3_astronomy_Horizon, <dynamic>[$at, $observer, get($mercury, "ra"), get($mercury, "dec")]),
      "altitude",
    );
    return absent;
  };
  dynamic $sunriseAltitude = callFn($mercuryAltitude, <dynamic>[get($sunrise, "date")]);
  dynamic $sunsetAltitude = callFn($mercuryAltitude, <dynamic>[get($sunset, "date")]);
  dynamic $witness = <String, dynamic>{
    "sunriseAt": invoke(get($sunrise, "date"), "toISOString", <dynamic>[]),
    "sunsetAt": invoke(get($sunset, "date"), "toISOString", <dynamic>[]),
    "sunriseAltitude": $sunriseAltitude,
    "sunsetAltitude": $sunsetAltitude,
  };
  if ((truth(relation($sunriseAltitude, ">", 1e-8)) && truth(relation($sunsetAltitude, "<", (-1e-8))))) {
    return <String, dynamic>{"phase": "morning", "sect": "day", ...fields($witness)};
  }
  if ((truth(relation($sunriseAltitude, "<", (-1e-8))) && truth(relation($sunsetAltitude, ">", 1e-8)))) {
    return <String, dynamic>{"phase": "evening", "sect": "night", ...fields($witness)};
  }
  return <String, dynamic>{"phase": "undetermined", "sect": absent, ...fields($witness)};
  return absent;
}

dynamic v61_ptolemy_natal_rulers_ptolemyNatalRulership(dynamic self, List argv) {
  dynamic $governors = arg(argv, 0);
  dynamic $body = arg(argv, 1);
  return invoke(
    <dynamic>[
      (truth((get($governors, "domicileRuler") == $body)) ? "domicile" : ""),
      (truth((get($governors, "exaltationRuler") == $body)) ? "exaltation" : ""),
      (truth(invoke(get($governors, "triplicityRulers"), "includes", <dynamic>[$body])) ? "triplicity" : ""),
      (truth((get(get($governors, "term"), "ruler") == $body)) ? "egyptian_term" : ""),
    ],
    "filter",
    <dynamic>[booleanFn],
  );
  return absent;
}

dynamic v61_ptolemy_natal_rulers_ptolemyNatalPlacementFamiliarities(dynamic self, List argv) {
  dynamic $governors = arg(argv, 0);
  dynamic $body = arg(argv, 1);
  dynamic $common =
      invoke(callFn(v61_ptolemy_natal_rulers_ptolemyNatalRulership, <dynamic>[$governors, $body]), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $role = arg(argv, 0);
          return ($role != "egyptian_term");
        },
      ]);
  dynamic $read = (dynamic self, List argv) {
    dynamic $term = arg(argv, 0);
    dynamic $roles = (truth((get($term, "ruler") == $body)) ? <dynamic>[...valuesOf($common), "term"] : $common);
    return <String, dynamic>{
      "roles": $roles,
      "multiple": (truth(relation(get($roles, "length"), ">=", 2))
          ? true
          : (truth((get($governors, "natalSect") == absent)) ? absent : false)),
    };
    return absent;
  };
  return <String, dynamic>{
    "profile": "robbins-I.23-same-table-familiarities-v1",
    "egyptian": callFn($read, <dynamic>[get($governors, "term")]),
    "author": callFn($read, <dynamic>[get($governors, "authorTerm")]),
  };
  return absent;
}
