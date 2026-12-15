// GENERATED from src/features/fortune/control/leo-rulership.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v68_leo_rulership_rulers = <dynamic>[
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
dynamic v68_leo_rulership_sourceBodies = <dynamic>[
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
dynamic v68_leo_rulership_normalize = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return remainder(plus(remainder($value, 360), 360), 360);
};
dynamic v68_leo_rulership_leoRulershipPolicy = <String, dynamic>{
  "profile": "leo-natal-pair-rulership-1928-support-v1",
  "basis": "leo-1928-fourth-edition-explicit-sign-table",
  "houseSystem": "placidus",
  "houseBasis": "actual-natal-cusp-sign-not-occupied-house-or-natural-house-number",
  "edition": "supporting-same-author-edition-not-verified-identical-to-1906",
  "outerBodies": "table-does-not-allot-domiciles; not-zero-ruled-houses-or-modern-assignments",
  "exchange": "reciprocal-sign-domicile-coordinates-not-source-mutual-disposition-or-effective-rescue",
};
dynamic v68_leo_rulership_readLeoSignRuler(dynamic self, List argv) {
  dynamic $sign = arg(argv, 0);
  if (((!truth(invoke(numberFn, "isInteger", <dynamic>[$sign])) || truth(relation($sign, "<", 0))) ||
      truth(relation($sign, ">", 11)))) {
    throw construct(errorFn, <dynamic>["Invalid Leo sign"]);
  }
  return get(v68_leo_rulership_rulers, keyOf($sign));
  return absent;
}

dynamic v68_leo_rulership_readLeoPairRulership(dynamic self, List argv) {
  dynamic $first = arg(argv, 0);
  dynamic $second = arg(argv, 1);
  dynamic $cusps = arg(argv, 2);
  if ((truth(
        invoke(
          <dynamic>[$first, $second],
          "some",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $p = arg(argv, 0);
              return either(
                either(
                  either(
                    (!truth(invoke(v68_leo_rulership_sourceBodies, "includes", <dynamic>[get($p, "body")]))),
                    () => (!truth(invoke(numberFn, "isFinite", <dynamic>[get($p, "longitude")]))),
                  ),
                  () => relation(get($p, "longitude"), "<", 0),
                ),
                () => relation(get($p, "longitude"), ">=", 360),
              );
            },
          ],
        ),
      ) ||
      truth((get($first, "body") == get($second, "body"))))) {
    throw construct(errorFn, <dynamic>["Invalid Leo natal pair"]);
  }
  if ((truth(($cusps != absent)) &&
      (((truth((get($cusps, "length") != 12)) ||
                  !truth(
                    invoke($cusps, "every", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $value = arg(argv, 0);
                        return both(
                          both(invoke(numberFn, "isFinite", <dynamic>[$value]), () => relation($value, ">=", 0)),
                          () => relation($value, "<", 360),
                        );
                      },
                    ]),
                  )) ||
              truth(
                invoke($cusps, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $value = arg(argv, 0);
                    dynamic $i = arg(argv, 1);
                    return relation(
                      callFn(v68_leo_rulership_normalize, <dynamic>[
                        (get($cusps, keyOf(remainder(plus($i, 1), 12))) - $value),
                      ]),
                      "<=",
                      1e-8,
                    );
                  },
                ]),
              )) ||
          truth(
            relation(
              invoke(mathClass, "abs", <dynamic>[
                (invoke($cusps, "reduce", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $sum = arg(argv, 0);
                        dynamic $value = arg(argv, 1);
                        dynamic $i = arg(argv, 2);
                        return plus(
                          $sum,
                          callFn(v68_leo_rulership_normalize, <dynamic>[
                            (get($cusps, keyOf(remainder(plus($i, 1), 12))) - $value),
                          ]),
                        );
                      },
                      0,
                    ]) -
                    360),
              ]),
              ">",
              1e-7,
            ),
          )))) {
    throw construct(errorFn, <dynamic>["Invalid Leo cusp cycle"]);
  }
  dynamic $cuspRulers = maybeInvoke($cusps, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $longitude = arg(argv, 0);
      dynamic $i = arg(argv, 1);
      return <String, dynamic>{
        "house": plus($i, 1),
        "longitude": $longitude,
        "sign": invoke(mathClass, "floor", <dynamic>[($longitude / 30)]),
        "ruler": callFn(v68_leo_rulership_readLeoSignRuler, <dynamic>[
          invoke(mathClass, "floor", <dynamic>[($longitude / 30)]),
        ]),
      };
    },
  ]);
  dynamic $body = (dynamic self, List argv) {
    dynamic $position = arg(argv, 0);
    dynamic $sign = invoke(mathClass, "floor", <dynamic>[(get($position, "longitude") / 30)]);
    dynamic $domicileSigns = invoke(v68_leo_rulership_rulers, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $ruler = arg(argv, 0);
        dynamic $i = arg(argv, 1);
        return (truth(($ruler == get($position, "body"))) ? <dynamic>[$i] : <dynamic>[]);
      },
    ]);
    dynamic $assigned = relation(get($domicileSigns, "length"), ">", 0);
    return <String, dynamic>{
      ...fields($position),
      "sign": $sign,
      "signRuler": callFn(v68_leo_rulership_readLeoSignRuler, <dynamic>[$sign]),
      "domicileSigns": $domicileSigns,
      "tableAssigned": $assigned,
      "status": (!truth($assigned)
          ? "not_allotted_in_supporting_table"
          : (truth($cuspRulers) ? "calculated_from_natal_cusps" : "house_frame_unavailable")),
      "ruledHouses": (truth($assigned)
          ? maybeInvoke($cuspRulers, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "ruler") == get($position, "body"));
              },
            ])
          : absent),
    };
    return absent;
  };
  dynamic $a = callFn($body, <dynamic>[$first]);
  dynamic $b = callFn($body, <dynamic>[$second]);
  return <String, dynamic>{
    "profile": get(v68_leo_rulership_leoRulershipPolicy, "profile"),
    "basis": get(v68_leo_rulership_leoRulershipPolicy, "basis"),
    "houseSystem": get(v68_leo_rulership_leoRulershipPolicy, "houseSystem"),
    "source1906TableVerified": false,
    "houseStatus": (truth($cuspRulers) ? "ready" : "unavailable"),
    "first": $a,
    "second": $b,
    "cuspRulers": $cuspRulers,
    "mutualDomicileExchange": ((truth(get($a, "tableAssigned")) && truth(get($b, "tableAssigned")))
        ? both((get($a, "signRuler") == get($b, "body")), () => (get($b, "signRuler") == get($a, "body")))
        : absent),
    "mutualDispositionInterpretationVerified": false,
    "favourableNatalAspectVerified": false,
    "effectiveBalanceVerified": false,
  };
  return absent;
}
