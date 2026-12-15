// GENERATED from src/features/fortune/control/lilly-accidental.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v88_lilly_accidental_arc = (dynamic self, List argv) {
  dynamic $n = arg(argv, 0);
  return (remainder(plus(remainder(plus($n, 540), 360), 360), 360) - 180);
};
dynamic v88_lilly_accidental_mainOrbs = <String, dynamic>{
  "Saturn": 10,
  "Jupiter": 12,
  "Mars": 7.5,
  "Sun": 17,
  "Venus": 8,
  "Mercury": 7,
  "Moon": 12.5,
};
dynamic v88_lilly_accidental_alternateOrbs = <String, dynamic>{
  "Saturn": 9,
  "Jupiter": 9,
  "Mars": 7,
  "Sun": 15,
  "Venus": 7,
  "Mercury": 7,
  "Moon": 12,
};
dynamic v88_lilly_accidental_meanArcseconds = <String, dynamic>{
  "Saturn": 121,
  "Jupiter": 299,
  "Mars": 1887,
  "Sun": 3548,
  "Venus": 3548,
  "Mercury": 3548,
  "Moon": 47436,
};
dynamic v88_lilly_accidental_lillyAccidentalPolicy = <String, dynamic>{
  "profile": "lilly-accidental-source-v1",
  "solar": <String, dynamic>{
    "cazimiArcminutes": 17,
    "combustionDegrees": 8.5,
    "beamsDegrees": 17,
    "combustionRequiresSameSign": true,
  },
  "solarExampleConflict": "p113-ten-degree-example-differs-from-eight-and-half-definition-not-used-to-expand-threshold",
  "orbPolicy": "both-printed-columns-separate-half-sum-of-each-body-orb-not-transit-product-orb",
  "motion": "signed-geocentric-longitude-speed-20-minute-central-difference",
  "moonSlowArcminutes": 790,
  "phase": "instantaneous-error-rate-not-a-forecast-of-perfection-or-refranation",
  "application": v89_lilly_application_lillyApplicationPolicy,
  "reception": "lilly-1647-p112-reciprocal-dignities-v1",
  "judgement": "no-total-score-or-well-affected-flag",
};
dynamic v88_lilly_accidental_lillyAspectOrbs(dynamic self, List argv) {
  dynamic $first = arg(argv, 0);
  dynamic $second = arg(argv, 1);
  return <String, dynamic>{
    "mainOrb":
        (plus(get(v88_lilly_accidental_mainOrbs, keyOf($first)), get(v88_lilly_accidental_mainOrbs, keyOf($second))) /
        2),
    "alternateOrb":
        (plus(
          get(v88_lilly_accidental_alternateOrbs, keyOf($first)),
          get(v88_lilly_accidental_alternateOrbs, keyOf($second)),
        ) /
        2),
  };
  return absent;
}

dynamic v88_lilly_accidental_lillyPrintedLongitudeMinute(dynamic self, List argv) {
  dynamic $longitude = arg(argv, 0);
  dynamic $sign = invoke(mathClass, "floor", <dynamic>[($longitude / 30)]);
  return plus(plus($sign, ":"), invoke(mathClass, "round", <dynamic>[(($longitude - ($sign * 30)) * 60)]));
  return absent;
}

dynamic v88_lilly_accidental_validPosition(dynamic self, List argv) {
  dynamic $p = arg(argv, 0);
  return both(
    both(
      both(
        both(
          both(
            $p,
            () => invoke(get(v87_lilly_essential_lillyEssentialPolicy, "planets"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $body = arg(argv, 0);
                return ($body == get($p, "body"));
              },
            ]),
          ),
          () => invoke(numberFn, "isFinite", <dynamic>[get($p, "longitude")]),
        ),
        () => relation(get($p, "longitude"), ">=", 0),
      ),
      () => relation(get($p, "longitude"), "<", 360),
    ),
    () => invoke(numberFn, "isFinite", <dynamic>[get($p, "speed")]),
  );
  return absent;
}

dynamic v88_lilly_accidental_lillySolarCondition(dynamic self, List argv) {
  dynamic $planet = arg(argv, 0);
  dynamic $sun = arg(argv, 1);
  if (((!truth(callFn(v88_lilly_accidental_validPosition, <dynamic>[$planet])) ||
          !truth(callFn(v88_lilly_accidental_validPosition, <dynamic>[$sun]))) ||
      truth((get($sun, "body") != "Sun")))) {
    throw construct(errorFn, <dynamic>["Invalid Lilly solar positions"]);
  }
  if (truth((get($planet, "body") == "Sun"))) {
    return <String, dynamic>{"condition": "not_applicable", "body": get($planet, "body")};
  }
  dynamic $signedDistance = callFn(v88_lilly_accidental_arc, <dynamic>[
    (get($planet, "longitude") - get($sun, "longitude")),
  ]);
  dynamic $separation = invoke(mathClass, "abs", <dynamic>[$signedDistance]);
  dynamic $signDistance = remainder(
    plus(
      (invoke(mathClass, "floor", <dynamic>[(get($planet, "longitude") / 30)]) -
          invoke(mathClass, "floor", <dynamic>[(get($sun, "longitude") / 30)])),
      12,
    ),
    12,
  );
  dynamic $sameSign = ($signDistance == 0);
  dynamic $cazimiDistance = relation($separation, "<=", (17 / 60));
  dynamic $combustionDistance = relation($separation, "<=", 8.5);
  dynamic $beamDistance = relation($separation, "<", 17);
  dynamic $condition = (truth($cazimiDistance)
      ? (truth($sameSign) ? "cazimi" : "cross_sign_cazimi_unresolved")
      : ((truth($combustionDistance) && truth($sameSign))
            ? "combust"
            : (truth($beamDistance) ? "under_beams" : "free_of_beams")));
  dynamic $distanceRate =
      (invoke(mathClass, "sign", <dynamic>[$signedDistance]) * (get($planet, "speed") - get($sun, "speed")));
  return <String, dynamic>{
    "body": get($planet, "body"),
    "condition": $condition,
    "separation": $separation,
    "sameSign": $sameSign,
    "adjacentOrSameSign": invoke(<dynamic>[0, 1, 11], "includes", <dynamic>[$signDistance]),
    "withinCazimiDistance": $cazimiDistance,
    "withinCombustionDistance": $combustionDistance,
    "withinBeamDistance": $beamDistance,
    "definitionExampleConflict": true,
    "distanceRate": $distanceRate,
    "relativePhase":
        ((truth(relation($separation, "<", 1e-9)) ||
            truth(relation(invoke(mathClass, "abs", <dynamic>[($separation - 180)]), "<", 1e-9)))
        ? "at_angle"
        : (truth(relation($distanceRate, "<", (-1e-9)))
              ? "closing"
              : (truth(relation($distanceRate, ">", 1e-9)) ? "opening" : "instantaneous_rate_zero"))),
    "solarSide":
        ((truth(relation($separation, "<", 1e-9)) ||
            truth(relation(invoke(mathClass, "abs", <dynamic>[($separation - 180)]), "<", 1e-9)))
        ? "boundary"
        : (truth(relation($signedDistance, "<", 0)) ? "oriental" : "occidental")),
  };
  return absent;
}

dynamic v88_lilly_accidental_mutualReception(dynamic self, List argv) {
  dynamic $subject = arg(argv, 0);
  dynamic $other = arg(argv, 1);
  dynamic $sect = arg(argv, 2);
  dynamic $receivedByOther = callFn(v87_lilly_essential_lillyEssentialDignities, <dynamic>[
    get($other, "body"),
    get($subject, "longitude"),
  ]);
  dynamic $receivedBySubject = callFn(v87_lilly_essential_lillyEssentialDignities, <dynamic>[
    get($subject, "body"),
    get($other, "longitude"),
  ]);
  dynamic $mutualHouse = both(get($receivedByOther, "domicile"), () => get($receivedBySubject, "domicile"));
  dynamic $mutualExaltation = both(get($receivedByOther, "exalted"), () => get($receivedBySubject, "exalted"));
  dynamic $mutualFace = both(get($receivedByOther, "inOwnFace"), () => get($receivedBySubject, "inOwnFace"));
  dynamic $byDay = both(
    (get($receivedByOther, "triplicityDayLord") == get($other, "body")),
    () => (get($receivedBySubject, "triplicityDayLord") == get($subject, "body")),
  );
  dynamic $byNight = both(
    (get($receivedByOther, "triplicityNightLord") == get($other, "body")),
    () => (get($receivedBySubject, "triplicityNightLord") == get($subject, "body")),
  );
  dynamic $mutualTriplicity = (truth($sect)
      ? (truth(($sect == "day")) ? $byDay : $byNight)
      : (truth(($byDay == $byNight)) ? $byDay : absent));
  dynamic $termSides = <dynamic>[get($receivedByOther, "inOwnTerm"), get($receivedBySubject, "inOwnTerm")];
  dynamic $mutualTerm = (truth(invoke($termSides, "includes", <dynamic>[false]))
      ? false
      : (truth(invoke($termSides, "includes", <dynamic>[absent])) ? absent : true));
  if (!((((truth($mutualHouse) || truth($mutualExaltation)) || truth($mutualFace)) ||
          truth(($mutualTriplicity != false))) ||
      truth(($mutualTerm != false)))) {
    return <dynamic>[];
  }
  return <dynamic>[
    <String, dynamic>{
      "otherBody": get($other, "body"),
      "mutualHouse": $mutualHouse,
      "mutualExaltation": $mutualExaltation,
      "mutualFace": $mutualFace,
      "mutualTriplicity": $mutualTriplicity,
      "triplicityBySect": ((truth($byDay) || truth($byNight))
          ? <String, dynamic>{"day": $byDay, "night": $byNight}
          : absent),
      "mutualTerm": $mutualTerm,
      "termVariantUnresolved": ($mutualTerm == absent),
    },
  ];
  return absent;
}

dynamic v88_lilly_accidental_lillyPlanetConditions(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $positions = arg(argv, 1);
  dynamic $house = arg(argv, 2);
  dynamic $motion = arg(argv, 3);
  dynamic $sect = arg(argv, 4);
  if (((((!truth(
                    invoke(get(v87_lilly_essential_lillyEssentialPolicy, "planets"), "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $p = arg(argv, 0);
                        return ($p == $body);
                      },
                    ]),
                  ) ||
                  truth((get($positions, "length") != 7))) ||
              truth(
                invoke($positions, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $p = arg(argv, 0);
                    return (!truth(callFn(v88_lilly_accidental_validPosition, <dynamic>[$p])));
                  },
                ]),
              )) ||
          truth(
            (get(
                  construct(setFn, <dynamic>[
                    invoke($positions, "map", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $p = arg(argv, 0);
                        return get($p, "body");
                      },
                    ]),
                  ]),
                  "size",
                ) !=
                7),
          )) ||
      (truth(($house != absent)) &&
          ((!truth(invoke(numberFn, "isInteger", <dynamic>[$house])) || truth(relation($house, "<", 1))) ||
              truth(relation($house, ">", 12)))))) {
    throw construct(errorFn, <dynamic>["Invalid Lilly epoch"]);
  }
  dynamic $subject = invoke($positions, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "body") == $body);
    },
  ]);
  dynamic $sun = invoke($positions, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "body") == "Sun");
    },
  ]);
  dynamic $solar = callFn(v88_lilly_accidental_lillySolarCondition, <dynamic>[$subject, $sun]);
  dynamic $actualSign = invoke(mathClass, "floor", <dynamic>[(get($subject, "longitude") / 30)]);
  dynamic $contacts = invoke(
    invoke($positions, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $p = arg(argv, 0);
        return (get($p, "body") != $body);
      },
    ]),
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $other = arg(argv, 0);
        return invoke(v89_lilly_application_lillyMajorAspects, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $aspect = arg(argv, 0);
            dynamic $delta = callFn(v88_lilly_accidental_arc, <dynamic>[
              (get($other, "longitude") - get($subject, "longitude")),
            ]);
            dynamic $separation = invoke(mathClass, "abs", <dynamic>[$delta]);
            dynamic $error = invoke(mathClass, "abs", <dynamic>[($separation - get($aspect, "angle"))]);
            final temp1 = callFn(v88_lilly_accidental_lillyAspectOrbs, <dynamic>[
              get($subject, "body"),
              get($other, "body"),
            ]);
            dynamic $mainOrb = get(temp1, "mainOrb");
            dynamic $alternateOrb = get(temp1, "alternateOrb");
            if (truth(relation($error, ">", invoke(mathClass, "max", <dynamic>[$mainOrb, $alternateOrb])))) {
              return <dynamic>[];
            }
            dynamic $residual = callFn(v88_lilly_accidental_arc, <dynamic>[
              ($delta - (truth(relation($delta, "<", 0)) ? (-get($aspect, "angle")) : get($aspect, "angle"))),
            ]);
            dynamic $errorRate =
                (invoke(mathClass, "sign", <dynamic>[$residual]) * (get($other, "speed") - get($subject, "speed")));
            dynamic $signDifference = invoke(mathClass, "abs", <dynamic>[
              (invoke(mathClass, "floor", <dynamic>[(get($other, "longitude") / 30)]) - $actualSign),
            ]);
            dynamic $signAspectMatches =
                ((invoke(mathClass, "min", <dynamic>[$signDifference, (12 - $signDifference)]) * 30) ==
                get($aspect, "angle"));
            dynamic $phase = (truth(relation($error, "<", 1e-9))
                ? "at_angle"
                : (truth(relation($errorRate, "<", (-1e-9)))
                      ? "closing"
                      : (truth(relation($errorRate, ">", 1e-9)) ? "opening" : "instantaneous_rate_zero")));
            dynamic $application = (((truth($motion) && truth($signAspectMatches)) && truth(($phase == "closing")))
                ? callFn(v89_lilly_application_lillyApplicationSequence, <dynamic>[
                    get($motion, "at"),
                    $subject,
                    $other,
                    get($aspect, "angle"),
                    get($motion, "read"),
                  ])
                : absent);
            dynamic $checksInterposition = either(
              (get($aspect, "type") == "conjunction"),
              () => both(
                either(($body == "Saturn"), () => ($body == "Moon")),
                () => either((get($aspect, "type") == "sextile"), () => (get($aspect, "type") == "trine")),
              ),
            );
            dynamic $interpositions = (((truth($motion) && truth($application)) && truth($checksInterposition))
                ? callFn(v89_lilly_application_lillyApplicationInterpositions, <dynamic>[
                    get($motion, "at"),
                    $subject,
                    $other,
                    $positions,
                    get($motion, "read"),
                    $application,
                    get($aspect, "type"),
                  ])
                : absent);
            return <dynamic>[
              <String, dynamic>{
                "otherBody": get($other, "body"),
                "aspectType": get($aspect, "type"),
                "angle": get($aspect, "angle"),
                "separation": $separation,
                "error": $error,
                "sameDegreeOfSign":
                    (invoke(mathClass, "floor", <dynamic>[remainder(get($other, "longitude"), 30)]) ==
                    invoke(mathClass, "floor", <dynamic>[remainder(get($subject, "longitude"), 30)])),
                "mainOrb": $mainOrb,
                "alternateOrb": $alternateOrb,
                "inMainOrb": relation($error, "<=", $mainOrb),
                "inAlternateOrb": relation($error, "<=", $alternateOrb),
                "orbAgreement":
                    (truth(relation($error, "<=", invoke(mathClass, "min", <dynamic>[$mainOrb, $alternateOrb])))
                    ? "both_columns"
                    : "column_dependent"),
                "signAspectMatches": $signAspectMatches,
                "phase": $phase,
                "application": $application,
                "interpositions": (truth(maybeGet($interpositions, "length")) ? $interpositions : absent),
              },
            ];
            return absent;
          },
        ]);
      },
    ],
  );
  dynamic $receptions = invoke(
    invoke($positions, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $p = arg(argv, 0);
        return (get($p, "body") != $body);
      },
    ]),
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $other = arg(argv, 0);
        return callFn(v88_lilly_accidental_mutualReception, <dynamic>[$subject, $other, $sect]);
      },
    ],
  );
  dynamic $antiscionContacts = invoke(
    invoke($positions, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $p = arg(argv, 0);
        return (get($p, "body") != $body);
      },
    ]),
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $other = arg(argv, 0);
        dynamic $antiscion = remainder((540 - get($other, "longitude")), 360);
        dynamic $contraAntiscion = remainder(plus($antiscion, 180), 360);
        return invoke(
          <dynamic>[
            <String, dynamic>{"kind": "antiscion", "longitude": $antiscion},
            <String, dynamic>{"kind": "contra_antiscion", "longitude": $contraAntiscion},
          ],
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $point = arg(argv, 0);
              if (truth(
                (invoke(mathClass, "floor", <dynamic>[get($subject, "longitude")]) !=
                    invoke(mathClass, "floor", <dynamic>[get($point, "longitude")])),
              )) {
                return <dynamic>[];
              }
              return <dynamic>[
                <String, dynamic>{
                  ...fields($point),
                  "otherBody": get($other, "body"),
                  "distance": invoke(mathClass, "abs", <dynamic>[
                    (get($subject, "longitude") - get($point, "longitude")),
                  ]),
                },
              ];
              return absent;
            },
          ],
        );
        return absent;
      },
    ],
  );
  dynamic $saturn = invoke($positions, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "body") == "Saturn");
    },
  ]);
  dynamic $mars = invoke($positions, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "body") == "Mars");
    },
  ]);
  dynamic $maleficsSameSign = both(
    ($actualSign == invoke(mathClass, "floor", <dynamic>[(get($saturn, "longitude") / 30)])),
    () => ($actualSign == invoke(mathClass, "floor", <dynamic>[(get($mars, "longitude") / 30)])),
  );
  dynamic $besiegement = ((truth(($body == "Saturn")) || truth(($body == "Mars")))
      ? <String, dynamic>{"status": "not_applicable"}
      : (truth($maleficsSameSign)
            ? <String, dynamic>{
                "status": "same_sign_body_example",
                "between": both(
                  relation(
                    get($subject, "longitude"),
                    ">",
                    invoke(mathClass, "min", <dynamic>[get($saturn, "longitude"), get($mars, "longitude")]),
                  ),
                  () => relation(
                    get($subject, "longitude"),
                    "<",
                    invoke(mathClass, "max", <dynamic>[get($saturn, "longitude"), get($mars, "longitude")]),
                  ),
                ),
                "saturnLongitude": get($saturn, "longitude"),
                "marsLongitude": get($mars, "longitude"),
              }
            : <String, dynamic>{"status": "other_configurations_unresolved"}));
  dynamic $meanSpeed = (get(v88_lilly_accidental_meanArcseconds, keyOf(get($subject, "body"))) / 3600);
  dynamic $magnitude = invoke(mathClass, "abs", <dynamic>[get($subject, "speed")]);
  dynamic $moonElongation = (truth(($body == "Moon"))
      ? remainder(plus((get($subject, "longitude") - get($sun, "longitude")), 360), 360)
      : absent);
  dynamic $translations = both(
    $motion,
    () => callFn(v89_lilly_application_lillyTranslationWitnesses, <dynamic>[
      get($motion, "at"),
      get($subject, "body"),
      $positions,
      get($motion, "read"),
      v88_lilly_accidental_lillyAspectOrbs,
    ]),
  );
  return <String, dynamic>{
    "profile": get(v88_lilly_accidental_lillyAccidentalPolicy, "profile"),
    "body": get($subject, "body"),
    "speed": get($subject, "speed"),
    "directFortitudeApplicable": both(($body != "Sun"), () => ($body != "Moon")),
    "motion": (truth(relation(invoke(mathClass, "abs", <dynamic>[get($subject, "speed")]), "<", 1e-9))
        ? "instantaneous_rate_zero"
        : (truth(relation(get($subject, "speed"), "<", 0)) ? "retrograde" : "direct")),
    "sourceMeanSpeed": $meanSpeed,
    "magnitudeComparedToMean":
        (truth(relation(invoke(mathClass, "abs", <dynamic>[($magnitude - $meanSpeed)]), "<", 1e-9))
        ? "equal"
        : (truth(relation($magnitude, ">", $meanSpeed)) ? "faster" : "slower")),
    "moonBelowPrintedSlowThreshold": (truth(($body == "Moon"))
        ? relation(get($subject, "speed"), "<", (790 / 60))
        : absent),
    "moonElongation": $moonElongation,
    "moonLight": (truth(($moonElongation == absent))
        ? absent
        : (truth(relation($moonElongation, "<", 1e-9))
              ? "new_phase"
              : (truth(relation(invoke(mathClass, "abs", <dynamic>[($moonElongation - 180)]), "<", 1e-9))
                    ? "full_phase"
                    : (truth(relation($moonElongation, "<", 180)) ? "increasing" : "decreasing")))),
    "solar": $solar,
    "contacts": $contacts,
    "translations": $translations,
    "antiscionContacts": $antiscionContacts,
    "receptionProfile": get(v88_lilly_accidental_lillyAccidentalPolicy, "reception"),
    "receptions": $receptions,
    "besiegement": $besiegement,
    "house": $house,
    "houseKind": (truth(($house == absent))
        ? absent
        : (truth(invoke(<dynamic>[1, 4, 7, 10], "includes", <dynamic>[$house]))
              ? "angular"
              : (truth(invoke(<dynamic>[2, 5, 8, 11], "includes", <dynamic>[$house])) ? "succedent" : "cadent"))),
    "judgement": "unresolved-overall-condition-fixed-stars-and-future-perfection",
  };
  return absent;
}

dynamic v88_lilly_accidental_housePoints = <String, dynamic>{
  "1": 5,
  "2": 3,
  "3": 1,
  "4": 4,
  "5": 3,
  "6": (-2),
  "7": 4,
  "8": (-2),
  "9": 2,
  "10": 5,
  "11": 4,
  "12": (-5),
};
dynamic v88_lilly_accidental_bookThreeEighthHouseExtraPenalty = 2;
dynamic v88_lilly_accidental_solarPoints = <String, dynamic>{
  "cazimi": 5,
  "combust": (-5),
  "under_beams": (-4),
  "free_of_beams": 5,
  "not_applicable": 0,
  "cross_sign_cazimi_unresolved": absent,
};
dynamic v88_lilly_accidental_helpfulPartilePoints = <String, dynamic>{"conjunction": 5, "trine": 4, "sextile": 3};
dynamic v88_lilly_accidental_difficultPartilePoints = <String, dynamic>{
  "conjunction": (-5),
  "opposition": (-4),
  "square": (-3),
};
dynamic v88_lilly_accidental_fortunateFixedStarPoints = <String, dynamic>{"Regulus": 6, "Spica": 5};
dynamic v88_lilly_accidental_degreesToRadians = (get(mathClass, "PI") / 180);
dynamic v88_lilly_accidental_masPerRadian = (3600000 / v88_lilly_accidental_degreesToRadians);
dynamic v88_lilly_accidental_p115FixedStars = <dynamic>[
  <String, dynamic>{
    "star": "Regulus",
    "ra": (15 * plus(plus(10, (8 / 60)), (22.31099 / 3600))),
    "dec": plus(plus(11, (58 / 60)), (1.9516 / 3600)),
    "pmRa": (-248.73),
    "pmDec": 5.59,
  },
  <String, dynamic>{
    "star": "Spica",
    "ra": (15 * plus(plus(13, (25 / 60)), (11.57937 / 3600))),
    "dec": (-plus(plus(11, (9 / 60)), (40.7501 / 3600))),
    "pmRa": (-42.35),
    "pmDec": (-30.67),
  },
  <String, dynamic>{
    "star": "Algol",
    "ra": (15 * plus(plus(3, (8 / 60)), (10.132 / 3600))),
    "dec": plus(plus(40, (57 / 60)), (20.3 / 3600)),
    "pmRa": 2.39,
    "pmDec": (-1.44),
  },
];
dynamic v88_lilly_accidental_lillyFixedStarPositions(dynamic self, List argv) {
  dynamic $at = arg(argv, 0);
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[
    construct(dateFn, <dynamic>[$at]),
  ]);
  dynamic $years = (get($time, "tt") / 365.25);
  dynamic $rotation = callFn(v3_astronomy_Rotation_EQJ_ECT, <dynamic>[$time]);
  return invoke(v88_lilly_accidental_p115FixedStars, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $star = arg(argv, 0);
      dynamic $ra = (get($star, "ra") * v88_lilly_accidental_degreesToRadians);
      dynamic $dec = (get($star, "dec") * v88_lilly_accidental_degreesToRadians);
      dynamic $cosRa = orbitCos($ra);
      dynamic $sinRa = orbitSin($ra);
      dynamic $cosDec = orbitCos($dec);
      dynamic $sinDec = orbitSin($dec);
      dynamic $east = ((get($star, "pmRa") * $years) / v88_lilly_accidental_masPerRadian);
      dynamic $north = ((get($star, "pmDec") * $years) / v88_lilly_accidental_masPerRadian);
      dynamic $position = construct(v3_astronomy_Vector, <dynamic>[
        ((($cosDec * $cosRa) - ($east * $sinRa)) - (($north * $sinDec) * $cosRa)),
        (plus(($cosDec * $sinRa), ($east * $cosRa)) - (($north * $sinDec) * $sinRa)),
        plus($sinDec, ($north * $cosDec)),
        $time,
      ]);
      final temp2 = callFn(v3_astronomy_SphereFromVector, <dynamic>[
        callFn(v3_astronomy_RotateVector, <dynamic>[$rotation, $position]),
      ]);
      dynamic $lon = get(temp2, "lon");
      dynamic $lat = get(temp2, "lat");
      return <String, dynamic>{"star": get($star, "star"), "longitude": $lon, "latitude": $lat};
      return absent;
    },
  ]);
  return absent;
}

dynamic v88_lilly_accidental_lillyLunarNodes(dynamic self, List argv) {
  dynamic $at = arg(argv, 0);
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[
    construct(dateFn, <dynamic>[$at]),
  ]);
  dynamic $t = (get($time, "tt") / 36525);
  dynamic $omega = plus(
    450160.398036,
    ($t * plus((-6962890.5431), ($t * plus(7.4722, ($t * (0.007702 - (0.00005939 * $t))))))),
  );
  dynamic $normalize = (dynamic self, List argv) {
    dynamic $degrees = arg(argv, 0);
    return remainder(plus(remainder($degrees, 360), 360), 360);
  };
  dynamic $mean = callFn($normalize, <dynamic>[
    (plus($omega, get(callFn(v3_astronomy_e_tilt, <dynamic>[$time]), "dpsi")) / 3600),
  ]);
  final temp3 = callFn(v3_astronomy_RotateState, <dynamic>[
    callFn(v3_astronomy_Rotation_EQJ_ECT, <dynamic>[$time]),
    callFn(v3_astronomy_GeoMoonState, <dynamic>[$time]),
  ]);
  dynamic $x = get(temp3, "x");
  dynamic $y = get(temp3, "y");
  dynamic $z = get(temp3, "z");
  dynamic $vx = get(temp3, "vx");
  dynamic $vy = get(temp3, "vy");
  dynamic $vz = get(temp3, "vz");
  dynamic $osculating = callFn($normalize, <dynamic>[
    ((orbitAtan2((($y * $vz) - ($z * $vy)), (($x * $vz) - ($z * $vx))) * 180) / get(mathClass, "PI")),
  ]);
  return <String, dynamic>{
    "ascending": <String, dynamic>{"mean": $mean, "osculating": $osculating},
    "descending": <String, dynamic>{
      "mean": callFn($normalize, <dynamic>[plus($mean, 180)]),
      "osculating": callFn($normalize, <dynamic>[plus($osculating, 180)]),
    },
  };
  return absent;
}

dynamic v88_lilly_accidental_lillyP115Orientation(dynamic self, List argv) {
  dynamic $conditions = arg(argv, 0);
  final temp4 = $conditions;
  dynamic $body = get(temp4, "body");
  dynamic $solar = get(temp4, "solar");
  if ((truth(($body == "Sun")) || truth(($body == "Moon")))) {
    return 0;
  }
  if ((truth((get($solar, "condition") == "not_applicable")) || truth((get($solar, "solarSide") == "boundary")))) {
    return absent;
  }
  dynamic $inferior = either(($body == "Venus"), () => ($body == "Mercury"));
  if ((truth($inferior) && !truth(get($solar, "adjacentOrSameSign")))) {
    return absent;
  }
  return (truth((get($solar, "solarSide") == (truth($inferior) ? "occidental" : "oriental"))) ? 2 : (-2));
  return absent;
}

dynamic v88_lilly_accidental_lillyP115Points(dynamic self, List argv) {
  dynamic $essential = arg(argv, 0);
  dynamic $conditions = arg(argv, 1);
  dynamic $lunarNodes = arg(argv, 2);
  dynamic $fixedStars = arg(argv, 3);
  dynamic $receivesDomicile = invoke(get($conditions, "receptions"), "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return get($row, "mutualHouse");
    },
  ]);
  dynamic $receivesExaltation = invoke(get($conditions, "receptions"), "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return get($row, "mutualExaltation");
    },
  ]);
  dynamic $ownOrReceivedDomicile = either(get($essential, "domicile"), () => $receivesDomicile);
  dynamic $ownOrReceivedExaltation = either(get($essential, "exalted"), () => $receivesExaltation);
  dynamic $peregrine = ((truth($receivesDomicile) || truth($receivesExaltation))
      ? false
      : (truth((get($essential, "hasEssentialDignity") == absent))
            ? absent
            : (!truth(get($essential, "hasEssentialDignity")))));
  dynamic $partileContacts = invoke(get($conditions, "contacts"), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $contact = arg(argv, 0);
      if ((!truth(get($contact, "signAspectMatches")) || !truth(get($contact, "sameDegreeOfSign")))) {
        return <dynamic>[];
      }
      dynamic $weights =
          (truth(invoke(<dynamic>["Jupiter", "Venus"], "includes", <dynamic>[get($contact, "otherBody")]))
          ? v88_lilly_accidental_helpfulPartilePoints
          : (truth(invoke(<dynamic>["Saturn", "Mars"], "includes", <dynamic>[get($contact, "otherBody")]))
                ? v88_lilly_accidental_difficultPartilePoints
                : absent));
      dynamic $points = maybeGet($weights, keyOf(get($contact, "aspectType")));
      return (truth(($points == absent))
          ? <dynamic>[]
          : <dynamic>[
              <String, dynamic>{
                "body": get($contact, "otherBody"),
                "aspect": get($contact, "aspectType"),
                "points": $points,
              },
            ]);
      return absent;
    },
  ]);
  dynamic $nodeContact = (dynamic self, List argv) {
    dynamic $node = arg(argv, 0);
    dynamic $points = arg(argv, 1);
    dynamic $degree = invoke(mathClass, "floor", <dynamic>[get($essential, "longitude")]);
    dynamic $meanConjunction = ($degree == invoke(mathClass, "floor", <dynamic>[get($node, "mean")]));
    dynamic $osculatingConjunction = ($degree == invoke(mathClass, "floor", <dynamic>[get($node, "osculating")]));
    return <String, dynamic>{
      ...fields($node),
      "meanConjunction": $meanConjunction,
      "osculatingConjunction": $osculatingConjunction,
      "points": (truth(($meanConjunction == $osculatingConjunction))
          ? (truth($meanConjunction) ? $points : 0)
          : absent),
    };
    return absent;
  };
  dynamic $nodeContacts = both(
    $lunarNodes,
    () => <String, dynamic>{
      "ascending": callFn($nodeContact, <dynamic>[get($lunarNodes, "ascending"), 4]),
      "descending": callFn($nodeContact, <dynamic>[get($lunarNodes, "descending"), (-4)]),
    },
  );
  dynamic $fixedStarContacts = maybeInvoke($fixedStars, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $star = arg(argv, 0);
      dynamic $separation = invoke(mathClass, "abs", <dynamic>[
        callFn(v88_lilly_accidental_arc, <dynamic>[(get($star, "longitude") - get($essential, "longitude"))]),
      ]);
      dynamic $samePrintedMinute =
          (callFn(v88_lilly_accidental_lillyPrintedLongitudeMinute, <dynamic>[get($star, "longitude")]) ==
          callFn(v88_lilly_accidental_lillyPrintedLongitudeMinute, <dynamic>[get($essential, "longitude")]));
      dynamic $points = (truth((get($star, "star") == "Algol"))
          ? (truth(relation($separation, "<=", 5)) ? (-5) : 0)
          : (truth($samePrintedMinute)
                ? get(v88_lilly_accidental_fortunateFixedStarPoints, keyOf(get($star, "star")))
                : absent));
      return <String, dynamic>{
        ...fields($star),
        "separation": $separation,
        "sameDegree":
            (invoke(mathClass, "floor", <dynamic>[get($star, "longitude")]) ==
            invoke(mathClass, "floor", <dynamic>[get($essential, "longitude")])),
        "samePrintedMinute": $samePrintedMinute,
        "points": $points,
      };
      return absent;
    },
  ]);
  dynamic $points = <String, dynamic>{
    "domicile": (truth($ownOrReceivedDomicile) ? 5 : 0),
    "exaltation": (truth($ownOrReceivedExaltation) ? 4 : 0),
    "triplicity": (truth((get($essential, "inTriplicity") == absent))
        ? absent
        : (truth(get($essential, "inTriplicity")) ? 3 : 0)),
    "term": (truth((get($essential, "inOwnTerm") == absent)) ? absent : (truth(get($essential, "inOwnTerm")) ? 2 : 0)),
    "face": (truth(get($essential, "inOwnFace")) ? 1 : 0),
    "detriment": (truth(get($essential, "detriment")) ? (-5) : 0),
    "fall": (truth(get($essential, "fall")) ? (-4) : 0),
    "peregrine": (truth(($peregrine == absent)) ? absent : (truth($peregrine) ? (-5) : 0)),
    "house": (truth((get($conditions, "house") == absent))
        ? absent
        : get(v88_lilly_accidental_housePoints, keyOf(get($conditions, "house")))),
    "direction": (!truth(get($conditions, "directFortitudeApplicable"))
        ? 0
        : get(<String, dynamic>{
            "direct": 4,
            "retrograde": (-5),
            "instantaneous_rate_zero": absent,
          }, keyOf(get($conditions, "motion")))),
    "speed": get(<String, dynamic>{
      "faster": 2,
      "slower": (-2),
      "equal": 0,
    }, keyOf(get($conditions, "magnitudeComparedToMean"))),
    "solar": get(v88_lilly_accidental_solarPoints, keyOf(get(get($conditions, "solar"), "condition"))),
    "orientation": callFn(v88_lilly_accidental_lillyP115Orientation, <dynamic>[$conditions]),
    "moonLight": (truth((get($conditions, "moonLight") == "increasing"))
        ? 2
        : (truth((get($conditions, "moonLight") == "decreasing"))
              ? (-2)
              : (truth((get($conditions, "body") == "Moon")) ? absent : 0))),
    "besiegement": (truth((get(get($conditions, "besiegement"), "status") == "same_sign_body_example"))
        ? (truth(get(get($conditions, "besiegement"), "between")) ? (-5) : 0)
        : (truth((get(get($conditions, "besiegement"), "status") == "not_applicable")) ? 0 : absent)),
  };
  dynamic $known = invoke(
    <dynamic>[
      ...valuesOf(invoke(objectClass, "values", <dynamic>[$points])),
      ...valuesOf(
        invoke($partileContacts, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $contact = arg(argv, 0);
            return get($contact, "points");
          },
        ]),
      ),
      ...valuesOf(
        fallback(
          maybeInvoke($fixedStarContacts, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              return get($contact, "points");
            },
          ]),
          () => <dynamic>[],
        ),
      ),
      maybeGet(maybeGet($nodeContacts, "ascending"), "points"),
      maybeGet(maybeGet($nodeContacts, "descending"), "points"),
    ],
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $value = arg(argv, 0);
        return ($value != absent);
      },
    ],
  );
  return <String, dynamic>{
    "profile": "lilly-book-one-p115-selected-points-v1",
    "points": $points,
    "partileContacts": $partileContacts,
    "nodeContacts": $nodeContacts,
    "fixedStarContacts": $fixedStarContacts,
    "fortitudes": invoke(
      invoke($known, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $value = arg(argv, 0);
          return relation($value, ">", 0);
        },
      ]),
      "reduce",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $sum = arg(argv, 0);
          dynamic $value = arg(argv, 1);
          return plus($sum, $value);
        },
        0,
      ],
    ),
    "debilities": invoke(
      invoke($known, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $value = arg(argv, 0);
          return relation($value, "<", 0);
        },
      ]),
      "reduce",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $sum = arg(argv, 0);
          dynamic $value = arg(argv, 1);
          return ($sum - $value);
        },
        0,
      ],
    ),
  };
  return absent;
}

dynamic v88_lilly_accidental_lillyP745NatalMoonBalance(dynamic self, List argv) {
  dynamic $score = arg(argv, 0);
  dynamic $house = arg(argv, 1);
  final temp5 = $score;
  dynamic $fortitudes = get(temp5, "fortitudes");
  dynamic $debilities = plus(
    get($score, "debilities"),
    (truth(($house == 8)) ? v88_lilly_accidental_bookThreeEighthHouseExtraPenalty : 0),
  );
  return <String, dynamic>{
    "profile": "lilly-book-three-p745-natal-moon-v1",
    "fortitudes": $fortitudes,
    "debilities": $debilities,
    "net": ($fortitudes - $debilities),
  };
  return absent;
}

dynamic v88_lilly_accidental_lillyNatalMoonUpperBalance(dynamic self, List argv) {
  dynamic $conditions = arg(argv, 0);
  dynamic $score = arg(argv, 1);
  final temp6 = $score;
  dynamic $points = get(temp6, "points");
  dynamic $knownPartileDebilities = invoke(get($score, "partileContacts"), "reduce", <dynamic>[
    (dynamic self, List argv) {
      dynamic $sum = arg(argv, 0);
      dynamic $contact = arg(argv, 1);
      return plus($sum, invoke(mathClass, "min", <dynamic>[0, get($contact, "points")]));
    },
    0,
  ]);
  dynamic $algol = fallback(
    maybeGet(
      maybeInvoke(get($score, "fixedStarContacts"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $star = arg(argv, 0);
          return (get($star, "star") == "Algol");
        },
      ]),
      "points",
    ),
    () => 0,
  );
  dynamic $certainNet = plus(
    plus(
      invoke(invoke(objectClass, "values", <dynamic>[$points]), "reduce", <dynamic>[
        (dynamic self, List argv) {
          dynamic $sum = arg(argv, 0);
          dynamic $value = arg(argv, 1);
          return plus($sum, fallback($value, () => 0));
        },
        0,
      ]),
      $knownPartileDebilities,
    ),
    $algol,
  );
  dynamic $possibleDignities = plus(
    (truth((get($points, "triplicity") == absent)) ? 3 : 0),
    (truth((get($points, "term") == absent)) ? 2 : 0),
  );
  dynamic $possibleHelpfulContacts = invoke(
    invoke(get($conditions, "contacts"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $contact = arg(argv, 0);
        return invoke(<dynamic>["Jupiter", "Venus"], "includes", <dynamic>[get($contact, "otherBody")]);
      },
    ]),
    "reduce",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $sum = arg(argv, 0);
        dynamic $contact = arg(argv, 1);
        return plus(
          $sum,
          fallback(get(v88_lilly_accidental_helpfulPartilePoints, keyOf(get($contact, "aspectType"))), () => 0),
        );
      },
      0,
    ],
  );
  dynamic $possibleNodeAndStars = plus(
    plus(4, get(v88_lilly_accidental_fortunateFixedStarPoints, "Regulus")),
    get(v88_lilly_accidental_fortunateFixedStarPoints, "Spica"),
  );
  dynamic $bookOneUpperNet = plus(
    plus(plus($certainNet, $possibleDignities), $possibleHelpfulContacts),
    $possibleNodeAndStars,
  );
  dynamic $bookThreeUpperNet =
      ($bookOneUpperNet -
      (truth((get($conditions, "house") == 8)) ? v88_lilly_accidental_bookThreeEighthHouseExtraPenalty : 0));
  return <String, dynamic>{"bookOneUpperNet": $bookOneUpperNet, "bookThreeUpperNet": $bookThreeUpperNet};
  return absent;
}

dynamic v88_lilly_accidental_lillyNatalMoonDebility(dynamic self, List argv) {
  dynamic $conditions = arg(argv, 0);
  dynamic $score = arg(argv, 1);
  final temp7 = $score;
  dynamic $points = get(temp7, "points");
  if (((((truth((get($conditions, "body") != "Moon")) || truth((get($conditions, "house") == absent))) ||
              (truth((get($points, "detriment") == 0)) && truth((get($points, "fall") == 0)))) ||
          truth((get(get($conditions, "solar"), "condition") != "combust"))) ||
      truth((get($conditions, "moonLight") != "decreasing")))) {
    return absent;
  }
  dynamic $balance = callFn(v88_lilly_accidental_lillyNatalMoonUpperBalance, <dynamic>[$conditions, $score]);
  return <String, dynamic>{
    ...fields($balance),
    "weakInBoth": relation(
      invoke(mathClass, "max", <dynamic>[get($balance, "bookOneUpperNet"), get($balance, "bookThreeUpperNet")]),
      "<",
      0,
    ),
  };
  return absent;
}

dynamic v88_lilly_accidental_lillyNatalMoonWorkedDebility(dynamic self, List argv) {
  dynamic $conditions = arg(argv, 0);
  dynamic $score = arg(argv, 1);
  if (((((truth((get($conditions, "body") != "Moon")) || truth((get($conditions, "house") == absent))) ||
              truth((get(get($conditions, "solar"), "condition") != "under_beams"))) ||
          truth(get(get($conditions, "solar"), "withinCombustionDistance"))) ||
      truth((get($conditions, "moonLight") != "decreasing")))) {
    return absent;
  }
  dynamic $balance = callFn(v88_lilly_accidental_lillyNatalMoonUpperBalance, <dynamic>[$conditions, $score]);
  return <String, dynamic>{
    ...fields($balance),
    "atMostWorkedExample": relation(
      invoke(mathClass, "max", <dynamic>[get($balance, "bookOneUpperNet"), get($balance, "bookThreeUpperNet")]),
      "<=",
      (-4),
    ),
  };
  return absent;
}

dynamic v88_lilly_accidental_lillyP115ConfirmedNodeAndStarFortitudes(dynamic self, List argv) {
  dynamic $score = arg(argv, 0);
  return plus(
    fallback(maybeGet(maybeGet(get($score, "nodeContacts"), "ascending"), "points"), () => 0),
    invoke(fallback(get($score, "fixedStarContacts"), () => <dynamic>[]), "reduce", <dynamic>[
      (dynamic self, List argv) {
        dynamic $sum = arg(argv, 0);
        dynamic $star = arg(argv, 1);
        return plus($sum, invoke(mathClass, "max", <dynamic>[fallback(get($star, "points"), () => 0), 0]));
      },
      0,
    ]),
  );
  return absent;
}

dynamic v88_lilly_accidental_lillyNatalMoonWorkedFortitude(dynamic self, List argv) {
  dynamic $conditions = arg(argv, 0);
  dynamic $score = arg(argv, 1);
  if (((((truth((get($conditions, "body") != "Moon")) || truth((get($conditions, "house") == absent))) ||
              truth((get(get($conditions, "solar"), "condition") != "free_of_beams"))) ||
          truth((get($conditions, "moonLight") == absent))) ||
      truth(
        invoke(get($conditions, "contacts"), "some", <dynamic>[
          (dynamic self, List argv) {
            final temp8 = arg(argv, 0);
            dynamic $otherBody = get(temp8, "otherBody");
            dynamic $aspectType = get(temp8, "aspectType");
            return both(
              invoke(<dynamic>["Mars", "Saturn"], "includes", <dynamic>[$otherBody]),
              () => (get(v88_lilly_accidental_difficultPartilePoints, keyOf($aspectType)) != absent),
            );
          },
        ]),
      ))) {
    return absent;
  }
  final temp9 = $score;
  dynamic $points = get(temp9, "points");
  dynamic $conservativePoints = <String, dynamic>{
    ...fields($points),
    "peregrine": fallback(get($points, "peregrine"), () => (-5)),
    "moonLight": fallback(get($points, "moonLight"), () => (-2)),
    "besiegement": fallback(get($points, "besiegement"), () => (-5)),
  };
  dynamic $supportedNet = plus(
    invoke(invoke(objectClass, "values", <dynamic>[$conservativePoints]), "reduce", <dynamic>[
      (dynamic self, List argv) {
        dynamic $sum = arg(argv, 0);
        dynamic $value = arg(argv, 1);
        return plus($sum, fallback($value, () => 0));
      },
      0,
    ]),
    invoke(get($score, "partileContacts"), "reduce", <dynamic>[
      (dynamic self, List argv) {
        dynamic $sum = arg(argv, 0);
        dynamic $row = arg(argv, 1);
        return plus($sum, get($row, "points"));
      },
      0,
    ]),
  );
  dynamic $descendingNode = fallback(
    maybeGet(maybeGet(get($score, "nodeContacts"), "descending"), "points"),
    () => (-4),
  );
  dynamic $algol = fallback(
    maybeGet(
      maybeInvoke(get($score, "fixedStarContacts"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $star = arg(argv, 0);
          return (get($star, "star") == "Algol");
        },
      ]),
      "points",
    ),
    () => (-5),
  );
  dynamic $bookOneLowerNet = plus(
    plus(plus($supportedNet, $descendingNode), $algol),
    callFn(v88_lilly_accidental_lillyP115ConfirmedNodeAndStarFortitudes, <dynamic>[$score]),
  );
  dynamic $bookThreeLowerNet =
      ($bookOneLowerNet -
      (truth((get($conditions, "house") == 8)) ? v88_lilly_accidental_bookThreeEighthHouseExtraPenalty : 0));
  return <String, dynamic>{
    "bookOneLowerNet": $bookOneLowerNet,
    "bookThreeLowerNet": $bookThreeLowerNet,
    "atLeastWorkedExample": relation(
      invoke(mathClass, "min", <dynamic>[$bookOneLowerNet, $bookThreeLowerNet]),
      ">=",
      3,
    ),
  };
  return absent;
}

dynamic v88_lilly_accidental_lillyVenusFortitudeAtReturn(dynamic self, List argv) {
  dynamic $essential = arg(argv, 0);
  dynamic $conditions = arg(argv, 1);
  dynamic $score = arg(argv, 2);
  dynamic $eighthHouseWitness = arg(argv, 3);
  final temp10 = $score;
  dynamic $points = get(temp10, "points");
  dynamic $workedEighthHouse = both((get($conditions, "house") == 8), () => ($eighthHouseWitness != absent));
  dynamic $supportedHouse = either(
    relation(fallback(get($points, "house"), () => 0), ">", 0),
    () => $workedEighthHouse,
  );
  dynamic $supportedSolarCondition = either(
    (get(get($conditions, "solar"), "condition") == "free_of_beams"),
    () => (get(get($conditions, "solar"), "condition") == "cazimi"),
  );
  dynamic $majorDignity = (truth($workedEighthHouse)
      ? plus((truth(get($essential, "domicile")) ? 5 : 0), (truth(get($essential, "exalted")) ? 4 : 0))
      : plus(get($points, "domicile"), get($points, "exaltation")));
  if ((((((truth((get($conditions, "body") != "Venus")) || !truth($supportedHouse)) || !truth($majorDignity)) ||
              !truth($supportedSolarCondition)) ||
          truth((get($conditions, "motion") != "direct"))) ||
      truth(
        invoke(get($conditions, "contacts"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $contact = arg(argv, 0);
            return both(
              invoke(<dynamic>["Mars", "Saturn"], "includes", <dynamic>[get($contact, "otherBody")]),
              () => (get(v88_lilly_accidental_difficultPartilePoints, keyOf(get($contact, "aspectType"))) != absent),
            );
          },
        ]),
      ))) {
    return absent;
  }
  if (truth($workedEighthHouse)) {
    dynamic $mars = callFn(v88_lilly_accidental_arc, <dynamic>[
      (get($eighthHouseWitness, "marsLongitude") - get($essential, "longitude")),
    ]);
    dynamic $saturn = callFn(v88_lilly_accidental_arc, <dynamic>[
      (get($eighthHouseWitness, "saturnLongitude") - get($essential, "longitude")),
    ]);
    if (((((((((!truth(get($essential, "domicile")) || !truth(get($essential, "inOwnTerm"))) ||
                                truth((get($essential, "termStatus") != "ready"))) ||
                            truth((get(get($conditions, "solar"), "condition") != "cazimi"))) ||
                        truth((get(get($conditions, "solar"), "solarSide") != "occidental"))) ||
                    truth((get($conditions, "magnitudeComparedToMean") != "faster"))) ||
                truth(relation(($mars * $saturn), "<=", 0))) ||
            truth((invoke(mathClass, "abs", <dynamic>[$mars]) == 180))) ||
        truth((invoke(mathClass, "abs", <dynamic>[$saturn]) == 180)))) {
      return absent;
    }
  }
  dynamic $house = (truth($workedEighthHouse) ? (-4) : fallback(get($points, "house"), () => 0));
  dynamic $besiegement = (truth($workedEighthHouse) ? 0 : fallback(get($points, "besiegement"), () => (-5)));
  dynamic $certainNet = plus(
    plus(
      plus(
        plus(
          plus(
            plus(
              plus(
                plus(
                  plus(plus($majorDignity, get($points, "detriment")), get($points, "fall")),
                  fallback(get($points, "triplicity"), () => 0),
                ),
                (truth((get($essential, "termStatus") == "ready")) ? fallback(get($points, "term"), () => 0) : 0),
              ),
              get($points, "face"),
            ),
            $house,
          ),
          fallback(get($points, "direction"), () => 0),
        ),
        fallback(get($points, "speed"), () => (-2)),
      ),
      fallback(get($points, "solar"), () => 0),
    ),
    fallback(get($points, "orientation"), () => (-2)),
  );
  dynamic $descendingNode = fallback(
    maybeGet(maybeGet(get($score, "nodeContacts"), "descending"), "points"),
    () => (-4),
  );
  dynamic $algol = fallback(
    maybeGet(
      maybeInvoke(get($score, "fixedStarContacts"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $star = arg(argv, 0);
          return (get($star, "star") == "Algol");
        },
      ]),
      "points",
    ),
    () => (-5),
  );
  dynamic $partileSupport = invoke(get($score, "partileContacts"), "reduce", <dynamic>[
    (dynamic self, List argv) {
      dynamic $sum = arg(argv, 0);
      dynamic $contact = arg(argv, 1);
      return plus($sum, invoke(mathClass, "max", <dynamic>[get($contact, "points"), 0]));
    },
    0,
  ]);
  dynamic $lowerNet = plus(
    plus(plus(plus(plus($certainNet, $besiegement), $descendingNode), $algol), $partileSupport),
    callFn(v88_lilly_accidental_lillyP115ConfirmedNodeAndStarFortitudes, <dynamic>[$score]),
  );
  return <String, dynamic>{"lowerNet": $lowerNet, "atLeastWorkedExample": relation($lowerNet, ">=", 16)};
  return absent;
}
