// GENERATED from src/features/fortune/control/bazi-smth-month-duty.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v77_bazi_smth_month_duty_chapterSchedule = <String, dynamic>{
  "寅": <dynamic>[
    <dynamic>["艮土", 5],
    <dynamic>["丙", 5],
    <dynamic>["甲", 20],
  ],
  "卯": <dynamic>[
    <dynamic>["甲", 7],
    <dynamic>["乙", 23],
  ],
  "辰": <dynamic>[
    <dynamic>["乙", 7],
    <dynamic>["壬", 5],
    <dynamic>["戊", 18],
  ],
  "巳": <dynamic>[
    <dynamic>["戊", 7],
    <dynamic>["庚", 5],
    <dynamic>["丙", 18],
  ],
  "午": <dynamic>[
    <dynamic>["丙", 7],
    <dynamic>["丁", 23],
  ],
  "未": <dynamic>[
    <dynamic>["丁", 7],
    <dynamic>["甲", 5],
    <dynamic>["己", 18],
  ],
  "申": <dynamic>[
    <dynamic>["坤土", 5],
    <dynamic>["壬", 5],
    <dynamic>["庚", 20],
  ],
  "酉": <dynamic>[
    <dynamic>["庚", 7],
    <dynamic>["辛", 23],
  ],
  "戌": <dynamic>[
    <dynamic>["辛", 7],
    <dynamic>["丙", 5],
    <dynamic>["戊", 18],
  ],
  "亥": <dynamic>[
    <dynamic>["戊", 5],
    <dynamic>["甲", 5],
    <dynamic>["壬", 20],
  ],
  "子": <dynamic>[
    <dynamic>["壬", 7],
    <dynamic>["癸", 23],
  ],
  "丑": <dynamic>[
    <dynamic>["癸", 7],
    <dynamic>["庚", 5],
    <dynamic>["己", 18],
  ],
};
dynamic v77_bazi_smth_month_duty_jadeWellAllocations = <String, dynamic>{
  "寅": <dynamic>[
    <dynamic>["己", 7],
    <dynamic>["丙", 5],
    <dynamic>["甲", 18],
  ],
  "卯": <dynamic>[
    <dynamic>["乙", 18],
    <dynamic>["甲", 9],
    <dynamic>["癸", 3],
  ],
  "辰": <dynamic>[
    <dynamic>["戊", 18],
    <dynamic>["乙", 9],
    <dynamic>["癸", 3],
  ],
  "巳": <dynamic>[
    <dynamic>["丙", 18],
    <dynamic>["戊", 7],
    <dynamic>["庚", 5],
  ],
  "午": <dynamic>[
    <dynamic>["丁", 18],
    <dynamic>["丙", 9],
    <dynamic>["乙", 3],
  ],
  "未": <dynamic>[
    <dynamic>["己", 18],
    <dynamic>["乙", 5],
    <dynamic>["丁", 7],
  ],
  "申": <dynamic>[
    <dynamic>["庚", 17],
    <dynamic>["己", 7],
    <dynamic>["戊", 3],
    <dynamic>["壬", 3],
  ],
  "酉": <dynamic>[
    <dynamic>["辛", 20],
    <dynamic>["庚", 7],
    <dynamic>["丁", 5],
  ],
  "戌": <dynamic>[
    <dynamic>["戊", 18],
    <dynamic>["辛", 7],
    <dynamic>["丁", 5],
  ],
  "亥": <dynamic>[
    <dynamic>["壬", 18],
    <dynamic>["甲", 5],
    <dynamic>["戊", 7],
  ],
  "子": <dynamic>[
    <dynamic>["癸", 18],
    <dynamic>["壬", 5],
    <dynamic>["辛", 3],
  ],
  "丑": <dynamic>[
    <dynamic>["己", 18],
    <dynamic>["癸", 7],
    <dynamic>["辛", 5],
  ],
};
dynamic v77_bazi_smth_month_duty_termNames = <String, dynamic>{
  "寅": "立春",
  "卯": "惊蛰",
  "辰": "清明",
  "巳": "立夏",
  "午": "芒种",
  "未": "小暑",
  "申": "立秋",
  "酉": "白露",
  "戌": "寒露",
  "亥": "立冬",
  "子": "大雪",
  "丑": "小寒",
};
dynamic v77_bazi_smth_month_duty_dayMs = 86400000;
dynamic v77_bazi_smth_month_duty_smthMonthDutyPolicy = "smth-volume-two-month-duty-elapsed-jie-v1";
dynamic v77_bazi_smth_month_duty_middleTerms = <dynamic>[
  "雨水",
  "春分",
  "谷雨",
  "小满",
  "夏至",
  "大暑",
  "处暑",
  "秋分",
  "霜降",
  "小雪",
  "冬至",
  "大寒",
];
dynamic v77_bazi_smth_month_duty_monthGenerals = "亥戌酉申未午巳辰卯寅丑子";
dynamic v77_bazi_smth_month_duty_smthBirthMonthGeneral(dynamic self, List argv) {
  dynamic $birthAt = arg(argv, 0);
  dynamic $monthBranch = arg(argv, 1);
  if ((!truth(invoke(numberFn, "isSafeInteger", <dynamic>[$birthAt])) ||
      !truth(invoke(objectClass, "hasOwn", <dynamic>[v77_bazi_smth_month_duty_termNames, $monthBranch])))) {
    return absent;
  }
  dynamic $lunar = callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[$birthAt]);
  if (truth((get(invoke($lunar, "getMonthInGanZhiExact", <dynamic>[]), keyOf(1)) != $monthBranch))) {
    return absent;
  }
  dynamic $previous = invoke($lunar, "getPrevQi", <dynamic>[false]);
  if (!truth($previous)) {
    return absent;
  }
  dynamic $middleTerm = invoke($previous, "getName", <dynamic>[]);
  dynamic $actualBranch = get(
    v77_bazi_smth_month_duty_monthGenerals,
    keyOf(invoke(v77_bazi_smth_month_duty_middleTerms, "indexOf", <dynamic>[$middleTerm])),
  );
  dynamic $expectedBranch = get(
    v77_bazi_smth_month_duty_monthGenerals,
    keyOf(invoke("寅卯辰巳午未申酉戌亥子丑", "indexOf", <dynamic>[$monthBranch])),
  );
  dynamic $start = invoke(dateFn, "parse", <dynamic>[
    plus(
      invoke(invoke(invoke($previous, "getSolar", <dynamic>[]), "toYmdHms", <dynamic>[]), "replace", <dynamic>[
        " ",
        "T",
      ]),
      "+08:00",
    ),
  ]);
  if ((!truth($actualBranch) || !truth(relation($start, "<=", $birthAt)))) {
    return absent;
  }
  return <String, dynamic>{
    "middleTerm": $middleTerm,
    "start": invoke(construct(dateFn, <dynamic>[$start]), "toISOString", <dynamic>[]),
    "actualBranch": $actualBranch,
    "expectedBranch": $expectedBranch,
    "matchesHeavenVirtueGeneral": ($actualBranch == $expectedBranch),
  };
  return absent;
}

dynamic v77_bazi_smth_month_duty_dutyLabel(dynamic self, List argv) {
  dynamic $name = arg(argv, 0);
  dynamic $printedDays = arg(argv, 1);
  dynamic $dayStem = arg(argv, 2);
  if (truth((get($name, "length") != 1))) {
    return <String, dynamic>{"label": $name, "element": "土", "printedDays": $printedDays};
  }
  final temp1 = callFn(v33_bazi_calculation_describeBaZiStem, <dynamic>[$name, $dayStem]);
  dynamic $stem = get(temp1, "stem");
  dynamic $stemElement = get(temp1, "stemElement");
  dynamic $tenGod = get(temp1, "tenGod");
  return <String, dynamic>{
    "label": plus($stem, $stemElement),
    "element": $stemElement,
    "stem": $stem,
    "tenGod": $tenGod,
    "printedDays": $printedDays,
  };
  return absent;
}

dynamic v77_bazi_smth_month_duty_smthMonthDuty(dynamic self, List argv) {
  dynamic $birthAt = arg(argv, 0);
  dynamic $monthBranch = arg(argv, 1);
  dynamic $dayStem = arg(argv, 2);
  if ((!truth(invoke(numberFn, "isSafeInteger", <dynamic>[$birthAt])) ||
      !truth(invoke(objectClass, "hasOwn", <dynamic>[v77_bazi_smth_month_duty_chapterSchedule, $monthBranch])))) {
    return absent;
  }
  dynamic $local = callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[$birthAt]);
  if (truth((get(invoke($local, "getMonthInGanZhiExact", <dynamic>[]), keyOf(1)) != $monthBranch))) {
    return absent;
  }
  dynamic $previous = invoke($local, "getPrevJie", <dynamic>[]);
  if (!truth($previous)) {
    return absent;
  }
  dynamic $start = invoke(dateFn, "parse", <dynamic>[
    plus(
      invoke(invoke(invoke($previous, "getSolar", <dynamic>[]), "toYmdHms", <dynamic>[]), "replace", <dynamic>[
        " ",
        "T",
      ]),
      "+08:00",
    ),
  ]);
  dynamic $next = callFn(v28_fortune_preview_nextSolarBoundary, <dynamic>[$birthAt]);
  if (!(truth(relation($start, "<=", $birthAt)) && truth(relation($birthAt, "<", get($next, "time"))))) {
    return absent;
  }
  dynamic $cursor = $start;
  dynamic $slots = invoke(get(v77_bazi_smth_month_duty_chapterSchedule, keyOf($monthBranch)), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp2 = valuesOf(arg(argv, 0)).toList();
      dynamic $name = arg(temp2, 0);
      dynamic $printedDays = arg(temp2, 1);
      dynamic $slotStart = $cursor;
      ($cursor = plus($cursor, ($printedDays * v77_bazi_smth_month_duty_dayMs)));
      dynamic $slotEnd = invoke(mathClass, "min", <dynamic>[$cursor, get($next, "time")]);
      return (truth(relation($slotStart, "<", $slotEnd))
          ? <dynamic>[
              <String, dynamic>{
                ...fields(callFn(v77_bazi_smth_month_duty_dutyLabel, <dynamic>[$name, $printedDays, $dayStem])),
                "start": invoke(construct(dateFn, <dynamic>[$slotStart]), "toISOString", <dynamic>[]),
                "end": invoke(construct(dateFn, <dynamic>[$slotEnd]), "toISOString", <dynamic>[]),
              },
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  dynamic $slot = invoke($slots, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        relation(invoke(dateFn, "parse", <dynamic>[get($row, "start")]), "<=", $birthAt),
        () => relation($birthAt, "<", invoke(dateFn, "parse", <dynamic>[get($row, "end")])),
      );
    },
  ]);
  dynamic $jadeWell = invoke(get(v77_bazi_smth_month_duty_jadeWellAllocations, keyOf($monthBranch)), "map", <dynamic>[
    (dynamic self, List argv) {
      final temp3 = valuesOf(arg(argv, 0)).toList();
      dynamic $name = arg(temp3, 0);
      dynamic $days = arg(temp3, 1);
      return callFn(v77_bazi_smth_month_duty_dutyLabel, <dynamic>[$name, $days, $dayStem]);
    },
  ]);
  return <String, dynamic>{
    "profile": v77_bazi_smth_month_duty_smthMonthDutyPolicy,
    "startTerm": get(v77_bazi_smth_month_duty_termNames, keyOf($monthBranch)),
    "endTerm": get($next, "name"),
    "start": invoke(construct(dateFn, <dynamic>[$start]), "toISOString", <dynamic>[]),
    "end": invoke(construct(dateFn, <dynamic>[get($next, "time")]), "toISOString", <dynamic>[]),
    "elapsedDay": plus(
      invoke(mathClass, "floor", <dynamic>[(($birthAt - $start) / v77_bazi_smth_month_duty_dayMs)]),
      1,
    ),
    "slots": $slots,
    "slot": $slot,
    "outsidePrintedDays": relation($birthAt, ">=", $cursor),
    "jadeWell": $jadeWell,
    "jadeWellPrintedTotal": invoke($jadeWell, "reduce", <dynamic>[
      (dynamic self, List argv) {
        dynamic $total = arg(argv, 0);
        dynamic $row = arg(argv, 1);
        return plus($total, get($row, "printedDays"));
      },
      0,
    ]),
  };
  return absent;
}
