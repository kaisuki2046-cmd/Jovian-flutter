// GENERATED from src/features/fortune/control/bazi-school-exam.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v75_bazi_school_exam_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v75_bazi_school_exam_officerPositions = "申申亥亥寅寅巳巳亥亥";
dynamic v75_bazi_school_exam_yangNobles = "未申酉亥丑子丑寅卯巳";
dynamic v75_bazi_school_exam_yinNobles = "丑子亥酉未申未午巳卯";
dynamic v75_bazi_school_exam_nayinSeals = <String, dynamic>{"金": "乙丑", "木": "癸未", "火": "甲戌", "水": "壬辰", "土": "丙辰"};
dynamic v75_bazi_school_exam_nayinLinguan = <String, dynamic>{"金": "申", "木": "寅", "火": "巳", "水": "亥", "土": "亥"};
dynamic v75_bazi_school_exam_nobleStemGroups = <dynamic>[
  <String, dynamic>{"branches": "丑未", "stems": "甲戊庚"},
  <String, dynamic>{"branches": "子申", "stems": "乙己"},
  <String, dynamic>{"branches": "酉亥", "stems": "丙丁"},
];
dynamic v75_bazi_school_exam_baziSchoolExamPolicy = <String, dynamic>{
  "profile": "smth-school-exam-atomic-v1",
  "month": "same-month-and-year-pair-combination-or-same-direction-generation",
  "officer": "officer-linguan-from-school-chapter-year-and-day-bases-separated",
  "noble": "tongxuan-two-tables-with-birth-solstice-as-one-attested-reading",
  "seal": "volume3-full-pillar-nayin-storehouse-and-day-stem-ten-god-separated",
  "review": "smth-school-exam-documented-positions-v4",
};
dynamic v75_bazi_school_exam_schoolExamNobleSeason(dynamic self, List argv) {
  dynamic $birthAt = arg(argv, 0);
  if (!truth(invoke(numberFn, "isFinite", <dynamic>[$birthAt]))) {
    return absent;
  }
  dynamic $lunar = callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[$birthAt]);
  dynamic $terms = invoke($lunar, "getJieQiTable", <dynamic>[]);
  dynamic $starts = invoke(
    <dynamic>[
      ...valuesOf(
        invoke(
          <dynamic>["冬至", "DONG_ZHI"],
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $key = arg(argv, 0);
              return <String, dynamic>{"key": $key, "season": "阳贵"};
            },
          ],
        ),
      ),
      ...valuesOf(
        invoke(
          <dynamic>["夏至", "XIA_ZHI"],
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $key = arg(argv, 0);
              return <String, dynamic>{"key": $key, "season": "阴贵"};
            },
          ],
        ),
      ),
    ],
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        final temp1 = arg(argv, 0);
        dynamic $key = get(temp1, "key");
        dynamic $season = get(temp1, "season");
        dynamic $term = maybeInvoke(get($terms, keyOf($key)), "toYmdHms", <dynamic>[]);
        dynamic $start = (truth($term)
            ? invoke(dateFn, "parse", <dynamic>[
                plus(invoke($term, "replace", <dynamic>[" ", "T"]), "+08:00"),
              ])
            : double.nan);
        return ((truth(invoke(numberFn, "isFinite", <dynamic>[$start])) && truth(relation($start, "<=", $birthAt)))
            ? <dynamic>[
                <String, dynamic>{"season": $season, "start": $start},
              ]
            : <dynamic>[]);
        return absent;
      },
    ],
  );
  return get(
    invoke($starts, "sort", <dynamic>[
      (dynamic self, List argv) {
        dynamic $a = arg(argv, 0);
        dynamic $b = arg(argv, 1);
        return (get($b, "start") - get($a, "start"));
      },
    ]),
    keyOf(0),
  );
  return absent;
}

dynamic v75_bazi_school_exam_smthTianyiBranches(dynamic self, List argv) {
  dynamic $stem = arg(argv, 0);
  dynamic $season = arg(argv, 1);
  dynamic $index = invoke(v75_bazi_school_exam_stems, "indexOf", <dynamic>[$stem]);
  dynamic $yangBranch = get(v75_bazi_school_exam_yangNobles, keyOf($index));
  dynamic $yinBranch = get(v75_bazi_school_exam_yinNobles, keyOf($index));
  dynamic $chosenNobleBranch = (truth(($season == "阳贵"))
      ? $yangBranch
      : (truth(($season == "阴贵")) ? $yinBranch : absent));
  return <String, dynamic>{"yangBranch": $yangBranch, "yinBranch": $yinBranch, "chosenNobleBranch": $chosenNobleBranch};
  return absent;
}

dynamic v75_bazi_school_exam_baziSchoolExamContext(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $timeKnown = arg(argv, 1);
  dynamic $annualPillar = arg(argv, 2);
  dynamic $luckPillar = arg(argv, 3);
  dynamic $dayStem = get(get($natal, "day"), keyOf(0));
  dynamic $natalYearStem = get(get($natal, "year"), keyOf(0));
  dynamic $year = callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$annualPillar, $dayStem]);
  dynamic $sourceMonth = callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($natal, "month")]);
  dynamic $compared = callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
    <dynamic>[
      <String, dynamic>{"id": "month", "pillar": get($natal, "month")},
      <String, dynamic>{"id": "annual", "pillar": $annualPillar},
    ],
  ]);
  dynamic $monthRelations = invoke(get($compared, "pairs"), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      return get($pair, "kind");
    },
  ]);
  dynamic $jointMonthCombination = both(
    invoke($monthRelations, "includes", <dynamic>["天干五合"]),
    () => invoke($monthRelations, "includes", <dynamic>["六合"]),
  );
  dynamic $jointMonthOpposition = both(
    invoke($monthRelations, "includes", <dynamic>["天干四冲"]),
    () => invoke($monthRelations, "includes", <dynamic>["六冲"]),
  );
  dynamic $monthBranchFriction = invoke($monthRelations, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $kind = arg(argv, 0);
      return invoke(<dynamic>["相刑", "六冲", "六害", "六破"], "includes", <dynamic>[$kind]);
    },
  ]);
  dynamic $stemRelation = maybeGet(
    invoke(get($compared, "elemental"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "part") == "stem");
      },
    ]),
    "kind",
  );
  dynamic $branchRelation = maybeGet(
    invoke(get($compared, "elemental"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "part") == "branch");
      },
    ]),
    "kind",
  );
  dynamic $verifiedMonthBranchCombination = both(
    both(
      both(
        both(invoke($monthRelations, "includes", <dynamic>["六合"]), () => (!truth($jointMonthCombination))),
        () => (get($monthBranchFriction, "length") == 0),
      ),
      () => (!truth(invoke($monthRelations, "includes", <dynamic>["天干四冲"]))),
    ),
    () => either(either(($stemRelation == "同五行"), () => ($stemRelation == "前生后")), () => ($stemRelation == "后生前")),
  );
  dynamic $isolatedMonthStemCombination = both(
    both(
      both(invoke($monthRelations, "includes", <dynamic>["天干五合"]), () => (!truth($jointMonthCombination))),
      () => (!truth(invoke($monthRelations, "includes", <dynamic>["天干四冲"]))),
    ),
    () => (get($monthBranchFriction, "length") == 0),
  );
  dynamic $verifiedMonthStemCombination = both($isolatedMonthStemCombination, () => ($branchRelation == "同五行"));
  dynamic $verifiedMonthStemCombinationWithBranchGeneration = both(
    $isolatedMonthStemCombination,
    () => either(($branchRelation == "前生后"), () => ($branchRelation == "后生前")),
  );
  dynamic $monthGenerationDirection = (truth(($stemRelation != $branchRelation))
      ? absent
      : (truth(($stemRelation == "前生后"))
            ? "month-to-annual"
            : (truth(($stemRelation == "后生前")) ? "annual-to-month" : absent)));
  dynamic $monthPairAssessment = (truth($jointMonthCombination)
      ? (truth(get($monthBranchFriction, "length")) ? "combination-with-friction" : "stem-branch-combination")
      : (truth($jointMonthOpposition)
            ? "stem-branch-opposition"
            : (truth($monthGenerationDirection)
                  ? (truth(get($monthBranchFriction, "length"))
                        ? "generation-with-friction"
                        : "same-direction-generation")
                  : absent)));
  dynamic $monthHarmonyCandidate =
      (((((truth($jointMonthCombination) || truth($verifiedMonthBranchCombination)) ||
                  truth($verifiedMonthStemCombination)) ||
              truth($verifiedMonthStemCombinationWithBranchGeneration)) ||
          truth(($monthPairAssessment == "same-direction-generation")))
      ? true
      : (truth($jointMonthOpposition) ? false : absent));
  dynamic $monthNayinRelation = callFn(v33_bazi_calculation_baziElementRelation, <dynamic>[
    fallback(maybeInvoke(get($sourceMonth, "naYin"), "slice", <dynamic>[(-1)]), () => ""),
    fallback(maybeInvoke(get($year, "naYin"), "slice", <dynamic>[(-1)]), () => ""),
  ]);
  dynamic $corroboratedMonthGeneration = both(
    ($monthPairAssessment == "same-direction-generation"),
    () => ($monthNayinRelation == $stemRelation),
  );
  dynamic $birthNayin = get(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($natal, "year")]), "naYin");
  dynamic $birthNayinElement = fallback(maybeInvoke($birthNayin, "slice", <dynamic>[(-1)]), () => "");
  dynamic $sealPillar = get(v75_bazi_school_exam_nayinSeals, keyOf($birthNayinElement));
  dynamic $nayinStorehouseSeal = (truth(($sealPillar == absent)) ? absent : ($annualPillar == $sealPillar));
  dynamic $nayinSealVoidSources = (truth($nayinStorehouseSeal)
      ? callFn(v33_bazi_calculation_baziNatalVoidSources, <dynamic>[$natal, get($year, "branch")])
      : <dynamic>[]);
  dynamic $nayinSealVoidBoth = (get($nayinSealVoidSources, "length") == 2);
  dynamic $sealPartner = (truth(get($nayinSealVoidSources, "length"))
      ? callFn(v33_bazi_calculation_baziLiuHePartner, <dynamic>[get($year, "branch")])
      : absent);
  dynamic $nayinSealVoidCombinations = (truth($sealPartner)
      ? invoke(
          <dynamic>["year", "month", "day", "hour"],
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $position = arg(argv, 0);
              dynamic $pillar = ((truth(($position == "hour")) && !truth($timeKnown))
                  ? absent
                  : get($natal, keyOf($position)));
              return ((truth($pillar) && truth((get($pillar, keyOf(1)) == $sealPartner)))
                  ? <dynamic>[
                      <String, dynamic>{"position": $position, "pillar": $pillar},
                    ]
                  : <dynamic>[]);
              return absent;
            },
          ],
        )
      : <dynamic>[]);
  dynamic $nayinSealNatalDamage = (truth($nayinStorehouseSeal)
      ? invoke(
          <dynamic>["year", "month", "day", "hour"],
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $position = arg(argv, 0);
              dynamic $pillar = ((truth(($position == "hour")) && !truth($timeKnown))
                  ? absent
                  : get($natal, keyOf($position)));
              return (truth($pillar)
                  ? invoke(
                      invoke(
                        get(
                          callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
                            <dynamic>[
                              <String, dynamic>{"id": $position, "pillar": $pillar},
                              <String, dynamic>{"id": "annual", "pillar": $annualPillar},
                            ],
                          ]),
                          "pairs",
                        ),
                        "filter",
                        <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $pair = arg(argv, 0);
                            return invoke(<dynamic>["相刑", "六冲", "六破", "六害"], "includes", <dynamic>[get($pair, "kind")]);
                          },
                        ],
                      ),
                      "map",
                      <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $pair = arg(argv, 0);
                          return <String, dynamic>{
                            "kind": get($pair, "kind"),
                            "position": $position,
                            "natalPillar": $pillar,
                            "annualPillar": $annualPillar,
                            "branches": get($pair, "values"),
                          };
                        },
                      ],
                    )
                  : <dynamic>[]);
              return absent;
            },
          ],
        )
      : <dynamic>[]);
  dynamic $sealPunishment = invoke($nayinSealNatalDamage, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      return both((get($pair, "position") == "year"), () => (get($pair, "kind") == "相刑"));
    },
  ]);
  dynamic $nayinSealSameElementPunishment = (truth($sealPunishment)
      ? <String, dynamic>{
          "birthPillar": get($natal, "year"),
          "annualPillar": $annualPillar,
          "branches": get($sealPunishment, "branches"),
          "element": $birthNayinElement,
        }
      : absent);
  dynamic $nayinSealNamedPunishment =
      (((truth($sealPunishment) && truth((get($natal, "year") == "庚戌"))) && truth(($annualPillar == "乙丑")))
      ? <String, dynamic>{
          "birthPillar": get($natal, "year"),
          "annualPillar": $annualPillar,
          "branches": get($sealPunishment, "branches"),
        }
      : absent);
  dynamic $dayStemSeal = (get($year, "tenGod") == "正印");
  dynamic $season = (truth($timeKnown)
      ? callFn(v75_bazi_school_exam_schoolExamNobleSeason, <dynamic>[
          invoke(dateFn, "parse", <dynamic>[get($natal, "utc")]),
        ])
      : absent);
  dynamic $bases = invoke(
    <dynamic>[
      <dynamic>["year", $natalYearStem],
      <dynamic>["day", $dayStem],
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp2 = valuesOf(arg(argv, 0)).toList();
        dynamic $basis = arg(temp2, 0);
        dynamic $stem = arg(temp2, 1);
        dynamic $index = invoke(v75_bazi_school_exam_stems, "indexOf", <dynamic>[$stem]);
        dynamic $officerBranch = get(v75_bazi_school_exam_officerPositions, keyOf($index));
        final temp3 = callFn(v33_bazi_calculation_smthLuNextBranch, <dynamic>[$stem]);
        dynamic $luBranch = get(temp3, "luBranch");
        final temp4 = callFn(v75_bazi_school_exam_smthTianyiBranches, <dynamic>[$stem, maybeGet($season, "season")]);
        dynamic $yangBranch = get(temp4, "yangBranch");
        dynamic $yinBranch = get(temp4, "yinBranch");
        dynamic $chosenNobleBranch = get(temp4, "chosenNobleBranch");
        dynamic $nobleContact = (truth($chosenNobleBranch) ? (get($year, "branch") == $chosenNobleBranch) : absent);
        dynamic $branchLu = (get($year, "branch") == $luBranch);
        dynamic $seal = (truth(($basis == "year"))
            ? both(
                both($nayinStorehouseSeal, () => (!truth($nayinSealVoidBoth))),
                () => (!truth($nayinSealSameElementPunishment)),
              )
            : $dayStemSeal);
        dynamic $supports = <dynamic>[
          ...valuesOf((truth(($seal == true)) ? <dynamic>["正印"] : <dynamic>[])),
          ...valuesOf((truth(($nobleContact == true)) ? <dynamic>["天乙"] : <dynamic>[])),
          ...valuesOf((truth($branchLu) ? <dynamic>["禄"] : <dynamic>[])),
        ];
        return <String, dynamic>{
          "basis": $basis,
          "stem": $stem,
          "officerBranch": $officerBranch,
          "luBranch": $luBranch,
          "yangBranch": $yangBranch,
          "yinBranch": $yinBranch,
          "chosenNobleBranch": $chosenNobleBranch,
          "nobleContact": $nobleContact,
          "branchLu": $branchLu,
          "supports": $supports,
          "officerContact": (truth($luckPillar) ? (get($luckPillar, keyOf(1)) == $officerBranch) : absent),
        };
        return absent;
      },
    ],
  );
  dynamic $birthBranch = get(get($natal, "year"), keyOf(1));
  dynamic $documentedSupports = <dynamic>[
    ...valuesOf(
      ((truth(invoke("丑未", "includes", <dynamic>[$birthBranch])) &&
              truth(invoke("甲戊庚", "includes", <dynamic>[get($year, "stem")])))
          ? <dynamic>["正天乙原例"]
          : <dynamic>[]),
    ),
    ...valuesOf(
      ((truth(($birthBranch == "寅")) && truth((get($year, "stem") == "甲"))) ? <dynamic>["本家禄原例"] : <dynamic>[]),
    ),
  ];
  dynamic $annualStemLuBranch = get(
    callFn(v33_bazi_calculation_smthLuNextBranch, <dynamic>[get($year, "stem")]),
    "luBranch",
  );
  dynamic $annualFamilyLu = ($birthBranch == $annualStemLuBranch);
  dynamic $nobleGroup = invoke(v75_bazi_school_exam_nobleStemGroups, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $group = arg(argv, 0);
      return both(
        invoke(get($group, "branches"), "includes", <dynamic>[$birthBranch]),
        () => invoke(get($group, "stems"), "includes", <dynamic>[get($year, "stem")]),
      );
    },
  ]);
  dynamic $natalNobleMembers = (((truth($nobleGroup) && truth($timeKnown)) && truth(get($natal, "hour")))
      ? invoke(
          <dynamic>["month", "day", "hour"],
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $position = arg(argv, 0);
              dynamic $pillar = get($natal, keyOf($position));
              return ((truth($pillar) &&
                      truth(invoke(get($nobleGroup, "stems"), "includes", <dynamic>[get($pillar, keyOf(0))])))
                  ? <dynamic>[
                      <String, dynamic>{"position": $position, "stem": get($pillar, keyOf(0))},
                    ]
                  : <dynamic>[]);
              return absent;
            },
          ],
        )
      : absent);
  dynamic $distinctNatalStems = construct(setFn, <dynamic>[
    maybeInvoke($natalNobleMembers, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "stem");
      },
    ]),
  ]);
  dynamic $annualNobleGroup = ((truth($nobleGroup) && truth($natalNobleMembers))
      ? <String, dynamic>{
          "requiredStemPool": get($nobleGroup, "stems"),
          "natalMembers": $natalNobleMembers,
          "natalGroupComplete": relation(get($distinctNatalStems, "size"), ">=", 2),
          "annualCompletesGroup": both(
            (get($distinctNatalStems, "size") == 1),
            () => (!truth(invoke($distinctNatalStems, "has", <dynamic>[get($year, "stem")]))),
          ),
        }
      : absent);
  dynamic $otherFamilyLu = both(
    $annualFamilyLu,
    () => (!truth(invoke($documentedSupports, "includes", <dynamic>["本家禄原例"]))),
  );
  dynamic $completesNobleGroup = (maybeGet($annualNobleGroup, "annualCompletesGroup") == true);
  dynamic $luckNayin = (truth($luckPillar)
      ? get(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$luckPillar]), "naYin")
      : absent);
  dynamic $linguanBranch = get(v75_bazi_school_exam_nayinLinguan, keyOf($birthNayinElement));
  dynamic $yearSupports = <dynamic>[
    ...valuesOf(get(get($bases, keyOf(0)), "supports")),
    ...valuesOf($documentedSupports),
    ...valuesOf((truth($otherFamilyLu) ? <dynamic>["本家禄"] : <dynamic>[])),
    ...valuesOf((truth($completesNobleGroup) ? <dynamic>["岁干补齐天乙干组"] : <dynamic>[])),
  ];
  dynamic $nayinOffice = ((truth($luckPillar) && truth($linguanBranch))
      ? <String, dynamic>{
          "linguanBranch": $linguanBranch,
          "luckNayin": $luckNayin,
          "sameElement": (maybeInvoke($luckNayin, "slice", <dynamic>[(-1)]) == $birthNayinElement),
          "matchesBranch": (get($luckPillar, keyOf(1)) == $linguanBranch),
          "supports": $yearSupports,
        }
      : absent);
  dynamic $corroboratedYearOffice = (truth($luckPillar)
      ? both(
          both(
            (get(get($bases, keyOf(0)), "officerContact") == true),
            () => (maybeGet($nayinOffice, "sameElement") == true),
          ),
          () => get($nayinOffice, "matchesBranch"),
        )
      : absent);
  dynamic $corroboratedNayinSealAtOffice = (truth($luckPillar)
      ? both(
          both(
            both(
              both(both(($corroboratedYearOffice == true), () => ($nayinStorehouseSeal == true)), () => $timeKnown),
              () => callFn(booleanFn, <dynamic>[get($natal, "hour")]),
            ),
            () => (get($nayinSealVoidSources, "length") == 0),
          ),
          () => (get($nayinSealNatalDamage, "length") == 0),
        )
      : absent);
  dynamic $corroboratedFamilyLuAtOffice = (truth($luckPillar)
      ? both(($corroboratedYearOffice == true), () => $annualFamilyLu)
      : absent);
  dynamic $corroboratedNobleAtOffice = (truth($luckPillar)
      ? both(
          both(($corroboratedYearOffice == true), () => (get(get($bases, keyOf(0)), "nobleContact") == true)),
          () => $completesNobleGroup,
        )
      : absent);
  dynamic $stemOfficeSupport = invoke($bases, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(get($row, "officerContact"), () => relation(get(get($row, "supports"), "length"), ">", 0));
    },
  ]);
  dynamic $examSupportRoutes = (truth($luckPillar)
      ? <dynamic>[
          ...valuesOf((truth($stemOfficeSupport) ? <dynamic>["stem-office"] : <dynamic>[])),
          ...valuesOf(
            ((truth(get(get($bases, keyOf(0)), "officerContact")) && truth(get($documentedSupports, "length")))
                ? <dynamic>["documented-year-support"]
                : <dynamic>[]),
          ),
          ...valuesOf(
            ((truth(get(get($bases, keyOf(0)), "officerContact")) && truth($otherFamilyLu))
                ? <dynamic>["annual-family-lu"]
                : <dynamic>[]),
          ),
          ...valuesOf(
            (((truth(get(get($bases, keyOf(0)), "officerContact")) && truth($completesNobleGroup)) &&
                    !truth(invoke($documentedSupports, "includes", <dynamic>["正天乙原例"])))
                ? <dynamic>["annual-noble-group"]
                : <dynamic>[]),
          ),
          ...valuesOf(
            (((truth(maybeGet($nayinOffice, "sameElement")) && truth(get($nayinOffice, "matchesBranch"))) &&
                    truth(get($yearSupports, "length")))
                ? <dynamic>["nayin-office"]
                : <dynamic>[]),
          ),
        ]
      : absent);
  return <String, dynamic>{
    "profile": get(v75_bazi_school_exam_baziSchoolExamPolicy, "profile"),
    "examReviewProfile": get(v75_bazi_school_exam_baziSchoolExamPolicy, "review"),
    "annualPillar": $annualPillar,
    "natalMonth": get($natal, "month"),
    "birthBranch": $birthBranch,
    "birthNayin": $birthNayin,
    "annualNayin": get($year, "naYin"),
    "monthNayin": get($sourceMonth, "naYin"),
    "monthRelations": $monthRelations,
    "monthElements": get($compared, "elemental"),
    "monthNayinRelation": $monthNayinRelation,
    "corroboratedMonthGeneration": $corroboratedMonthGeneration,
    "monthHarmonyCandidate": $monthHarmonyCandidate,
    "jointMonthCombination": $jointMonthCombination,
    "jointMonthOpposition": $jointMonthOpposition,
    "verifiedMonthBranchCombination": $verifiedMonthBranchCombination,
    "verifiedMonthStemCombination": $verifiedMonthStemCombination,
    "verifiedMonthStemCombinationWithBranchGeneration": $verifiedMonthStemCombinationWithBranchGeneration,
    "monthPairAssessment": $monthPairAssessment,
    "monthBranchFriction": $monthBranchFriction,
    "monthGenerationDirection": $monthGenerationDirection,
    "sealPillar": $sealPillar,
    "nayinStorehouseSeal": $nayinStorehouseSeal,
    "nayinSealVoidSources": $nayinSealVoidSources,
    "nayinSealVoidBoth": $nayinSealVoidBoth,
    "nayinSealVoidCombinations": $nayinSealVoidCombinations,
    "nayinSealNamedPunishment": $nayinSealNamedPunishment,
    "nayinSealSameElementPunishment": $nayinSealSameElementPunishment,
    "nayinSealNatalDamage": $nayinSealNatalDamage,
    "dayStemSeal": $dayStemSeal,
    "annualStemTenGod": get($year, "tenGod"),
    "season": maybeGet($season, "season"),
    "seasonStart": (truth($season)
        ? invoke(construct(dateFn, <dynamic>[get($season, "start")]), "toISOString", <dynamic>[])
        : absent),
    "luckPillar": $luckPillar,
    "confirmed": (truth($luckPillar) ? true : absent),
    "bases": $bases,
    "documentedSupports": $documentedSupports,
    "annualStemLuBranch": $annualStemLuBranch,
    "annualFamilyLu": $annualFamilyLu,
    "annualNobleGroup": $annualNobleGroup,
    "nayinOffice": $nayinOffice,
    "corroboratedNayinSealAtOffice": $corroboratedNayinSealAtOffice,
    "corroboratedFamilyLuAtOffice": $corroboratedFamilyLuAtOffice,
    "corroboratedNobleAtOffice": $corroboratedNobleAtOffice,
    "examSupportRoutes": $examSupportRoutes,
    "examSupportCandidate": (truth($examSupportRoutes) ? relation(get($examSupportRoutes, "length"), ">", 0) : absent),
  };
  return absent;
}
