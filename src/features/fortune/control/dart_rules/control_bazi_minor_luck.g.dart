// GENERATED from src/features/fortune/control/bazi-minor-luck.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v82_bazi_minor_luck_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v82_bazi_minor_luck_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v82_bazi_minor_luck_cycle = invoke(arrayFn, "from", <dynamic>[
  <String, dynamic>{"length": 60},
  (dynamic self, List argv) {
    dynamic $_ = arg(argv, 0);
    dynamic $i = arg(argv, 1);
    return plus(
      get(v82_bazi_minor_luck_stems, keyOf(remainder($i, 10))),
      get(v82_bazi_minor_luck_branches, keyOf(remainder($i, 12))),
    );
  },
]);
dynamic v82_bazi_minor_luck_natalLayers = <dynamic>["year", "month", "day", "hour"];
dynamic v82_bazi_minor_luck_baziMinorLuckPolicy = <String, dynamic>{
  "profile": "smth-minor-luck-alternatives-atomic-v1",
  "age": "beijing-li-chun-birth-year-one-candidate-not-source-calendar-verification",
  "variants": <dynamic>["zuixing-hour-year-direction", "fixed-bingyin-renshen", "female-bingshen-opening-reading"],
  "selection": "gender-basis-from-unique-archived-luck-table-no-other-method-inference",
  "p245": "smth-p245-independent-contacts-and-shared-support-v1",
  "majorHistory": "smth-volume-two-p245-major-luck-history-v10",
  "horse": "smth-volume-three-year-horse-types-v2",
  "canopy": "smth-year-canopy-with-natal-noble-flanks-v1",
  "nobleCombinations": "smth-sanmings-tiyao-two-noble-combinations-v1",
  "yanNobleCombinations": "smth-yan-dongsou-named-noble-combination-pillars-v1",
  "moonVirtue": "smth-month-virtue-stem-pair-with-counter-v1",
  "heavenVirtue": "smth-heaven-virtue-stem-pair-month-general-v1",
  "directNoble": "smth-tongxuan-noble-seat-obstructions-v1",
  "effects": "no-usefulness-rescue-or-auspicious-counting",
};
dynamic v82_bazi_minor_luck_shift(dynamic self, List argv) {
  dynamic $pillar = arg(argv, 0);
  dynamic $amount = arg(argv, 1);
  dynamic $index = invoke(v82_bazi_minor_luck_cycle, "indexOf", <dynamic>[$pillar]);
  if ((truth(relation($index, "<", 0)) || !truth(invoke(numberFn, "isSafeInteger", <dynamic>[$amount])))) {
    throw construct(errorFn, <dynamic>["Invalid minor-luck cycle input"]);
  }
  return get(v82_bazi_minor_luck_cycle, keyOf(remainder(plus(remainder(plus($index, $amount), 60), 60), 60)));
  return absent;
}

dynamic v82_bazi_minor_luck_smthMinorLuckVariants(dynamic self, List argv) {
  dynamic $natalYear = arg(argv, 0);
  dynamic $hour = arg(argv, 1);
  dynamic $gender = arg(argv, 2);
  dynamic $ordinal = arg(argv, 3);
  if ((((!truth(invoke(v82_bazi_minor_luck_cycle, "includes", <dynamic>[$natalYear])) ||
              !truth(invoke(<dynamic>["男", "女"], "includes", <dynamic>[$gender]))) ||
          !truth(invoke(numberFn, "isSafeInteger", <dynamic>[$ordinal]))) ||
      truth(relation($ordinal, "<", 1)))) {
    throw construct(errorFn, <dynamic>["Invalid minor-luck basis"]);
  }
  if ((truth(($hour != absent)) && !truth(invoke(v82_bazi_minor_luck_cycle, "includes", <dynamic>[$hour])))) {
    throw construct(errorFn, <dynamic>["Invalid minor-luck hour"]);
  }
  dynamic $forward =
      ((remainder(invoke(v82_bazi_minor_luck_stems, "indexOf", <dynamic>[get($natalYear, keyOf(0))]), 2) == 0) ==
      ($gender == "男"));
  return <dynamic>[
    ...valuesOf(
      (truth($hour)
          ? <dynamic>[
              <String, dynamic>{
                "variant": "zuixing-hour-year-direction",
                "direction": (truth($forward) ? "forward" : "backward"),
                "pillar": callFn(v82_bazi_minor_luck_shift, <dynamic>[
                  $hour,
                  ((truth($forward) ? 1 : (-1)) * remainder($ordinal, 60)),
                ]),
              },
            ]
          : <dynamic>[]),
    ),
    <String, dynamic>{
      "variant": "fixed-bingyin-renshen",
      "direction": (truth(($gender == "男")) ? "forward" : "backward"),
      "pillar": callFn(v82_bazi_minor_luck_shift, <dynamic>[
        (truth(($gender == "男")) ? "丙寅" : "壬申"),
        ((truth(($gender == "男")) ? 1 : (-1)) * remainder(($ordinal - 1), 60)),
      ]),
    },
    ...valuesOf(
      (truth(($gender == "女"))
          ? <dynamic>[
              <String, dynamic>{
                "variant": "female-bingshen-opening-reading",
                "direction": "backward",
                "pillar": callFn(v82_bazi_minor_luck_shift, <dynamic>["丙申", (-remainder(($ordinal - 1), 60))]),
              },
            ]
          : <dynamic>[]),
    ),
  ];
  return absent;
}

dynamic v82_bazi_minor_luck_liChunYear(dynamic self, List argv) {
  dynamic $instant = arg(argv, 0);
  if ((!truth(invoke(numberFn, "isSafeInteger", <dynamic>[$instant])) ||
      !truth(
        invoke(numberFn, "isFinite", <dynamic>[
          invoke(construct(dateFn, <dynamic>[$instant]), "getTime", <dynamic>[]),
        ]),
      ))) {
    throw construct(errorFn, <dynamic>["Invalid minor-luck instant"]);
  }
  dynamic $year = invoke(construct(dateFn, <dynamic>[plus($instant, (8 * 3600000))]), "getUTCFullYear", <dynamic>[]);
  dynamic $pillar = invoke(
    callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[$instant]),
    "getYearInGanZhiExact",
    <dynamic>[],
  );
  dynamic $yearPillar = (dynamic self, List argv) {
    dynamic $y = arg(argv, 0);
    return get(v82_bazi_minor_luck_cycle, keyOf(remainder(plus(remainder(($y - 1984), 60), 60), 60)));
  };
  dynamic $label = (truth(($pillar == callFn($yearPillar, <dynamic>[$year])))
      ? $year
      : (truth(($pillar == callFn($yearPillar, <dynamic>[($year - 1)]))) ? ($year - 1) : absent));
  if (truth(($label == absent))) {
    throw construct(errorFn, <dynamic>["Inconsistent Li-Chun year"]);
  }
  return <String, dynamic>{"label": $label, "pillar": $pillar};
  return absent;
}

dynamic v82_bazi_minor_luck_minorLuckOrdinal(dynamic self, List argv) {
  dynamic $birthAt = arg(argv, 0);
  dynamic $at = arg(argv, 1);
  dynamic $birth = callFn(v82_bazi_minor_luck_liChunYear, <dynamic>[$birthAt]);
  dynamic $current = callFn(v82_bazi_minor_luck_liChunYear, <dynamic>[$at]);
  if (truth(relation($at, "<", $birthAt))) {
    return absent;
  }
  return <String, dynamic>{
    "birthYearLabel": get($birth, "label"),
    "yearLabel": get($current, "label"),
    "yearPillar": get($current, "pillar"),
    "ordinal": plus((get($current, "label") - get($birth, "label")), 1),
    "calendarVerified": false,
  };
  return absent;
}

dynamic v82_bazi_minor_luck_minorLuckCalendarAgreement(dynamic self, List argv) {
  dynamic $birthAt = arg(argv, 0);
  dynamic $ordinal = arg(argv, 1);
  dynamic $range = arg(argv, 2);
  dynamic $lunarYear =
      (plus(
        invoke(callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[$birthAt]), "getYear", <dynamic>[]),
        $ordinal,
      ) -
      1);
  final temp1 = lunarLibrary;
  dynamic $Lunar = get(temp1, "Lunar");
  dynamic $lunarNewYear = (dynamic self, List argv) {
    dynamic $year = arg(argv, 0);
    return invoke(dateFn, "parse", <dynamic>[
      plus(
        invoke(
          invoke(invoke($Lunar, "fromYmd", <dynamic>[$year, 1, 1]), "getSolar", <dynamic>[]),
          "toYmd",
          <dynamic>[],
        ),
        "T00:00:00+08:00",
      ),
    ]);
  };
  dynamic $start = invoke(mathClass, "max", <dynamic>[
    get($range, "start"),
    callFn($lunarNewYear, <dynamic>[$lunarYear]),
  ]);
  dynamic $end = invoke(mathClass, "min", <dynamic>[
    get($range, "end"),
    callFn($lunarNewYear, <dynamic>[plus($lunarYear, 1)]),
  ]);
  return (truth(relation($start, "<", $end)) ? <String, dynamic>{"start": $start, "end": $end} : absent);
  return absent;
}

dynamic v82_bazi_minor_luck_horseRows = <dynamic>[
  <String, dynamic>{
    "group": "申子辰",
    "at": "寅",
    "combinesAt": "亥",
    "responseBranches": "亥卯未寅",
    "classes": <dynamic>["正禄文星马", "福星马", "伏马", "破禄马", "截路马"],
  },
  <String, dynamic>{
    "group": "寅午戌",
    "at": "申",
    "combinesAt": "巳",
    "responseBranches": "巳酉丑申",
    "classes": <dynamic>["截路空日马", "大败马", "福星伏马", "逢天关马", "大败马"],
  },
  <String, dynamic>{
    "group": "巳酉丑",
    "at": "亥",
    "combinesAt": "寅",
    "responseBranches": "申子辰亥",
    "classes": <dynamic>["天德马", "天乙马", "旺禄马", "正禄马", "大败马"],
  },
  <String, dynamic>{
    "group": "亥卯未",
    "at": "巳",
    "combinesAt": "申",
    "responseBranches": "寅午戌巳",
    "classes": <dynamic>["正禄马", "旺气马", "九天禄库马", "截路马", "天乙伏马"],
  },
];
dynamic v82_bazi_minor_luck_horseClassesRequiringReview = construct(setFn, <dynamic>[
  <dynamic>["截路空日马", "截路马", "大败马", "破禄马"],
]);
dynamic v82_bazi_minor_luck_readHorseClass(dynamic self, List argv) {
  dynamic $row = arg(argv, 0);
  dynamic $pillar = arg(argv, 1);
  if (truth((get($pillar, keyOf(1)) != get($row, "at")))) {
    return absent;
  }
  dynamic $name = get(
    get($row, "classes"),
    keyOf(
      invoke(mathClass, "floor", <dynamic>[
        (invoke(v82_bazi_minor_luck_stems, "indexOf", <dynamic>[get($pillar, keyOf(0))]) / 2),
      ]),
    ),
  );
  dynamic $supportUnverified = either(
    ($pillar == "乙亥"),
    () => invoke(v82_bazi_minor_luck_horseClassesRequiringReview, "has", <dynamic>[$name]),
  );
  return <String, dynamic>{"name": $name, "supportUnverified": $supportUnverified};
  return absent;
}

dynamic v82_bazi_minor_luck_stemSupport(dynamic self, List argv) {
  dynamic $stem = arg(argv, 0);
  dynamic $branch = arg(argv, 1);
  dynamic $eligibleNoble = arg(argv, 2);
  final temp2 = callFn(v74_bazi_annual_luck_smthStemGrowthBranches, <dynamic>[$stem]);
  dynamic $birth = get(temp2, "birth");
  dynamic $peak = get(temp2, "peak");
  return invoke(
    <dynamic>[
      (truth(($branch == $birth)) ? "长生" : ""),
      (truth(($branch == $peak)) ? "帝旺" : ""),
      (truth(($branch == get(callFn(v33_bazi_calculation_smthLuNextBranch, <dynamic>[$stem]), "luBranch"))) ? "禄" : ""),
      (truth($eligibleNoble) ? "天乙" : ""),
    ],
    "filter",
    <dynamic>[booleanFn],
  );
  return absent;
}

dynamic v82_bazi_minor_luck_yearJieWangSeats = <dynamic>[
  <String, dynamic>{"branches": "申子辰", "jieBranch": "巳", "wangBranch": "亥"},
  <String, dynamic>{"branches": "寅午戌", "jieBranch": "亥", "wangBranch": "巳"},
  <String, dynamic>{"branches": "巳酉丑", "jieBranch": "寅", "wangBranch": "申"},
  <String, dynamic>{"branches": "亥卯未", "jieBranch": "申", "wangBranch": "寅"},
];
dynamic v82_bazi_minor_luck_smthBathingJieWang(dynamic self, List argv) {
  dynamic $yearPillar = arg(argv, 0);
  dynamic $yearNaYin = arg(argv, 1);
  dynamic $actors = arg(argv, 2);
  dynamic $hasXingOrControl = arg(argv, 3);
  dynamic $group = invoke(v82_bazi_minor_luck_yearJieWangSeats, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(get($row, "branches"), "includes", <dynamic>[get($yearPillar, keyOf(1))]);
    },
  ]);
  if ((!truth($group) || !truth($yearNaYin))) {
    return absent;
  }
  final temp3 = $group;
  dynamic $jieBranch = get(temp3, "jieBranch");
  dynamic $wangBranch = get(temp3, "wangBranch");
  dynamic $seats = invoke($actors, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $actor = arg(argv, 0);
      dynamic $branch = get(get($actor, "pillar"), keyOf(1));
      dynamic $star = (truth(($branch == $jieBranch)) ? "劫煞" : (truth(($branch == $wangBranch)) ? "亡神" : absent));
      if (!truth($star)) {
        return <dynamic>[];
      }
      dynamic $naYin = get(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($actor, "pillar")]), "naYin");
      return <dynamic>[
        <String, dynamic>{
          ...fields($actor),
          "star": $star,
          "naYin": $naYin,
          "naYinRelation": callFn(v33_bazi_calculation_baziElementRelation, <dynamic>[
            fallback(maybeInvoke($naYin, "slice", <dynamic>[(-1)]), () => ""),
            invoke($yearNaYin, "slice", <dynamic>[(-1)]),
          ]),
        },
      ];
      return absent;
    },
  ]);
  return <String, dynamic>{
    "yearPillar": $yearPillar,
    "yearNaYin": $yearNaYin,
    "jieBranch": $jieBranch,
    "wangBranch": $wangBranch,
    "seats": $seats,
    "hasXingOrControl": $hasXingOrControl,
    "candidate": both(
      $hasXingOrControl,
      () => invoke($seats, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $seat = arg(argv, 0);
          return (get($seat, "naYinRelation") == "前克后");
        },
      ]),
    ),
  };
  return absent;
}

dynamic v82_bazi_minor_luck_smthMinorMajorLuckHistory(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $annualPillar = arg(argv, 1);
  dynamic $luckPillar = arg(argv, 2);
  dynamic $earlierStages = arg(argv, 3);
  dynamic $pair = callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
    <dynamic>[
      <String, dynamic>{"id": "luck", "pillar": $luckPillar},
      <String, dynamic>{"id": "annual", "pillar": $annualPillar},
    ],
  ]);
  dynamic $clashes = invoke(
    invoke(get($pair, "pairs"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return invoke(<dynamic>["相刑", "六冲", "天干四冲", "六破"], "includes", <dynamic>[get($row, "kind")]);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "kind");
      },
    ],
  );
  dynamic $controls = invoke(
    invoke(get($pair, "elemental"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return either((get($row, "kind") == "前克后"), () => (get($row, "kind") == "后克前"));
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          "part": get($row, "part"),
          "source": (truth((get($row, "kind") == "前克后")) ? "luck" : "annual"),
        };
      },
    ],
  );
  dynamic $hasContention = either(
    relation(get($clashes, "length"), ">", 0),
    () => relation(get($controls, "length"), ">", 0),
  );
  dynamic $naYin = get(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($natal, "year")]), "naYin");
  dynamic $dayStem = get(get($natal, "day"), keyOf(0));
  dynamic $bases = invoke(
    <dynamic>[
      <String, dynamic>{
        "basis": "year-nayin",
        "value": $naYin,
        "phase": (dynamic self, List argv) {
          dynamic $pillar = arg(argv, 0);
          return callFn(v33_bazi_calculation_smthNaYinPhase, <dynamic>[
            fallback(maybeInvoke($naYin, "slice", <dynamic>[(-1)]), () => ""),
            get($pillar, keyOf(1)),
          ]);
        },
      },
      <String, dynamic>{
        "basis": "day-stem",
        "value": $dayStem,
        "phase": (dynamic self, List argv) {
          dynamic $pillar = arg(argv, 0);
          return get(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$pillar, $dayStem]), "phase");
        },
      },
    ],
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        final temp4 = arg(argv, 0);
        dynamic $basis = get(temp4, "basis");
        dynamic $value = get(temp4, "value");
        dynamic $phase = get(temp4, "phase");
        dynamic $currentPhase = callFn($phase, <dynamic>[$luckPillar]);
        if (!truth($currentPhase)) {
          return <dynamic>[];
        }
        dynamic $previous = invoke($earlierStages, "at", <dynamic>[(-1)]);
        dynamic $previousPhase = both($previous, () => callFn($phase, <dynamic>[get($previous, "pillar")]));
        dynamic $birthStage = invoke($earlierStages, "findLast", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (callFn($phase, <dynamic>[get($row, "pillar")]) == "长生");
          },
        ]);
        dynamic $peakStage = invoke($earlierStages, "findLast", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (callFn($phase, <dynamic>[get($row, "pillar")]) == "帝旺");
          },
        ]);
        dynamic $toEvidence = (dynamic self, List argv) {
          dynamic $stage = arg(argv, 0);
          return <String, dynamic>{
            "pillar": get($stage, "pillar"),
            "start": invoke(construct(dateFn, <dynamic>[get($stage, "start")]), "toISOString", <dynamic>[]),
          };
        };
        dynamic $birthStatus = (truth(($currentPhase == "长生"))
            ? "current-stage"
            : (truth($birthStage) ? "passed" : "not-reached"));
        return <dynamic>[
          <String, dynamic>{
            "basis": $basis,
            "value": $value,
            "currentPhase": $currentPhase,
            "previousPhase": $previousPhase,
            "birthStatus": $birthStatus,
            "earlierBirth": both($birthStage, () => callFn($toEvidence, <dynamic>[$birthStage])),
            "earlierPeak": both($peakStage, () => callFn($toEvidence, <dynamic>[$peakStage])),
            "contentionBeforeBirth": both($hasContention, () => ($birthStatus == "not-reached")),
            "contentionAtBathingAfterBirth": both(
              both($hasContention, () => ($previousPhase == "长生")),
              () => ($currentPhase == "沐浴"),
            ),
            "deathOrExtinctionAfterPeak": both(
              callFn(booleanFn, <dynamic>[$peakStage]),
              () => invoke(<dynamic>["死", "绝"], "includes", <dynamic>[$currentPhase]),
            ),
          },
        ];
        return absent;
      },
    ],
  );
  dynamic $weakBases = invoke(
    invoke($bases, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "contentionBeforeBirth");
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "basis");
      },
    ],
  );
  dynamic $bathingBases = invoke(
    invoke($bases, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both((get($row, "previousPhase") == "长生"), () => (get($row, "currentPhase") == "沐浴"));
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "basis");
      },
    ],
  );
  dynamic $yearStem = get(get($natal, "year"), keyOf(0));
  final temp5 = callFn(v33_bazi_calculation_smthLuNextBranch, <dynamic>[$yearStem]);
  dynamic $bladeBranch = get(temp5, "bladeBranch");
  dynamic $flyingBranch = get(
    v82_bazi_minor_luck_branches,
    keyOf(remainder(plus(invoke(v82_bazi_minor_luck_branches, "indexOf", <dynamic>[$bladeBranch]), 6), 12)),
  );
  dynamic $actors = <dynamic>[
    <String, dynamic>{"position": "annual", "pillar": $annualPillar},
    <String, dynamic>{"position": "luck", "pillar": $luckPillar},
  ];
  dynamic $bladeSeats = invoke($actors, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get(get($row, "pillar"), keyOf(1)) == $bladeBranch);
    },
  ]);
  dynamic $hasXingOrControl = either(
    invoke($clashes, "includes", <dynamic>["相刑"]),
    () => relation(get($controls, "length"), ">", 0),
  );
  dynamic $bathingBladeReview = (truth(get($bathingBases, "length"))
      ? <String, dynamic>{
          "bases": $bathingBases,
          "yearStem": $yearStem,
          "bladeBranch": $bladeBranch,
          "seats": $bladeSeats,
          "flyingBranch": $flyingBranch,
          "flyingSeats": invoke($actors, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get(get($row, "pillar"), keyOf(1)) == $flyingBranch);
            },
          ]),
          "hasXingOrControl": $hasXingOrControl,
          "candidate": both(relation(get($bladeSeats, "length"), ">", 0), () => $hasXingOrControl),
        }
      : absent);
  dynamic $bathingJieWangReview = (truth(get($bathingBases, "length"))
      ? callFn(v82_bazi_minor_luck_smthBathingJieWang, <dynamic>[
          get($natal, "year"),
          $naYin,
          $actors,
          $hasXingOrControl,
        ])
      : absent);
  dynamic $adverseCases = <dynamic>[
    ...valuesOf((truth(get($weakBases, "length")) ? <dynamic>["unreached-birth-contention"] : <dynamic>[])),
    ...valuesOf(
      (truth(maybeGet($bathingBladeReview, "candidate")) ? <dynamic>["bathing-blade-contention"] : <dynamic>[]),
    ),
    ...valuesOf(
      (truth(maybeGet($bathingJieWangReview, "candidate")) ? <dynamic>["bathing-jie-wang-contention"] : <dynamic>[]),
    ),
  ];
  dynamic $majorLuckNaYin = callFn(v74_bazi_annual_luck_smthMajorLuckNaYin, <dynamic>[
    get($natal, "year"),
    $luckPillar,
  ]);
  dynamic $waterNaYinLuck = callFn(v74_bazi_annual_luck_smthWaterNaYinLuck, <dynamic>[$natal, $luckPillar]);
  dynamic $namedMajorExamples = callFn(v74_bazi_annual_luck_smthNamedMajorLuckExamples, <dynamic>[$natal, $luckPillar]);
  dynamic $namedAdverseExamples = invoke($namedMajorExamples, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $example = arg(argv, 0);
      return both(
        both(
          (get($example, "sourceCase") == "bing-zi-to-ren-yin"),
          () => invoke(get($example, "contacts"), "includes", <dynamic>["天干四冲"]),
        ),
        () => (get($example, "stemRelation") == "后克前"),
      );
    },
  ]);
  invoke($adverseCases, "push", <dynamic>[
    ...valuesOf(
      invoke($namedAdverseExamples, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $example = arg(argv, 0);
          return get($example, "sourceCase");
        },
      ]),
    ),
  ]);
  dynamic $favorableBases = <dynamic>[];
  if ((truth(maybeGet($majorLuckNaYin, "directionMatches")) && truth((get($majorLuckNaYin, "relation") == "同五行")))) {
    invoke($favorableBases, "push", <dynamic>["nayin-in-own-direction"]);
  }
  if (truth((maybeGet($waterNaYinLuck, "chain") == "earth-metal-water"))) {
    invoke($favorableBases, "push", <dynamic>["earth-metal-water"]);
  }
  if (truth(maybeGet(maybeGet(maybeGet($waterNaYinLuck, "fireBranchReview"), "candidateBases"), "length"))) {
    invoke($favorableBases, "push", <dynamic>["water-and-fire-branches"]);
  }
  for (final loop6 in valuesOf($namedMajorExamples)) {
    dynamic $example = loop6;
    {
      if ((truth((get($example, "sourceCase") == "wu-yin-to-ding-chou")) ||
          (truth((get($example, "sourceCase") == "ding-chou-to-ding-wei")) &&
              truth((get($example, "dingChouWeiException") == false))))) {
        invoke($favorableBases, "push", <dynamic>[get($example, "sourceCase")]);
      }
      if ((((((truth((get($example, "sourceCase") == "geng-chen-and-yi-you")) &&
                          truth(invoke(get($example, "contacts"), "includes", <dynamic>["天干五合"]))) &&
                      truth(invoke(get($example, "contacts"), "includes", <dynamic>["六合"]))) &&
                  truth((get(get($example, "natalPillarPositions"), "length") == 1))) &&
              !truth(get(get($example, "luckPillarPositions"), "length"))) &&
          !truth(maybeGet(get($example, "yiGengYearYouPositions"), "length")))) {
        invoke($favorableBases, "push", <dynamic>[get($example, "sourceCase")]);
      }
    }
  }
  dynamic $favorableConflict = both(
    relation(get($favorableBases, "length"), ">", 0),
    () => either(
      (maybeGet($waterNaYinLuck, "chain") == "fire-earth-water"),
      () => (maybeGet(maybeGet($waterNaYinLuck, "waterLuckReview"), "candidate") == true),
    ),
  );
  return <String, dynamic>{
    "profile": get(v82_bazi_minor_luck_baziMinorLuckPolicy, "majorHistory"),
    "bases": $bases,
    "clashes": $clashes,
    "controls": $controls,
    "weakBases": $weakBases,
    "bathingBladeReview": $bathingBladeReview,
    "bathingJieWangReview": $bathingJieWangReview,
    "adverseCases": $adverseCases,
    "favorableBases": (truth($favorableConflict) ? <dynamic>[] : $favorableBases),
    "favorableConflict": $favorableConflict,
    "majorLuckNaYin": $majorLuckNaYin,
    "majorLuckPolarity": callFn(v74_bazi_annual_luck_smthMajorLuckPolarity, <dynamic>[$natal, $luckPillar]),
    "waterNaYinLuck": $waterNaYinLuck,
    "namedMajorExamples": $namedMajorExamples,
    "namedAdverseExamples": $namedAdverseExamples,
  };
  return absent;
}

dynamic v82_bazi_minor_luck_canopyNobleFlanks = <dynamic>[
  <String, dynamic>{"yearStems": "丙丁", "center": "戌", "branches": "酉亥"},
  <String, dynamic>{"yearStems": "壬癸", "center": "辰", "branches": "卯巳"},
];
dynamic v82_bazi_minor_luck_smthMinorCanopyContext(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $annualPillar = arg(argv, 1);
  dynamic $minorPillar = arg(argv, 2);
  dynamic $pairs = arg(argv, 3);
  dynamic $branch = callFn(v33_bazi_calculation_smthCanopyBranch, <dynamic>[get(get($natal, "year"), keyOf(1))]);
  if (!truth($branch)) {
    return absent;
  }
  dynamic $seats = invoke(
    <dynamic>[
      <String, dynamic>{"position": "annual", "pillar": $annualPillar},
      <String, dynamic>{"position": "minor", "pillar": $minorPillar},
    ],
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get(get($row, "pillar"), keyOf(1)) == $branch);
      },
    ],
  );
  if (!truth(get($seats, "length"))) {
    return absent;
  }
  dynamic $yearStem = get(get($natal, "year"), keyOf(0));
  dynamic $listed = invoke(v82_bazi_minor_luck_canopyNobleFlanks, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        (get($row, "center") == $branch),
        () => invoke(get($row, "yearStems"), "includes", <dynamic>[$yearStem]),
      );
    },
  ]);
  dynamic $flanks = both(
    $listed,
    () => invoke(
      <dynamic>[...valuesOf(get($listed, "branches"))],
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $branch = arg(argv, 0);
          return <String, dynamic>{
            "branch": $branch,
            "columns": invoke(
              invoke(v82_bazi_minor_luck_natalLayers, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $position = arg(argv, 0);
                  return (get(get($natal, keyOf($position)), keyOf(1)) == $branch);
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $position = arg(argv, 0);
                  return <String, dynamic>{"position": $position, "pillar": get($natal, keyOf($position))};
                },
              ],
            ),
          };
        },
      ],
    ),
  );
  dynamic $voidBases =
      invoke(callFn(v33_bazi_calculation_baziNatalVoidSources, <dynamic>[$natal, $branch]), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "basis");
        },
      ]);
  dynamic $obstructions = invoke($seats, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp7 = arg(argv, 0);
      dynamic $position = get(temp7, "position");
      return invoke(
        invoke($pairs, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              either((get($row, "kind") == "六冲"), () => (get($row, "kind") == "六破")),
              () => invoke(get($row, "members"), "includes", <dynamic>[$position]),
            );
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return <String, dynamic>{
              "position": $position,
              "target": invoke(get($row, "members"), "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $id = arg(argv, 0);
                  return ($id != $position);
                },
              ]),
              "kind": get($row, "kind"),
            };
          },
        ],
      );
    },
  ]);
  dynamic $bothAtCanopy = (get($seats, "length") == 2);
  dynamic $candidate = both(
    both(
      both(
        $bothAtCanopy,
        () =>
            (maybeInvoke($flanks, "every", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return relation(get(get($row, "columns"), "length"), ">", 0);
              },
            ]) ==
            true),
      ),
      () => (get($voidBases, "length") == 0),
    ),
    () => (get($obstructions, "length") == 0),
  );
  return <String, dynamic>{
    "branch": $branch,
    "yearStem": $yearStem,
    "seats": $seats,
    "flanks": $flanks,
    "voidBases": $voidBases,
    "obstructions": $obstructions,
    "bothAtCanopy": $bothAtCanopy,
    "candidate": $candidate,
  };
  return absent;
}

dynamic v82_bazi_minor_luck_smthMinorNobleCombinations(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $annualPillar = arg(argv, 1);
  dynamic $minorPillar = arg(argv, 2);
  dynamic $actors = <dynamic>[
    <String, dynamic>{"position": "annual", "pillar": $annualPillar},
    <String, dynamic>{"position": "minor", "pillar": $minorPillar},
  ];
  return invoke(
    <dynamic>["year", "day"],
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $basis = arg(argv, 0);
        dynamic $stem = get(get($natal, keyOf($basis)), keyOf(0));
        final temp8 = callFn(v75_bazi_school_exam_smthTianyiBranches, <dynamic>[$stem]);
        dynamic $yangBranch = get(temp8, "yangBranch");
        dynamic $yinBranch = get(temp8, "yinBranch");
        dynamic $matches = invoke($actors, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            dynamic $nobleBranch = callFn(v33_bazi_calculation_baziLiuHePartner, <dynamic>[
              get(get($row, "pillar"), keyOf(1)),
            ]);
            return ((truth($nobleBranch) &&
                    (truth(($nobleBranch == $yangBranch)) || truth(($nobleBranch == $yinBranch))))
                ? <dynamic>[
                    <String, dynamic>{...fields($row), "nobleBranch": $nobleBranch},
                  ]
                : <dynamic>[]);
            return absent;
          },
        ]);
        return (truth(get($matches, "length"))
            ? <dynamic>[
                <String, dynamic>{
                  "basis": $basis,
                  "stem": $stem,
                  "matches": $matches,
                  "distinctPairs": get(
                    construct(setFn, <dynamic>[
                      invoke($matches, "map", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return get($row, "nobleBranch");
                        },
                      ]),
                    ]),
                    "size",
                  ),
                },
              ]
            : <dynamic>[]);
        return absent;
      },
    ],
  );
  return absent;
}

dynamic v82_bazi_minor_luck_yanNobleCombinations = <String, dynamic>{
  "甲": <dynamic>["己丑", "己未"],
  "戊": <dynamic>["癸丑", "癸未"],
  "庚": <dynamic>["乙丑", "乙未"],
  "乙": <dynamic>["庚子", "庚申"],
  "己": <dynamic>["甲子", "甲申"],
  "丙": <dynamic>["辛酉", "辛亥"],
  "丁": <dynamic>["壬寅", "壬辰"],
};
dynamic v82_bazi_minor_luck_smthMinorYanNobleCombinations(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $actors = arg(argv, 1);
  return invoke(
    <dynamic>["year", "day"],
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $basis = arg(argv, 0);
        dynamic $stem = get(get($natal, keyOf($basis)), keyOf(0));
        dynamic $printedPillars = get(v82_bazi_minor_luck_yanNobleCombinations, keyOf($stem));
        if (!truth($printedPillars)) {
          return <dynamic>[];
        }
        dynamic $seats = invoke(
          invoke($actors, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return invoke($printedPillars, "includes", <dynamic>[get($row, "pillar")]);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              final temp9 = arg(argv, 0);
              dynamic $position = get(temp9, "position");
              dynamic $pillar = get(temp9, "pillar");
              dynamic $contacts = get(temp9, "contacts");
              return <String, dynamic>{
                "position": $position,
                "pillar": $pillar,
                "voidSources": callFn(v33_bazi_calculation_baziNatalVoidSources, <dynamic>[
                  $natal,
                  get($pillar, keyOf(1)),
                ]),
                "obstructions": invoke($contacts, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return either((get($row, "kind") == "六冲"), () => (get($row, "kind") == "六破"));
                  },
                ]),
              };
            },
          ],
        );
        if (!truth(get($seats, "length"))) {
          return <dynamic>[];
        }
        dynamic $candidate = both(
          (get(
                construct(setFn, <dynamic>[
                  invoke($seats, "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return get($row, "pillar");
                    },
                  ]),
                ]),
                "size",
              ) ==
              2),
          () => invoke($seats, "every", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                (get(get($row, "voidSources"), "length") == 0),
                () => (get(get($row, "obstructions"), "length") == 0),
              );
            },
          ]),
        );
        return <dynamic>[
          <String, dynamic>{
            "basis": $basis,
            "stem": $stem,
            "printedPillars": $printedPillars,
            "seats": $seats,
            "candidate": $candidate,
          },
        ];
        return absent;
      },
    ],
  );
  return absent;
}

dynamic v82_bazi_minor_luck_smthMinorStemVirtue(dynamic self, List argv) {
  dynamic $monthBranch = arg(argv, 0);
  dynamic $rule = arg(argv, 1);
  dynamic $pillars = arg(argv, 2);
  if (!truth($rule)) {
    return absent;
  }
  final temp10 = $rule;
  dynamic $stem = get(temp10, "stem");
  dynamic $partner = get(temp10, "partner");
  dynamic $taboo = get(temp10, "taboo");
  dynamic $seats = invoke($pillars, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        either((get($row, "id") == "annual"), () => (get($row, "id") == "minor")),
        () => either(
          (get(get($row, "pillar"), keyOf(0)) == $stem),
          () => (get(get($row, "pillar"), keyOf(0)) == $partner),
        ),
      );
    },
  ]);
  if (!truth(get($seats, "length"))) {
    return absent;
  }
  dynamic $paired = both(
    (get($seats, "length") == 2),
    () => (get(get(get($seats, keyOf(0)), "pillar"), keyOf(0)) != get(get(get($seats, keyOf(1)), "pillar"), keyOf(0))),
  );
  dynamic $obstructions = invoke($pillars, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get(get($row, "pillar"), keyOf(0)) == $taboo);
    },
  ]);
  return <String, dynamic>{
    "monthBranch": $monthBranch,
    "stem": $stem,
    "partner": $partner,
    "taboo": $taboo,
    "seats": $seats,
    "paired": $paired,
    "obstructions": $obstructions,
    "candidate": both($paired, () => (!truth(get($obstructions, "length")))),
  };
  return absent;
}

dynamic v82_bazi_minor_luck_smthMinorHeavenVirtue(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $pillars = arg(argv, 1);
  dynamic $monthBranch = get(get($natal, "month"), keyOf(1));
  dynamic $stemReview = callFn(v82_bazi_minor_luck_smthMinorStemVirtue, <dynamic>[
    $monthBranch,
    callFn(v33_bazi_calculation_smthHeavenVirtueStemRule, <dynamic>[$monthBranch]),
    $pillars,
  ]);
  if (!truth($stemReview)) {
    return absent;
  }
  dynamic $monthGeneral = ((truth(get($stemReview, "paired")) && truth(get($natal, "utc")))
      ? callFn(v77_bazi_smth_month_duty_smthBirthMonthGeneral, <dynamic>[
          invoke(dateFn, "parse", <dynamic>[get($natal, "utc")]),
          $monthBranch,
        ])
      : absent);
  return <String, dynamic>{
    ...fields($stemReview),
    "monthGeneral": $monthGeneral,
    "candidate": both(
      get($stemReview, "candidate"),
      () => (maybeGet($monthGeneral, "matchesHeavenVirtueGeneral") == true),
    ),
  };
  return absent;
}

dynamic v82_bazi_minor_luck_heavenVirtueDirections = <dynamic>[
  <String, dynamic>{
    "month": "卯",
    "trigram": "坤",
    "partner": "巽",
    "pairs": <dynamic>["申巳", "申辰"],
  },
  <String, dynamic>{
    "month": "午",
    "trigram": "乾",
    "partner": "艮",
    "pairs": <dynamic>["寅亥", "寅戌"],
  },
  <String, dynamic>{
    "month": "酉",
    "trigram": "艮",
    "partner": "乾",
    "pairs": <dynamic>["寅亥", "寅戌"],
  },
  <String, dynamic>{
    "month": "子",
    "trigram": "巽",
    "partner": "坤",
    "pairs": <dynamic>["申巳", "申辰"],
  },
];
dynamic v82_bazi_minor_luck_smthMinorHeavenVirtueDirection(dynamic self, List argv) {
  dynamic $monthBranch = arg(argv, 0);
  dynamic $annualPillar = arg(argv, 1);
  dynamic $minorPillar = arg(argv, 2);
  dynamic $rule = invoke(v82_bazi_minor_luck_heavenVirtueDirections, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "month") == $monthBranch);
    },
  ]);
  dynamic $pairedBranches = maybeInvoke(maybeGet($rule, "pairs"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      return either(
        ($pair == plus(get($annualPillar, keyOf(1)), get($minorPillar, keyOf(1)))),
        () => ($pair == plus(get($minorPillar, keyOf(1)), get($annualPillar, keyOf(1)))),
      );
    },
  ]);
  return ((truth($rule) && truth($pairedBranches))
      ? <String, dynamic>{
          "monthBranch": $monthBranch,
          "trigram": get($rule, "trigram"),
          "partner": get($rule, "partner"),
          "pairedBranches": $pairedBranches,
        }
      : absent);
  return absent;
}

dynamic v82_bazi_minor_luck_baziMinorLuckContext(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $timeKnown = arg(argv, 1);
  dynamic $annualPillar = arg(argv, 2);
  dynamic $luckPillar = arg(argv, 3);
  dynamic $variant = arg(argv, 4);
  dynamic $present = invoke(v82_bazi_minor_luck_natalLayers, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $layer = arg(argv, 0);
      return either(($layer != "hour"), () => $timeKnown);
    },
  ]);
  if (((!truth(
            invoke(
              <dynamic>[
                ...valuesOf(
                  invoke($present, "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $layer = arg(argv, 0);
                      return get($natal, keyOf($layer));
                    },
                  ]),
                ),
                $annualPillar,
                get($variant, "pillar"),
                ...valuesOf((truth(($luckPillar != absent)) ? <dynamic>[$luckPillar] : <dynamic>[])),
              ],
              "every",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $p = arg(argv, 0);
                  return invoke(v82_bazi_minor_luck_cycle, "includes", <dynamic>[$p]);
                },
              ],
            ),
          ) ||
          !truth(
            invoke(get(v82_bazi_minor_luck_baziMinorLuckPolicy, "variants"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $value = arg(argv, 0);
                return ($value == get($variant, "variant"));
              },
            ]),
          )) ||
      !truth(invoke(<dynamic>["forward", "backward"], "includes", <dynamic>[get($variant, "direction")])))) {
    throw construct(errorFn, <dynamic>["Invalid annual/minor-luck context"]);
  }
  dynamic $pillars = <dynamic>[
    ...valuesOf(
      invoke($present, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $layer = arg(argv, 0);
          return <String, dynamic>{"id": plus("natal:", $layer), "pillar": get($natal, keyOf($layer))};
        },
      ]),
    ),
    ...valuesOf(
      (truth($luckPillar)
          ? <dynamic>[
              <String, dynamic>{"id": "luck", "pillar": $luckPillar},
            ]
          : <dynamic>[]),
    ),
    <String, dynamic>{"id": "annual", "pillar": $annualPillar},
    <String, dynamic>{"id": "minor", "pillar": get($variant, "pillar")},
  ];
  dynamic $relations = callFn(v33_bazi_calculation_baziInteractions, <dynamic>[$pillars]);
  dynamic $contacts = (dynamic self, List argv) {
    dynamic $actor = arg(argv, 0);
    return invoke(
      invoke(get($relations, "pairs"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return invoke(get($row, "members"), "includes", <dynamic>[$actor]);
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return <String, dynamic>{
            "target": invoke(get($row, "members"), "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $id = arg(argv, 0);
                return ($id != $actor);
              },
            ]),
            "kind": get($row, "kind"),
          };
        },
      ],
    );
  };
  dynamic $annualContacts = callFn($contacts, <dynamic>["annual"]);
  dynamic $minorContacts = callFn($contacts, <dynamic>["minor"]);
  dynamic $harmContacts = (dynamic self, List argv) {
    dynamic $items = arg(argv, 0);
    return invoke($items, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return either((get($row, "kind") == "相刑"), () => (get($row, "kind") == "六害"));
      },
    ]);
  };
  dynamic $annualHarm = callFn($harmContacts, <dynamic>[$annualContacts]);
  dynamic $minorHarm = callFn($harmContacts, <dynamic>[$minorContacts]);
  dynamic $annualHarmTargets = invoke($annualHarm, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return get($row, "target");
    },
  ]);
  dynamic $minorHarmTargets = invoke($minorHarm, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return get($row, "target");
    },
  ]);
  dynamic $independent = (dynamic self, List argv) {
    dynamic $items = arg(argv, 0);
    dynamic $movingPeer = arg(argv, 1);
    return invoke(
      invoke($items, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "target") != $movingPeer);
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return <String, dynamic>{
            ...fields($row),
            "pillar": get(
              invoke($pillars, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $item = arg(argv, 0);
                  return (get($item, "id") == get($row, "target"));
                },
              ]),
              "pillar",
            ),
          };
        },
      ],
    );
  };
  dynamic $annualIndependent = callFn($independent, <dynamic>[$annualHarm, "minor"]);
  dynamic $minorIndependent = callFn($independent, <dynamic>[$minorHarm, "annual"]);
  dynamic $mutual = invoke(
    invoke($annualHarm, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "target") == "minor");
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "kind");
      },
    ],
  );
  dynamic $harmEvidence = <String, dynamic>{
    "annual": $annualIndependent,
    "minor": $minorIndependent,
    "mutual": $mutual,
  };
  dynamic $hasIndependentHarm = ((truth(get($annualIndependent, "length")) && truth(get($minorIndependent, "length")))
      ? true
      : (((truth($timeKnown) && !truth(get($minorIndependent, "length"))) && !truth(get($mutual, "length")))
            ? false
            : absent));
  dynamic $dayLu = get(
    callFn(v33_bazi_calculation_smthLuNextBranch, <dynamic>[get(get($natal, "day"), keyOf(0))]),
    "luBranch",
  );
  dynamic $yearLu = get(
    callFn(v33_bazi_calculation_smthLuNextBranch, <dynamic>[get(get($natal, "year"), keyOf(0))]),
    "luBranch",
  );
  dynamic $yearHorse = invoke(v82_bazi_minor_luck_horseRows, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(get($row, "group"), "includes", <dynamic>[get(get($natal, "year"), keyOf(1))]);
    },
  ]);
  dynamic $annualBranch = get($annualPillar, keyOf(1));
  dynamic $minorBranch = get(get($variant, "pillar"), keyOf(1));
  dynamic $nobleSeason = ((truth($timeKnown) && truth(get($natal, "utc")))
      ? maybeGet(
          callFn(v75_bazi_school_exam_schoolExamNobleSeason, <dynamic>[
            invoke(dateFn, "parse", <dynamic>[get($natal, "utc")]),
          ]),
          "season",
        )
      : absent);
  dynamic $actors = <dynamic>[
    <String, dynamic>{"position": "annual", "pillar": $annualPillar, "contacts": $annualContacts},
    <String, dynamic>{"position": "minor", "pillar": get($variant, "pillar"), "contacts": $minorContacts},
  ];
  dynamic $stemReviews = invoke(
    <dynamic>["year", "day"],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $basis = arg(argv, 0);
        dynamic $stem = get(get($natal, keyOf($basis)), keyOf(0));
        final temp11 = callFn(v75_bazi_school_exam_smthTianyiBranches, <dynamic>[$stem, $nobleSeason]);
        dynamic $nobleBranch = get(temp11, "chosenNobleBranch");
        dynamic $sides = invoke($actors, "map", <dynamic>[
          (dynamic self, List argv) {
            final temp12 = arg(argv, 0);
            dynamic $position = get(temp12, "position");
            dynamic $pillar = get(temp12, "pillar");
            dynamic $contacts = get(temp12, "contacts");
            dynamic $branch = get($pillar, keyOf(1));
            if (truth(($branch != $nobleBranch))) {
              return <String, dynamic>{
                "support": callFn(v82_bazi_minor_luck_stemSupport, <dynamic>[$stem, $branch, false]),
              };
            }
            dynamic $voidSources = callFn(v33_bazi_calculation_baziNatalVoidSources, <dynamic>[$natal, $branch]);
            dynamic $obstructions = invoke($contacts, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return either((get($row, "kind") == "六冲"), () => (get($row, "kind") == "六破"));
              },
            ]);
            dynamic $voidCombinations = (truth(get($voidSources, "length"))
                ? invoke($contacts, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get($row, "kind") == "六合");
                    },
                  ])
                : <dynamic>[]);
            dynamic $eligible = both(
              (!truth(get($voidSources, "length"))),
              () => (!truth(get($obstructions, "length"))),
            );
            return <String, dynamic>{
              "support": callFn(v82_bazi_minor_luck_stemSupport, <dynamic>[$stem, $branch, $eligible]),
              "noble": <String, dynamic>{
                "position": $position,
                "pillar": $pillar,
                "voidSources": $voidSources,
                "obstructions": $obstructions,
                "voidCombinations": $voidCombinations,
                "eligible": $eligible,
              },
            };
            return absent;
          },
        ]);
        final temp13 = valuesOf($sides).toList();
        dynamic $annual = arg(temp13, 0);
        dynamic $minor = arg(temp13, 1);
        dynamic $seats = invoke($sides, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (truth(get($row, "noble")) ? <dynamic>[get($row, "noble")] : <dynamic>[]);
          },
        ]);
        dynamic $blocked = both(
          invoke($sides, "every", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return either(get(get($row, "support"), "length"), () => get($row, "noble"));
            },
          ]),
          () => invoke($sides, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (!truth(get(get($row, "support"), "length")));
            },
          ]),
        );
        return <String, dynamic>{
          "basis": $basis,
          "stem": $stem,
          "nobleBranch": $nobleBranch,
          "seats": $seats,
          "blocked": $blocked,
          "annual": get($annual, "support"),
          "minor": get($minor, "support"),
        };
        return absent;
      },
    ],
  );
  dynamic $commonStemSupport = invoke(
    invoke($stemReviews, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(get(get($row, "annual"), "length"), () => get(get($row, "minor"), "length"));
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp14 = arg(argv, 0);
        dynamic $basis = get(temp14, "basis");
        dynamic $stem = get(temp14, "stem");
        dynamic $annual = get(temp14, "annual");
        dynamic $minor = get(temp14, "minor");
        return <String, dynamic>{"basis": $basis, "stem": $stem, "annual": $annual, "minor": $minor};
      },
    ],
  );
  dynamic $directNobleReview = invoke(
    invoke($stemReviews, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get(get($row, "seats"), "length");
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp15 = arg(argv, 0);
        dynamic $basis = get(temp15, "basis");
        dynamic $stem = get(temp15, "stem");
        dynamic $nobleBranch = get(temp15, "nobleBranch");
        dynamic $seats = get(temp15, "seats");
        return <String, dynamic>{"basis": $basis, "stem": $stem, "nobleBranch": $nobleBranch, "seats": $seats};
      },
    ],
  );
  dynamic $annualHorseClass = callFn(v82_bazi_minor_luck_readHorseClass, <dynamic>[$yearHorse, $annualPillar]);
  dynamic $minorHorseClass = callFn(v82_bazi_minor_luck_readHorseClass, <dynamic>[$yearHorse, get($variant, "pillar")]);
  dynamic $stemBranchCombine = both(
    both(
      invoke(<dynamic>[$annualBranch, $minorBranch], "includes", <dynamic>[get($yearHorse, "at")]),
      () => invoke(<dynamic>[$annualBranch, $minorBranch], "includes", <dynamic>[get($yearHorse, "combinesAt")]),
    ),
    () => invoke(get($relations, "pairs"), "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          both((get($row, "kind") == "天干五合"), () => invoke(get($row, "members"), "includes", <dynamic>["annual"])),
          () => invoke(get($row, "members"), "includes", <dynamic>["minor"]),
        );
      },
    ]),
  );
  dynamic $commonHorseSupport = ((truth($annualHorseClass) && truth($minorHorseClass))
      ? "same_horse_position"
      : ((truth(($annualBranch == get($yearHorse, "combinesAt"))) &&
                truth(($minorBranch == get($yearHorse, "combinesAt"))))
            ? "both_combine_with_horse"
            : (truth($stemBranchCombine) ? "stem_and_branch_combine_with_horse" : absent)));
  dynamic $horseSeats = invoke(
    invoke(
      <dynamic>[
        <String, dynamic>{"position": "annual", "pillar": $annualPillar},
        <String, dynamic>{"position": "minor", "pillar": get($variant, "pillar")},
      ],
      "filter",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get(get($row, "pillar"), keyOf(1)) == get($yearHorse, "at"));
        },
      ],
    ),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return callFn(v76_bazi_smth_horse_smthHorseSeatReview, <dynamic>[$natal, $row, get($relations, "pairs")]);
      },
    ],
  );
  dynamic $blockedHorseSeats = invoke(
    invoke($horseSeats, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return either(
          get($row, "progressRestriction"),
          () => both(
            both($timeKnown, () => relation(get(get($row, "voidSources"), "length"), ">", 0)),
            () => (!truth(get(get($row, "voidCombinations"), "length"))),
          ),
        );
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "position");
      },
    ],
  );
  dynamic $horseSupports = both(
    both(
      both(($commonHorseSupport != absent), () => (!truth(maybeGet($annualHorseClass, "supportUnverified")))),
      () => (!truth(maybeGet($minorHorseClass, "supportUnverified"))),
    ),
    () => (!truth(get($blockedHorseSeats, "length"))),
  );
  dynamic $canopyReview = (truth($timeKnown)
      ? callFn(v82_bazi_minor_luck_smthMinorCanopyContext, <dynamic>[
          $natal,
          $annualPillar,
          get($variant, "pillar"),
          get($relations, "pairs"),
        ])
      : absent);
  dynamic $nobleCombinationReview = callFn(v82_bazi_minor_luck_smthMinorNobleCombinations, <dynamic>[
    $natal,
    $annualPillar,
    get($variant, "pillar"),
  ]);
  dynamic $yanNobleCombinationReview = ((truth($timeKnown) && truth($luckPillar))
      ? callFn(v82_bazi_minor_luck_smthMinorYanNobleCombinations, <dynamic>[$natal, $actors])
      : absent);
  dynamic $monthBranch = get(get($natal, "month"), keyOf(1));
  dynamic $moonVirtueReview = ((truth($timeKnown) && truth($luckPillar))
      ? callFn(v82_bazi_minor_luck_smthMinorStemVirtue, <dynamic>[
          $monthBranch,
          callFn(v33_bazi_calculation_smthMoonVirtueRule, <dynamic>[$monthBranch]),
          $pillars,
        ])
      : absent);
  dynamic $heavenVirtueReview = ((truth($timeKnown) && truth($luckPillar))
      ? callFn(v82_bazi_minor_luck_smthMinorHeavenVirtue, <dynamic>[$natal, $pillars])
      : absent);
  dynamic $heavenVirtueDirectionReview = ((truth($timeKnown) && truth($luckPillar))
      ? callFn(v82_bazi_minor_luck_smthMinorHeavenVirtueDirection, <dynamic>[
          $monthBranch,
          $annualPillar,
          get($variant, "pillar"),
        ])
      : absent);
  dynamic $detail = (dynamic self, List argv) {
    dynamic $pillar = arg(argv, 0);
    dynamic $computed = callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
      $pillar,
      get(get($natal, "day"), keyOf(0)),
    ]);
    return <String, dynamic>{
      "tenGod": get($computed, "tenGod"),
      "mainQiTenGod": maybeGet(get(get($computed, "hiddenStems"), keyOf(0)), "tenGod"),
      "naYin": get($computed, "naYin"),
      "standardDayPhase": get($computed, "phase"),
      "atDayLu": (get($pillar, keyOf(1)) == $dayLu),
      "atYearLu": (get($pillar, keyOf(1)) == $yearLu),
      "atYearHorse": (get($pillar, keyOf(1)) == get($yearHorse, "at")),
    };
    return absent;
  };
  return <String, dynamic>{
    "profile": get(v82_bazi_minor_luck_baziMinorLuckPolicy, "profile"),
    "variant": get($variant, "variant"),
    "direction": get($variant, "direction"),
    "timeKnown": $timeKnown,
    "dayMaster": get(get($natal, "day"), keyOf(0)),
    "annualPillar": $annualPillar,
    "minorPillar": get($variant, "pillar"),
    "luckPillar": $luckPillar,
    "hasMajorLuck": callFn(booleanFn, <dynamic>[$luckPillar]),
    "annual": callFn($detail, <dynamic>[$annualPillar]),
    "minor": callFn($detail, <dynamic>[get($variant, "pillar")]),
    "dayLuBranch": $dayLu,
    "yearLuBranch": $yearLu,
    "yearHorseBranch": get($yearHorse, "at"),
    "yearHorseCombineBranch": get($yearHorse, "combinesAt"),
    "harmEvidence": $harmEvidence,
    "hasIndependentHarm": $hasIndependentHarm,
    "commonStemSupport": $commonStemSupport,
    "commonHorseSupport": $commonHorseSupport,
    "nobleSeason": $nobleSeason,
    "horseProfile": get(v82_bazi_minor_luck_baziMinorLuckPolicy, "horse"),
    "horseEvidence": <String, dynamic>{
      "annual": $annualHorseClass,
      "minor": $minorHorseClass,
      "annualAtResponseBranch": invoke(get($yearHorse, "responseBranches"), "includes", <dynamic>[$annualBranch]),
      "minorAtResponseBranch": invoke(get($yearHorse, "responseBranches"), "includes", <dynamic>[$minorBranch]),
      "seats": $horseSeats,
      "blockedPositions": $blockedHorseSeats,
    },
    "hasSharedSourceSupport": ((truth(get($commonStemSupport, "length")) || truth($horseSupports))
        ? true
        : ((truth(
                    invoke($stemReviews, "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return get($row, "blocked");
                      },
                    ]),
                  ) ||
                  (truth($commonHorseSupport) && truth(get($blockedHorseSeats, "length"))))
              ? false
              : absent)),
    "directNobleProfile": get(v82_bazi_minor_luck_baziMinorLuckPolicy, "directNoble"),
    "directNobleReview": $directNobleReview,
    "canopyProfile": (truth($timeKnown) ? get(v82_bazi_minor_luck_baziMinorLuckPolicy, "canopy") : absent),
    "canopyReview": $canopyReview,
    "hasSharedCanopySupport": (truth($timeKnown) ? (maybeGet($canopyReview, "candidate") == true) : absent),
    "nobleCombinationProfile": get(v82_bazi_minor_luck_baziMinorLuckPolicy, "nobleCombinations"),
    "nobleCombinationReview": $nobleCombinationReview,
    "hasSharedNobleCombinationSupport": invoke($nobleCombinationReview, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "distinctPairs") == 2);
      },
    ]),
    "yanNobleCombinationProfile": (truth($yanNobleCombinationReview)
        ? get(v82_bazi_minor_luck_baziMinorLuckPolicy, "yanNobleCombinations")
        : absent),
    "yanNobleCombinationReview": $yanNobleCombinationReview,
    "hasSharedYanNobleCombinationSupport": maybeInvoke($yanNobleCombinationReview, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "candidate");
      },
    ]),
    "moonVirtueProfile": ((truth($timeKnown) && truth($luckPillar))
        ? get(v82_bazi_minor_luck_baziMinorLuckPolicy, "moonVirtue")
        : absent),
    "moonVirtueReview": $moonVirtueReview,
    "hasSharedMoonVirtueSupport": (maybeGet($moonVirtueReview, "candidate") == true),
    "heavenVirtueProfile": ((truth($timeKnown) && truth($luckPillar))
        ? get(v82_bazi_minor_luck_baziMinorLuckPolicy, "heavenVirtue")
        : absent),
    "heavenVirtueReview": $heavenVirtueReview,
    "heavenVirtueDirectionReview": $heavenVirtueDirectionReview,
    "hasSharedHeavenVirtueSupport": (maybeGet($heavenVirtueReview, "candidate") == true),
    "annualContacts": $annualContacts,
    "minorContacts": $minorContacts,
    "annualHarmTargets": $annualHarmTargets,
    "minorHarmTargets": $minorHarmTargets,
    "jointNatalHarmTargets": <dynamic>[
      ...valuesOf(
        construct(setFn, <dynamic>[
          invoke($annualHarmTargets, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $id = arg(argv, 0);
              return both(
                invoke($id, "startsWith", <dynamic>["natal:"]),
                () => invoke($minorHarmTargets, "includes", <dynamic>[$id]),
              );
            },
          ]),
        ]),
      ),
    ],
    "threePunishments": invoke(
      invoke(get($relations, "groups"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both(
            (get($row, "kind") == "三刑"),
            () => invoke(invoke(get($row, "byBranch"), "flat", <dynamic>[]), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $id = arg(argv, 0);
                return either(($id == "annual"), () => ($id == "minor"));
              },
            ]),
          );
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return <String, dynamic>{"branches": get($row, "values"), "participants": get($row, "byBranch")};
        },
      ],
    ),
    "sourceEffects": "unresolved-source-calendar-variant-actors-and-usefulness",
  };
  return absent;
}

dynamic v82_bazi_minor_luck_smthMinorLuckAgreement(dynamic self, List argv) {
  dynamic $readings = arg(argv, 0);
  dynamic $history = arg(argv, 1);
  final temp16 = valuesOf($readings).toList();
  dynamic $first = arg(temp16, 0);
  dynamic $others = temp16.skip(1).toList();
  dynamic $ownDirection = invoke(get($history, "favorableBases"), "includes", <dynamic>["nayin-in-own-direction"]);
  dynamic $namedFavorable = invoke(get($history, "favorableBases"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $basis = arg(argv, 0);
      return invoke(
        <dynamic>["geng-chen-and-yi-you", "ding-chou-to-ding-wei", "wu-yin-to-ding-chou"],
        "includes",
        <dynamic>[$basis],
      );
    },
  ]);
  dynamic $sharedHarm =
      (((truth($ownDirection) || truth($namedFavorable)) && truth((get(get($history, "adverseCases"), "length") == 0)))
      ? invoke(get(get($first, "harmEvidence"), "annual"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $annual = arg(argv, 0);
            return both(
              invoke(get($annual, "target"), "startsWith", <dynamic>["natal:"]),
              () => invoke($readings, "every", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return invoke(get(get($row, "harmEvidence"), "minor"), "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $minor = arg(argv, 0);
                      return both(
                        (get($minor, "target") == get($annual, "target")),
                        () => (get($minor, "kind") == get($annual, "kind")),
                      );
                    },
                  ]);
                },
              ]),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $harm = (truth($ownDirection) ? $sharedHarm : <dynamic>[]);
  dynamic $namedHarm = (((!truth($ownDirection) && truth($namedFavorable)) && truth(get($sharedHarm, "length")))
      ? <String, dynamic>{"sourceCase": $namedFavorable, "positions": $sharedHarm}
      : absent);
  dynamic $minorOnlyHarm =
      (((truth($ownDirection) && truth((get(get($history, "adverseCases"), "length") == 0))) &&
          truth(
            invoke($readings, "every", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  (!truth(get(get(get($row, "harmEvidence"), "annual"), "length"))),
                  () => (!truth(get(get(get($row, "harmEvidence"), "mutual"), "length"))),
                );
              },
            ]),
          ))
      ? invoke(get(get($first, "harmEvidence"), "minor"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $witness = arg(argv, 0);
            return both(
              invoke(get($witness, "target"), "startsWith", <dynamic>["natal:"]),
              () => invoke($others, "every", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return invoke(get(get($row, "harmEvidence"), "minor"), "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $other = arg(argv, 0);
                      return both(
                        (get($other, "target") == get($witness, "target")),
                        () => (get($other, "kind") == get($witness, "kind")),
                      );
                    },
                  ]);
                },
              ]),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $agreesOnWeakLuck = both(
    (get(get($history, "weakBases"), "length") == 2),
    () => (get(get($history, "favorableBases"), "length") == 0),
  );
  dynamic $common = (truth($agreesOnWeakLuck)
      ? invoke(get($first, "commonStemSupport"), "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return invoke(
              <dynamic>["禄", "长生", "帝旺"],
              "flatMap",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $kind = arg(argv, 0);
                  return (((truth(invoke(get($row, "annual"), "includes", <dynamic>[$kind])) &&
                              truth(invoke(get($row, "minor"), "includes", <dynamic>[$kind]))) &&
                          truth(
                            invoke($others, "every", <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $other = arg(argv, 0);
                                return invoke(get($other, "commonStemSupport"), "some", <dynamic>[
                                  (dynamic self, List argv) {
                                    dynamic $support = arg(argv, 0);
                                    return both(
                                      both(
                                        both(
                                          (get($support, "basis") == get($row, "basis")),
                                          () => (get($support, "stem") == get($row, "stem")),
                                        ),
                                        () => invoke(get($support, "annual"), "includes", <dynamic>[$kind]),
                                      ),
                                      () => invoke(get($support, "minor"), "includes", <dynamic>[$kind]),
                                    );
                                  },
                                ]);
                              },
                            ]),
                          ))
                      ? <dynamic>[
                          <String, dynamic>{"basis": get($row, "basis"), "stem": get($row, "stem"), "kind": $kind},
                        ]
                      : <dynamic>[]);
                },
              ],
            );
          },
        ])
      : <dynamic>[]);
  dynamic $lu = invoke(
    invoke($common, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "kind") == "禄");
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp17 = arg(argv, 0);
        dynamic $basis = get(temp17, "basis");
        dynamic $stem = get(temp17, "stem");
        return <String, dynamic>{"basis": $basis, "stem": $stem};
      },
    ],
  );
  dynamic $stemGrowth = invoke($common, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "kind") != "禄");
    },
  ]);
  dynamic $directNoble = (truth($agreesOnWeakLuck)
      ? invoke(get($first, "directNobleReview"), "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp18 = arg(argv, 0);
            dynamic $basis = get(temp18, "basis");
            dynamic $stem = get(temp18, "stem");
            dynamic $nobleBranch = get(temp18, "nobleBranch");
            return ((truth($nobleBranch) &&
                    truth(
                      invoke($readings, "every", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return invoke(get($row, "directNobleReview"), "some", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $review = arg(argv, 0);
                              return both(
                                both(
                                  both(
                                    both((get($review, "basis") == $basis), () => (get($review, "stem") == $stem)),
                                    () => (get($review, "nobleBranch") == $nobleBranch),
                                  ),
                                  () => (get(get($review, "seats"), "length") == 2),
                                ),
                                () => invoke(get($review, "seats"), "every", <dynamic>[
                                  (dynamic self, List argv) {
                                    dynamic $seat = arg(argv, 0);
                                    return get($seat, "eligible");
                                  },
                                ]),
                              );
                            },
                          ]);
                        },
                      ]),
                    ))
                ? <dynamic>[
                    <String, dynamic>{"basis": $basis, "stem": $stem, "branch": $nobleBranch},
                  ]
                : <dynamic>[]);
          },
        ])
      : <dynamic>[]);
  return <String, dynamic>{
    "harm": $harm,
    "lu": $lu,
    ...fields(both($namedHarm, () => <String, dynamic>{"namedHarm": $namedHarm})),
    ...fields(both(get($minorOnlyHarm, "length"), () => <String, dynamic>{"minorOnlyHarm": $minorOnlyHarm})),
    ...fields(both(get($stemGrowth, "length"), () => <String, dynamic>{"stemGrowth": $stemGrowth})),
    ...fields(both(get($directNoble, "length"), () => <String, dynamic>{"directNoble": $directNoble})),
  };
  return absent;
}
