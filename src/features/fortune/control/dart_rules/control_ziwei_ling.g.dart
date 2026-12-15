// GENERATED from src/features/fortune/control/ziwei-ling.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v27_ziwei_ling_lingZiweiPolicy = <String, dynamic>{
  "profile": "ling-doujun-jie-month-civil-day-v1",
  "table": "ling-ten-stems-geng-double-ji-v1",
  "dayBoundary": "北京日历午夜",
  "monthBoundary": "农历月宫与交节月干分别切段",
  "leapPolicy": "regular-flow-months-before-insertion-resolved",
  "taiyinBrightness": "ling-taiyin-source-table-v1",
  "wenchangBrightness": "ling-wenchang-temple-or-prosperous-six-palaces-v1",
  "natalLiteraryPlacementProof": "ling-wenchang-wenqu-birth-hour-v1",
  "dailyLifeArea": "daily-life-void-support-peach-contact-travel-v2",
  "dailyLearningPlacementProof": "ling-verified-daily-void-pair-v1",
  "dailyStudySupportPlacementProof": "ling-verified-daily-study-support-v1",
};
dynamic v27_ziwei_ling_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v27_ziwei_ling_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v27_ziwei_ling_palaceNames = <dynamic>["命宫", "兄弟", "夫妻", "子女", "财帛", "疾厄", "迁移", "仆役", "官禄", "田宅", "福德", "父母"];
dynamic v27_ziwei_ling_table = <dynamic>[
  <dynamic>["廉贞", "破军", "武曲", "太阳"],
  <dynamic>["天机", "天梁", "紫微", "太阴"],
  <dynamic>["天同", "天机", "文昌", "廉贞"],
  <dynamic>["太阴", "天同", "天机", "巨门"],
  <dynamic>["贪狼", "太阴", "右弼", "天机"],
  <dynamic>["武曲", "贪狼", "天梁", "文曲"],
  <dynamic>["太阳", "武曲", "太阴", "天同"],
  <dynamic>["巨门", "太阳", "文曲", "文昌"],
  <dynamic>["天梁", "紫微", "左辅", "武曲"],
  <dynamic>["破军", "巨门", "太阴", "贪狼"],
];
dynamic v27_ziwei_ling_lunarYears = lunarLibrary;
dynamic v27_ziwei_ling_mod12 = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return remainder(plus(remainder($value, 12), 12), 12);
};
dynamic v27_ziwei_ling_hourMs = 3600000;
dynamic v27_ziwei_ling_dayMs = (24 * v27_ziwei_ling_hourMs);
dynamic v27_ziwei_ling_offset = (8 * v27_ziwei_ling_hourMs);
dynamic v27_ziwei_ling_beijingMidnight = (dynamic self, List argv) {
  dynamic $instant = arg(argv, 0);
  return ((invoke(mathClass, "floor", <dynamic>[(plus($instant, v27_ziwei_ling_offset) / v27_ziwei_ling_dayMs)]) *
          v27_ziwei_ling_dayMs) -
      v27_ziwei_ling_offset);
};
dynamic v27_ziwei_ling_auspiciousStars = <dynamic>["左辅", "右弼", "文昌", "文曲", "天魁", "天钺", "禄存"];
dynamic v27_ziwei_ling_literaryStars = <dynamic>["文昌", "文曲"];
dynamic v27_ziwei_ling_nobleStars = <dynamic>["天魁", "天钺"];
dynamic v27_ziwei_ling_lingNoblePairs = <dynamic>["丑未", "子申", "亥酉", "亥酉", "丑未", "子申", "丑未", "午寅", "卯巳", "卯巳"];
dynamic v27_ziwei_ling_peachStars = <dynamic>["贪狼", "廉贞", "红鸾", "天喜", "天姚", "咸池"];
dynamic v27_ziwei_ling_lingTaiyinBrightness(dynamic self, List argv) {
  dynamic $branch = arg(argv, 0);
  dynamic $index = invoke(v27_ziwei_ling_branches, "indexOf", <dynamic>[$branch]);
  return ((truth((get($branch, "length") == 1)) && truth(relation($index, ">=", 0)))
      ? get("庙庙陷陷陷陷陷陷旺旺庙庙", keyOf($index))
      : absent);
  return absent;
}

dynamic v27_ziwei_ling_uniqueStarBranch(dynamic self, List argv) {
  dynamic $palaces = arg(argv, 0);
  dynamic $star = arg(argv, 1);
  dynamic $placements = invoke($palaces, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $palace = arg(argv, 0);
      return invoke(
        invoke(get($palace, "localStarNames"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $name = arg(argv, 0);
            return ($name == $star);
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            return get($palace, "branch");
          },
        ],
      );
    },
  ]);
  return (truth((get($placements, "length") == 1)) ? get($placements, keyOf(0)) : absent);
  return absent;
}

dynamic v27_ziwei_ling_palaceRelation(dynamic self, List argv) {
  dynamic $center = arg(argv, 0);
  dynamic $other = arg(argv, 1);
  dynamic $distance = callFn(v27_ziwei_ling_mod12, <dynamic>[
    (invoke(v27_ziwei_ling_branches, "indexOf", <dynamic>[$other]) -
        invoke(v27_ziwei_ling_branches, "indexOf", <dynamic>[$center])),
  ]);
  if (truth(($distance == 0))) {
    return "同宫";
  }
  if (truth(($distance == 6))) {
    return "对宫";
  }
  if ((truth(($distance == 4)) || truth(($distance == 8)))) {
    return "三合";
  }
  return absent;
  return absent;
}

dynamic v27_ziwei_ling_dailyLifeConditions(dynamic self, List argv) {
  dynamic $palaces = arg(argv, 0);
  dynamic $lifeBranch = arg(argv, 1);
  dynamic $area = arg(argv, 2);
  dynamic $contacts = arg(argv, 3);
  dynamic $voidPlacements = arg(argv, 4);
  dynamic $verifiedStarBranch = arg(argv, 5);
  dynamic $complete = arg(argv, 6);
  dynamic $decadeStemKnown = arg(argv, 7);
  dynamic $bathingBranch = arg(argv, 8);
  dynamic $positions = construct(mapFn, <dynamic>[]);
  for (final loop1 in valuesOf($palaces)) {
    dynamic $palace = loop1;
    {
      for (final loop2 in valuesOf(get($palace, "localStarNames"))) {
        dynamic $star = loop2;
        {
          invoke($positions, "set", <dynamic>[
            $star,
            (truth(invoke($positions, "has", <dynamic>[$star])) ? absent : get($palace, "branch")),
          ]);
        }
      }
    }
  }
  dynamic $knownPositions = (dynamic self, List argv) {
    dynamic $names = arg(argv, 0);
    return invoke($names, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        dynamic $branch = invoke($positions, "get", <dynamic>[$star]);
        return (truth($branch)
            ? <dynamic>[
                <String, dynamic>{"star": $star, "branch": $branch},
              ]
            : <dynamic>[]);
        return absent;
      },
    ]);
  };
  dynamic $placedContacts = invoke($contacts, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp3 = arg(argv, 0);
      dynamic $star = get(temp3, "star");
      dynamic $kind = get(temp3, "kind");
      dynamic $sourceScope = get(temp3, "sourceScope");
      dynamic $sourceStem = get(temp3, "sourceStem");
      dynamic $placements = get(temp3, "placements");
      dynamic $branch = maybeGet(get($placements, keyOf(0)), "branch");
      return ((truth($branch) && truth((invoke($positions, "get", <dynamic>[$star]) == $branch)))
          ? <dynamic>[
              <String, dynamic>{
                "star": $star,
                "kind": $kind,
                "sourceScope": $sourceScope,
                "sourceStem": $sourceStem,
                "branch": $branch,
              },
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  dynamic $voidsAtLife = invoke($voidPlacements, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "branch") == $lifeBranch);
    },
  ]);
  dynamic $dailyLearningVoidPairAtLife = (truth((get($voidsAtLife, "length") == 2))
      ? true
      : (truth(relation(get($voidPlacements, "length"), ">", get($voidsAtLife, "length"))) ? false : absent));
  dynamic $support = invoke(v27_ziwei_ling_auspiciousStars, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $star = arg(argv, 0);
      dynamic $branch = callFn($verifiedStarBranch, <dynamic>[$star]);
      return ((truth($branch) && truth(invoke($area, "includes", <dynamic>[$branch])))
          ? <dynamic>[
              <String, dynamic>{"star": $star, "branch": $branch},
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  dynamic $favorable = (dynamic self, List argv) {
    dynamic $kind = arg(argv, 0);
    return invoke(<dynamic>["禄", "权", "科"], "includes", <dynamic>[$kind]);
  };
  dynamic $beneficialContacts = invoke($placedContacts, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        both(
          invoke($area, "includes", <dynamic>[get($row, "branch")]),
          () => callFn($favorable, <dynamic>[get($row, "kind")]),
        ),
        () => (callFn($verifiedStarBranch, <dynamic>[get($row, "star")]) == get($row, "branch")),
      );
    },
  ]);
  dynamic $voidKe = invoke($beneficialContacts, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        both((get($row, "branch") == $lifeBranch), () => (get($row, "kind") == "科")),
        () => invoke(<dynamic>["武曲", "紫微"], "includes", <dynamic>[get($row, "star")]),
      );
    },
  ]);
  dynamic $transformations = invoke($beneficialContacts, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (!truth(invoke($voidKe, "includes", <dynamic>[$row])));
    },
  ]);
  dynamic $dailyStudySupport = (truth(get($voidsAtLife, "length"))
      ? <String, dynamic>{
          "voidsAtLife": $voidsAtLife,
          "support": $support,
          "transformations": $transformations,
          "voidKe": $voidKe,
        }
      : absent);
  dynamic $hasSupport = (truth(relation(get($support, "length"), ">", 0))
      ? true
      : (truth(
              invoke(v27_ziwei_ling_auspiciousStars, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $star = arg(argv, 0);
                  return (callFn($verifiedStarBranch, <dynamic>[$star]) == absent);
                },
              ]),
            )
            ? absent
            : false));
  dynamic $hasBeneficialTransformation = (truth(relation(get($transformations, "length"), ">", 0))
      ? true
      : ((!truth($decadeStemKnown) ||
                truth(
                  invoke($contacts, "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return both(
                        callFn($favorable, <dynamic>[get($row, "kind")]),
                        () => (callFn($verifiedStarBranch, <dynamic>[get($row, "star")]) == absent),
                      );
                    },
                  ]),
                ))
            ? absent
            : false));
  dynamic $studyChecks = <dynamic>[$dailyLearningVoidPairAtLife, $hasSupport, $hasBeneficialTransformation];
  dynamic $study = <String, dynamic>{
    "dailyLearningPlacementProof": get(v27_ziwei_ling_lingZiweiPolicy, "dailyLearningPlacementProof"),
    "dailyLearningVoidPairAtLife": $dailyLearningVoidPairAtLife,
    "dailyStudySupportPlacementProof": get(v27_ziwei_ling_lingZiweiPolicy, "dailyStudySupportPlacementProof"),
    "dailyStudySupportedCandidate": (truth(invoke($studyChecks, "includes", <dynamic>[false]))
        ? false
        : (truth(invoke($studyChecks, "includes", <dynamic>[absent])) ? absent : true)),
    "dailyStudySupport": $dailyStudySupport,
  };
  if (!truth($complete)) {
    return $study;
  }
  dynamic $peachPositions = callFn($knownPositions, <dynamic>[v27_ziwei_ling_peachStars]);
  if (truth($bathingBranch)) {
    invoke($peachPositions, "push", <dynamic>[
      <String, dynamic>{"star": "沐浴", "branch": $bathingBranch},
    ]);
  }
  dynamic $dailyLu = invoke($placedContacts, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        both((get($row, "sourceScope") == "daily"), () => (get($row, "kind") == "禄")),
        () => invoke(<dynamic>["廉贞", "贪狼"], "includes", <dynamic>[get($row, "star")]),
      );
    },
  ]);
  dynamic $dailyPeachLu = both(
    $dailyLu,
    () => <String, dynamic>{
      ...fields($dailyLu),
      "companions": invoke($peachPositions, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $position = arg(argv, 0);
          dynamic $relation = callFn(v27_ziwei_ling_palaceRelation, <dynamic>[
            get($dailyLu, "branch"),
            get($position, "branch"),
          ]);
          return ((truth((get($position, "star") != get($dailyLu, "star"))) && truth($relation))
              ? <dynamic>[
                  <String, dynamic>{...fields($position), "relation": $relation},
                ]
              : <dynamic>[]);
          return absent;
        },
      ]),
    },
  );
  dynamic $migrationBranch = get(
    v27_ziwei_ling_branches,
    keyOf(
      callFn(v27_ziwei_ling_mod12, <dynamic>[
        plus(invoke(v27_ziwei_ling_branches, "indexOf", <dynamic>[$lifeBranch]), 6),
      ]),
    ),
  );
  dynamic $movementBranches = <dynamic>[$lifeBranch, $migrationBranch];
  dynamic $tianjiJi = invoke($placedContacts, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        both(
          both(
            both((get($row, "sourceScope") == "daily"), () => (get($row, "star") == "天机")),
            () => (get($row, "kind") == "忌"),
          ),
          () => (callFn($verifiedStarBranch, <dynamic>[get($row, "star")]) == get($row, "branch")),
        ),
        () => invoke($movementBranches, "includes", <dynamic>[get($row, "branch")]),
      );
    },
  ]);
  dynamic $tianliangBranch = callFn($verifiedStarBranch, <dynamic>["天梁"]);
  dynamic $horseBranch = callFn($verifiedStarBranch, <dynamic>["天马"]);
  dynamic $pairRelation = both(
    both($tianliangBranch, () => $horseBranch),
    () => callFn(v27_ziwei_ling_palaceRelation, <dynamic>[$tianliangBranch, $horseBranch]),
  );
  dynamic $liangMa =
      (((((truth($tianliangBranch) && truth($horseBranch)) &&
                  truth(invoke($movementBranches, "includes", <dynamic>[$tianliangBranch]))) &&
              truth(invoke("寅申巳亥", "includes", <dynamic>[$horseBranch]))) &&
          ((truth(($pairRelation == "同宫")) && truth(($tianliangBranch == "寅"))) ||
              (truth(invoke("申巳亥", "includes", <dynamic>[$tianliangBranch])) &&
                  (truth(($pairRelation == "同宫")) || truth(($pairRelation == "对宫"))))))
      ? <String, dynamic>{"tianliangBranch": $tianliangBranch, "horseBranch": $horseBranch, "relation": $pairRelation}
      : absent);
  dynamic $dailyTravelReasons = <dynamic>[
    ...valuesOf((truth($tianjiJi) ? <dynamic>["天机化忌"] : <dynamic>[])),
    ...valuesOf((truth($liangMa) ? <dynamic>["梁马飘荡"] : <dynamic>[])),
  ];
  return <String, dynamic>{
    ...fields($study),
    "dailyPeachLuCandidate": callFn(booleanFn, <dynamic>[maybeGet(maybeGet($dailyPeachLu, "companions"), "length")]),
    "dailyPeachLu": $dailyPeachLu,
    "dailyTravelReasons": $dailyTravelReasons,
    "dailyTravelEvidence": ((truth($tianjiJi) || truth($liangMa))
        ? <String, dynamic>{"tianjiJi": $tianjiJi, "liangMa": $liangMa}
        : absent),
  };
  return absent;
}

dynamic v27_ziwei_ling_lingTransformations(dynamic self, List argv) {
  dynamic $stem = arg(argv, 0);
  dynamic $row = get(v27_ziwei_ling_table, keyOf(invoke(v27_ziwei_ling_stems, "indexOf", <dynamic>[$stem])));
  if (!truth($row)) {
    throw construct(errorFn, <dynamic>["Unknown Ling transformation stem"]);
  }
  return <dynamic>[
    ...valuesOf(
      invoke($row, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $star = arg(argv, 0);
          dynamic $index = arg(argv, 1);
          return <String, dynamic>{
            "star": $star,
            "kind": get(<dynamic>["禄", "权", "科", "忌"], keyOf($index)),
          };
        },
      ]),
    ),
    ...valuesOf(
      (truth(($stem == "庚"))
          ? <dynamic>[
              <String, dynamic>{"star": "天相", "kind": "忌"},
            ]
          : <dynamic>[]),
    ),
  ];
  return absent;
}

dynamic v27_ziwei_ling_lingDoujun(dynamic self, List argv) {
  dynamic $yearBranch = arg(argv, 0);
  dynamic $birthMonth = arg(argv, 1);
  dynamic $birthHourBranch = arg(argv, 2);
  if (((((((!truth(invoke(v27_ziwei_ling_branches, "includes", <dynamic>[$yearBranch])) ||
                          truth((get($yearBranch, "length") != 1))) ||
                      !truth(invoke(v27_ziwei_ling_branches, "includes", <dynamic>[$birthHourBranch]))) ||
                  truth((get($birthHourBranch, "length") != 1))) ||
              !truth(invoke(numberFn, "isInteger", <dynamic>[$birthMonth]))) ||
          truth(relation($birthMonth, "<", 1))) ||
      truth(relation($birthMonth, ">", 12)))) {
    throw construct(errorFn, <dynamic>["Invalid Ling Doujun basis"]);
  }
  return get(
    v27_ziwei_ling_branches,
    keyOf(
      callFn(v27_ziwei_ling_mod12, <dynamic>[
        plus(
          (invoke(v27_ziwei_ling_branches, "indexOf", <dynamic>[$yearBranch]) - ($birthMonth - 1)),
          invoke(v27_ziwei_ling_branches, "indexOf", <dynamic>[$birthHourBranch]),
        ),
      ]),
    ),
  );
  return absent;
}

dynamic v27_ziwei_ling_birthBasis(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $date = maybeGet(get($natal, "rawDates"), "lunarDate");
  dynamic $hour = maybeGet(maybeGet(maybeGet(get($natal, "rawDates"), "chineseDate"), "hourly"), keyOf(1));
  dynamic $yearStem = maybeGet(maybeGet(maybeGet(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(0));
  dynamic $yearBranch = maybeGet(maybeGet(maybeGet(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1));
  dynamic $valid = both(
    both(
      both(
        both(
          both(
            both(
              both(
                both(
                  both(
                    both($date, () => invoke(numberFn, "isInteger", <dynamic>[get($date, "lunarMonth")])),
                    () => relation(get($date, "lunarMonth"), ">=", 1),
                  ),
                  () => relation(get($date, "lunarMonth"), "<=", 12),
                ),
                () => (kindOf(get($date, "isLeap")) == "boolean"),
              ),
              () => (kindOf($hour) == "string"),
            ),
            () => (get($hour, "length") == 1),
          ),
          () => invoke(v27_ziwei_ling_branches, "includes", <dynamic>[$hour]),
        ),
        () => (kindOf($yearStem) == "string"),
      ),
      () => (get($yearStem, "length") == 1),
    ),
    () => invoke(v27_ziwei_ling_stems, "includes", <dynamic>[$yearStem]),
  );
  if (!truth($valid)) {
    return absent;
  }
  dynamic $verifiedYearBranch =
      (((truth(invoke(numberFn, "isInteger", <dynamic>[get($date, "lunarYear")])) &&
              truth(
                (get(
                      v27_ziwei_ling_stems,
                      keyOf(remainder(plus(remainder((get($date, "lunarYear") - 4), 10), 10), 10)),
                    ) ==
                    $yearStem),
              )) &&
          truth(
            (get(
                  v27_ziwei_ling_branches,
                  keyOf(callFn(v27_ziwei_ling_mod12, <dynamic>[(get($date, "lunarYear") - 4)])),
                ) ==
                $yearBranch),
          ))
      ? $yearBranch
      : absent);
  return <String, dynamic>{
    "month": get($date, "lunarMonth"),
    "leap": get($date, "isLeap"),
    "hour": $hour,
    "yearStem": $yearStem,
    "yearBranch": $verifiedYearBranch,
  };
  return absent;
}

dynamic v27_ziwei_ling_validPalaces(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  return both(
    both(
      both(
        both(
          invoke(arrayFn, "isArray", <dynamic>[get($natal, "palaces")]),
          () => (get(get($natal, "palaces"), "length") == 12),
        ),
        () =>
            (get(
              construct(setFn, <dynamic>[
                invoke(get($natal, "palaces"), "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $palace = arg(argv, 0);
                    return get($palace, "index");
                  },
                ]),
              ]),
              "size",
            ) ==
            12),
      ),
      () =>
          (get(
            construct(setFn, <dynamic>[
              invoke(get($natal, "palaces"), "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $palace = arg(argv, 0);
                  return get($palace, "earthlyBranch");
                },
              ]),
            ]),
            "size",
          ) ==
          12),
    ),
    () => invoke(get($natal, "palaces"), "every", <dynamic>[
      (dynamic self, List argv) {
        dynamic $palace = arg(argv, 0);
        return both(
          both(
            both(
              both(
                both(
                  both(
                    invoke(numberFn, "isInteger", <dynamic>[get($palace, "index")]),
                    () => relation(get($palace, "index"), ">=", 0),
                  ),
                  () => relation(get($palace, "index"), "<", 12),
                ),
                () => invoke(v27_ziwei_ling_branches, "includes", <dynamic>[get($palace, "earthlyBranch")]),
              ),
              () => (get(get($palace, "earthlyBranch"), "length") == 1),
            ),
            () =>
                (get($palace, "index") ==
                callFn(v27_ziwei_ling_mod12, <dynamic>[
                  (invoke(v27_ziwei_ling_branches, "indexOf", <dynamic>[get($palace, "earthlyBranch")]) - 2),
                ])),
          ),
          () => invoke(
            <dynamic>[get($palace, "majorStars"), get($palace, "minorStars"), get($palace, "adjectiveStars")],
            "every",
            <dynamic>[get(arrayFn, "isArray")],
          ),
        );
      },
    ]),
  );
  return absent;
}

dynamic v27_ziwei_ling_buildLingZiweiWindow(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $period = arg(argv, 1);
  dynamic $natal = arg(argv, 2);
  dynamic $decades = arg(argv, 3);
  if ((((!truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "start")])) ||
              !truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "end")]))) ||
          truth(relation(get($window, "end"), "<=", get($window, "start")))) ||
      truth(relation((get($window, "end") - get($window, "start")), ">", (368 * v27_ziwei_ling_dayMs))))) {
    throw construct(errorFn, <dynamic>["Invalid Ling window"]);
  }
  dynamic $birth = callFn(v27_ziwei_ling_birthBasis, <dynamic>[$natal]);
  if ((!truth($birth) || !truth(callFn(v27_ziwei_ling_validPalaces, <dynamic>[$natal])))) {
    return <String, dynamic>{
      "status": "unavailable",
      "warnings": <dynamic>["令东来口径缺少完整生月、生时或十二宫依据"],
      "rows": <dynamic>[],
    };
  }
  dynamic $targets = (truth(($period == "year"))
      ? <dynamic>["decadal", "yearly"]
      : (truth(($period == "month"))
            ? <dynamic>["decadal", "yearly", "monthly"]
            : <dynamic>["decadal", "yearly", "monthly", "daily"]));
  dynamic $cuts = construct(setFn, <dynamic>[
    <dynamic>[get($window, "start"), get($window, "end")],
  ]);
  dynamic $includesDaily = invoke($targets, "includes", <dynamic>["daily"]);
  {
    dynamic $at = callFn(v27_ziwei_ling_beijingMidnight, <dynamic>[get($window, "start")]);
    for (; truth(relation($at, "<", get($window, "end"))); ($at = plus($at, v27_ziwei_ling_dayMs))) {
      if (truth(relation($at, ">", get($window, "start")))) {
        invoke($cuts, "add", <dynamic>[$at]);
      }
      dynamic $lateZi = (plus($at, v27_ziwei_ling_dayMs) - v27_ziwei_ling_hourMs);
      if (((truth($includesDaily) && truth(relation(get($window, "start"), "<", $lateZi))) &&
          truth(relation($lateZi, "<", get($window, "end"))))) {
        invoke($cuts, "add", <dynamic>[$lateZi]);
      }
    }
  }
  dynamic $jieNames = construct(mapFn, <dynamic>[]);
  {
    dynamic $term = callFn(v28_fortune_preview_nextSolarBoundary, <dynamic>[(get($window, "start") - 1)]);
    for (
      ;
      truth(relation(get($term, "time"), "<", get($window, "end")));
      ($term = callFn(v28_fortune_preview_nextSolarBoundary, <dynamic>[get($term, "time")]))
    ) {
      invoke($cuts, "add", <dynamic>[get($term, "time")]);
      invoke($jieNames, "set", <dynamic>[get($term, "time"), get($term, "name")]);
    }
  }
  for (final loop4 in valuesOf($decades)) {
    dynamic $decade = loop4;
    {
      for (final loop5 in valuesOf(<dynamic>[get($decade, "start"), get($decade, "end")])) {
        dynamic $at = loop5;
        {
          if ((truth(relation(get($window, "start"), "<", $at)) && truth(relation($at, "<", get($window, "end"))))) {
            invoke($cuts, "add", <dynamic>[$at]);
          }
        }
      }
    }
  }
  dynamic $points = invoke(
    <dynamic>[...valuesOf($cuts)],
    "sort",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $a = arg(argv, 0);
        dynamic $b = arg(argv, 1);
        return ($a - $b);
      },
    ],
  );
  dynamic $leapMonths = construct(mapFn, <dynamic>[]);
  dynamic $bathingPalaces = (truth($includesDaily)
      ? invoke(get($natal, "palaces"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $palace = arg(argv, 0);
            return (get($palace, "changsheng12") == "沐浴");
          },
        ])
      : <dynamic>[]);
  dynamic $bathingBranch = (truth((get($bathingPalaces, "length") == 1))
      ? get(get($bathingPalaces, keyOf(0)), "earthlyBranch")
      : absent);
  dynamic $byScope = construct(mapFn, <dynamic>[
    invoke($targets, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $scope = arg(argv, 0);
        return <dynamic>[$scope, <dynamic>[]];
      },
    ]),
  ]);
  {
    dynamic $i = 1;
    for (; truth(relation($i, "<", get($points, "length"))); ($i++)) {
      dynamic $start = get($points, keyOf(($i - 1)));
      dynamic $end = get($points, keyOf($i));
      dynamic $lunar = callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[$start]);
      dynamic $year = invoke($lunar, "getYear", <dynamic>[]);
      dynamic $month = invoke($lunar, "getMonth", <dynamic>[]);
      dynamic $day = invoke($lunar, "getDay", <dynamic>[]);
      dynamic $yearPillar = invoke($lunar, "getYearInGanZhi", <dynamic>[]);
      dynamic $monthPillar = invoke($lunar, "getMonthInGanZhiExact", <dynamic>[]);
      dynamic $leapMonth = fallback(
        invoke($leapMonths, "get", <dynamic>[$year]),
        () => invoke(
          invoke(get(v27_ziwei_ling_lunarYears, "LunarYear"), "fromYear", <dynamic>[$year]),
          "getLeapMonth",
          <dynamic>[],
        ),
      );
      invoke($leapMonths, "set", <dynamic>[$year, $leapMonth]);
      dynamic $flowMonthReady = both(
        relation($month, ">", 0),
        () => either(($leapMonth == 0), () => relation($month, "<=", $leapMonth)),
      );
      dynamic $decade = invoke($decades, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $decade = arg(argv, 0);
          return both(relation(get($decade, "start"), "<=", $start), () => relation($end, "<=", get($decade, "end")));
        },
      ]);
      dynamic $decadeStem =
          (((truth((get($decade, "length") == 1)) &&
                  truth((get(get(get($decade, keyOf(0)), "stem"), "length") == 1))) &&
              truth(invoke(v27_ziwei_ling_stems, "includes", <dynamic>[get(get($decade, keyOf(0)), "stem")])))
          ? get(get($decade, keyOf(0)), "stem")
          : absent);
      dynamic $decadeBranch =
          (((truth((get($decade, "length") == 1)) &&
                  truth((get(get(get($decade, keyOf(0)), "branch"), "length") == 1))) &&
              truth(invoke(v27_ziwei_ling_branches, "includes", <dynamic>[get(get($decade, keyOf(0)), "branch")])))
          ? get(get($decade, keyOf(0)), "branch")
          : "");
      dynamic $doujun = callFn(v27_ziwei_ling_lingDoujun, <dynamic>[
        get($yearPillar, keyOf(1)),
        get($birth, "month"),
        get($birth, "hour"),
      ]);
      dynamic $monthBranch = get(
        v27_ziwei_ling_branches,
        keyOf(
          callFn(v27_ziwei_ling_mod12, <dynamic>[
            (plus(
                  invoke(v27_ziwei_ling_branches, "indexOf", <dynamic>[$doujun]),
                  invoke(mathClass, "abs", <dynamic>[$month]),
                ) -
                1),
          ]),
        ),
      );
      for (final loop6 in valuesOf($targets)) {
        dynamic $scope = loop6;
        {
          dynamic $calendarReady = (truth(($scope == "decadal"))
              ? callFn(booleanFn, <dynamic>[$decadeBranch])
              : either(($scope == "yearly"), () => both((!truth(get($birth, "leap"))), () => $flowMonthReady)));
          dynamic $row = <String, dynamic>{
            "start": $start,
            "end": $end,
            "scope": $scope,
            "lifeBranch": (truth(($scope == "decadal"))
                ? $decadeBranch
                : (truth(($scope == "yearly"))
                      ? get($yearPillar, keyOf(1))
                      : (truth(($scope == "monthly"))
                            ? $monthBranch
                            : get(
                                v27_ziwei_ling_branches,
                                keyOf(
                                  callFn(v27_ziwei_ling_mod12, <dynamic>[
                                    (plus(invoke(v27_ziwei_ling_branches, "indexOf", <dynamic>[$monthBranch]), $day) -
                                        1),
                                  ]),
                                ),
                              )))),
            "sourceStem": (truth(($scope == "decadal"))
                ? fallback($decadeStem, () => "")
                : (truth(($scope == "yearly"))
                      ? get($yearPillar, keyOf(0))
                      : (truth(($scope == "monthly"))
                            ? get($monthPillar, keyOf(0))
                            : get(invoke($lunar, "getDayInGanZhiExact2", <dynamic>[]), keyOf(0))))),
            "yearStem": get($yearPillar, keyOf(0)),
            "decadeStem": $decadeStem,
            "lunarYear": $year,
            ...fields(
              (((truth(($period == "year")) && truth(($scope == "yearly"))) && truth($decadeBranch))
                  ? <String, dynamic>{"decadeBranch": $decadeBranch}
                  : <String, dynamic>{}),
            ),
            ...fields(
              ((truth(($scope == "monthly")) || truth(($scope == "daily")))
                  ? <String, dynamic>{
                      "monthStem": get($monthPillar, keyOf(0)),
                      "lunarMonth": invoke(mathClass, "abs", <dynamic>[$month]),
                      "lunarMonthIsLeap": relation($month, "<", 0),
                    }
                  : <String, dynamic>{}),
            ),
            ...fields(
              (truth(($scope == "daily"))
                  ? <String, dynamic>{
                      "lunarDay": $day,
                      "sourceDayAgreed": relation(
                        $start,
                        "<",
                        (plus(callFn(v27_ziwei_ling_beijingMidnight, <dynamic>[$start]), v27_ziwei_ling_dayMs) -
                            v27_ziwei_ling_hourMs),
                      ),
                    }
                  : <String, dynamic>{}),
            ),
            "calendarReady": $calendarReady,
            "ready": both($calendarReady, () => callFn(booleanFn, <dynamic>[$decadeStem])),
            "reason": (!truth($calendarReady)
                ? (truth(($scope == "decadal"))
                      ? "缺少唯一有效大限命宫"
                      : (truth(get($birth, "leap")) ? "闰生月的斗君起点仍待核" : "流年进入闰月后的月日续排仍待核"))
                : (!truth($decadeStem) ? "缺少唯一有效大限发干，不能完整合看各层四化" : absent)),
          };
          dynamic $rows = invoke($byScope, "get", <dynamic>[$scope]);
          dynamic $previous = invoke($rows, "at", <dynamic>[(-1)]);
          dynamic $identity = (dynamic self, List argv) {
            final temp7 = arg(argv, 0);
            dynamic $_start = get(temp7, "start");
            dynamic $_end = get(temp7, "end");
            dynamic $value = omit(temp7, ["start", "end"]);
            return invoke(jsonClass, "stringify", <dynamic>[$value]);
          };
          if (((truth($previous) && truth((get($previous, "end") == $start))) &&
              truth((callFn($identity, <dynamic>[$previous]) == callFn($identity, <dynamic>[$row]))))) {
            put($previous, "end", $end);
          } else {
            invoke($rows, "push", <dynamic>[$row]);
          }
        }
      }
    }
  }
  dynamic $expectedHongluanBranch = (truth((get($birth, "yearBranch") == absent))
      ? absent
      : get(
          v27_ziwei_ling_branches,
          keyOf(
            callFn(v27_ziwei_ling_mod12, <dynamic>[
              (3 - invoke(v27_ziwei_ling_branches, "indexOf", <dynamic>[get($birth, "yearBranch")])),
            ]),
          ),
        ));
  dynamic $checksNatalPositions = either(($period == "year"), () => $includesDaily);
  dynamic $calculatedAuxiliary = (truth($checksNatalPositions)
      ? get(
          callFn(v35_ziwei_source_support_quanshuAuxiliaryPositions, <dynamic>[
            get($birth, "month"),
            get($birth, "hour"),
            get($birth, "yearStem"),
          ]),
          "named",
        )
      : <dynamic>[]);
  dynamic $archivedAt = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    dynamic $branch = arg(argv, 1);
    dynamic $layer = arg(argv, 2);
    return both(
      (get(
            invoke(get($natal, "palaces"), "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $palace = arg(argv, 0);
                return invoke(
                  <dynamic>[
                    ...valuesOf(get($palace, "majorStars")),
                    ...valuesOf(get($palace, "minorStars")),
                    ...valuesOf(get($palace, "adjectiveStars")),
                  ],
                  "filter",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get($row, "name") == $star);
                    },
                  ],
                );
              },
            ]),
            "length",
          ) ==
          1),
      () => invoke(get($natal, "palaces"), "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $palace = arg(argv, 0);
          return both(
            (get($palace, "earthlyBranch") == $branch),
            () => invoke(get($palace, keyOf($layer)), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "name") == $star);
              },
            ]),
          );
        },
      ]),
    );
  };
  dynamic $writingPlacements = invoke($calculatedAuxiliary, "filter", <dynamic>[
    (dynamic self, List argv) {
      final temp8 = arg(argv, 0);
      dynamic $star = get(temp8, "star");
      dynamic $branch = get(temp8, "branch");
      return both(
        invoke(v27_ziwei_ling_literaryStars, "includes", <dynamic>[$star]),
        () => callFn($archivedAt, <dynamic>[$star, $branch, "minorStars"]),
      );
    },
  ]);
  dynamic $noblePair = get(
    v27_ziwei_ling_lingNoblePairs,
    keyOf(invoke(v27_ziwei_ling_stems, "indexOf", <dynamic>[get($birth, "yearStem")])),
  );
  dynamic $archivedNobles = (truth($checksNatalPositions)
      ? invoke(v27_ziwei_ling_nobleStars, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $star = arg(argv, 0);
            dynamic $branch = invoke(
              <dynamic>[...valuesOf($noblePair)],
              "find",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $branch = arg(argv, 0);
                  return callFn($archivedAt, <dynamic>[$star, $branch, "minorStars"]);
                },
              ],
            );
            return (truth($branch)
                ? <dynamic>[
                    <String, dynamic>{"star": $star, "branch": $branch},
                  ]
                : <dynamic>[]);
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $noblePlacements =
      (truth(
        (get(
              construct(setFn, <dynamic>[
                invoke($archivedNobles, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return get($row, "branch");
                  },
                ]),
              ]),
              "size",
            ) ==
            get($archivedNobles, "length")),
      )
      ? $archivedNobles
      : <dynamic>[]);
  dynamic $birthDay = get(get(get($natal, "rawDates"), "lunarDate"), "lunarDay");
  dynamic $examPlacements =
      (((((truth(($period == "year")) && !truth(get($birth, "leap"))) &&
                  truth(invoke(numberFn, "isInteger", <dynamic>[$birthDay]))) &&
              truth(relation($birthDay, ">=", 1))) &&
          truth(relation($birthDay, "<=", 30)))
      ? invoke(
          <dynamic>[
            <dynamic>["三台", "左辅", 1],
            <dynamic>["八座", "右弼", (-1)],
          ],
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              final temp9 = valuesOf(arg(argv, 0)).toList();
              dynamic $star = arg(temp9, 0);
              dynamic $anchor = arg(temp9, 1);
              dynamic $direction = arg(temp9, 2);
              dynamic $start = maybeGet(
                invoke($calculatedAuxiliary, "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "star") == $anchor);
                  },
                ]),
                "branch",
              );
              if ((!truth($start) || !truth(callFn($archivedAt, <dynamic>[$anchor, $start, "minorStars"])))) {
                return <dynamic>[];
              }
              dynamic $branch = get(
                v27_ziwei_ling_branches,
                keyOf(
                  callFn(v27_ziwei_ling_mod12, <dynamic>[
                    plus(invoke(v27_ziwei_ling_branches, "indexOf", <dynamic>[$start]), ($direction * ($birthDay - 1))),
                  ]),
                ),
              );
              return (truth(callFn($archivedAt, <dynamic>[$star, $branch, "adjectiveStars"]))
                  ? <dynamic>[
                      <String, dynamic>{"star": $star, "branch": $branch},
                    ]
                  : <dynamic>[]);
              return absent;
            },
          ],
        )
      : <dynamic>[]);
  dynamic $writingBranch = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    return maybeGet(
      invoke($writingPlacements, "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "star") == $star);
        },
      ]),
      "branch",
    );
  };
  dynamic $native = (truth($checksNatalPositions)
      ? callFn(v30_ziwei_quanshu_readQuanshuNatal, <dynamic>[$natal])
      : absent);
  dynamic $verifiedMajors = (truth((maybeGet($native, "status") == "ready"))
      ? callFn(v29_ziwei_birth_major_anchor_quanshuBirthAnchoredMajorPositions, <dynamic>[
          $natal,
          get(callFn(v32_ziwei_growth_stages_quanshuLifeBureau, <dynamic>[$natal, $native]), "verifiedLifeBureau"),
          (dynamic self, List argv) {
            dynamic $star = arg(argv, 0);
            dynamic $seat = invoke(get($natal, "palaces"), "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $palace = arg(argv, 0);
                return invoke(get($palace, "majorStars"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "name") == $star);
                  },
                ]);
              },
            ]);
            return ((truth($seat) &&
                    truth(callFn($archivedAt, <dynamic>[$star, get($seat, "earthlyBranch"), "majorStars"])))
                ? get($seat, "earthlyBranch")
                : absent);
            return absent;
          },
        ])
      : absent);
  dynamic $lingAnnualMajorBirthAnchorProof = (truth((maybeGet($verifiedMajors, "ziweiBirthAnchorVerified") == true))
      ? v29_ziwei_birth_major_anchor_quanshuZiweiBirthAnchorProof
      : absent);
  dynamic $nativeYearStars = callFn(v30_ziwei_quanshu_quanshuLuYangTuo, <dynamic>[get($birth, "yearStem")]);
  dynamic $dailyFireBell =
      (((truth($includesDaily) && truth(get($birth, "yearBranch"))) &&
          truth(invoke("寅午戌", "includes", <dynamic>[get($birth, "yearBranch")])))
      ? get(
          callFn(v31_ziwei_firebell_positions_readQuanshuArchivedFireBell, <dynamic>[
            $natal,
            get($birth, "yearBranch"),
            get($birth, "hour"),
          ]),
          "verifiedArchivedFireBell",
        )
      : <dynamic>[]);
  dynamic $dailyYangBranch =
      ((truth($includesDaily) &&
          truth(callFn($archivedAt, <dynamic>["擎羊", get($nativeYearStars, "qingyangBranch"), "minorStars"])))
      ? get($nativeYearStars, "qingyangBranch")
      : absent);
  dynamic $annualHorse = ((truth($includesDaily) && truth(get($birth, "yearBranch")))
      ? <dynamic>[
          <String, dynamic>{
            "star": "天马",
            "branch": get(
              "寅亥申巳",
              keyOf(remainder(invoke(v27_ziwei_ling_branches, "indexOf", <dynamic>[get($birth, "yearBranch")]), 4)),
            ),
          },
        ]
      : <dynamic>[]);
  dynamic $checkedAuxiliary = construct(mapFn, <dynamic>[
    invoke(
      invoke(
        <dynamic>[
          ...valuesOf($calculatedAuxiliary),
          ...valuesOf($noblePlacements),
          ...valuesOf($annualHorse),
          <String, dynamic>{"star": "禄存", "branch": get($nativeYearStars, "lucunBranch")},
        ],
        "filter",
        <dynamic>[
          (dynamic self, List argv) {
            final temp11 = arg(argv, 0);
            dynamic $star = get(temp11, "star");
            dynamic $branch = get(temp11, "branch");
            return callFn($archivedAt, <dynamic>[$star, $branch, "minorStars"]);
          },
        ],
      ),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          final temp10 = arg(argv, 0);
          dynamic $star = get(temp10, "star");
          dynamic $branch = get(temp10, "branch");
          return <dynamic>[$star, $branch];
        },
      ],
    ),
  ]);
  dynamic $verifiedStarBranch = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    return fallback(
      invoke($checkedAuxiliary, "get", <dynamic>[$star]),
      () => maybeInvoke(maybeGet($verifiedMajors, "positions"), "get", <dynamic>[$star]),
    );
  };
  dynamic $voids =
      ((truth(($period == "year")) || truth(maybeGet(invoke($byScope, "get", <dynamic>["daily"]), "length")))
      ? callFn(v34_ziwei_kongjie_quanshuKongJiePositions, <dynamic>[$natal])
      : absent);
  dynamic $skyBranch = (truth(maybeGet($voids, "ready"))
      ? get($voids, "skyBranch")
      : maybeGet($voids, "verifiedSkyBranch"));
  dynamic $robberyBranch = (truth(maybeGet($voids, "ready"))
      ? get($voids, "robberyBranch")
      : maybeGet($voids, "verifiedRobberyBranch"));
  dynamic $voidPlacements = <dynamic>[
    ...valuesOf(
      (truth($skyBranch)
          ? <dynamic>[
              <String, dynamic>{"star": "地空", "branch": $skyBranch},
            ]
          : <dynamic>[]),
    ),
    ...valuesOf(
      (truth($robberyBranch)
          ? <dynamic>[
              <String, dynamic>{"star": "地劫", "branch": $robberyBranch},
            ]
          : <dynamic>[]),
    ),
  ];
  dynamic $rows = invoke(
    invoke(<dynamic>[...valuesOf(invoke($byScope, "values", <dynamic>[]))], "flat", <dynamic>[]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        dynamic $sourceStems = <dynamic>[
          <String, dynamic>{"scope": "natal", "stem": get($birth, "yearStem")},
          ...valuesOf(
            (truth(get($row, "decadeStem"))
                ? <dynamic>[
                    <String, dynamic>{"scope": "decadal", "stem": get($row, "decadeStem")},
                  ]
                : <dynamic>[]),
          ),
          ...valuesOf(
            (truth((get($row, "scope") != "decadal"))
                ? <dynamic>[
                    <String, dynamic>{"scope": "yearly", "stem": get($row, "yearStem")},
                  ]
                : <dynamic>[]),
          ),
          ...valuesOf(
            ((truth((get($row, "scope") == "monthly")) || truth((get($row, "scope") == "daily")))
                ? <dynamic>[
                    <String, dynamic>{"scope": "monthly", "stem": get($row, "monthStem")},
                  ]
                : <dynamic>[]),
          ),
          ...valuesOf(
            (truth((get($row, "scope") == "daily"))
                ? <dynamic>[
                    <String, dynamic>{"scope": "daily", "stem": get($row, "sourceStem")},
                  ]
                : <dynamic>[]),
          ),
        ];
        dynamic $palaces = (truth(get($row, "lifeBranch"))
            ? invoke(get($natal, "palaces"), "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $palace = arg(argv, 0);
                  dynamic $distance = callFn(v27_ziwei_ling_mod12, <dynamic>[
                    (invoke(v27_ziwei_ling_branches, "indexOf", <dynamic>[get($row, "lifeBranch")]) -
                        invoke(v27_ziwei_ling_branches, "indexOf", <dynamic>[get($palace, "earthlyBranch")])),
                  ]);
                  return <String, dynamic>{
                    "palaceIndex": get($palace, "index"),
                    "branch": get($palace, "earthlyBranch"),
                    "natalName": get($palace, "name"),
                    "gender": callFn(stringFn, <dynamic>[get($natal, "gender")]),
                    "brightStarNames": invoke(
                      invoke(
                        <dynamic>[...valuesOf(get($palace, "majorStars")), ...valuesOf(get($palace, "minorStars"))],
                        "filter",
                        <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $star = arg(argv, 0);
                            return invoke(
                              <dynamic>["庙", "旺"],
                              "includes",
                              <dynamic>[fallback(get($star, "brightness"), () => "")],
                            );
                          },
                        ],
                      ),
                      "map",
                      <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $star = arg(argv, 0);
                          return callFn(stringFn, <dynamic>[get($star, "name")]);
                        },
                      ],
                    ),
                    "flowName": get(v27_ziwei_ling_palaceNames, keyOf($distance)),
                    "localStarNames": invoke(
                      <dynamic>[
                        ...valuesOf(get($palace, "majorStars")),
                        ...valuesOf(get($palace, "minorStars")),
                        ...valuesOf(get($palace, "adjectiveStars")),
                      ],
                      "map",
                      <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $star = arg(argv, 0);
                          return callFn(stringFn, <dynamic>[get($star, "name")]);
                        },
                      ],
                    ),
                    "dailyVerifiedMajorStars":
                        ((truth((get($row, "scope") == "daily")) && truth(get($row, "calendarReady")))
                        ? invoke(
                            invoke(get($palace, "majorStars"), "map", <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $star = arg(argv, 0);
                                return callFn(stringFn, <dynamic>[get($star, "name")]);
                              },
                            ]),
                            "filter",
                            <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $star = arg(argv, 0);
                                return (maybeInvoke(maybeGet($verifiedMajors, "positions"), "get", <dynamic>[$star]) ==
                                    get($palace, "earthlyBranch"));
                              },
                            ],
                          )
                        : absent),
                    "dailyVerifiedAuxiliaryStars":
                        ((truth((get($row, "scope") == "daily")) && truth(get($row, "calendarReady")))
                        ? <dynamic>[
                            ...valuesOf(
                              (truth((callFn($writingBranch, <dynamic>["文昌"]) == get($palace, "earthlyBranch")))
                                  ? <dynamic>["文昌"]
                                  : <dynamic>[]),
                            ),
                            ...valuesOf(
                              (truth(($dailyYangBranch == get($palace, "earthlyBranch")))
                                  ? <dynamic>["擎羊"]
                                  : <dynamic>[]),
                            ),
                            ...valuesOf(
                              invoke(
                                invoke($dailyFireBell, "filter", <dynamic>[
                                  (dynamic self, List argv) {
                                    dynamic $star = arg(argv, 0);
                                    return (get($star, "branch") == get($palace, "earthlyBranch"));
                                  },
                                ]),
                                "map",
                                <dynamic>[
                                  (dynamic self, List argv) {
                                    dynamic $star = arg(argv, 0);
                                    return get($star, "star");
                                  },
                                ],
                              ),
                            ),
                          ]
                        : absent),
                  };
                  return absent;
                },
              ])
            : <dynamic>[]);
        dynamic $life = invoke($palaces, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $palace = arg(argv, 0);
            return (get($palace, "flowName") == "命宫");
          },
        ]);
        dynamic $area = (truth($life)
            ? <dynamic>[
                get($life, "branch"),
                get(
                  v27_ziwei_ling_branches,
                  keyOf(
                    callFn(v27_ziwei_ling_mod12, <dynamic>[
                      plus(invoke(v27_ziwei_ling_branches, "indexOf", <dynamic>[get($life, "branch")]), 4),
                    ]),
                  ),
                ),
                get(
                  v27_ziwei_ling_branches,
                  keyOf(
                    callFn(v27_ziwei_ling_mod12, <dynamic>[
                      plus(invoke(v27_ziwei_ling_branches, "indexOf", <dynamic>[get($life, "branch")]), 6),
                    ]),
                  ),
                ),
                get(
                  v27_ziwei_ling_branches,
                  keyOf(
                    callFn(v27_ziwei_ling_mod12, <dynamic>[
                      plus(invoke(v27_ziwei_ling_branches, "indexOf", <dynamic>[get($life, "branch")]), 8),
                    ]),
                  ),
                ),
              ]
            : <dynamic>[]);
        dynamic $yearlyGeometryReady = both(
          both(get($row, "calendarReady"), () => ($period == "year")),
          () => (get($row, "scope") == "yearly"),
        );
        dynamic $contacts = invoke($sourceStems, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $source = arg(argv, 0);
            return invoke(callFn(v27_ziwei_ling_lingTransformations, <dynamic>[get($source, "stem")]), "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $transformation = arg(argv, 0);
                dynamic $placements = invoke($palaces, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $palace = arg(argv, 0);
                    return invoke(get($palace, "localStarNames"), "includes", <dynamic>[get($transformation, "star")]);
                  },
                ]);
                dynamic $located = both(
                  (get($placements, "length") == 1),
                  () =>
                      (get(
                        invoke(get(get($placements, keyOf(0)), "localStarNames"), "filter", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $star = arg(argv, 0);
                            return ($star == get($transformation, "star"));
                          },
                        ]),
                        "length",
                      ) ==
                      1),
                );
                dynamic $verifiedYearlyMajorRecipient = both(
                  both(both($yearlyGeometryReady, () => (get($source, "scope") == "yearly")), () => $located),
                  () =>
                      (maybeInvoke(maybeGet($verifiedMajors, "positions"), "get", <dynamic>[
                        get($transformation, "star"),
                      ]) ==
                      get(get($placements, keyOf(0)), "branch")),
                );
                return <String, dynamic>{
                  ...fields($transformation),
                  "sourceScope": get($source, "scope"),
                  "sourceStem": get($source, "stem"),
                  "placements": $placements,
                  "located": $located,
                  "verifiedYearlyMajorRecipient": $verifiedYearlyMajorRecipient,
                };
                return absent;
              },
            ]);
          },
        ]);
        dynamic $ready = both(
          get($row, "ready"),
          () => invoke($contacts, "every", <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              return get($contact, "located");
            },
          ]),
        );
        dynamic $jieName = ((truth((get($row, "scope") == "monthly")) && truth(get($row, "calendarReady")))
            ? invoke($jieNames, "get", <dynamic>[get($row, "start")])
            : absent);
        dynamic $previous = (truth($jieName)
            ? callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[(get($row, "start") - 1)])
            : absent);
        dynamic $beforeStem = maybeGet(maybeInvoke($previous, "getMonthInGanZhiExact", <dynamic>[]), keyOf(0));
        dynamic $jieWithinSameMonth = both(
          both(
            both(
              both($previous, () => (invoke($previous, "getYear", <dynamic>[]) == get($row, "lunarYear"))),
              () => (invoke($previous, "getMonth", <dynamic>[]) == get($row, "lunarMonth")),
            ),
            () => $beforeStem,
          ),
          () => ($beforeStem != get($row, "sourceStem")),
        );
        dynamic $beforeTransformations = ((truth($jieWithinSameMonth) && truth($beforeStem))
            ? invoke(callFn(v27_ziwei_ling_lingTransformations, <dynamic>[$beforeStem]), "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $transformation = arg(argv, 0);
                  return <String, dynamic>{
                    ...fields($transformation),
                    "branch": callFn(v27_ziwei_ling_uniqueStarBranch, <dynamic>[
                      $palaces,
                      get($transformation, "star"),
                    ]),
                  };
                },
              ])
            : absent);
        dynamic $monthJie =
            (((truth($jieName) &&
                    truth(
                      maybeInvoke($beforeTransformations, "every", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $transformation = arg(argv, 0);
                          return get($transformation, "branch");
                        },
                      ]),
                    )) &&
                truth(
                  invoke(
                    invoke($contacts, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $contact = arg(argv, 0);
                        return (get($contact, "sourceScope") == "monthly");
                      },
                    ]),
                    "every",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $contact = arg(argv, 0);
                        return callFn(v27_ziwei_ling_uniqueStarBranch, <dynamic>[$palaces, get($contact, "star")]);
                      },
                    ],
                  ),
                ))
            ? <String, dynamic>{
                "name": $jieName,
                "at": invoke(construct(dateFn, <dynamic>[get($row, "start")]), "toISOString", <dynamic>[]),
                "beforeStem": $beforeStem,
                "beforeTransformations": $beforeTransformations,
              }
            : absent);
        dynamic $decadalGeometryReady = both(
          both(get($row, "calendarReady"), () => ($period == "year")),
          () => (get($row, "scope") == "decadal"),
        );
        dynamic $taiyinBranch = ((truth($yearlyGeometryReady) || truth($decadalGeometryReady))
            ? maybeInvoke(maybeGet($verifiedMajors, "positions"), "get", <dynamic>["太阴"])
            : absent);
        dynamic $wenchangBranch = (truth($taiyinBranch) ? callFn($writingBranch, <dynamic>["文昌"]) : absent);
        dynamic $taiyinBrightness = (truth($taiyinBranch)
            ? callFn(v27_ziwei_ling_lingTaiyinBrightness, <dynamic>[$taiyinBranch])
            : absent);
        dynamic $wenchangBrightness = (truth($wenchangBranch)
            ? <String, dynamic>{
                "wenchangBrightnessProfile": get(v27_ziwei_ling_lingZiweiPolicy, "wenchangBrightness"),
                "wenchangInAuthorBrightPalace": invoke("申子辰巳酉丑", "includes", <dynamic>[$wenchangBranch]),
                "wenchangHaiTempleInAuthorStarNotes": ($wenchangBranch == "亥"),
              }
            : absent);
        dynamic $taiyinWenchangInLifeArea = ((truth($taiyinBranch) && truth($wenchangBranch))
            ? both(
                invoke($area, "includes", <dynamic>[$taiyinBranch]),
                () => invoke($area, "includes", <dynamic>[$wenchangBranch]),
              )
            : absent);
        dynamic $decadeLifeTaiyinWenchangVerified = both(
          both($decadalGeometryReady, () => ($taiyinWenchangInLifeArea == true)),
          () => either(($taiyinBrightness == "庙"), () => ($taiyinBrightness == "旺")),
        );
        dynamic $decadalConditions =
            ((((truth($decadalGeometryReady) && (truth($ready) || truth($decadeLifeTaiyinWenchangVerified))) &&
                    truth($taiyinBranch)) &&
                truth($wenchangBranch))
            ? <String, dynamic>{
                "taiyinTable": get(v27_ziwei_ling_lingZiweiPolicy, "taiyinBrightness"),
                "lingAnnualMajorBirthAnchorProof": $lingAnnualMajorBirthAnchorProof,
                "natalLiteraryPlacementProof": get(v27_ziwei_ling_lingZiweiPolicy, "natalLiteraryPlacementProof"),
                "taiyinBrightness": $taiyinBrightness,
                ...fields($wenchangBrightness),
                "taiyinBranch": $taiyinBranch,
                "wenchangBranch": $wenchangBranch,
                "taiyinBirthDaylight": (truth(invoke("寅卯辰巳午未", "includes", <dynamic>[get($birth, "hour")]))
                    ? "day"
                    : "night"),
                "taiyinWenchangInLifeArea": $taiyinWenchangInLifeArea,
                "decadeLifeTaiyinWenchangVerified": $decadeLifeTaiyinWenchangVerified,
              }
            : absent);
        dynamic $writingStars = (truth($yearlyGeometryReady)
            ? invoke($writingPlacements, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return invoke($area, "includes", <dynamic>[get($row, "branch")]);
                },
              ])
            : <dynamic>[]);
        dynamic $literaryTransforms = (truth($yearlyGeometryReady)
            ? invoke($contacts, "flatMap", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $contact = arg(argv, 0);
                  if (((!truth(get($contact, "located")) ||
                          !truth(invoke(<dynamic>["科", "权"], "includes", <dynamic>[get($contact, "kind")]))) ||
                      (!truth($ready) && truth((get($contact, "sourceScope") != "yearly"))))) {
                    return <dynamic>[];
                  }
                  final temp12 = valuesOf(get($contact, "placements")).toList();
                  dynamic $placement = arg(temp12, 0);
                  if (!truth(invoke($area, "includes", <dynamic>[get($placement, "branch")]))) {
                    return <dynamic>[];
                  }
                  if ((truth(invoke(v27_ziwei_ling_literaryStars, "includes", <dynamic>[get($contact, "star")])) &&
                      truth((callFn($writingBranch, <dynamic>[get($contact, "star")]) != get($placement, "branch"))))) {
                    return <dynamic>[];
                  }
                  if ((truth((get($contact, "sourceScope") == "yearly")) &&
                      truth(
                        (callFn($verifiedStarBranch, <dynamic>[get($contact, "star")]) != get($placement, "branch")),
                      ))) {
                    return <dynamic>[];
                  }
                  return <dynamic>[
                    <String, dynamic>{
                      "star": get($contact, "star"),
                      "kind": get($contact, "kind"),
                      "sourceScope": get($contact, "sourceScope"),
                      "sourceStem": get($contact, "sourceStem"),
                      "branch": get($placement, "branch"),
                    },
                  ];
                  return absent;
                },
              ])
            : <dynamic>[]);
        dynamic $annualLiteraryKinds = <dynamic>[
          ...valuesOf(
            construct(setFn, <dynamic>[
              invoke(
                invoke($literaryTransforms, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $contact = arg(argv, 0);
                    return (get($contact, "sourceScope") == "yearly");
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $contact = arg(argv, 0);
                    return get($contact, "kind");
                  },
                ],
              ),
            ]),
          ),
        ];
        dynamic $yearLifeLiteraryPairVerified = both(
          both((get($writingStars, "length") == 2), () => invoke($annualLiteraryKinds, "includes", <dynamic>["科"])),
          () => invoke($annualLiteraryKinds, "includes", <dynamic>["权"]),
        );
        dynamic $yearLifeExamStars = (truth($yearlyGeometryReady)
            ? invoke($examPlacements, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return invoke($area, "includes", <dynamic>[get($row, "branch")]);
                },
              ])
            : <dynamic>[]);
        dynamic $yearLifeExamKeOpposition = invoke($literaryTransforms, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $contact = arg(argv, 0);
            return both(
              both((get($contact, "sourceScope") == "yearly"), () => (get($contact, "kind") == "科")),
              () =>
                  (callFn(v27_ziwei_ling_palaceRelation, <dynamic>[get($row, "lifeBranch"), get($contact, "branch")]) ==
                  "对宫"),
            );
          },
        ]);
        dynamic $yearLifeExamStructureVerified = both(
          both((get($writingStars, "length") == 2), () => (get($yearLifeExamStars, "length") == 2)),
          () => ($yearLifeExamKeOpposition != absent),
        );
        dynamic $yearLifeNobles = invoke($noblePlacements, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return invoke($area, "includes", <dynamic>[get($row, "branch")]);
          },
        ]);
        dynamic $yearLifeExamKeWithNoblesVerified = both(
          both((get($writingStars, "length") == 2), () => invoke($annualLiteraryKinds, "includes", <dynamic>["科"])),
          () =>
              (get(
                construct(setFn, <dynamic>[
                  invoke($yearLifeNobles, "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return get($row, "branch");
                    },
                  ]),
                ]),
                "size",
              ) ==
              2),
        );
        dynamic $literaryConditions = <String, dynamic>{
          "natalLiteraryPlacementProof": get(v27_ziwei_ling_lingZiweiPolicy, "natalLiteraryPlacementProof"),
          "yearLifeAreaWritingStars": $writingStars,
          "yearLifeAreaWritingStarNames": invoke($writingStars, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $placement = arg(argv, 0);
              return get($placement, "star");
            },
          ]),
          "yearLifeAreaLiteraryTransforms": $literaryTransforms,
          "yearLifeAreaLiteraryKinds": <dynamic>[
            ...valuesOf(
              construct(setFn, <dynamic>[
                invoke($literaryTransforms, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $contact = arg(argv, 0);
                    return get($contact, "kind");
                  },
                ]),
              ]),
            ),
          ],
          "yearLifeAreaAnnualLiteraryKinds": $annualLiteraryKinds,
          "yearLifeLiteraryPairVerified": $yearLifeLiteraryPairVerified,
          "yearLifeExamStars": $yearLifeExamStars,
          "yearLifeExamKeOpposition": $yearLifeExamKeOpposition,
          "yearLifeExamStructureVerified": $yearLifeExamStructureVerified,
          "yearLifeNobles": $yearLifeNobles,
          "yearLifeExamKeWithNoblesVerified": $yearLifeExamKeWithNoblesVerified,
        };
        dynamic $archivedHongluanBranch = (truth($yearlyGeometryReady)
            ? callFn(v27_ziwei_ling_uniqueStarBranch, <dynamic>[$palaces, "红鸾"])
            : absent);
        dynamic $natalHongluanBranch =
            (((truth($archivedHongluanBranch) && truth(($archivedHongluanBranch == $expectedHongluanBranch))) &&
                truth(
                  maybeInvoke(
                    maybeGet(
                      invoke(get($natal, "palaces"), "find", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $palace = arg(argv, 0);
                          return (get($palace, "earthlyBranch") == $archivedHongluanBranch);
                        },
                      ]),
                      "adjectiveStars",
                    ),
                    "some",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $star = arg(argv, 0);
                        return (get($star, "name") == "红鸾");
                      },
                    ],
                  ),
                ))
            ? $archivedHongluanBranch
            : absent);
        dynamic $yearLifeKeScopes = invoke(
          invoke($literaryTransforms, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              return both(
                both((get($contact, "kind") == "科"), () => (get($contact, "branch") == get($row, "lifeBranch"))),
                () => (callFn($verifiedStarBranch, <dynamic>[get($contact, "star")]) == get($row, "lifeBranch")),
              );
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              return get($contact, "sourceScope");
            },
          ],
        );
        dynamic $natalHongluanInYearLife = (truth(($natalHongluanBranch == absent))
            ? absent
            : ($natalHongluanBranch == get($row, "lifeBranch")));
        dynamic $yearLifeRomancePairVerified = both(
          ($natalHongluanInYearLife == true),
          () => invoke($yearLifeKeScopes, "includes", <dynamic>["yearly"]),
        );
        dynamic $yearLifeVerifiedStars = (truth($yearlyGeometryReady)
            ? invoke(
                <dynamic>[
                  ...valuesOf(v27_ziwei_ling_literaryStars),
                  "左辅",
                  "右弼",
                  ...valuesOf(v27_ziwei_ling_nobleStars),
                ],
                "filter",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $star = arg(argv, 0);
                    return (callFn($verifiedStarBranch, <dynamic>[$star]) == get($row, "lifeBranch"));
                  },
                ],
              )
            : absent);
        dynamic $yearLifeFinance = (truth($yearlyGeometryReady)
            ? invoke($contacts, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $contact = arg(argv, 0);
                  return both(
                    both(
                      both(
                        both(
                          both(get($contact, "located"), () => (get($contact, "sourceScope") == "yearly")),
                          () => invoke(<dynamic>["武曲", "太阴"], "includes", <dynamic>[get($contact, "star")]),
                        ),
                        () => invoke(<dynamic>["禄", "忌"], "includes", <dynamic>[get($contact, "kind")]),
                      ),
                      () => (maybeGet(get(get($contact, "placements"), keyOf(0)), "branch") == get($row, "lifeBranch")),
                    ),
                    () => (callFn($verifiedStarBranch, <dynamic>[get($contact, "star")]) == get($row, "lifeBranch")),
                  );
                },
              ])
            : <dynamic>[]);
        dynamic $yearlyConditions =
            ((truth($yearlyGeometryReady) && (truth($ready) || truth($yearLifeRomancePairVerified)))
            ? <String, dynamic>{
                ...fields($literaryConditions),
                ...fields($wenchangBrightness),
                "taiyinWenchangCoGuardDecadeLife":
                    ((((truth(get($row, "decadeBranch")) && truth($taiyinBranch)) && truth($wenchangBranch)) &&
                        truth($taiyinBrightness))
                    ? both(
                        both(
                          ($taiyinBranch == get($row, "decadeBranch")),
                          () => ($wenchangBranch == get($row, "decadeBranch")),
                        ),
                        () => invoke(<dynamic>["庙", "旺"], "includes", <dynamic>[$taiyinBrightness]),
                      )
                    : absent),
                "yearLifeKeScopes": $yearLifeKeScopes,
                "yearLifeRomancePairVerified": $yearLifeRomancePairVerified,
                "lingAnnualMajorBirthAnchorProof": $lingAnnualMajorBirthAnchorProof,
                "natalHongluanBranch": $natalHongluanBranch,
                "natalHongluanProof": (truth(($expectedHongluanBranch == absent))
                    ? absent
                    : <String, dynamic>{
                        "expectedBranch": $expectedHongluanBranch,
                        "archivedBranch": $archivedHongluanBranch,
                        "verified": ($natalHongluanBranch != absent),
                      }),
                "natalHongluanInYearLife": $natalHongluanInYearLife,
                "yearLifeVerifiedStars": $yearLifeVerifiedStars,
                "yearLifeFinanceKinds": invoke($yearLifeFinance, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $contact = arg(argv, 0);
                    return get($contact, "kind");
                  },
                ]),
                "yearLifeVoidPairVerified": callFn(booleanFn, <dynamic>[
                  both(
                    both(both($skyBranch, () => $robberyBranch), () => ($skyBranch == get($row, "lifeBranch"))),
                    () => ($robberyBranch == get($row, "lifeBranch")),
                  ),
                ]),
                "natalTianfuYearLifeZiwei": both(
                  both(
                    (maybeGet($native, "status") == "ready"),
                    () => (callFn($verifiedStarBranch, <dynamic>["天府"]) == get($native, "lifeBranch")),
                  ),
                  () => (callFn($verifiedStarBranch, <dynamic>["紫微"]) == get($row, "lifeBranch")),
                ),
              }
            : (((truth($yearLifeLiteraryPairVerified) || truth($yearLifeExamStructureVerified)) ||
                      truth($yearLifeExamKeWithNoblesVerified))
                  ? $literaryConditions
                  : absent));
        dynamic $dailyConditions = ((truth(get($row, "calendarReady")) && truth((get($row, "scope") == "daily")))
            ? callFn(v27_ziwei_ling_dailyLifeConditions, <dynamic>[
                $palaces,
                get($row, "lifeBranch"),
                $area,
                $contacts,
                $voidPlacements,
                $verifiedStarBranch,
                $ready,
                (get($row, "decadeStem") != absent),
                $bathingBranch,
              ])
            : absent);
        return <String, dynamic>{
          ...fields($row),
          "profile": get(v27_ziwei_ling_lingZiweiPolicy, "profile"),
          "tableVersion": get(v27_ziwei_ling_lingZiweiPolicy, "table"),
          "palaces": $palaces,
          "lifeAreaBranches": $area,
          "contacts": $contacts,
          "ready": $ready,
          "monthJie": $monthJie,
          "lifeConditions": fallback(fallback($decadalConditions, () => $yearlyConditions), () => $dailyConditions),
        };
        return absent;
      },
    ],
  );
  dynamic $warnings = <dynamic>[
    ...valuesOf(
      construct(setFn, <dynamic>[
        invoke($rows, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return <dynamic>[
              ...valuesOf((truth(get($row, "reason")) ? <dynamic>[get($row, "reason")] : <dynamic>[])),
              ...valuesOf(
                (!truth(
                      invoke(get($row, "contacts"), "every", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $contact = arg(argv, 0);
                          return get($contact, "located");
                        },
                      ]),
                    )
                    ? <dynamic>["部分受化星未在唯一宫位定位"]
                    : <dynamic>[]),
              ),
            ];
          },
        ]),
      ]),
    ),
  ];
  return <String, dynamic>{
    "status": (truth(get($warnings, "length")) ? "partial" : "ready"),
    "warnings": $warnings,
    "rows": $rows,
  };
  return absent;
}
