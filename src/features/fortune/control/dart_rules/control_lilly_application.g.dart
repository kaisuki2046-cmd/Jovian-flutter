// GENERATED from src/features/fortune/control/lilly-application.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v89_lilly_application_day = 86400000;
dynamic v89_lilly_application_arc = (dynamic self, List argv) {
  dynamic $degrees = arg(argv, 0);
  return (remainder(plus(remainder(plus($degrees, 540), 360), 360), 360) - 180);
};
dynamic v89_lilly_application_sign = (dynamic self, List argv) {
  dynamic $longitude = arg(argv, 0);
  return invoke(mathClass, "floor", <dynamic>[($longitude / 30)]);
};
dynamic v89_lilly_application_lillyMajorAspects = <dynamic>[
  <String, dynamic>{"type": "conjunction", "angle": 0},
  <String, dynamic>{"type": "sextile", "angle": 60},
  <String, dynamic>{"type": "square", "angle": 90},
  <String, dynamic>{"type": "trine", "angle": 120},
  <String, dynamic>{"type": "opposition", "angle": 180},
];
dynamic v89_lilly_application_lillyApplicationPolicy = <String, dynamic>{
  "profile": "lilly-same-chart-application-v1",
  "sampleMs": (v89_lilly_application_day / 4),
  "maxDays": 32,
  "toleranceMs": 1000,
};
dynamic v89_lilly_application_bracket(dynamic self, List argv) {
  dynamic $left = arg(argv, 0);
  dynamic $right = arg(argv, 1);
  dynamic $before = arg(argv, 2);
  while (truth(relation(($right - $left), ">", get(v89_lilly_application_lillyApplicationPolicy, "toleranceMs")))) {
    dynamic $mid = invoke(mathClass, "floor", <dynamic>[(plus($left, $right) / 2)]);
    if (truth(callFn($before, <dynamic>[$mid]))) {
      ($left = $mid);
    } else {
      ($right = $mid);
    }
  }
  return $right;
  return absent;
}

dynamic v89_lilly_application_lillyApplicationSequence(dynamic self, List argv) {
  dynamic $at = arg(argv, 0);
  dynamic $subject = arg(argv, 1);
  dynamic $other = arg(argv, 2);
  dynamic $angle = arg(argv, 3);
  dynamic $read = arg(argv, 4);
  dynamic $before = defaultValue(
    arg(argv, 5),
    () => plus($at, (get(v89_lilly_application_lillyApplicationPolicy, "maxDays") * v89_lilly_application_day)),
  );
  dynamic $direction = callFn(v89_lilly_application_arc, <dynamic>[
    (get($other, "longitude") - get($subject, "longitude")),
  ]);
  dynamic $target = (truth(($angle == 180)) ? 180 : (invoke(mathClass, "sign", <dynamic>[$direction]) * $angle));
  dynamic $side = invoke(mathClass, "sign", <dynamic>[
    callFn(v89_lilly_application_arc, <dynamic>[($direction - $target)]),
  ]);
  dynamic $subjectSign = callFn(v89_lilly_application_sign, <dynamic>[get($subject, "longitude")]);
  dynamic $otherSign = callFn(v89_lilly_application_sign, <dynamic>[get($other, "longitude")]);
  dynamic $initiallyApplying = (truth(relation($side, ">", 0)) ? $subject : $other);
  dynamic $bothDirect = both(relation(get($subject, "speed"), ">", 0), () => relation(get($other, "speed"), ">", 0));
  dynamic $end = invoke(mathClass, "min", <dynamic>[
    $before,
    plus($at, (get(v89_lilly_application_lillyApplicationPolicy, "maxDays") * v89_lilly_application_day)),
  ]);
  dynamic $sample = (dynamic self, List argv) {
    dynamic $instant = arg(argv, 0);
    dynamic $first = callFn($read, <dynamic>[get($subject, "body"), $instant]);
    dynamic $second = callFn($read, <dynamic>[get($other, "body"), $instant]);
    return <String, dynamic>{
      "residual":
          ($side *
          callFn(v89_lilly_application_arc, <dynamic>[
            ((get($second, "longitude") - get($first, "longitude")) - $target),
          ])),
      "rate": ($side * (get($second, "speed") - get($first, "speed"))),
      "first": $first,
      "second": $second,
      "sameSigns": both(
        (callFn(v89_lilly_application_sign, <dynamic>[get($first, "longitude")]) == $subjectSign),
        () => (callFn(v89_lilly_application_sign, <dynamic>[get($second, "longitude")]) == $otherSign),
      ),
    };
    return absent;
  };
  dynamic $applyingSpeed = (dynamic self, List argv) {
    dynamic $data = arg(argv, 0);
    return (truth(($initiallyApplying == $subject))
        ? get(get($data, "first"), "speed")
        : get(get($data, "second"), "speed"));
  };
  dynamic $lossOfApproachAt = absent;
  dynamic $applyingStationAt = absent;
  dynamic $witness = (dynamic self, List argv) {
    dynamic $status = arg(argv, 0);
    dynamic $eventAt = arg(argv, 1);
    return <String, dynamic>{
      "profile": get(v89_lilly_application_lillyApplicationPolicy, "profile"),
      "status": $status,
      "eventAt": invoke(construct(dateFn, <dynamic>[$eventAt]), "toISOString", <dynamic>[]),
      "lossOfApproachAt": (truth(($lossOfApproachAt == absent))
          ? absent
          : invoke(construct(dateFn, <dynamic>[$lossOfApproachAt]), "toISOString", <dynamic>[])),
      "applyingRetrogradeStation": (truth(($applyingStationAt == absent))
          ? absent
          : <String, dynamic>{
              "body": get($initiallyApplying, "body"),
              "at": invoke(construct(dateFn, <dynamic>[$applyingStationAt]), "toISOString", <dynamic>[]),
            }),
    };
  };
  dynamic $left = $at;
  dynamic $first = callFn($sample, <dynamic>[$at]);
  while (truth(relation($left, "<", $end))) {
    dynamic $right = invoke(mathClass, "min", <dynamic>[
      plus($left, get(v89_lilly_application_lillyApplicationPolicy, "sampleMs")),
      $end,
    ]);
    dynamic $last = callFn($sample, <dynamic>[$right]);
    dynamic $station =
        ((((truth($bothDirect) && truth(($applyingStationAt == absent))) &&
                truth(relation(callFn($applyingSpeed, <dynamic>[$first]), ">=", 0))) &&
            truth(relation(callFn($applyingSpeed, <dynamic>[$last]), "<", 0)))
        ? callFn(v89_lilly_application_bracket, <dynamic>[
            $left,
            $right,
            (dynamic self, List argv) {
              dynamic $t = arg(argv, 0);
              return relation(
                callFn($applyingSpeed, <dynamic>[
                  callFn($sample, <dynamic>[$t]),
                ]),
                ">",
                0,
              );
            },
          ])
        : absent);
    dynamic $breaks = invoke(
      <dynamic>[
        ...valuesOf(
          (truth(relation((get(get($first, "first"), "speed") * get(get($last, "first"), "speed")), "<", 0))
              ? <dynamic>[
                  callFn(v89_lilly_application_bracket, <dynamic>[
                    $left,
                    $right,
                    (dynamic self, List argv) {
                      dynamic $t = arg(argv, 0);
                      return relation(
                        (get(get(callFn($sample, <dynamic>[$t]), "first"), "speed") *
                            get(get($first, "first"), "speed")),
                        ">",
                        0,
                      );
                    },
                  ]),
                ]
              : <dynamic>[]),
        ),
        ...valuesOf(
          (truth(relation((get(get($first, "second"), "speed") * get(get($last, "second"), "speed")), "<", 0))
              ? <dynamic>[
                  callFn(v89_lilly_application_bracket, <dynamic>[
                    $left,
                    $right,
                    (dynamic self, List argv) {
                      dynamic $t = arg(argv, 0);
                      return relation(
                        (get(get(callFn($sample, <dynamic>[$t]), "second"), "speed") *
                            get(get($first, "second"), "speed")),
                        ">",
                        0,
                      );
                    },
                  ]),
                ]
              : <dynamic>[]),
        ),
        ...valuesOf(
          ((truth(relation(get($first, "rate"), "<", 0)) && truth(relation(get($last, "rate"), ">=", 0)))
              ? <dynamic>[
                  callFn(v89_lilly_application_bracket, <dynamic>[
                    $left,
                    $right,
                    (dynamic self, List argv) {
                      dynamic $t = arg(argv, 0);
                      return relation(get(callFn($sample, <dynamic>[$t]), "rate"), "<", 0);
                    },
                  ]),
                ]
              : <dynamic>[]),
        ),
        $right,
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
    dynamic $from = $left;
    dynamic $initial = $first;
    for (final loop1 in valuesOf($breaks)) {
      dynamic $to = loop1;
      {
        dynamic $final = callFn($sample, <dynamic>[$to]);
        dynamic $exact = (truth(relation(get($final, "residual"), "<=", 0))
            ? callFn(v89_lilly_application_bracket, <dynamic>[
                $from,
                $to,
                (dynamic self, List argv) {
                  dynamic $t = arg(argv, 0);
                  return relation(get(callFn($sample, <dynamic>[$t]), "residual"), ">", 0);
                },
              ])
            : absent);
        dynamic $signExit = (!truth(get($final, "sameSigns"))
            ? callFn(v89_lilly_application_bracket, <dynamic>[
                $from,
                $to,
                (dynamic self, List argv) {
                  dynamic $t = arg(argv, 0);
                  return get(callFn($sample, <dynamic>[$t]), "sameSigns");
                },
              ])
            : absent);
        dynamic $firstEvent = invoke(mathClass, "min", <dynamic>[
          fallback($exact, () => double.infinity),
          fallback($signExit, () => double.infinity),
        ]);
        if (((truth(($lossOfApproachAt == absent)) && truth(relation(get($initial, "rate"), "<", 0))) &&
            truth(relation(get($final, "rate"), ">=", 0)))) {
          dynamic $turn = callFn(v89_lilly_application_bracket, <dynamic>[
            $from,
            $to,
            (dynamic self, List argv) {
              dynamic $t = arg(argv, 0);
              return relation(get(callFn($sample, <dynamic>[$t]), "rate"), "<", 0);
            },
          ]);
          if (truth(relation($turn, "<", $firstEvent))) {
            ($lossOfApproachAt = $turn);
          }
        }
        if (((truth(($station != absent)) && truth(relation($station, "<=", $to))) &&
            truth(relation($station, "<", $firstEvent)))) {
          ($applyingStationAt = $station);
        }
        if (((truth(($exact != absent)) && truth(($signExit != absent))) &&
            truth(
              relation(
                invoke(mathClass, "abs", <dynamic>[($exact - $signExit)]),
                "<=",
                get(v89_lilly_application_lillyApplicationPolicy, "toleranceMs"),
              ),
            ))) {
          return callFn($witness, <dynamic>["ordering_unresolved", $firstEvent]);
        }
        if (truth(invoke(numberFn, "isFinite", <dynamic>[$firstEvent]))) {
          return callFn($witness, <dynamic>[(truth(($firstEvent == $exact)) ? "exact" : "sign_exit"), $firstEvent]);
        }
        ($from = $to);
        ($initial = $final);
      }
    }
    ($left = $right);
    ($first = $last);
  }
  return callFn($witness, <dynamic>["window_end", $end]);
  return absent;
}

dynamic v89_lilly_application_forwardExactBefore(dynamic self, List argv) {
  dynamic $at = arg(argv, 0);
  dynamic $moving = arg(argv, 1);
  dynamic $target = arg(argv, 2);
  dynamic $angle = arg(argv, 3);
  dynamic $before = arg(argv, 4);
  dynamic $read = arg(argv, 5);
  dynamic $separation = callFn(v89_lilly_application_arc, <dynamic>[
    (get($target, "longitude") - get($moving, "longitude")),
  ]);
  dynamic $signedAngle = (truth(($angle == 180)) ? 180 : (invoke(mathClass, "sign", <dynamic>[$separation]) * $angle));
  if ((!(truth(relation(get($moving, "speed"), ">", get($target, "speed"))) &&
          truth(relation(get($target, "speed"), ">", 0))) ||
      truth(relation(callFn(v89_lilly_application_arc, <dynamic>[($separation - $signedAngle)]), "<=", 1e-9)))) {
    return absent;
  }
  dynamic $result = callFn(v89_lilly_application_lillyApplicationSequence, <dynamic>[
    $at,
    $moving,
    $target,
    $angle,
    $read,
    $before,
  ]);
  return (((truth((get($result, "status") == "exact")) && truth((get($result, "lossOfApproachAt") == absent))) &&
          truth(
            relation(
              invoke(dateFn, "parse", <dynamic>[get($result, "eventAt")]),
              "<",
              ($before - get(v89_lilly_application_lillyApplicationPolicy, "toleranceMs")),
            ),
          ))
      ? get($result, "eventAt")
      : absent);
  return absent;
}

dynamic v89_lilly_application_lillyApplicationInterpositions(dynamic self, List argv) {
  dynamic $at = arg(argv, 0);
  dynamic $first = arg(argv, 1);
  dynamic $second = arg(argv, 2);
  dynamic $positions = arg(argv, 3);
  dynamic $read = arg(argv, 4);
  dynamic $application = arg(argv, 5);
  dynamic $primaryAspect = arg(argv, 6);
  if ((((truth((get($application, "status") != "exact")) || truth((get($application, "lossOfApproachAt") != absent))) ||
          truth(relation(get($first, "speed"), "<=", 0))) ||
      truth(relation(get($second, "speed"), "<=", 0)))) {
    return <dynamic>[];
  }
  final temp2 = valuesOf(
    (truth(relation(get($first, "speed"), ">", get($second, "speed")))
        ? <dynamic>[$first, $second]
        : <dynamic>[$second, $first]),
  ).toList();
  dynamic $applying = arg(temp2, 0);
  dynamic $receiving = arg(temp2, 1);
  dynamic $before = invoke(dateFn, "parse", <dynamic>[get($application, "eventAt")]);
  dynamic $aspectFrom = (dynamic self, List argv) {
    dynamic $third = arg(argv, 0);
    dynamic $target = arg(argv, 1);
    dynamic $distance = invoke(mathClass, "abs", <dynamic>[
      (callFn(v89_lilly_application_sign, <dynamic>[get($third, "longitude")]) -
          callFn(v89_lilly_application_sign, <dynamic>[get($target, "longitude")])),
    ]);
    return invoke(v89_lilly_application_lillyMajorAspects, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "angle") == (invoke(mathClass, "min", <dynamic>[$distance, (12 - $distance)]) * 30));
      },
    ]);
    return absent;
  };
  return invoke($positions, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $third = arg(argv, 0);
      if (((truth((get($third, "body") == get($first, "body"))) ||
              truth((get($third, "body") == get($second, "body")))) ||
          truth(relation(get($third, "speed"), "<=", 0)))) {
        return <dynamic>[];
      }
      dynamic $applyingAspect = callFn($aspectFrom, <dynamic>[$third, $applying]);
      dynamic $receivingAspect = callFn($aspectFrom, <dynamic>[$third, $receiving]);
      if ((!truth($applyingAspect) || !truth($receivingAspect))) {
        return <dynamic>[];
      }
      dynamic $roles = <String, dynamic>{
        "thirdBody": get($third, "body"),
        "applyingBody": get($applying, "body"),
        "receivingBody": get($receiving, "body"),
        "aspectType": get($receivingAspect, "type"),
      };
      if (truth(relation(get($third, "speed"), ">", get($applying, "speed")))) {
        dynamic $applyingContactAt = callFn(v89_lilly_application_forwardExactBefore, <dynamic>[
          $at,
          $third,
          $applying,
          get($applyingAspect, "angle"),
          $before,
          $read,
        ]);
        if (!truth($applyingContactAt)) {
          return <dynamic>[];
        }
        dynamic $receivingContactAt = callFn(v89_lilly_application_forwardExactBefore, <dynamic>[
          $at,
          $third,
          $receiving,
          get($receivingAspect, "angle"),
          $before,
          $read,
        ]);
        if ((!truth($receivingContactAt) ||
            truth(
              relation(
                (invoke(dateFn, "parse", <dynamic>[$receivingContactAt]) -
                    invoke(dateFn, "parse", <dynamic>[$applyingContactAt])),
                "<=",
                get(v89_lilly_application_lillyApplicationPolicy, "toleranceMs"),
              ),
            ))) {
          return <dynamic>[];
        }
        dynamic $applyingAspectType = (truth((get($applyingAspect, "type") == get($receivingAspect, "type")))
            ? absent
            : get($applyingAspect, "type"));
        return <dynamic>[
          <String, dynamic>{
            ...fields($roles),
            "kind": ((truth((get($receivingAspect, "angle") == 0)) && truth((get($applyingAspect, "angle") == 0)))
                ? "bodily_prohibition"
                : "aspectual_prohibition"),
            "applyingAspectType": $applyingAspectType,
            "applyingContactAt": $applyingContactAt,
            "receivingContactAt": $receivingContactAt,
          },
        ];
      }
      if ((truth(($primaryAspect != "conjunction")) || truth((get($receivingAspect, "angle") != 0)))) {
        return <dynamic>[];
      }
      dynamic $receivingContactAt = callFn(v89_lilly_application_forwardExactBefore, <dynamic>[
        $at,
        $receiving,
        $third,
        0,
        $before,
        $read,
      ]);
      return (truth($receivingContactAt)
          ? <dynamic>[
              <String, dynamic>{...fields($roles), "kind": "frustration", "receivingContactAt": $receivingContactAt},
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  return absent;
}

dynamic v89_lilly_application_lillyTranslationWitnesses(dynamic self, List argv) {
  dynamic $at = arg(argv, 0);
  dynamic $body = arg(argv, 1);
  dynamic $positions = arg(argv, 2);
  dynamic $read = arg(argv, 3);
  dynamic $aspectOrbs = arg(argv, 4);
  dynamic $reverse = (dynamic self, List argv) {
    dynamic $planet = arg(argv, 0);
    dynamic $instant = arg(argv, 1);
    dynamic $row = callFn($read, <dynamic>[$planet, ((2 * $at) - $instant)]);
    return <String, dynamic>{"longitude": get($row, "longitude"), "speed": (-get($row, "speed"))};
    return absent;
  };
  dynamic $directOrder = (dynamic self, List argv) {
    dynamic $moving = arg(argv, 0);
    dynamic $target = arg(argv, 1);
    return both(
      relation(get($moving, "speed"), ">", get($target, "speed")),
      () => relation(get($target, "speed"), ">", 0),
    );
  };
  return invoke($positions, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $moving = arg(argv, 0);
      dynamic $signAspectGeometry = invoke($positions, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $other = arg(argv, 0);
          if (truth((get($other, "body") == get($moving, "body")))) {
            return <dynamic>[];
          }
          dynamic $signDistance = invoke(mathClass, "abs", <dynamic>[
            (callFn(v89_lilly_application_sign, <dynamic>[get($moving, "longitude")]) -
                callFn(v89_lilly_application_sign, <dynamic>[get($other, "longitude")])),
          ]);
          dynamic $aspect = invoke(v89_lilly_application_lillyMajorAspects, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "angle") ==
                  (invoke(mathClass, "min", <dynamic>[$signDistance, (12 - $signDistance)]) * 30));
            },
          ]);
          if (!truth($aspect)) {
            return <dynamic>[];
          }
          dynamic $arcBetween = callFn(v89_lilly_application_arc, <dynamic>[
            (get($other, "longitude") - get($moving, "longitude")),
          ]);
          dynamic $signedAngle = (truth((get($aspect, "angle") == 180))
              ? 180
              : (invoke(mathClass, "sign", <dynamic>[$arcBetween]) * get($aspect, "angle")));
          dynamic $residual = callFn(v89_lilly_application_arc, <dynamic>[($arcBetween - $signedAngle)]);
          final temp3 = callFn($aspectOrbs, <dynamic>[get($moving, "body"), get($other, "body")]);
          dynamic $mainOrb = get(temp3, "mainOrb");
          dynamic $alternateOrb = get(temp3, "alternateOrb");
          return <dynamic>[
            <String, dynamic>{
              "other": $other,
              "aspect": $aspect,
              "residual": $residual,
              "inBothOrbs": relation(
                invoke(mathClass, "abs", <dynamic>[$residual]),
                "<=",
                invoke(mathClass, "min", <dynamic>[$mainOrb, $alternateOrb]),
              ),
            },
          ];
          return absent;
        },
      ]);
      dynamic $contacts = invoke($signAspectGeometry, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both(get($row, "inBothOrbs"), () => callFn($directOrder, <dynamic>[$moving, get($row, "other")]));
        },
      ]);
      if (truth(
        invoke($contacts, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return relation(invoke(mathClass, "abs", <dynamic>[get($row, "residual")]), "<=", 1e-9);
          },
        ]),
      )) {
        return <dynamic>[];
      }
      dynamic $separating = invoke($contacts, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return relation(get($row, "residual"), "<", 0);
        },
      ]);
      dynamic $applying = invoke($contacts, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return relation(get($row, "residual"), ">", 0);
        },
      ]);
      if (((!truth(get($separating, "length")) || !truth(get($applying, "length"))) ||
          (truth((get($moving, "body") != $body)) &&
              !truth(
                invoke($contacts, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get(get($row, "other"), "body") == $body);
                  },
                ]),
              )))) {
        return <dynamic>[];
      }
      dynamic $scan = (dynamic self, List argv) {
        dynamic $rows = arg(argv, 0);
        dynamic $backwards = arg(argv, 1);
        return invoke($rows, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp4 = arg(argv, 0);
            dynamic $other = get(temp4, "other");
            dynamic $aspect = get(temp4, "aspect");
            dynamic $result = (truth($backwards)
                ? callFn(v89_lilly_application_lillyApplicationSequence, <dynamic>[
                    $at,
                    <String, dynamic>{...fields($moving), "speed": (-get($moving, "speed"))},
                    <String, dynamic>{...fields($other), "speed": (-get($other, "speed"))},
                    get($aspect, "angle"),
                    $reverse,
                  ])
                : callFn(v89_lilly_application_lillyApplicationSequence, <dynamic>[
                    $at,
                    $moving,
                    $other,
                    get($aspect, "angle"),
                    $read,
                  ]));
            if (((truth((get($result, "status") != "exact")) || truth((get($result, "lossOfApproachAt") != absent))) ||
                truth(get($result, "applyingRetrogradeStation")))) {
              return <dynamic>[];
            }
            dynamic $elapsed = (invoke(dateFn, "parse", <dynamic>[get($result, "eventAt")]) - $at);
            dynamic $time = (truth($backwards) ? ($at - $elapsed) : plus($at, $elapsed));
            if (!truth(
              callFn($directOrder, <dynamic>[
                callFn($read, <dynamic>[get($moving, "body"), $time]),
                callFn($read, <dynamic>[get($other, "body"), $time]),
              ]),
            )) {
              return <dynamic>[];
            }
            return <dynamic>[
              <String, dynamic>{"body": get($other, "body"), "aspect": get($aspect, "type"), "time": $time},
            ];
            return absent;
          },
        ]);
      };
      dynamic $prior = invoke(callFn($scan, <dynamic>[$separating, true]), "sort", <dynamic>[
        (dynamic self, List argv) {
          dynamic $a = arg(argv, 0);
          dynamic $b = arg(argv, 1);
          return (get($b, "time") - get($a, "time"));
        },
      ]);
      dynamic $next = invoke(callFn($scan, <dynamic>[$applying, false]), "sort", <dynamic>[
        (dynamic self, List argv) {
          dynamic $a = arg(argv, 0);
          dynamic $b = arg(argv, 1);
          return (get($a, "time") - get($b, "time"));
        },
      ]);
      final temp5 = valuesOf($prior).toList();
      dynamic $from = arg(temp5, 0);
      dynamic $previous = arg(temp5, 1);
      final temp6 = valuesOf($next).toList();
      dynamic $to = arg(temp6, 0);
      dynamic $following = arg(temp6, 1);
      if (((((!truth($from) || !truth($to)) ||
                  !truth(
                    invoke(
                      <dynamic>[get($moving, "body"), get($from, "body"), get($to, "body")],
                      "includes",
                      <dynamic>[$body],
                    ),
                  )) ||
              (truth($previous) &&
                  truth(
                    relation(
                      (get($from, "time") - get($previous, "time")),
                      "<=",
                      get(v89_lilly_application_lillyApplicationPolicy, "toleranceMs"),
                    ),
                  ))) ||
          (truth($following) &&
              truth(
                relation(
                  (get($following, "time") - get($to, "time")),
                  "<=",
                  get(v89_lilly_application_lillyApplicationPolicy, "toleranceMs"),
                ),
              )))) {
        return <dynamic>[];
      }
      dynamic $deadline = plus(get($to, "time"), get(v89_lilly_application_lillyApplicationPolicy, "toleranceMs"));
      dynamic $meetsThirdBodyFirst = invoke($signAspectGeometry, "some", <dynamic>[
        (dynamic self, List argv) {
          final temp7 = arg(argv, 0);
          dynamic $other = get(temp7, "other");
          dynamic $aspect = get(temp7, "aspect");
          dynamic $residual = get(temp7, "residual");
          if ((truth((get($other, "body") == get($from, "body"))) ||
              truth((get($other, "body") == get($to, "body"))))) {
            return false;
          }
          if (truth(relation(invoke(mathClass, "abs", <dynamic>[$residual]), "<=", 1e-9))) {
            return true;
          }
          dynamic $result = callFn(v89_lilly_application_lillyApplicationSequence, <dynamic>[
            $at,
            $moving,
            $other,
            get($aspect, "angle"),
            $read,
            $deadline,
          ]);
          return both(
            either((get($result, "status") == "exact"), () => (get($result, "status") == "ordering_unresolved")),
            () => relation(invoke(dateFn, "parse", <dynamic>[get($result, "eventAt")]), "<=", $deadline),
          );
          return absent;
        },
      ]);
      if (truth($meetsThirdBodyFirst)) {
        return <dynamic>[];
      }
      return <dynamic>[
        <String, dynamic>{
          "movingBody": get($moving, "body"),
          "fromBody": get($from, "body"),
          "fromAspect": get($from, "aspect"),
          "fromAt": invoke(construct(dateFn, <dynamic>[get($from, "time")]), "toISOString", <dynamic>[]),
          "toBody": get($to, "body"),
          "toAspect": get($to, "aspect"),
          "toAt": invoke(construct(dateFn, <dynamic>[get($to, "time")]), "toISOString", <dynamic>[]),
        },
      ];
      return absent;
    },
  ]);
  return absent;
}
