// GENERATED from src/features/fortune/control/fortune-preview.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v28_fortune_preview_hourMs = 3600000;
dynamic v28_fortune_preview_dayMs = (24 * v28_fortune_preview_hourMs);
dynamic v28_fortune_preview_beijingOffsetMs = (8 * v28_fortune_preview_hourMs);
dynamic v28_fortune_preview_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v28_fortune_preview_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v28_fortune_preview_readNatalDay(dynamic self, List argv) {
  dynamic $report = arg(argv, 0);
  dynamic $snapshot = get($report, "chartSnapshot");
  if (truth(maybeGet(maybeGet(maybeGet($snapshot, "bazi"), "rawResult"), "length"))) {
    return callFn(v28_fortune_preview_readSnapshotNatalDay, <dynamic>[$snapshot]);
  }
  dynamic $rows = fallback(
    maybeGet(
      invoke(get($report, "charts"), "find", <dynamic>[
        (dynamic self, List argv) {
          final temp1 = arg(argv, 0);
          dynamic $method = get(temp1, "method");
          return ($method == "bazi");
        },
      ]),
      "rows",
    ),
    () => <dynamic>[],
  );
  dynamic $days = invoke($rows, "filter", <dynamic>[
    (dynamic self, List argv) {
      final temp2 = arg(argv, 0);
      dynamic $label = get(temp2, "label");
      return ($label == "日柱");
    },
  ]);
  if (truth((get($days, "length") != 1))) {
    return null;
  }
  dynamic $pillar = invoke(
    get(
      invoke(get(get($days, keyOf(0)), "value"), "split", <dynamic>[
        RegExp("\\r?\\n", caseSensitive: true, unicode: true),
      ]),
      keyOf(0),
    ),
    "trim",
    <dynamic>[],
  );
  return (truth(callFn(v28_fortune_preview_isPillar, <dynamic>[$pillar]))
      ? <String, dynamic>{"pillar": $pillar, "timeKnown": get($report, "timeKnown")}
      : null);
  return absent;
}

dynamic v28_fortune_preview_readSnapshotNatalDay(dynamic self, List argv) {
  dynamic $snapshot = arg(argv, 0);
  dynamic $candidates = get(get($snapshot, "bazi"), "rawResult");
  dynamic $pillar = maybeGet(get($candidates, keyOf(0)), "day");
  return ((truth(callFn(v28_fortune_preview_isPillar, <dynamic>[$pillar])) &&
          truth(
            invoke($candidates, "every", <dynamic>[
              (dynamic self, List argv) {
                dynamic $candidate = arg(argv, 0);
                return (maybeGet($candidate, "day") == $pillar);
              },
            ]),
          ))
      ? <String, dynamic>{"pillar": $pillar, "timeKnown": get($snapshot, "timeKnown")}
      : null);
  return absent;
}

dynamic v28_fortune_preview_isPillar(dynamic self, List argv) {
  dynamic $pillar = arg(argv, 0);
  if ((truth((kindOf($pillar) != "string")) || truth((get($pillar, "length") != 2)))) {
    return false;
  }
  dynamic $stem = invoke(v28_fortune_preview_stems, "indexOf", <dynamic>[get($pillar, keyOf(0))]);
  dynamic $branch = invoke(v28_fortune_preview_branches, "indexOf", <dynamic>[get($pillar, keyOf(1))]);
  return both(
    both(relation($stem, ">=", 0), () => relation($branch, ">=", 0)),
    () => (remainder($stem, 2) == remainder($branch, 2)),
  );
  return absent;
}

dynamic v28_fortune_preview_nextSolarBoundary(dynamic self, List argv) {
  dynamic $at = arg(argv, 0);
  dynamic $lunar = callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[$at]);
  dynamic $terms = $lunar;
  dynamic $term = invoke($terms, "getNextJie", <dynamic>[]);
  dynamic $time = invoke(dateFn, "parse", <dynamic>[
    plus(
      invoke(invoke(invoke($term, "getSolar", <dynamic>[]), "toYmdHms", <dynamic>[]), "replace", <dynamic>[" ", "T"]),
      "+08:00",
    ),
  ]);
  if (!truth(relation($time, ">", $at))) {
    throw construct(errorFn, <dynamic>["Invalid solar term boundary"]);
  }
  return <String, dynamic>{"time": $time, "name": invoke($term, "getName", <dynamic>[])};
  return absent;
}

dynamic v28_fortune_preview_previewFact(dynamic self, List argv) {
  dynamic $at = arg(argv, 0);
  dynamic $reason = arg(argv, 1);
  dynamic $period = arg(argv, 2);
  dynamic $natal = arg(argv, 3);
  dynamic $lunar = callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[$at]);
  dynamic $year = invoke($lunar, "getYearInGanZhiExact", <dynamic>[]);
  dynamic $month = invoke($lunar, "getMonthInGanZhiExact", <dynamic>[]);
  dynamic $day = invoke($lunar, "getDayInGanZhiExact", <dynamic>[]);
  dynamic $pillar = (truth(($period == "year")) ? $year : (truth(($period == "month")) ? $month : $day));
  return <String, dynamic>{
    "at": $at,
    "reason": $reason,
    "year": $year,
    "month": $month,
    "day": $day,
    "tenGod": (truth($natal)
        ? get(get(lunarUtil, "SHI_SHEN"), keyOf(plus(get(get($natal, "pillar"), keyOf(0)), get($pillar, keyOf(0)))))
        : absent),
  };
  return absent;
}

dynamic v28_fortune_preview_buildFortunePreview(dynamic self, List argv) {
  dynamic $asOf = arg(argv, 0);
  dynamic $period = arg(argv, 1);
  dynamic $natal = defaultValue(arg(argv, 2), () => null);
  dynamic $display = arg(argv, 3);
  dynamic $window = callFn(v20_period_window_buildDisplayWindow, <dynamic>[$asOf, $period, $display]);
  dynamic $boundaries = construct(mapFn, <dynamic>[
    <dynamic>[
      <dynamic>[get($window, "start"), "周期起点"],
    ],
  ]);
  {
    dynamic $term = callFn(v28_fortune_preview_nextSolarBoundary, <dynamic>[get($window, "start")]);
    for (
      ;
      truth(relation(get($term, "time"), "<", get($window, "end")));
      ($term = callFn(v28_fortune_preview_nextSolarBoundary, <dynamic>[get($term, "time")]))
    ) {
      invoke($boundaries, "set", <dynamic>[get($term, "time"), plus(get($term, "name"), "交节")]);
    }
  }
  if ((truth(($period == "day")) || truth(($period == "week")))) {
    dynamic $offset = plus(v28_fortune_preview_beijingOffsetMs, v28_fortune_preview_hourMs);
    dynamic $first =
        ((plus(
              invoke(mathClass, "floor", <dynamic>[(plus(get($window, "start"), $offset) / v28_fortune_preview_dayMs)]),
              1,
            ) *
            v28_fortune_preview_dayMs) -
        $offset);
    {
      dynamic $at = $first;
      for (; truth(relation($at, "<", get($window, "end"))); ($at = plus($at, v28_fortune_preview_dayMs))) {
        invoke($boundaries, "set", <dynamic>[
          $at,
          (truth(invoke($boundaries, "has", <dynamic>[$at]))
              ? plus(invoke($boundaries, "get", <dynamic>[$at]), " · 换日")
              : "换日"),
        ]);
      }
    }
  }
  return <String, dynamic>{
    "window": $window,
    "current": callFn(v28_fortune_preview_previewFact, <dynamic>[$asOf, "参考时刻", $period, $natal]),
    "events": invoke(
      invoke(
        <dynamic>[...valuesOf(invoke($boundaries, "entries", <dynamic>[]))],
        "sort",
        <dynamic>[
          (dynamic self, List argv) {
            final temp4 = valuesOf(arg(argv, 0)).toList();
            dynamic $a = arg(temp4, 0);
            final temp5 = valuesOf(arg(argv, 1)).toList();
            dynamic $b = arg(temp5, 0);
            return ($a - $b);
          },
        ],
      ),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          final temp3 = valuesOf(arg(argv, 0)).toList();
          dynamic $at = arg(temp3, 0);
          dynamic $reason = arg(temp3, 1);
          return callFn(v28_fortune_preview_previewFact, <dynamic>[$at, $reason, $period, $natal]);
        },
      ],
    ),
  };
  return absent;
}
