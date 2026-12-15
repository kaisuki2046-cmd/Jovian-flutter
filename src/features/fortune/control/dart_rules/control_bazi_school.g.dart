// GENERATED from src/features/fortune/control/bazi-school.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v81_bazi_school_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v81_bazi_school_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v81_bazi_school_layers = <dynamic>["year", "month", "day", "hour"];
dynamic v81_bazi_school_schoolEntryPhases = <String, dynamic>{"0": "长生", "1": "沐浴", "7": "死"};
dynamic v81_bazi_school_namedNobleSchools = <String, dynamic>{
  "己酉": <dynamic>["丙子", "庚子"],
  "壬午": <dynamic>["辛卯"],
};
dynamic v81_bazi_school_baziSchoolPolicy = <String, dynamic>{
  "profile": "smth-school-alternatives-atomic-v1",
  "source": "volume03-school-separate-four-birth-palaces-nayin-and-day-stem",
  "dayPhase": "volume2-ten-stem-birth-and-independent-engine-comparison",
  "age": "elapsed-civil-birthdays-at-exact-luck-start-not-source-five-seven",
  "entry": "smth-school-exact-entry-five-seven-age-comparisons-v2",
  "effect": "geometry-and-directed-controls-do-not-establish-damage-or-scholastic-outcome",
};
dynamic v81_bazi_school_validPillar(dynamic self, List argv) {
  dynamic $pillar = arg(argv, 0);
  return both(
    both(
      both(
        both((kindOf($pillar) == "string"), () => (get($pillar, "length") == 2)),
        () => invoke(v81_bazi_school_stems, "includes", <dynamic>[get($pillar, keyOf(0))]),
      ),
      () => invoke(v81_bazi_school_branches, "includes", <dynamic>[get($pillar, keyOf(1))]),
    ),
    () =>
        (remainder(invoke(v81_bazi_school_stems, "indexOf", <dynamic>[get($pillar, keyOf(0))]), 2) ==
        remainder(invoke(v81_bazi_school_branches, "indexOf", <dynamic>[get($pillar, keyOf(1))]), 2)),
  );
  return absent;
}

dynamic v81_bazi_school_absence(dynamic self, List argv) {
  dynamic $positions = arg(argv, 0);
  dynamic $allKnown = arg(argv, 1);
  return (truth(get($positions, "length")) ? false : (truth($allKnown) ? true : absent));
  return absent;
}

dynamic v81_bazi_school_schoolEntryAge(dynamic self, List argv) {
  dynamic $birthAt = arg(argv, 0);
  dynamic $entryAt = arg(argv, 1);
  dynamic $timeZone = arg(argv, 2);
  if (((!truth(invoke(numberFn, "isSafeInteger", <dynamic>[$birthAt])) ||
          !truth(invoke(numberFn, "isSafeInteger", <dynamic>[$entryAt]))) ||
      truth(relation($entryAt, "<", $birthAt)))) {
    return absent;
  }
  dynamic $wallTime = (dynamic self, List argv) {
    dynamic $at = arg(argv, 0);
    return (truth($timeZone)
        ? plus(
            callFn(v20_period_window_civilClockEpoch, <dynamic>[$at, $timeZone]),
            remainder(plus(remainder($at, 1000), 1000), 1000),
          )
        : plus($at, (8 * 3600000)));
  };
  dynamic $birth = absent;
  dynamic $entry = absent;
  try {
    ($birth = construct(dateFn, <dynamic>[
      callFn($wallTime, <dynamic>[$birthAt]),
    ]));
    ($entry = construct(dateFn, <dynamic>[
      callFn($wallTime, <dynamic>[$entryAt]),
    ]));
  } catch (caughtError, caughtStack) {
    traceFailure(caughtError, caughtStack);
    {
      return absent;
    }
  }
  if ((!truth(invoke(numberFn, "isFinite", <dynamic>[invoke($birth, "getTime", <dynamic>[])])) ||
      !truth(invoke(numberFn, "isFinite", <dynamic>[invoke($entry, "getTime", <dynamic>[])])))) {
    return absent;
  }
  dynamic $years = (invoke($entry, "getUTCFullYear", <dynamic>[]) - invoke($birth, "getUTCFullYear", <dynamic>[]));
  dynamic $anniversary = construct(dateFn, <dynamic>[$birth]);
  invoke($anniversary, "setUTCFullYear", <dynamic>[invoke($entry, "getUTCFullYear", <dynamic>[])]);
  return ($years -
      callFn(numberFn, <dynamic>[
        relation(invoke($entry, "getTime", <dynamic>[]), "<", invoke($anniversary, "getTime", <dynamic>[])),
      ]));
  return absent;
}

dynamic v81_bazi_school_schoolLuckEntryAges(dynamic self, List argv) {
  dynamic $birthAt = arg(argv, 0);
  dynamic $entryAt = arg(argv, 1);
  dynamic $timeZone = arg(argv, 2);
  dynamic $civilYears = callFn(v81_bazi_school_schoolEntryAge, <dynamic>[$birthAt, $entryAt, $timeZone]);
  if (truth(($civilYears == absent))) {
    return absent;
  }
  dynamic $liChunOrdinal = maybeGet(
    callFn(v82_bazi_minor_luck_minorLuckOrdinal, <dynamic>[$birthAt, $entryAt]),
    "ordinal",
  );
  if (truth(($liChunOrdinal == absent))) {
    return absent;
  }
  dynamic $lunarOrdinal = plus(
    (invoke(callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[$entryAt]), "getYear", <dynamic>[]) -
        invoke(callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[$birthAt]), "getYear", <dynamic>[])),
    1,
  );
  return <String, dynamic>{
    "civilYears": $civilYears,
    "civilClock": (truth($timeZone) ? "birthplace" : "beijing"),
    "liChunOrdinal": $liChunOrdinal,
    "lunarOrdinal": $lunarOrdinal,
  };
  return absent;
}

dynamic v81_bazi_school_baziSchoolContext(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $timeKnown = arg(argv, 1);
  dynamic $luckPillar = arg(argv, 2);
  dynamic $present = invoke(v81_bazi_school_layers, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $layer = arg(argv, 0);
      return either(($layer != "hour"), () => $timeKnown);
    },
  ]);
  if (!truth(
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
        $luckPillar,
      ],
      "every",
      <dynamic>[v81_bazi_school_validPillar],
    ),
  )) {
    throw construct(errorFn, <dynamic>["Invalid school pillars"]);
  }
  dynamic $dayMaster = get(get($natal, "day"), keyOf(0));
  dynamic $pillars = invoke($present, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $layer = arg(argv, 0);
      return <String, dynamic>{"id": $layer, "pillar": get($natal, keyOf($layer))};
    },
  ]);
  dynamic $nobleSchoolPillars = fallback(
    get(v81_bazi_school_namedNobleSchools, keyOf(get($natal, "year"))),
    () => <dynamic>[],
  );
  dynamic $nobleSchoolWitnesses = invoke(
    invoke($present, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $position = arg(argv, 0);
        return both(
          either(($position == "day"), () => ($position == "hour")),
          () => invoke($nobleSchoolPillars, "includes", <dynamic>[get($natal, keyOf($position))]),
        );
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $position = arg(argv, 0);
        return <String, dynamic>{"position": $position, "pillar": get($natal, keyOf($position))};
      },
    ],
  );
  dynamic $hasNamedNobleSchool = (truth(relation(get($nobleSchoolWitnesses, "length"), ">", 0))
      ? true
      : ((truth($timeKnown) || !truth(get($nobleSchoolPillars, "length"))) ? false : absent));
  dynamic $fourBirthPositions = invoke($present, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $layer = arg(argv, 0);
      return invoke("寅申巳亥", "includes", <dynamic>[get(get($natal, keyOf($layer)), keyOf(1))]);
    },
  ]);
  dynamic $yearNaYin = get(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($natal, "year")]), "naYin");
  dynamic $yearNaYinElement = maybeInvoke($yearNaYin, "slice", <dynamic>[(-1)]);
  dynamic $yearNaYinSchoolBranch = get(
    v33_bazi_calculation_smthNaYinBirthBranches,
    keyOf(fallback($yearNaYinElement, () => "")),
  );
  dynamic $naYinPositions = invoke($present, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $layer = arg(argv, 0);
      return (get(get($natal, keyOf($layer)), keyOf(1)) == $yearNaYinSchoolBranch);
    },
  ]);
  dynamic $sameNaYinPositions = invoke($naYinPositions, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $layer = arg(argv, 0);
      return maybeInvoke(
        get(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($natal, keyOf($layer))]), "naYin"),
        "endsWith",
        <dynamic>[$yearNaYinElement],
      );
    },
  ]);
  dynamic $dayStart = invoke(
    <dynamic>[...valuesOf(v81_bazi_school_branches)],
    "find",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $branch = arg(argv, 0);
        return (get(
              callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
                plus(
                  get(
                    v81_bazi_school_stems,
                    keyOf(remainder(invoke(v81_bazi_school_branches, "indexOf", <dynamic>[$branch]), 2)),
                  ),
                  $branch,
                ),
                $dayMaster,
              ]),
              "phase",
            ) ==
            "长生");
      },
    ],
  );
  dynamic $dayMonthHourPositions = invoke(
    <dynamic>[
      "month",
      ...valuesOf((truth($timeKnown) ? <dynamic>["hour"] : <dynamic>[])),
    ],
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $layer = arg(argv, 0);
        return (get(get($natal, keyOf($layer)), keyOf(1)) == $dayStart);
      },
    ],
  );
  dynamic $standardLuck = callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$luckPillar, $dayMaster]);
  dynamic $directSourceDayStart = get(
    callFn(v74_bazi_annual_luck_smthStemGrowthBranches, <dynamic>[$dayMaster]),
    "birth",
  );
  dynamic $step =
      ((invoke(v81_bazi_school_branches, "indexOf", <dynamic>[get($luckPillar, keyOf(1))]) -
          invoke(v81_bazi_school_branches, "indexOf", <dynamic>[$directSourceDayStart])) *
      (truth((remainder(invoke(v81_bazi_school_stems, "indexOf", <dynamic>[$dayMaster]), 2) == 0)) ? 1 : (-1)));
  dynamic $sourceLuckPhase = get(v81_bazi_school_schoolEntryPhases, keyOf(remainder(plus($step, 12), 12)));
  dynamic $daySourcePositions = invoke(
    <dynamic>[
      "month",
      ...valuesOf((truth($timeKnown) ? <dynamic>["hour"] : <dynamic>[])),
    ],
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $layer = arg(argv, 0);
        return (get(get($natal, keyOf($layer)), keyOf(1)) == $directSourceDayStart);
      },
    ],
  );
  dynamic $dayLongevityAbsent = callFn(v81_bazi_school_absence, <dynamic>[
    invoke($present, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $layer = arg(argv, 0);
        return (get(get($natal, keyOf($layer)), keyOf(1)) == $directSourceDayStart);
      },
    ]),
    $timeKnown,
  ]);
  dynamic $fourBirthAbsent = callFn(v81_bazi_school_absence, <dynamic>[$fourBirthPositions, $timeKnown]);
  dynamic $naYinAbsent = callFn(v81_bazi_school_absence, <dynamic>[$naYinPositions, $timeKnown]);
  dynamic $daySourceAbsent = callFn(v81_bazi_school_absence, <dynamic>[$daySourcePositions, $timeKnown]);
  dynamic $sourceSchoolAbsenceCandidate =
      (truth(invoke(<dynamic>[$fourBirthAbsent, $naYinAbsent, $daySourceAbsent], "includes", <dynamic>[true]))
      ? true
      : (truth($timeKnown) ? false : absent));
  dynamic $luckSchoolRelations = (truth(($sourceLuckPhase == "长生"))
      ? callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
          <dynamic>[
            <String, dynamic>{"id": "luck", "pillar": $luckPillar},
            ...valuesOf($pillars),
          ],
        ])
      : absent);
  dynamic $luckSchoolContacts = (truth($luckSchoolRelations)
      ? invoke(
          invoke(get($luckSchoolRelations, "pairs"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                (get(get($row, "members"), keyOf(0)) == "luck"),
                () => invoke(<dynamic>["六冲", "六破", "相刑"], "includes", <dynamic>[get($row, "kind")]),
              );
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return <String, dynamic>{
                "kind": get($row, "kind"),
                "position": get(get($row, "members"), keyOf(1)),
                "pillar": get($natal, keyOf(get(get($row, "members"), keyOf(1)))),
              };
            },
          ],
        )
      : <dynamic>[]);
  dynamic $luckSchoolChecks = both(
    $luckSchoolRelations,
    () => <String, dynamic>{
      "natalColumnsComplete": $timeKnown,
      "voidSources": callFn(v33_bazi_calculation_baziNatalVoidSources, <dynamic>[$natal, get($standardLuck, "branch")]),
      "controls": invoke($pillars, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          dynamic $parts = invoke(
            invoke(get($luckSchoolRelations, "elemental"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $edge = arg(argv, 0);
                return both(
                  both((get($edge, "from") == "luck"), () => (get($edge, "to") == get($row, "id"))),
                  () => (get($edge, "kind") == "后克前"),
                );
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $edge = arg(argv, 0);
                return get($edge, "part");
              },
            ],
          );
          dynamic $natalNaYinElement = maybeInvoke(
            get(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($row, "pillar")]), "naYin"),
            "slice",
            <dynamic>[(-1)],
          );
          if (((truth($natalNaYinElement) && truth(get($standardLuck, "naYin"))) &&
              truth(
                (callFn(v33_bazi_calculation_baziElementRelation, <dynamic>[
                      $natalNaYinElement,
                      invoke(get($standardLuck, "naYin"), "slice", <dynamic>[(-1)]),
                    ]) ==
                    "前克后"),
              ))) {
            invoke($parts, "push", <dynamic>["nayin"]);
          }
          return (truth(get($parts, "length"))
              ? <dynamic>[
                  <String, dynamic>{"position": get($row, "id"), "pillar": get($row, "pillar"), "parts": $parts},
                ]
              : <dynamic>[]);
          return absent;
        },
      ]),
    },
  );
  dynamic $hasClashOrBreak = invoke($luckSchoolContacts, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return either((get($row, "kind") == "六冲"), () => (get($row, "kind") == "六破"));
    },
  ]);
  dynamic $hasSelfPunishment = invoke($luckSchoolContacts, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        (get($row, "kind") == "相刑"),
        () => (get(get($row, "pillar"), keyOf(1)) == get($standardLuck, "branch")),
      );
    },
  ]);
  dynamic $sourceLuckSchoolClashOrBreak = (truth($hasClashOrBreak)
      ? true
      : ((truth($timeKnown) || truth(($sourceLuckPhase != "长生"))) ? false : absent));
  dynamic $sourceLuckSchoolSelfPunishment = (truth($hasSelfPunishment)
      ? true
      : ((truth($timeKnown) || truth(($sourceLuckPhase != "长生"))) ? false : absent));
  dynamic $checkedSchoolAbsenceAtLongevity = both(
    both(
      both(
        both(
          both(
            both(
              both(
                both(
                  both(
                    both(($sourceLuckPhase == "长生"), () => (!truth(invoke("戊己", "includes", <dynamic>[$dayMaster])))),
                    () => ($dayStart == $directSourceDayStart),
                  ),
                  () => ($fourBirthAbsent == true),
                ),
                () => ($naYinAbsent == true),
              ),
              () => ($daySourceAbsent == true),
            ),
            () => ($dayLongevityAbsent == true),
          ),
          () => ($hasNamedNobleSchool == false),
        ),
        () => (!truth(get($luckSchoolContacts, "length"))),
      ),
      () => (maybeGet(maybeGet($luckSchoolChecks, "voidSources"), "length") == 0),
    ),
    () => (get(get($luckSchoolChecks, "controls"), "length") == 0),
  );
  dynamic $witnesses = invoke(
    <dynamic>[
      ...valuesOf(
        invoke($fourBirthPositions, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $position = arg(argv, 0);
            return <String, dynamic>{"variant": "four_birth_palaces", "position": $position};
          },
        ]),
      ),
      ...valuesOf(
        invoke($naYinPositions, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $position = arg(argv, 0);
            return <String, dynamic>{"variant": "year_nayin_birth", "position": $position};
          },
        ]),
      ),
      ...valuesOf(
        invoke($dayMonthHourPositions, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $position = arg(argv, 0);
            return <String, dynamic>{"variant": "day_month_hour_comparison", "position": $position};
          },
        ]),
      ),
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $witness = arg(argv, 0);
        dynamic $target = get($witness, "position");
        dynamic $targetPillar = get($natal, keyOf($target));
        dynamic $others = <dynamic>[
          ...valuesOf(
            invoke($pillars, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $p = arg(argv, 0);
                return (get($p, "id") != $target);
              },
            ]),
          ),
          <String, dynamic>{"id": "luck", "pillar": $luckPillar},
        ];
        dynamic $relations = callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
          <dynamic>[
            <String, dynamic>{"id": $target, "pillar": $targetPillar},
            ...valuesOf($others),
          ],
        ]);
        dynamic $controls = invoke(
          invoke(
            invoke(get($relations, "elemental"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $r = arg(argv, 0);
                return both(
                  (get($r, "part") == "stem"),
                  () => either((get($r, "kind") == "前克后"), () => (get($r, "kind") == "后克前")),
                );
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $r = arg(argv, 0);
                return <String, dynamic>{
                  "from": (truth((get($r, "kind") == "前克后")) ? get($r, "from") : get($r, "to")),
                  "to": (truth((get($r, "kind") == "前克后")) ? get($r, "to") : get($r, "from")),
                };
              },
            ],
          ),
          "filter",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $r = arg(argv, 0);
              return (get($r, "to") == $target);
            },
          ],
        );
        dynamic $elementOrder = "木火土金水";
        dynamic $targetElement = maybeInvoke(
          get(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$targetPillar]), "naYin"),
          "slice",
          <dynamic>[(-1)],
        );
        dynamic $naYinControls = invoke(
          invoke($others, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $other = arg(argv, 0);
              dynamic $from = maybeInvoke(
                get(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($other, "pillar")]), "naYin"),
                "slice",
                <dynamic>[(-1)],
              );
              return both(
                both($from, () => $targetElement),
                () =>
                    (remainder(
                      plus(
                        (invoke($elementOrder, "indexOf", <dynamic>[$targetElement]) -
                            invoke($elementOrder, "indexOf", <dynamic>[$from])),
                        5,
                      ),
                      5,
                    ) ==
                    2),
              );
              return absent;
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $other = arg(argv, 0);
              return get($other, "id");
            },
          ],
        );
        return <String, dynamic>{
          ...fields($witness),
          "pillar": $targetPillar,
          "natalYearVoid": invoke(
            get(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($natal, "year")]), "voidBranches"),
            "includes",
            <dynamic>[get($targetPillar, keyOf(1))],
          ),
          "natalDayVoid": invoke(
            get(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($natal, "day")]), "voidBranches"),
            "includes",
            <dynamic>[get($targetPillar, keyOf(1))],
          ),
          "branchContacts": invoke(
            invoke(get($relations, "pairs"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $r = arg(argv, 0);
                return both(
                  invoke(get($r, "members"), "includes", <dynamic>[$target]),
                  () => invoke(<dynamic>["六冲", "六破", "相刑"], "includes", <dynamic>[get($r, "kind")]),
                );
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $r = arg(argv, 0);
                return <String, dynamic>{
                  "kind": get($r, "kind"),
                  "other": invoke(get($r, "members"), "find", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $id = arg(argv, 0);
                      return ($id != $target);
                    },
                  ]),
                };
              },
            ],
          ),
          "stemControls": invoke($controls, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $r = arg(argv, 0);
              return get($r, "from");
            },
          ]),
          "naYinControls": $naYinControls,
        };
        return absent;
      },
    ],
  );
  return <String, dynamic>{
    "profile": get(v81_bazi_school_baziSchoolPolicy, "profile"),
    "dayMaster": $dayMaster,
    "timeKnown": $timeKnown,
    "luckPillar": $luckPillar,
    "fourBirthPositions": $fourBirthPositions,
    "fourBirthAbsent": $fourBirthAbsent,
    "yearNaYin": $yearNaYin,
    "yearNaYinElement": $yearNaYinElement,
    "yearNaYinSchoolBranch": $yearNaYinSchoolBranch,
    "naYinPositions": $naYinPositions,
    "sameNaYinPositions": $sameNaYinPositions,
    "naYinAbsent": $naYinAbsent,
    "standardDayStartBranch": $dayStart,
    "standardDayMonthHourPositions": $dayMonthHourPositions,
    "standardDayMonthHourAbsent": callFn(v81_bazi_school_absence, <dynamic>[$dayMonthHourPositions, $timeKnown]),
    "directSourceDayStart": $directSourceDayStart,
    "directSourceDayStartAgrees": (truth($directSourceDayStart) ? ($dayStart == $directSourceDayStart) : absent),
    "daySourcePositions": $daySourcePositions,
    "daySourceAbsent": $daySourceAbsent,
    "dayLongevityAbsent": $dayLongevityAbsent,
    "sourceSchoolAbsenceCandidate": $sourceSchoolAbsenceCandidate,
    "hasNamedNobleSchool": $hasNamedNobleSchool,
    "nobleSchoolWitnesses": $nobleSchoolWitnesses,
    "sourceLuckAtDayStart": ($sourceLuckPhase == "长生"),
    "sourceLuckPhase": $sourceLuckPhase,
    "luckSchoolContacts": $luckSchoolContacts,
    "sourceLuckSchoolClashOrBreak": $sourceLuckSchoolClashOrBreak,
    "sourceLuckSchoolSelfPunishment": $sourceLuckSchoolSelfPunishment,
    "luckSchoolChecks": $luckSchoolChecks,
    "checkedSchoolAbsenceAtLongevity": $checkedSchoolAbsenceAtLongevity,
    "standardLuckPhase": get($standardLuck, "phase"),
    "luckAtYearNaYinBirth": (get($luckPillar, keyOf(1)) == $yearNaYinSchoolBranch),
    "witnesses": $witnesses,
    "injuryEffect": "unresolved-source-void-basis-strength-and-rescue",
  };
  return absent;
}
