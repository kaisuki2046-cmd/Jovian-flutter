// GENERATED from src/features/fortune/control/lilly-essential.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v87_lilly_essential_classical = <dynamic>["Sun", "Moon", "Mercury", "Venus", "Mars", "Jupiter", "Saturn"];
dynamic v87_lilly_essential_houses = <dynamic>[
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
dynamic v87_lilly_essential_exaltations = <dynamic>[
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
dynamic v87_lilly_essential_exaltationOrdinals = <dynamic>[
  19,
  3,
  absent,
  15,
  absent,
  15,
  21,
  absent,
  absent,
  28,
  absent,
  27,
];
dynamic v87_lilly_essential_triplicities = <dynamic>[
  <dynamic>["Sun", "Jupiter"],
  <dynamic>["Venus", "Moon"],
  <dynamic>["Saturn", "Mercury"],
  <dynamic>["Mars", "Mars"],
];
dynamic v87_lilly_essential_termEnds = <dynamic>[
  <dynamic>[6, 14, 21, 26, 30],
  <dynamic>[8, 15, 22, 26, 30],
  <dynamic>[7, 14, 21, 25, 30],
  <dynamic>[6, 13, 20, 27, 30],
  <dynamic>[6, 13, 19, 25, 30],
  <dynamic>[7, 13, 18, 24, 30],
  <dynamic>[6, 11, 19, 24, 30],
  <dynamic>[6, 14, 21, 27, 30],
  <dynamic>[8, 14, 20, 25, 30],
  <dynamic>[6, 12, 19, 25, 30],
  <dynamic>[6, 12, 20, 25, 30],
  <dynamic>[8, 14, 20, 26, 30],
];
dynamic v87_lilly_essential_termLords = <dynamic>[
  <dynamic>["Jupiter", "Venus", "Mercury", "Mars", "Saturn"],
  <dynamic>["Venus", "Mercury", "Jupiter", "Saturn", "Mars"],
  <dynamic>["Mercury", "Jupiter", "Venus", "Saturn", "Mars"],
  <dynamic>["Mars", "Jupiter", "Mercury", "Venus", "Saturn"],
  <dynamic>["Saturn", "Mercury", "Venus", "Jupiter", "Mars"],
  <dynamic>["Mercury", "Venus", "Jupiter", "Saturn", "Mars"],
  <dynamic>["Saturn", "Venus", "Jupiter", "Mercury", "Mars"],
  <dynamic>["Mars", "Jupiter", "Venus", "Mercury", "Saturn"],
  <dynamic>["Jupiter", "Venus", "Mercury", "Saturn", "Mars"],
  <dynamic>["Venus", "Mercury", "Jupiter", "Mars", "Saturn"],
  <dynamic>["Saturn", "Mercury", "Venus", "Jupiter", "Mars"],
  <dynamic>["Venus", "Jupiter", "Mercury", "Mars", "Saturn"],
];
dynamic v87_lilly_essential_faceLords = <dynamic>[
  <dynamic>["Mars", "Sun", "Venus"],
  <dynamic>["Mercury", "Moon", "Saturn"],
  <dynamic>["Jupiter", "Mars", "Sun"],
  <dynamic>["Venus", "Mercury", "Moon"],
  <dynamic>["Saturn", "Jupiter", "Mars"],
  <dynamic>["Sun", "Venus", "Mercury"],
  <dynamic>["Moon", "Saturn", "Jupiter"],
  <dynamic>["Mars", "Sun", "Venus"],
  <dynamic>["Mercury", "Moon", "Saturn"],
  <dynamic>["Jupiter", "Mars", "Sun"],
  <dynamic>["Venus", "Mercury", "Moon"],
  <dynamic>["Saturn", "Jupiter", "Mars"],
];
dynamic v87_lilly_essential_lillyEssentialPolicy = <String, dynamic>{
  "profile": "lilly-1647-essential-prose-v2",
  "zodiac": "tropical",
  "planets": v87_lilly_essential_classical,
  "edition": "wellcome-b30338724-p104-compared-with-ca-william-lilly-and-world-astrology-transcription",
  "bounds": "half-open-from-printed-cumulative-endpoints-no-rounding",
  "waterTriplicity": "mars-day-and-night-not-dorothean",
  "conflicts": <dynamic>[
    "taurus-endpoint-20-vs-26",
    "libra-fourth-term-venus-vs-mercury",
    "sagittarius-mercury-saturn-boundary-19-vs-20",
    "gemini-venus-twenty-first-degree-gap",
  ],
  "termResolution": "same-book-saturn-p57-mars-p65-and-mercury-p77-prose-preserves-table-readings",
  "judgement": "no-strength-score-or-well-affected-shortcut",
};
dynamic v87_lilly_essential_lillyEssentialDignities(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $longitude = arg(argv, 1);
  dynamic $sect = arg(argv, 2);
  if (((((!truth(
                    invoke(v87_lilly_essential_classical, "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $p = arg(argv, 0);
                        return ($p == $body);
                      },
                    ]),
                  ) ||
                  !truth(invoke(numberFn, "isFinite", <dynamic>[$longitude]))) ||
              truth(relation($longitude, "<", 0))) ||
          truth(relation($longitude, ">=", 360))) ||
      (truth(($sect != absent)) && !truth(invoke(<dynamic>["day", "night"], "includes", <dynamic>[$sect]))))) {
    throw construct(errorFn, <dynamic>["Invalid Lilly dignity input"]);
  }
  dynamic $sign = invoke(mathClass, "floor", <dynamic>[($longitude / 30)]);
  dynamic $degree = ($longitude - ($sign * 30));
  dynamic $termIndex = invoke(get(v87_lilly_essential_termEnds, keyOf($sign)), "findIndex", <dynamic>[
    (dynamic self, List argv) {
      dynamic $end = arg(argv, 0);
      return relation($degree, "<", $end);
    },
  ]);
  dynamic $faceIndex = invoke(mathClass, "floor", <dynamic>[($degree / 10)]);
  final temp1 = valuesOf(get(v87_lilly_essential_triplicities, keyOf(remainder($sign, 4)))).toList();
  dynamic $dayLord = arg(temp1, 0);
  dynamic $nightLord = arg(temp1, 1);
  dynamic $termLord = get(get(v87_lilly_essential_termLords, keyOf($sign)), keyOf($termIndex));
  dynamic $sourceDifferences = ((truth(($sign == 1)) && truth(relation($degree, ">=", 20)))
      ? <dynamic>["taurus-endpoint-20-vs-26"]
      : (((truth(($sign == 6)) && truth(relation($degree, ">=", 19))) && truth(relation($degree, "<", 24)))
            ? <dynamic>["libra-fourth-term-venus-vs-mercury"]
            : (((truth(($sign == 8)) && truth(relation($degree, ">=", 19))) && truth(relation($degree, "<", 20)))
                  ? <dynamic>["sagittarius-mercury-saturn-boundary-19-vs-20"]
                  : (((truth(($sign == 2)) && truth(relation($degree, ">=", 20))) && truth(relation($degree, "<", 21)))
                        ? <dynamic>["gemini-venus-twenty-first-degree-gap"]
                        : <dynamic>[]))));
  dynamic $unresolvedTerm = invoke($sourceDifferences, "includes", <dynamic>["gemini-venus-twenty-first-degree-gap"]);
  dynamic $inTriplicity = (truth($sect)
      ? ($body == (truth(($sect == "day")) ? $dayLord : $nightLord))
      : (truth(($dayLord == $nightLord))
            ? ($body == $dayLord)
            : ((truth(($body != $dayLord)) && truth(($body != $nightLord))) ? false : absent)));
  dynamic $inOwnTerm = (((truth($unresolvedTerm) && truth(($body != "Sun"))) && truth(($body != "Moon")))
      ? absent
      : ($body == $termLord));
  dynamic $domicile = ($body == get(v87_lilly_essential_houses, keyOf($sign)));
  dynamic $exalted = ($body == get(v87_lilly_essential_exaltations, keyOf($sign)));
  dynamic $inOwnFace = ($body == get(get(v87_lilly_essential_faceLords, keyOf($sign)), keyOf($faceIndex)));
  dynamic $strengths = <dynamic>[$domicile, $exalted, $inTriplicity, $inOwnTerm, $inOwnFace];
  return <String, dynamic>{
    "profile": get(v87_lilly_essential_lillyEssentialPolicy, "profile"),
    "body": $body,
    "longitude": $longitude,
    "sign": $sign,
    "degree": $degree,
    "sect": $sect,
    "domicile": $domicile,
    "exalted": $exalted,
    "detriment": ($body == get(v87_lilly_essential_houses, keyOf(remainder(plus($sign, 6), 12)))),
    "fall": ($body == get(v87_lilly_essential_exaltations, keyOf(remainder(plus($sign, 6), 12)))),
    "signLord": get(v87_lilly_essential_houses, keyOf($sign)),
    "exaltationLord": get(v87_lilly_essential_exaltations, keyOf($sign)),
    "exaltationOrdinal": get(v87_lilly_essential_exaltationOrdinals, keyOf($sign)),
    "triplicityDayLord": $dayLord,
    "triplicityNightLord": $nightLord,
    "inTriplicity": $inTriplicity,
    "termLord": $termLord,
    "termStart": (truth($termIndex)
        ? get(get(v87_lilly_essential_termEnds, keyOf($sign)), keyOf(($termIndex - 1)))
        : 0),
    "termEnd": get(get(v87_lilly_essential_termEnds, keyOf($sign)), keyOf($termIndex)),
    "termStatus": (truth($unresolvedTerm)
        ? "source_variant"
        : (truth(get($sourceDifferences, "length")) ? "prose_resolved" : "ready")),
    "inOwnTerm": $inOwnTerm,
    "tableTermLord": (((truth(($sign == 6)) && truth(relation($degree, ">=", 19))) && truth(relation($degree, "<", 24)))
        ? "Venus"
        : (((truth(($sign == 8)) && truth(relation($degree, ">=", 19))) && truth(relation($degree, "<", 20)))
              ? "Saturn"
              : $termLord)),
    "faceLord": get(get(v87_lilly_essential_faceLords, keyOf($sign)), keyOf($faceIndex)),
    "faceStart": ($faceIndex * 10),
    "faceEnd": (plus($faceIndex, 1) * 10),
    "inOwnFace": $inOwnFace,
    "hasEssentialDignity": (truth(invoke($strengths, "includes", <dynamic>[true]))
        ? true
        : (truth(invoke($strengths, "includes", <dynamic>[absent])) ? absent : false)),
    "sourceDifferences": $sourceDifferences,
    "judgement": "unresolved-accidental-condition-and-source-favourability",
  };
  return absent;
}
