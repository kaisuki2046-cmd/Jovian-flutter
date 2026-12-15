// GENERATED from src/features/fortune/control/bazi-source-context.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v37_bazi_source_context_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v37_bazi_source_context_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v37_bazi_source_context_natalLayers = <dynamic>["year", "month", "day", "hour"];
dynamic v37_bazi_source_context_flowLayers = <dynamic>["year", "month", "day"];
dynamic v37_bazi_source_context_directionsByBranch = <dynamic>[
  <dynamic>["寅卯辰", "东"],
  <dynamic>["巳午未", "南"],
  <dynamic>["申酉戌", "西"],
  <dynamic>["亥子丑", "北"],
];
dynamic v37_bazi_source_context_baziSourceContextPolicy = <String, dynamic>{
  "version": "fortune-bazi-source-context-v1",
  "relationPolicy": "one-candidate-one-actual-interval-no-successful-transformation-claim",
  "transitionPolicy": "smth-forward-corners-same-season-and-gui-jia-separate-v2",
  "workTiming": "adee-work-timing-shared-natal-column-v1",
  "dailyBranchContacts": "adee-daily-branch-contacts-v1",
  "luTwist": "lu-first-degree-twist-v1",
  "luAnnualTwistCase": <String, dynamic>{"birthDate": "1919-07-07", "sourceDate": "1991-11-01", "luck": "癸亥"},
  "dayClock": "beijing-civil-23-v1",
};
dynamic v37_bazi_source_context_luAnnualTwistDayStart = invoke(dateFn, "parse", <dynamic>[
  plus(get(get(v37_bazi_source_context_baziSourceContextPolicy, "luAnnualTwistCase"), "sourceDate"), "T00:00:00+08:00"),
]);
dynamic v37_bazi_source_context_luPublishedDayRange(dynamic self, List argv) {
  dynamic $range = arg(argv, 0);
  dynamic $dayStart = arg(argv, 1);
  dynamic $start = invoke(mathClass, "max", <dynamic>[get($range, "start"), $dayStart]);
  dynamic $end = invoke(mathClass, "min", <dynamic>[get($range, "end"), plus($dayStart, 86400000)]);
  return (truth(relation($start, "<", $end)) ? <String, dynamic>{"start": $start, "end": $end} : absent);
  return absent;
}

dynamic v37_bazi_source_context_luAnnualTwistDayRange(dynamic self, List argv) {
  dynamic $range = arg(argv, 0);
  return callFn(v37_bazi_source_context_luPublishedDayRange, <dynamic>[
    $range,
    v37_bazi_source_context_luAnnualTwistDayStart,
  ]);
  return absent;
}

dynamic v37_bazi_source_context_validPillar(dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return both(
    both(
      both(
        both((kindOf($value) == "string"), () => (get($value, "length") == 2)),
        () => invoke(v37_bazi_source_context_stems, "includes", <dynamic>[get($value, keyOf(0))]),
      ),
      () => invoke(v37_bazi_source_context_branches, "includes", <dynamic>[get($value, keyOf(1))]),
    ),
    () =>
        (remainder(invoke(v37_bazi_source_context_stems, "indexOf", <dynamic>[get($value, keyOf(0))]), 2) ==
        remainder(invoke(v37_bazi_source_context_branches, "indexOf", <dynamic>[get($value, keyOf(1))]), 2)),
  );
  return absent;
}

dynamic v37_bazi_source_context_baziDailyBranchContext(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $timeKnown = arg(argv, 1);
  dynamic $day = arg(argv, 2);
  dynamic $month = arg(argv, 3);
  dynamic $shared = arg(argv, 4);
  dynamic $year = arg(argv, 5);
  dynamic $luck = arg(argv, 6);
  dynamic $workTiming = arg(argv, 7);
  dynamic $targets = <dynamic>[
    ...valuesOf(
      invoke(
        invoke(v37_bazi_source_context_natalLayers, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $layer = arg(argv, 0);
            return either(($layer != "hour"), () => $timeKnown);
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $layer = arg(argv, 0);
            return <String, dynamic>{"id": plus("natal:", $layer), "pillar": get($natal, keyOf($layer))};
          },
        ],
      ),
    ),
    <String, dynamic>{"id": "flow:month", "pillar": $month},
  ];
  dynamic $longerLayers = <dynamic>[
    <String, dynamic>{"layer": "month", "id": "flow:month", "pillar": $month},
    ...valuesOf(
      (truth($year)
          ? <dynamic>[
              <String, dynamic>{"layer": "year", "id": "flow:year", "pillar": $year},
            ]
          : <dynamic>[]),
    ),
    ...valuesOf(
      (truth($luck)
          ? <dynamic>[
              <String, dynamic>{"layer": "decadal", "id": "decadal", "pillar": $luck},
            ]
          : <dynamic>[]),
    ),
  ];
  final temp1 = fallback(
    $shared,
    () => callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
      <dynamic>[
        <String, dynamic>{"id": "flow:day", "pillar": $day},
        ...valuesOf($targets),
        ...valuesOf(invoke($longerLayers, "slice", <dynamic>[1])),
      ],
    ]),
  );
  dynamic $pairs = get(temp1, "pairs");
  dynamic $groups = get(temp1, "groups");
  dynamic $contacts = invoke($pairs, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp2 = arg(argv, 0);
      dynamic $kind = get(temp2, "kind");
      final temp3 = valuesOf(get(temp2, "members")).toList();
      dynamic $first = arg(temp3, 0);
      dynamic $second = arg(temp3, 1);
      if (((truth(($first != "flow:day")) && truth(($second != "flow:day"))) ||
          !truth(invoke(<dynamic>["六合", "六冲", "相刑", "六害"], "includes", <dynamic>[$kind])))) {
        return <dynamic>[];
      }
      dynamic $targetId = (truth(($first == "flow:day")) ? $second : $first);
      dynamic $target = invoke($targets, "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "id") == $targetId);
        },
      ]);
      if (!truth($target)) {
        return <dynamic>[];
      }
      dynamic $mainQiTenGod = maybeGet(
        get(
          get(
            callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
              get($target, "pillar"),
              get(get($natal, "day"), keyOf(0)),
            ]),
            "hiddenStems",
          ),
          keyOf(0),
        ),
        "tenGod",
      );
      return <dynamic>[
        <String, dynamic>{
          "kind": $kind,
          "target": get($target, "id"),
          "targetPillar": get($target, "pillar"),
          "targetBranch": get(get($target, "pillar"), keyOf(1)),
          "mainQiTenGod": $mainQiTenGod,
        },
      ];
      return absent;
    },
  ]);
  dynamic $repeatedContacts = invoke(
    invoke($contacts, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return invoke(get($row, "target"), "startsWith", <dynamic>["natal:"]);
      },
    ]),
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        final temp4 = arg(argv, 0);
        dynamic $kind = get(temp4, "kind");
        dynamic $target = get(temp4, "target");
        dynamic $targetPillar = get(temp4, "targetPillar");
        dynamic $background = invoke(
          invoke($longerLayers, "filter", <dynamic>[
            (dynamic self, List argv) {
              final temp6 = arg(argv, 0);
              dynamic $id = get(temp6, "id");
              dynamic $pillar = get(temp6, "pillar");
              return both(
                (get($pillar, keyOf(1)) == get($day, keyOf(1))),
                () => invoke($pairs, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $pair = arg(argv, 0);
                    return both(
                      both(
                        (get($pair, "kind") == $kind),
                        () => invoke(get($pair, "members"), "includes", <dynamic>[$id]),
                      ),
                      () => invoke(get($pair, "members"), "includes", <dynamic>[$target]),
                    );
                  },
                ]),
              );
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              final temp5 = arg(argv, 0);
              dynamic $layer = get(temp5, "layer");
              dynamic $pillar = get(temp5, "pillar");
              return <String, dynamic>{"layer": $layer, "pillar": $pillar};
            },
          ],
        );
        return (truth(get($background, "length"))
            ? <dynamic>[
                <String, dynamic>{
                  "kind": $kind,
                  "target": $target,
                  "targetPillar": $targetPillar,
                  "background": $background,
                },
              ]
            : <dynamic>[]);
        return absent;
      },
    ],
  );
  dynamic $permittedPositions = construct(setFn, <dynamic>[
    <dynamic>[
      "flow:day",
      ...valuesOf(
        invoke($targets, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $target = arg(argv, 0);
            return get($target, "id");
          },
        ]),
      ),
    ],
  ]);
  dynamic $completedGroups = invoke($groups, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp7 = arg(argv, 0);
      dynamic $kind = get(temp7, "kind");
      dynamic $values = get(temp7, "values");
      dynamic $byBranch = get(temp7, "byBranch");
      if ((!truth($timeKnown) || (truth(($kind != "三合")) && truth(($kind != "三刑"))))) {
        return <dynamic>[];
      }
      dynamic $positions = invoke($byBranch, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $ids = arg(argv, 0);
          return invoke($ids, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $id = arg(argv, 0);
              return invoke($permittedPositions, "has", <dynamic>[$id]);
            },
          ]);
        },
      ]);
      dynamic $suppliesMissingBranch = invoke($positions, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $ids = arg(argv, 0);
          return both((get($ids, "length") == 1), () => (get($ids, keyOf(0)) == "flow:day"));
        },
      ]);
      return ((truth($suppliesMissingBranch) &&
              truth(
                invoke($positions, "every", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $ids = arg(argv, 0);
                    return relation(get($ids, "length"), ">", 0);
                  },
                ]),
              ))
          ? <dynamic>[
              <String, dynamic>{"kind": $kind, "branches": $values, "positions": $positions},
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  dynamic $workMonthContact =
      (((truth(maybeInvoke(maybeGet($workTiming, "upperOfficerTargets"), "includes", <dynamic>["month"])) &&
              truth($year)) &&
          truth($luck))
      ? invoke($contacts, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "kind") == "六冲"), () => (get($row, "target") == "natal:month"));
          },
        ])
      : absent);
  dynamic $workMonthBranchWitness = both(
    $workMonthContact,
    () => <String, dynamic>{...fields($workMonthContact), "annualPillar": $year, "luckPillar": $luck},
  );
  dynamic $workRepeatedBranchWitnesses =
      (((truth($year) && truth($luck)) && truth(maybeGet(maybeGet($workTiming, "repeatedByMonth"), "length")))
      ? invoke($contacts, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return invoke(get($workTiming, "repeatedByMonth"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $column = arg(argv, 0);
                return (get($row, "target") == plus("natal:", $column));
              },
            ]);
          },
        ])
      : <dynamic>[]);
  return <String, dynamic>{
    "profile": get(v37_bazi_source_context_baziSourceContextPolicy, "dailyBranchContacts"),
    "dayClock": get(v37_bazi_source_context_baziSourceContextPolicy, "dayClock"),
    "dayPillar": $day,
    "dayBranch": get($day, keyOf(1)),
    "monthPillar": $month,
    "timeKnown": $timeKnown,
    "contacts": $contacts,
    "repeatedContacts": $repeatedContacts,
    "completedGroups": $completedGroups,
    "workMonthBranchWitness": $workMonthBranchWitness,
    "workMonthBranchConfirmed": callFn(booleanFn, <dynamic>[$workMonthBranchWitness]),
    "workRepeatedBranchWitnesses": $workRepeatedBranchWitnesses,
    "workRepeatedBranchConfirmed": relation(get($workRepeatedBranchWitnesses, "length"), ">", 0),
    "hasBranchContact": ((truth(get($contacts, "length")) || truth(get($completedGroups, "length")))
        ? true
        : (truth($timeKnown) ? false : absent)),
  };
  return absent;
}

dynamic v37_bazi_source_context_workRoles = <String, dynamic>{
  "正官": "官杀",
  "七杀": "官杀",
  "食神": "食伤",
  "伤官": "食伤",
  "正财": "财",
  "偏财": "财",
};
dynamic v37_bazi_source_context_baziWorkTimingContext(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $timeKnown = arg(argv, 1);
  dynamic $luck = arg(argv, 2);
  dynamic $year = arg(argv, 3);
  dynamic $month = arg(argv, 4);
  dynamic $day = arg(argv, 5);
  dynamic $native = invoke(
    invoke(v37_bazi_source_context_natalLayers, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $layer = arg(argv, 0);
        return either(($layer != "hour"), () => $timeKnown);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $id = arg(argv, 0);
        return <String, dynamic>{"id": $id, "pillar": get($natal, keyOf($id))};
      },
    ],
  );
  dynamic $lanes = <dynamic>[
    <String, dynamic>{"layer": "luck", "pillar": $luck},
    <String, dynamic>{"layer": "year", "pillar": $year},
    <String, dynamic>{"layer": "month", "pillar": $month},
    ...valuesOf(
      (truth($day)
          ? <dynamic>[
              <String, dynamic>{"layer": "day", "pillar": $day},
            ]
          : <dynamic>[]),
    ),
  ];
  if ((truth(
        invoke($native, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (!truth(callFn(v37_bazi_source_context_validPillar, <dynamic>[get($row, "pillar")])));
          },
        ]),
      ) ||
      truth(
        invoke($lanes, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (!truth(callFn(v37_bazi_source_context_validPillar, <dynamic>[get($row, "pillar")])));
          },
        ]),
      ))) {
    throw construct(errorFn, <dynamic>["Invalid BaZi work timing pillars"]);
  }
  dynamic $evidence = invoke($lanes, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      dynamic $detail = callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
        get($row, "pillar"),
        get(get($natal, "day"), keyOf(0)),
      ]);
      final temp8 = $detail;
      dynamic $stemGod = get(temp8, "tenGod");
      dynamic $hidden = get(temp8, "hiddenStems");
      dynamic $mainQiGod = maybeGet(get($hidden, keyOf(0)), "tenGod");
      dynamic $rolesFor = (dynamic self, List argv) {
        dynamic $gods = arg(argv, 0);
        return <dynamic>[
          ...valuesOf(
            construct(setFn, <dynamic>[
              invoke($gods, "flatMap", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $god = arg(argv, 0);
                  return ((truth($god) && truth(get(v37_bazi_source_context_workRoles, keyOf($god))))
                      ? <dynamic>[get(v37_bazi_source_context_workRoles, keyOf($god))]
                      : <dynamic>[]);
                },
              ]),
            ]),
          ),
        ];
      };
      final temp9 = callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
        <dynamic>[
          ...valuesOf($native),
          <String, dynamic>{"id": "moving", "pillar": get($row, "pillar")},
        ],
      ]);
      dynamic $pairs = get(temp9, "pairs");
      dynamic $contacts = invoke(
        invoke($pairs, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return invoke(get($pair, "members"), "includes", <dynamic>["moving"]);
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            dynamic $actualGods = (truth((get($pair, "kind") == "同柱"))
                ? <dynamic>[$stemGod, $mainQiGod]
                : <dynamic>[
                    (truth(invoke(get($pair, "kind"), "startsWith", <dynamic>["天干"])) ? $stemGod : $mainQiGod),
                  ]);
            return <String, dynamic>{
              "target": invoke(get($pair, "members"), "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $id = arg(argv, 0);
                  return ($id != "moving");
                },
              ]),
              "kind": get($pair, "kind"),
              "roles": callFn($rolesFor, <dynamic>[$actualGods]),
            };
            return absent;
          },
        ],
      );
      return <String, dynamic>{...fields($row), "stemGod": $stemGod, "mainQiGod": $mainQiGod, "contacts": $contacts};
      return absent;
    },
  ]);
  final temp10 = valuesOf($evidence).toList();
  dynamic $decade = arg(temp10, 0);
  dynamic $annual = arg(temp10, 1);
  dynamic $monthly = arg(temp10, 2);
  dynamic $daily = arg(temp10, 3);
  dynamic $sharedTargets = (dynamic self, List argv) {
    dynamic $requiresOfficer = arg(argv, 0);
    return invoke(
      invoke($native, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return invoke(
            <dynamic>[$decade, $annual],
            "every",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $lane = arg(argv, 0);
                return invoke(get($lane, "contacts"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $contact = arg(argv, 0);
                    return both(
                      (get($contact, "target") == get($row, "id")),
                      () => (truth($requiresOfficer)
                          ? invoke(get($contact, "roles"), "includes", <dynamic>["官杀"])
                          : get(get($contact, "roles"), "length")),
                    );
                  },
                ]);
              },
            ],
          );
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "id");
        },
      ],
    );
  };
  dynamic $upperWorkTargets = callFn($sharedTargets, <dynamic>[false]);
  dynamic $upperOfficerTargets = callFn($sharedTargets, <dynamic>[true]);
  dynamic $repeatedByMonth = invoke($upperWorkTargets, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $target = arg(argv, 0);
      return invoke(get($monthly, "contacts"), "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $contact = arg(argv, 0);
          return (get($contact, "target") == $target);
        },
      ]);
    },
  ]);
  dynamic $dayContacts = (truth($day)
      ? invoke(
          get(
            callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
              <dynamic>[
                <String, dynamic>{"id": "birth-month", "pillar": get($natal, "month")},
                <String, dynamic>{"id": "flow-month", "pillar": $month},
                <String, dynamic>{"id": "flow-day", "pillar": $day},
              ],
            ]),
            "pairs",
          ),
          "filter",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $edge = arg(argv, 0);
              return both(
                (get($edge, "kind") == "六冲"),
                () => invoke(get($edge, "members"), "includes", <dynamic>["flow-day"]),
              );
            },
          ],
        )
      : <dynamic>[]);
  dynamic $dayClashesBirthMonth = (truth($day)
      ? invoke($dayContacts, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $edge = arg(argv, 0);
            return invoke(get($edge, "members"), "includes", <dynamic>["birth-month"]);
          },
        ])
      : absent);
  dynamic $dayClashesFlowMonth = (truth($day)
      ? invoke($dayContacts, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $edge = arg(argv, 0);
            return invoke(get($edge, "members"), "includes", <dynamic>["flow-month"]);
          },
        ])
      : absent);
  dynamic $dayOfficer = (truth($daily)
      ? callFn(booleanFn, <dynamic>[
          both(
            get($daily, "stemGod"),
            () => (get(v37_bazi_source_context_workRoles, keyOf(get($daily, "stemGod"))) == "官杀"),
          ),
        ])
      : absent);
  return <String, dynamic>{
    "profile": get(v37_bazi_source_context_baziSourceContextPolicy, "workTiming"),
    "timeKnown": $timeKnown,
    "evidence": $evidence,
    "upperWorkTargets": $upperWorkTargets,
    "upperOfficerTargets": $upperOfficerTargets,
    "repeatedByMonth": $repeatedByMonth,
    "monthlyCandidate": relation(get($repeatedByMonth, "length"), ">", 0),
    "dayOfficer": $dayOfficer,
    "dayOfficerGod": (truth($dayOfficer) ? get($daily, "stemGod") : absent),
    "dayClashesBirthMonth": $dayClashesBirthMonth,
    "dayClashesFlowMonth": $dayClashesFlowMonth,
    "dailyCandidate": (truth($daily)
        ? both(
            relation(get($upperOfficerTargets, "length"), ">", 0),
            () => callFn(booleanFn, <dynamic>[
              either(either($dayOfficer, () => $dayClashesBirthMonth), () => $dayClashesFlowMonth),
            ]),
          )
        : absent),
  };
  return absent;
}

dynamic v37_bazi_source_context_describeFirstDegreeTwist(dynamic self, List argv) {
  dynamic $first = arg(argv, 0);
  dynamic $second = arg(argv, 1);
  if ((!truth(callFn(v37_bazi_source_context_validPillar, <dynamic>[$first])) ||
      !truth(callFn(v37_bazi_source_context_validPillar, <dynamic>[$second])))) {
    throw construct(errorFn, <dynamic>["Invalid twist pillars"]);
  }
  dynamic $stemDifference =
      (invoke(v37_bazi_source_context_stems, "indexOf", <dynamic>[get($second, keyOf(0))]) -
      invoke(v37_bazi_source_context_stems, "indexOf", <dynamic>[get($first, keyOf(0))]));
  dynamic $branchDifference =
      (invoke(v37_bazi_source_context_branches, "indexOf", <dynamic>[get($second, keyOf(1))]) -
      invoke(v37_bazi_source_context_branches, "indexOf", <dynamic>[get($first, keyOf(1))]));
  dynamic $step = (dynamic self, List argv) {
    dynamic $difference = arg(argv, 0);
    dynamic $size = arg(argv, 1);
    dynamic $offset = remainder(plus($difference, $size), $size);
    return (truth(($offset == 1)) ? 1 : (truth(($offset == ($size - 1))) ? (-1) : absent));
    return absent;
  };
  dynamic $stemStep = callFn($step, <dynamic>[$stemDifference, get(v37_bazi_source_context_stems, "length")]);
  dynamic $branchStep = callFn($step, <dynamic>[$branchDifference, get(v37_bazi_source_context_branches, "length")]);
  return <String, dynamic>{
    "first": $first,
    "second": $second,
    "stemStep": $stemStep,
    "branchStep": $branchStep,
    "firstDegree": both(($stemStep != absent), () => ($branchStep == (-$stemStep))),
    "stemWrap":
        (invoke(mathClass, "abs", <dynamic>[$stemDifference]) == (get(v37_bazi_source_context_stems, "length") - 1)),
    "branchWrap":
        (invoke(mathClass, "abs", <dynamic>[$branchDifference]) ==
        (get(v37_bazi_source_context_branches, "length") - 1)),
  };
  return absent;
}

dynamic v37_bazi_source_context_firstDegreeTwist(dynamic self, List argv) {
  dynamic $first = arg(argv, 0);
  dynamic $second = arg(argv, 1);
  return get(callFn(v37_bazi_source_context_describeFirstDegreeTwist, <dynamic>[$first, $second]), "firstDegree");
  return absent;
}

dynamic v37_bazi_source_context_luMonthDayTwist(dynamic self, List argv) {
  dynamic $month = arg(argv, 0);
  dynamic $day = arg(argv, 1);
  return <String, dynamic>{
    "profile": get(v37_bazi_source_context_baziSourceContextPolicy, "luTwist"),
    "dayClock": get(v37_bazi_source_context_baziSourceContextPolicy, "dayClock"),
    ...fields(callFn(v37_bazi_source_context_describeFirstDegreeTwist, <dynamic>[$month, $day])),
  };
  return absent;
}

dynamic v37_bazi_source_context_luAnnualDailyTwist(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $year = arg(argv, 1);
  dynamic $month = arg(argv, 2);
  dynamic $day = arg(argv, 3);
  dynamic $luck = arg(argv, 4);
  dynamic $base = <String, dynamic>{
    "profile": get(v37_bazi_source_context_baziSourceContextPolicy, "luTwist"),
    "dayClock": get(v37_bazi_source_context_baziSourceContextPolicy, "dayClock"),
  };
  if (((((((truth((get($natal, "year") != "己未")) || truth((get($natal, "month") != "庚午"))) ||
                      truth((get($natal, "day") != "庚申"))) ||
                  truth((get($natal, "hour") != "丙戌"))) ||
              truth(($year != "辛未"))) ||
          truth(($month != "戊戌"))) ||
      truth(($day != "乙亥")))) {
    return <String, dynamic>{...fields($base), "matchesPublishedGeometry": false};
  }
  dynamic $yearTwist = callFn(v37_bazi_source_context_describeFirstDegreeTwist, <dynamic>[get($natal, "day"), $year]);
  dynamic $dayTwist = callFn(v37_bazi_source_context_describeFirstDegreeTwist, <dynamic>[get($natal, "hour"), $day]);
  dynamic $pillars = <dynamic>[
    ...valuesOf(
      invoke(v37_bazi_source_context_natalLayers, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $layer = arg(argv, 0);
          return <String, dynamic>{"id": plus("natal:", $layer), "pillar": get($natal, keyOf($layer))};
        },
      ]),
    ),
    <String, dynamic>{"id": "flow:year", "pillar": $year},
    <String, dynamic>{"id": "flow:month", "pillar": $month},
    <String, dynamic>{"id": "flow:day", "pillar": $day},
    ...valuesOf(
      (truth($luck)
          ? <dynamic>[
              <String, dynamic>{"id": "decadal", "pillar": $luck},
            ]
          : <dynamic>[]),
    ),
  ];
  final temp11 = callFn(v33_bazi_calculation_baziInteractions, <dynamic>[$pillars]);
  dynamic $pairs = get(temp11, "pairs");
  dynamic $weiXu = invoke($pairs, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        (get($row, "kind") == "相刑"),
        () => invoke(<dynamic>["未戌", "戌未"], "includes", <dynamic>[get($row, "values")]),
      );
    },
  ]);
  dynamic $haiShen = invoke($pairs, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        (get($row, "kind") == "六害"),
        () => invoke(<dynamic>["亥申", "申亥"], "includes", <dynamic>[get($row, "values")]),
      );
    },
  ]);
  return <String, dynamic>{
    ...fields($base),
    "yearTwist": $yearTwist,
    "dayTwist": $dayTwist,
    "month": $month,
    "luck": $luck,
    "weiXu": $weiXu,
    "haiShen": $haiShen,
    "matchesPublishedGeometry": both(
      both(
        both(get($yearTwist, "firstDegree"), () => get($dayTwist, "firstDegree")),
        () => invoke($weiXu, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              invoke(get($row, "members"), "includes", <dynamic>["flow:year"]),
              () => invoke(get($row, "members"), "includes", <dynamic>["natal:hour"]),
            );
          },
        ]),
      ),
      () => invoke($haiShen, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both(
            invoke(get($row, "members"), "includes", <dynamic>["flow:day"]),
            () => invoke(get($row, "members"), "includes", <dynamic>["natal:day"]),
          );
        },
      ]),
    ),
  };
  return absent;
}

dynamic v37_bazi_source_context_luAnnualDailyTwistCase(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $birthTimeZone = arg(argv, 1);
  dynamic $year = arg(argv, 2);
  dynamic $month = arg(argv, 3);
  dynamic $day = arg(argv, 4);
  dynamic $luck = arg(argv, 5);
  dynamic $onPublishedDay = arg(argv, 6);
  dynamic $source = get(v37_bazi_source_context_baziSourceContextPolicy, "luAnnualTwistCase");
  dynamic $base = <String, dynamic>{
    "profile": get(v37_bazi_source_context_baziSourceContextPolicy, "luTwist"),
    "dayClock": get(v37_bazi_source_context_baziSourceContextPolicy, "dayClock"),
    "sourceDate": get($source, "sourceDate"),
  };
  if (!truth($onPublishedDay)) {
    return <String, dynamic>{...fields($base), "matchesPublishedGeometry": false};
  }
  dynamic $geometry = callFn(v37_bazi_source_context_luAnnualDailyTwist, <dynamic>[$natal, $year, $month, $day, $luck]);
  dynamic $birthDate = invoke(
    invoke(
      construct(dateFn, <dynamic>[
        callFn(v20_period_window_civilClockEpoch, <dynamic>[
          invoke(dateFn, "parse", <dynamic>[get($natal, "utc")]),
          $birthTimeZone,
        ]),
      ]),
      "toISOString",
      <dynamic>[],
    ),
    "slice",
    <dynamic>[0, 10],
  );
  return <String, dynamic>{
    ...fields($geometry),
    "sourceDate": get($source, "sourceDate"),
    "matchesPublishedGeometry": both(
      get($geometry, "matchesPublishedGeometry"),
      () => ($birthDate == get($source, "birthDate")),
    ),
    "hasPublishedLuck": (truth(($luck == absent)) ? absent : ($luck == get($source, "luck"))),
  };
  return absent;
}

dynamic v37_bazi_source_context_baziSourceContext(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $timeKnown = arg(argv, 1);
  dynamic $flows = arg(argv, 2);
  dynamic $present = invoke(v37_bazi_source_context_natalLayers, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $layer = arg(argv, 0);
      return either(($layer != "hour"), () => $timeKnown);
    },
  ]);
  if ((((truth(
                invoke($present, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $layer = arg(argv, 0);
                    return (!truth(callFn(v37_bazi_source_context_validPillar, <dynamic>[get($natal, keyOf($layer))])));
                  },
                ]),
              ) ||
              !truth(get($flows, "length"))) ||
          truth(
            invoke($flows, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $flow = arg(argv, 0);
                return either(
                  (!truth(invoke(v37_bazi_source_context_flowLayers, "includes", <dynamic>[get($flow, "layer")]))),
                  () => (!truth(callFn(v37_bazi_source_context_validPillar, <dynamic>[get($flow, "pillar")]))),
                );
              },
            ]),
          )) ||
      truth(
        (get(
              construct(setFn, <dynamic>[
                invoke($flows, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $flow = arg(argv, 0);
                    return get($flow, "layer");
                  },
                ]),
              ]),
              "size",
            ) !=
            get($flows, "length")),
      ))) {
    throw construct(errorFn, <dynamic>["Invalid BaZi source context"]);
  }
  dynamic $payload = <String, dynamic>{
    "policyVersion": get(v37_bazi_source_context_baziSourceContextPolicy, "version"),
    "calendarPolicy": get(v37_bazi_source_context_baziSourceContextPolicy, "dayClock"),
    "timeKnown": $timeKnown,
    "dayMaster": get(get($natal, "day"), keyOf(0)),
    "natalYear": get($natal, "year"),
    "natalMonth": get($natal, "month"),
    "natalDay": get($natal, "day"),
    ...fields((truth($timeKnown) ? <String, dynamic>{"natalHour": get($natal, "hour")} : <String, dynamic>{})),
    "natalMonthStem": get(get($natal, "month"), keyOf(0)),
    "natalBranches": invoke($present, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $layer = arg(argv, 0);
        return get(get($natal, keyOf($layer)), keyOf(1));
      },
    ]),
  };
  dynamic $pillars = invoke($present, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $layer = arg(argv, 0);
      return <String, dynamic>{"id": plus("natal:", $layer), "pillar": get($natal, keyOf($layer))};
    },
  ]);
  dynamic $relations = <dynamic>[];
  dynamic $twists = <dynamic>[];
  for (final loop12 in valuesOf($flows)) {
    dynamic $flow = loop12;
    {
      dynamic $detail = callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
        get($flow, "pillar"),
        get(get($natal, "day"), keyOf(0)),
      ]);
      put($payload, keyOf(get($flow, "layer")), get($flow, "pillar"));
      put($payload, keyOf(plus(get($flow, "layer"), "Available")), true);
      put($payload, keyOf(plus(get($flow, "layer"), "Stem")), get($detail, "stem"));
      put($payload, keyOf(plus(get($flow, "layer"), "Branch")), get($detail, "branch"));
      put($payload, keyOf(plus(get($flow, "layer"), "TenGod")), get($detail, "tenGod"));
      put($payload, keyOf(plus(get($flow, "layer"), "Element")), get($detail, "stemElement"));
      put(
        $payload,
        keyOf(plus(get($flow, "layer"), "MainQiTenGod")),
        maybeGet(get(get($detail, "hiddenStems"), keyOf(0)), "tenGod"),
      );
      put(
        $payload,
        keyOf(plus(get($flow, "layer"), "StemMainQiSameElement")),
        (get($detail, "stemElement") == maybeGet(get(get($detail, "hiddenStems"), keyOf(0)), "element")),
      );
      dynamic $compared = callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
        <dynamic>[
          ...valuesOf($pillars),
          <String, dynamic>{"id": "flow", "pillar": get($flow, "pillar")},
        ],
      ]);
      for (final loop13 in valuesOf(
        invoke(get($compared, "pairs"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return invoke(get($pair, "members"), "includes", <dynamic>["flow"]);
          },
        ]),
      )) {
        dynamic $pair = loop13;
        {
          dynamic $target = invoke(get($pair, "members"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $member = arg(argv, 0);
              return ($member != "flow");
            },
          ]);
          invoke($relations, "push", <dynamic>[
            plus(plus(plus(plus(get($flow, "layer"), ":"), $target), ":"), get($pair, "kind")),
          ]);
        }
      }
      for (final loop14 in valuesOf($pillars)) {
        dynamic $pillar = loop14;
        {
          if (truth(
            callFn(v37_bazi_source_context_firstDegreeTwist, <dynamic>[get($pillar, "pillar"), get($flow, "pillar")]),
          )) {
            invoke($twists, "push", <dynamic>[plus(plus(get($flow, "layer"), ":"), get($pillar, "id"))]);
          }
        }
      }
    }
  }
  for (final loop15 in valuesOf(<dynamic>[
    <dynamic>["year", "month"],
    <dynamic>["year", "day"],
  ])) {
    final temp16 = valuesOf(loop15).toList();
    dynamic $first = arg(temp16, 0);
    dynamic $second = arg(temp16, 1);
    {
      if ((truth(get($payload, keyOf($first))) && truth(get($payload, keyOf($second))))) {
        put(
          $payload,
          keyOf(plus(plus($first, (truth(($second == "month")) ? "Month" : "Day")), "SameStemElement")),
          (get($payload, keyOf(plus($first, "Element"))) == get($payload, keyOf(plus($second, "Element")))),
        );
      }
    }
  }
  return <String, dynamic>{...fields($payload), "relations": $relations, "firstDegreeTwists": $twists};
  return absent;
}

dynamic v37_bazi_source_context_baziLuckTransitions(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $directions = arg(argv, 1);
  if (((!truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "start")])) ||
          !truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "end")]))) ||
      truth(relation(get($window, "start"), ">=", get($window, "end"))))) {
    throw construct(errorFn, <dynamic>["Invalid luck transition window"]);
  }
  dynamic $selected = invoke($directions, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $direction = arg(argv, 0);
      return get($direction, "confirmed");
    },
  ]);
  return invoke((truth((get($selected, "length") == 1)) ? $selected : $directions), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $direction = arg(argv, 0);
      return invoke(get($direction, "stages"), "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $next = arg(argv, 0);
          dynamic $index = arg(argv, 1);
          dynamic $previous = get(get($direction, "stages"), keyOf(($index - 1)));
          if ((((((((!truth(maybeGet($previous, "pillar")) || !truth(get($next, "pillar"))) ||
                                  !truth(
                                    callFn(v37_bazi_source_context_validPillar, <dynamic>[
                                      get(get($previous, "pillar"), "pillar"),
                                    ]),
                                  )) ||
                              !truth(
                                callFn(v37_bazi_source_context_validPillar, <dynamic>[
                                  get(get($next, "pillar"), "pillar"),
                                ]),
                              )) ||
                          truth((plus(get($previous, "index"), 1) != get($next, "index")))) ||
                      truth((get($previous, "end") != get($next, "start")))) ||
                  !(truth(relation(get($previous, "start"), "<", get($previous, "end"))) &&
                      truth(relation(get($next, "start"), "<", get($next, "end"))))) ||
              !(truth(relation(get($window, "start"), "<=", get($next, "start"))) &&
                  truth(relation(get($next, "start"), "<", get($window, "end")))))) {
            return <dynamic>[];
          }
          dynamic $fromPillar = get(get($previous, "pillar"), "pillar");
          dynamic $toPillar = get(get($next, "pillar"), "pillar");
          dynamic $step = (truth((get($direction, "direction") == "forward"))
              ? 1
              : (truth((get($direction, "direction") == "backward")) ? (-1) : 0));
          if (((!truth($step) ||
                  truth(
                    (get(
                          v37_bazi_source_context_stems,
                          keyOf(
                            remainder(
                              plus(
                                plus(
                                  invoke(v37_bazi_source_context_stems, "indexOf", <dynamic>[
                                    get($fromPillar, keyOf(0)),
                                  ]),
                                  $step,
                                ),
                                10,
                              ),
                              10,
                            ),
                          ),
                        ) !=
                        get($toPillar, keyOf(0))),
                  )) ||
              truth(
                (get(
                      v37_bazi_source_context_branches,
                      keyOf(
                        remainder(
                          plus(
                            plus(
                              invoke(v37_bazi_source_context_branches, "indexOf", <dynamic>[
                                get($fromPillar, keyOf(1)),
                              ]),
                              $step,
                            ),
                            12,
                          ),
                          12,
                        ),
                      ),
                    ) !=
                    get($toPillar, keyOf(1))),
              ))) {
            return <dynamic>[];
          }
          dynamic $forwardCorner = invoke(
            <dynamic>["丑寅", "辰巳", "未申", "戌亥"],
            "includes",
            <dynamic>[plus(get($fromPillar, keyOf(1)), get($toPillar, keyOf(1)))],
          );
          dynamic $reverseCorner = invoke(
            <dynamic>["寅丑", "巳辰", "申未", "亥戌"],
            "includes",
            <dynamic>[plus(get($fromPillar, keyOf(1)), get($toPillar, keyOf(1)))],
          );
          dynamic $fromSeason = get(
            invoke(v37_bazi_source_context_directionsByBranch, "find", <dynamic>[
              (dynamic self, List argv) {
                final temp17 = valuesOf(arg(argv, 0)).toList();
                dynamic $group = arg(temp17, 0);
                return invoke($group, "includes", <dynamic>[get($fromPillar, keyOf(1))]);
              },
            ]),
            keyOf(1),
          );
          dynamic $toSeason = get(
            invoke(v37_bazi_source_context_directionsByBranch, "find", <dynamic>[
              (dynamic self, List argv) {
                final temp18 = valuesOf(arg(argv, 0)).toList();
                dynamic $group = arg(temp18, 0);
                return invoke($group, "includes", <dynamic>[get($toPillar, keyOf(1))]);
              },
            ]),
            keyOf(1),
          );
          return <dynamic>[
            <String, dynamic>{
              "at": get($next, "start"),
              "fromPillar": $fromPillar,
              "toPillar": $toPillar,
              "forwardCorner": $forwardCorner,
              "reverseCorner": $reverseCorner,
              "fromSeason": $fromSeason,
              "toSeason": $toSeason,
              "sameSeason": ($fromSeason == $toSeason),
              "transitionProfile": get(v37_bazi_source_context_baziSourceContextPolicy, "transitionPolicy"),
              "stemWrap": both((get($fromPillar, keyOf(0)) == "癸"), () => (get($toPillar, keyOf(0)) == "甲")),
              "confirmed": both((get($selected, "length") == 1), () => get($direction, "confirmed")),
              "direction": get($direction, "direction"),
              "policyVersion": get(v37_bazi_source_context_baziSourceContextPolicy, "version"),
            },
          ];
          return absent;
        },
      ]);
    },
  ]);
  return absent;
}
