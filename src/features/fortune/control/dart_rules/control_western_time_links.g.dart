// GENERATED from src/features/fortune/control/western-time-links.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v63_western_time_links_day = 86400000;
dynamic v63_western_time_links_westernTimeLinksPolicy = <String, dynamic>{
  "version": "western-source-time-links-v1",
  "lunation": "actual-new-moon-until-next-new-moon",
  "lunationPrecision": "nearest-second-canonical-boundary",
  "overlap": "same-natal-target-and-intersecting-complete-intervals-no-nature-or-direction-inference",
};
dynamic v63_western_time_links_buildLunationWindows(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  if ((((!truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "start")])) ||
              !truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "end")]))) ||
          truth(relation(get($window, "start"), ">=", get($window, "end")))) ||
      truth(relation((get($window, "end") - get($window, "start")), ">", (368 * v63_western_time_links_day))))) {
    throw construct(errorFn, <dynamic>["Invalid lunation window"]);
  }
  dynamic $firstRoot = maybeInvoke(
    maybeGet(
      callFn(v3_astronomy_SearchMoonPhase, <dynamic>[
        0,
        construct(dateFn, <dynamic>[(get($window, "start") - (32 * v63_western_time_links_day))]),
        35,
      ]),
      "date",
    ),
    "getTime",
    <dynamic>[],
  );
  if ((truth(($firstRoot == absent)) || truth(relation($firstRoot, ">", get($window, "start"))))) {
    throw construct(errorFn, <dynamic>["Missing preceding lunation"]);
  }
  dynamic $first = (invoke(mathClass, "round", <dynamic>[($firstRoot / 1000)]) * 1000);
  dynamic $rows = <dynamic>[];
  {
    dynamic $count = 0;
    for (; truth(relation($first, "<", get($window, "end"))); ($count++)) {
      if (truth(relation($count, ">", 15))) {
        throw construct(errorFn, <dynamic>["Invalid lunation sequence"]);
      }
      dynamic $found = maybeInvoke(
        maybeGet(
          callFn(v3_astronomy_SearchMoonPhase, <dynamic>[
            0,
            construct(dateFn, <dynamic>[plus($first, v63_western_time_links_day)]),
            35,
          ]),
          "date",
        ),
        "getTime",
        <dynamic>[],
      );
      dynamic $next = (truth(($found == absent))
          ? absent
          : (invoke(mathClass, "round", <dynamic>[($found / 1000)]) * 1000));
      if (((truth(($next == absent)) || truth(relation($next, "<=", $first))) ||
          truth(relation(($next - $first), ">", (32 * v63_western_time_links_day))))) {
        throw construct(errorFn, <dynamic>["Missing following lunation"]);
      }
      dynamic $start = invoke(mathClass, "max", <dynamic>[get($window, "start"), $first]);
      dynamic $end = invoke(mathClass, "min", <dynamic>[get($window, "end"), $next]);
      if (truth(relation($start, "<", $end))) {
        invoke($rows, "push", <dynamic>[
          <String, dynamic>{
            "start": $start,
            "end": $end,
            "newMoonAt": $first,
            "nextNewMoonAt": $next,
            "longitude": callFn(v24_solar_transits_readTransitLongitude, <dynamic>["Sun", $first]),
            "zodiac": "tropical",
            "startsBeforeQuery": relation($first, "<", get($window, "start")),
            "endsAfterQuery": relation($next, ">", get($window, "end")),
          },
        ]);
      }
      ($first = $next);
    }
  }
  return $rows;
  return absent;
}

dynamic v63_western_time_links_westernProgressionTransitOverlaps(dynamic self, List argv) {
  dynamic $facts = arg(argv, 0);
  dynamic $progressed = invoke($facts, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $f = arg(argv, 0);
      return both(
        both(
          both((get($f, "method") == "western"), () => (get($f, "factType") == "progressed_aspect")),
          () => (get($f, "scope") == "progressed"),
        ),
        () => (get($f, "completeness") == "complete"),
      );
    },
  ]);
  dynamic $transits = invoke($facts, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $f = arg(argv, 0);
      return both(
        both(
          both((get($f, "method") == "western"), () => (get($f, "factType") == "aspect_interval")),
          () => (get($f, "scope") == "transit"),
        ),
        () => (get($f, "completeness") == "complete"),
      );
    },
  ]);
  return invoke($progressed, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $first = arg(argv, 0);
      dynamic $p = get($first, "normalizedPayload");
      if ((((((!truth(get($first, "calculationRunId")) || !truth(get($first, "natalChartSnapshotId"))) ||
                      truth((get($p, "kind") != "secondary"))) ||
                  truth((get($p, "targetKind") != "natal"))) ||
              truth((get($p, "zodiac") != "tropical"))) ||
          truth((kindOf(get($p, "natalTargetId")) != "string")))) {
        return <dynamic>[];
      }
      return invoke($transits, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $second = arg(argv, 0);
          dynamic $t = get($second, "normalizedPayload");
          if (((((((truth((get($t, "natalTargetId") != get($p, "natalTargetId"))) ||
                                  truth((get($t, "zodiac") != get($p, "zodiac")))) ||
                              !truth(
                                invoke(
                                  <dynamic>["planet", "angle"],
                                  "includes",
                                  <dynamic>[
                                    callFn(stringFn, <dynamic>[get($t, "natalTargetType")]),
                                  ],
                                ),
                              )) ||
                          truth((get($first, "calculationRunId") != get($second, "calculationRunId")))) ||
                      truth((get($first, "natalChartSnapshotId") != get($second, "natalChartSnapshotId")))) ||
                  truth((get($first, "profileId") != get($second, "profileId")))) ||
              truth((get($first, "periodType") != get($second, "periodType"))))) {
            return <dynamic>[];
          }
          dynamic $start = invoke(mathClass, "max", <dynamic>[
            invoke(dateFn, "parse", <dynamic>[get($first, "activeFrom")]),
            invoke(dateFn, "parse", <dynamic>[get($second, "activeFrom")]),
          ]);
          dynamic $end = invoke(mathClass, "min", <dynamic>[
            invoke(dateFn, "parse", <dynamic>[get($first, "activeTo")]),
            invoke(dateFn, "parse", <dynamic>[get($second, "activeTo")]),
          ]);
          if (!truth(relation($start, "<", $end))) {
            return <dynamic>[];
          }
          return <dynamic>[
            <String, dynamic>{
              "start": $start,
              "end": $end,
              "progressedBody": get($p, "progressedBody"),
              "progressedAspectType": get($p, "aspectType"),
              "transitBody": get($t, "transitBody"),
              "transitAspectType": get($t, "aspectType"),
              "natalTargetId": get($p, "natalTargetId"),
              "progressionFactId": get($first, "factId"),
              "transitFactId": get($second, "factId"),
              "sourceFactIds": <dynamic>[
                ...valuesOf(
                  construct(setFn, <dynamic>[
                    <dynamic>[...valuesOf(get($first, "sourceFactIds")), ...valuesOf(get($second, "sourceFactIds"))],
                  ]),
                ),
              ],
              "overlapOnly": true,
              "kind": "secondary",
              "zodiac": "tropical",
            },
          ];
          return absent;
        },
      ]);
      return absent;
    },
  ]);
  return absent;
}
