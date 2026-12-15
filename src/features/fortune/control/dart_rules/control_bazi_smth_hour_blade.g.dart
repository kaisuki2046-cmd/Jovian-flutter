// GENERATED from src/features/fortune/control/bazi-smth-hour-blade.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v95_bazi_smth_hour_blade_layers = <dynamic>["year", "month", "day", "hour"];
dynamic v95_bazi_smth_hour_blade_monthBranches = "寅卯辰巳午未申酉戌亥子丑";
dynamic v95_bazi_smth_hour_blade_smthHourBladePolicy = <String, dynamic>{
  "profile": "smth-volume-five-hour-blade-v1",
  "publishedHour": "乙卯",
  "blade": "jia-day-lu-next-branch-and-known-hour-branch",
  "virtues": "birth-month-stem-lists-with-separate-directional-readings",
};
dynamic v95_bazi_smth_hour_blade_smthHourBlade(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $year = arg(argv, 1);
  dynamic $luck = arg(argv, 2);
  final temp1 = v95_bazi_smth_hour_blade_smthHourBladePolicy;
  dynamic $profile = get(temp1, "profile");
  dynamic $publishedHour = get(temp1, "publishedHour");
  dynamic $dayMaster = get(get($natal, "day"), keyOf(0));
  dynamic $yearBranch = get($year, keyOf(1));
  dynamic $stage = (truth((get($luck, "status") == "confirmed"))
      ? <String, dynamic>{"id": "decadal", "pillar": get($luck, "pillar")}
      : absent);
  dynamic $luckBranch = maybeGet(maybeGet($stage, "pillar"), keyOf(1));
  dynamic $namedYearContact = either(
    ($year == "己酉"),
    () => invoke(<dynamic>["亥", "未", "戌"], "includes", <dynamic>[$yearBranch]),
  );
  dynamic $yearRepeatsBlade = either(($year == "乙卯"), () => ($year == "丁卯"));
  if (((truth(($dayMaster != "甲")) ||
          ((!truth($namedYearContact) && !truth($yearRepeatsBlade)) &&
              (!truth($luckBranch) ||
                  !truth(invoke(<dynamic>["酉", "亥", "未", "戌"], "includes", <dynamic>[$luckBranch]))))) ||
      truth(
        (get(get($natal, "hour"), keyOf(1)) !=
            get(callFn(v33_bazi_calculation_smthLuNextBranch, <dynamic>[$dayMaster]), "bladeBranch")),
      ))) {
    return <String, dynamic>{
      "profile": $profile,
      "yearClashesHourBlade": false,
      "yearHourBladeCombinationCandidate": false,
      "verifiedSingleLayerContact": "none",
      "verifiedSamePillarBladeRepetition": false,
    };
  }
  dynamic $native = invoke(v95_bazi_smth_hour_blade_layers, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $layer = arg(argv, 0);
      return <String, dynamic>{"id": plus("natal:", $layer), "pillar": get($natal, keyOf($layer))};
    },
  ]);
  dynamic $activeYear = <String, dynamic>{"id": "flow:year", "pillar": $year};
  dynamic $blade = invoke($native, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "id") == "natal:hour");
    },
  ]);
  dynamic $hourContacts = (dynamic self, List argv) {
    dynamic $pairs = arg(argv, 0);
    return invoke($pairs, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          invoke(<dynamic>["六合", "六冲"], "includes", <dynamic>[get($row, "kind")]),
          () => invoke(get($row, "members"), "includes", <dynamic>[get($blade, "id")]),
        );
      },
    ]);
  };
  dynamic $natalRelationships = callFn(v33_bazi_calculation_baziInteractions, <dynamic>[$native]);
  dynamic $natalContacts = callFn($hourContacts, <dynamic>[get($natalRelationships, "pairs")]);
  dynamic $natalWoodGroup = maybeGet(
    invoke(get($natalRelationships, "groups"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          (get($row, "values") == "亥卯未"),
          () => invoke(get(get($row, "byBranch"), keyOf(1)), "includes", <dynamic>[get($blade, "id")]),
        );
      },
    ]),
    "byBranch",
  );
  dynamic $yearContacts = callFn($hourContacts, <dynamic>[
    get(
      callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
        <dynamic>[$blade, $activeYear],
      ]),
      "pairs",
    ),
  ]);
  dynamic $yearClashesHourBlade = both(
    ($year == "己酉"),
    () => invoke($yearContacts, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "kind") == "六冲");
      },
    ]),
  );
  dynamic $yearSixCombination = invoke($yearContacts, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "kind") == "六合");
    },
  ]);
  dynamic $yearHalfWoodContact = ((truth(($yearBranch == "亥")) || truth(($yearBranch == "未")))
      ? <String, dynamic>{
          "members": <dynamic>[get($blade, "id"), "flow:year"],
          "kind": "半合",
          "values": (truth(($yearBranch == "亥")) ? "亥卯" : "卯未"),
        }
      : absent);
  dynamic $yearWoodGroup = (truth($yearHalfWoodContact)
      ? maybeGet(
          invoke(
            get(
              callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
                (truth($stage)
                    ? <dynamic>[...valuesOf($native), $activeYear, $stage]
                    : <dynamic>[...valuesOf($native), $activeYear]),
              ]),
              "groups",
            ),
            "find",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  both(
                    (get($row, "values") == "亥卯未"),
                    () => invoke(get(get($row, "byBranch"), keyOf(1)), "includes", <dynamic>[get($blade, "id")]),
                  ),
                  () => invoke(get($row, "byBranch"), "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $columns = arg(argv, 0);
                      return invoke($columns, "includes", <dynamic>["flow:year"]);
                    },
                  ]),
                );
              },
            ],
          ),
          "byBranch",
        )
      : absent);
  dynamic $yearHourBladeCombinationCandidate = callFn(booleanFn, <dynamic>[
    either($yearSixCombination, () => $yearHalfWoodContact),
  ]);
  dynamic $withLuck = (truth($stage)
      ? callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
          <dynamic>[...valuesOf($native), $stage],
        ])
      : absent);
  dynamic $luckContacts = both(
    $withLuck,
    () => invoke(callFn($hourContacts, <dynamic>[get($withLuck, "pairs")]), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return invoke(get($row, "members"), "includes", <dynamic>["decadal"]);
      },
    ]),
  );
  dynamic $luckHalfWoodContact = ((truth(($luckBranch == "亥")) || truth(($luckBranch == "未")))
      ? <String, dynamic>{
          "members": <dynamic>[get($blade, "id"), "decadal"],
          "kind": "半合",
          "values": (truth(($luckBranch == "亥")) ? "亥卯" : "卯未"),
        }
      : absent);
  dynamic $luckWoodGroup = maybeGet(
    maybeInvoke(maybeGet($withLuck, "groups"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          both(
            (get($row, "values") == "亥卯未"),
            () => invoke(get(get($row, "byBranch"), keyOf(1)), "includes", <dynamic>[get($blade, "id")]),
          ),
          () => either(
            invoke(get(get($row, "byBranch"), keyOf(0)), "includes", <dynamic>["decadal"]),
            () => invoke(get(get($row, "byBranch"), keyOf(2)), "includes", <dynamic>["decadal"]),
          ),
        );
      },
    ]),
    "byBranch",
  );
  dynamic $repeated = (truth($luckContacts)
      ? either(relation(get($luckContacts, "length"), ">", 0), () => callFn(booleanFn, <dynamic>[$luckHalfWoodContact]))
      : (truth((get($luck, "status") == "before_luck")) ? false : absent));
  dynamic $jiaShenException = both((get($natal, "day") == "甲申"), () => (get($natal, "hour") == "丁卯"));
  dynamic $verifiedSamePillarBladeRepetition = (truth((get($luck, "status") == "unavailable"))
      ? absent
      : both(
          both(both((get($natal, "hour") == "丁卯"), () => (!truth($jiaShenException))), () => $yearRepeatsBlade),
          () => (maybeGet($stage, "pillar") == $year),
        ));
  dynamic $fullLuckContact = callFn(booleanFn, <dynamic>[
    either(maybeGet($luckContacts, "length"), () => $luckWoodGroup),
  ]);
  dynamic $verifiedJiYouAndLuckContact = (truth((get($luck, "status") == "unavailable"))
      ? absent
      : both(
          both(both((get($natal, "hour") == "丁卯"), () => (!truth($jiaShenException))), () => $yearClashesHourBlade),
          () => $fullLuckContact,
        ));
  dynamic $yearWoodCompanion = (truth(($yearBranch == "亥"))
      ? maybeGet($yearWoodGroup, keyOf(2))
      : maybeGet($yearWoodGroup, keyOf(0)));
  dynamic $annualCombination = (truth($yearSixCombination)
      ? "six-combination"
      : (truth(
              maybeInvoke($yearWoodCompanion, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $column = arg(argv, 0);
                  return invoke($column, "startsWith", <dynamic>["natal:"]);
                },
              ]),
            )
            ? "wood-group"
            : absent));
  dynamic $verifiedAnnualCombineAndLuckContact =
      (((truth((get($natal, "hour") == "丁卯")) && !truth($jiaShenException)) && truth($fullLuckContact))
      ? $annualCombination
      : absent);
  dynamic $verifiedSingleLayerContact = "none";
  if ((((truth($stage) && truth((get($natal, "hour") == "丁卯"))) && !truth($jiaShenException)) &&
      (truth(get($natalContacts, "length")) || truth($natalWoodGroup)))) {
    if ((((truth($yearClashesHourBlade) || truth($yearSixCombination)) || truth($yearWoodGroup)) &&
        truth(($repeated == false)))) {
      ($verifiedSingleLayerContact = "annual");
    } else {
      if (((truth(($yearBranch != "酉")) && !truth($namedYearContact)) && truth($fullLuckContact))) {
        ($verifiedSingleLayerContact = "luck");
      }
    }
  }
  if (((!truth($namedYearContact) && !truth($yearRepeatsBlade)) && truth(($verifiedSingleLayerContact != "luck")))) {
    return <String, dynamic>{
      "profile": $profile,
      "yearClashesHourBlade": $yearClashesHourBlade,
      "yearHourBladeCombinationCandidate": $yearHourBladeCombinationCandidate,
      "verifiedSingleLayerContact": $verifiedSingleLayerContact,
      "verifiedSamePillarBladeRepetition": false,
    };
  }
  dynamic $monthBranch = get(get($natal, "month"), keyOf(1));
  dynamic $by = (dynamic self, List argv) {
    dynamic $index = arg(argv, 0);
    dynamic $value = arg(argv, 1);
    return invoke(
      invoke($native, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get(get($row, "pillar"), keyOf($index)) == $value);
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
  final temp2 = callFn(v33_bazi_calculation_smthHeavenVirtue, <dynamic>[$monthBranch]);
  dynamic $heavenTrigram = get(temp2, "trigram");
  dynamic $readings = get(temp2, "readings");
  dynamic $heavenVirtue = invoke($readings, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return <String, dynamic>{
        ...fields($row),
        "positions": callFn($by, <dynamic>[(truth((get($row, "basis") == "stem")) ? 0 : 1), get($row, "value")]),
      };
    },
  ]);
  dynamic $moonVirtueRule = callFn(v33_bazi_calculation_smthMoonVirtueRule, <dynamic>[$monthBranch]);
  dynamic $moonVirtue = get($moonVirtueRule, "stem");
  dynamic $pardonDay = get(
    <dynamic>["戊寅", "甲午", "戊申", "甲子"],
    keyOf(
      invoke(mathClass, "floor", <dynamic>[
        (invoke(v95_bazi_smth_hour_blade_monthBranches, "indexOf", <dynamic>[$monthBranch]) / 3),
      ]),
    ),
  );
  dynamic $dayRootPositions = get(
    invoke(
      get(callFn(v93_bazi_conditions_baziNatalConditions, <dynamic>[$natal, true]), "stemConditions"),
      "find",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "stem") == $dayMaster);
        },
      ],
    ),
    "rootPositions",
  );
  dynamic $details = invoke($native, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return <String, dynamic>{
        ...fields(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($row, "pillar"), $dayMaster])),
        "position": get($row, "id"),
      };
    },
  ]);
  final temp3 = valuesOf($details).toList();
  dynamic $month = arg(temp3, 1);
  dynamic $day = arg(temp3, 2);
  dynamic $hour = arg(temp3, 3);
  dynamic $directHeavenRule = callFn(v33_bazi_calculation_smthHeavenVirtueStemRule, <dynamic>[$monthBranch]);
  dynamic $dayVirtueWitness =
      (((truth((maybeGet($directHeavenRule, "stem") == get($day, "stem"))) &&
              truth(($moonVirtue == get($day, "stem")))) &&
          truth((get($directHeavenRule, "taboo") == get($moonVirtueRule, "taboo"))))
      ? <String, dynamic>{
          "monthBranch": $monthBranch,
          "dayPillar": get($day, "pillar"),
          "hourPillar": get($hour, "pillar"),
          "stem": get($day, "stem"),
          "tabooStem": get($directHeavenRule, "taboo"),
          "tabooPillars": invoke(
            <dynamic>[
              ...valuesOf($native),
              $activeYear,
              ...valuesOf((truth($stage) ? <dynamic>[$stage] : <dynamic>[])),
            ],
            "filter",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get(get($row, "pillar"), keyOf(0)) == get($directHeavenRule, "taboo"));
              },
            ],
          ),
          "hourObstructions": <dynamic>[
            ...valuesOf(
              invoke(
                invoke(get($natalRelationships, "pairs"), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return both(
                      both(
                        invoke(get($row, "members"), "includes", <dynamic>[get($day, "position")]),
                        () => invoke(get($row, "members"), "includes", <dynamic>[get($hour, "position")]),
                      ),
                      () => invoke(<dynamic>["天干四冲", "六冲", "相刑", "六破"], "includes", <dynamic>[get($row, "kind")]),
                    );
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return get($row, "kind");
                  },
                ],
              ),
            ),
            ...valuesOf(
              invoke(
                invoke(get($natalRelationships, "elemental"), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return both(
                      both(
                        (get($row, "from") == get($day, "position")),
                        () => (get($row, "to") == get($hour, "position")),
                      ),
                      () => invoke(get($row, "kind"), "includes", <dynamic>["克"]),
                    );
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return get($row, "kind");
                  },
                ],
              ),
            ),
          ],
        }
      : absent);
  dynamic $verifiedUnopposedDayVirtuesWithHourBlade = (truth((get($luck, "status") == "unavailable"))
      ? absent
      : callFn(booleanFn, <dynamic>[
          both(
            both(
              both($dayVirtueWitness, () => (!truth(get(get($dayVirtueWitness, "tabooPillars"), "length")))),
              () => (!truth(get(get($dayVirtueWitness, "hourObstructions"), "length"))),
            ),
            () => either(
              either($verifiedJiYouAndLuckContact, () => $verifiedAnnualCombineAndLuckContact),
              () => $verifiedSamePillarBladeRepetition,
            ),
          ),
        ]));
  dynamic $seals = <dynamic>["正印", "偏印"];
  dynamic $dayQiScreen = <String, dynamic>{
    "dayPhase": get($day, "phase"),
    "listedDepletedPhase": invoke(
      <dynamic>["死", "绝", "衰", "病", "沐浴"],
      "includes",
      <dynamic>[fallback(get($day, "phase"), () => "")],
    ),
    "monthPillar": get($month, "pillar"),
    "monthPhase": get($month, "phase"),
    "monthMainQi": get(get($month, "hiddenStems"), keyOf(0)),
    "monthHiddenSupport": invoke(get($month, "hiddenStems"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return either(
          (get($row, "element") == get($day, "stemElement")),
          () => invoke($seals, "includes", <dynamic>[fallback(get($row, "tenGod"), () => "")]),
        );
      },
    ]),
    "exposedSeals": invoke(
      invoke($details, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return invoke($seals, "includes", <dynamic>[fallback(get($row, "tenGod"), () => "")]);
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          final temp4 = arg(argv, 0);
          dynamic $position = get(temp4, "position");
          dynamic $pillar = get(temp4, "pillar");
          dynamic $stem = get(temp4, "stem");
          dynamic $tenGod = get(temp4, "tenGod");
          return <String, dynamic>{"position": $position, "pillar": $pillar, "stem": $stem, "tenGod": $tenGod};
        },
      ],
    ),
    "hiddenSeals": invoke($details, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        final temp5 = arg(argv, 0);
        dynamic $position = get(temp5, "position");
        dynamic $pillar = get(temp5, "pillar");
        dynamic $hiddenStems = get(temp5, "hiddenStems");
        return invoke(
          invoke($hiddenStems, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return invoke($seals, "includes", <dynamic>[fallback(get($row, "tenGod"), () => "")]);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return <String, dynamic>{"position": $position, "pillar": $pillar, ...fields($row)};
            },
          ],
        );
      },
    ]),
  };
  dynamic $verifiedBladeContact = either(
    either(
      either(
        ($verifiedJiYouAndLuckContact == true),
        () => callFn(booleanFn, <dynamic>[$verifiedAnnualCombineAndLuckContact]),
      ),
      () => ($verifiedSamePillarBladeRepetition == true),
    ),
    () => ($verifiedSingleLayerContact != "none"),
  );
  dynamic $hourPeer = get(get($hour, "hiddenStems"), keyOf(0));
  dynamic $depletedDayBladeWithWealth =
      (((((((((truth($stage) && truth($verifiedBladeContact)) && truth(get($dayQiScreen, "listedDepletedPhase"))) &&
                              truth((get($month, "stemElement") != get($day, "stemElement")))) &&
                          !truth(get(get($dayQiScreen, "monthHiddenSupport"), "length"))) &&
                      !truth(get(get($dayQiScreen, "exposedSeals"), "length"))) &&
                  !truth(get(get($dayQiScreen, "hiddenSeals"), "length"))) &&
              !truth(
                invoke(
                  <dynamic>[
                    ...valuesOf(callFn(v33_bazi_calculation_baziColumnRoles, <dynamic>["annual", $year, $dayMaster])),
                    ...valuesOf(
                      callFn(v33_bazi_calculation_baziColumnRoles, <dynamic>[
                        "decadal",
                        get($stage, "pillar"),
                        $dayMaster,
                      ]),
                    ),
                  ],
                  "some",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return invoke($seals, "includes", <dynamic>[fallback(get($row, "god"), () => "")]);
                    },
                  ],
                ),
              )) &&
          truth((maybeGet($hourPeer, "stem") == "乙")))
      ? invoke(
          invoke(v95_bazi_smth_hour_blade_layers, "flatMap", <dynamic>[
            (dynamic self, List argv) {
              dynamic $column = arg(argv, 0);
              return callFn(v33_bazi_calculation_baziColumnRoles, <dynamic>[
                $column,
                get($natal, keyOf($column)),
                $dayMaster,
              ]);
            },
          ]),
          "filter",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                both(
                  (get($row, "placement") != "other_hidden"),
                  () => invoke(<dynamic>["正财", "偏财"], "includes", <dynamic>[fallback(get($row, "god"), () => "")]),
                ),
                () =>
                    callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($hourPeer, "stem"), get($row, "stem")]),
              );
            },
          ],
        )
      : <dynamic>[]);
  dynamic $exceptionStemPair = (truth($jiaShenException)
      ? <String, dynamic>{
          "day": <String, dynamic>{
            "position": get($day, "position"),
            "pillar": get($day, "pillar"),
            ...fields(
              invoke(get($day, "hiddenStems"), "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "stem") == "庚");
                },
              ]),
            ),
          },
          "hour": <String, dynamic>{
            "position": get($hour, "position"),
            "pillar": get($hour, "pillar"),
            ...fields(
              invoke(get($hour, "hiddenStems"), "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "stem") == "乙");
                },
              ]),
            ),
          },
          "hourOutput": <String, dynamic>{
            "position": get($hour, "position"),
            "pillar": get($hour, "pillar"),
            "stem": get($hour, "stem"),
            "tenGod": get($hour, "tenGod"),
          },
        }
      : absent);
  return <String, dynamic>{
    "profile": $profile,
    "publishedHour": $publishedHour,
    "dayMaster": $dayMaster,
    "natalDay": get($natal, "day"),
    "actualHour": get($blade, "pillar"),
    "year": $year,
    "monthBranch": $monthBranch,
    "yearClashesHourBlade": $yearClashesHourBlade,
    "yearHourBladeCombinationCandidate": $yearHourBladeCombinationCandidate,
    "yearSixCombination": $yearSixCombination,
    "yearHalfWoodContact": $yearHalfWoodContact,
    "yearWoodGroup": $yearWoodGroup,
    "yearRepeatsBlade": $yearRepeatsBlade,
    "verifiedSamePillarBladeRepetition": $verifiedSamePillarBladeRepetition,
    "jiaShenException": $jiaShenException,
    "exceptionStemPair": $exceptionStemPair,
    "dayQiScreen": $dayQiScreen,
    "exceptionWealthPositions": (truth($jiaShenException)
        ? invoke(
            invoke($native, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return invoke("戊己", "includes", <dynamic>[get(get($row, "pillar"), keyOf(0))]);
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "id");
              },
            ],
          )
        : absent),
    "natalContacts": $natalContacts,
    "natalWoodGroup": $natalWoodGroup,
    "luckStatus": get($luck, "status"),
    "luckPillar": maybeGet($stage, "pillar"),
    "luckContacts": $luckContacts,
    "luckHalfWoodContact": $luckHalfWoodContact,
    "luckWoodGroup": $luckWoodGroup,
    "repeated": $repeated,
    "verifiedJiYouAndLuckContact": $verifiedJiYouAndLuckContact,
    "verifiedAnnualCombineAndLuckContact": $verifiedAnnualCombineAndLuckContact,
    "verifiedSingleLayerContact": $verifiedSingleLayerContact,
    "dayRootPositions": $dayRootPositions,
    "heavenTrigram": $heavenTrigram,
    "heavenVirtue": $heavenVirtue,
    "moonVirtue": $moonVirtue,
    "moonVirtuePositions": callFn($by, <dynamic>[0, $moonVirtue]),
    "dayVirtueWitness": $dayVirtueWitness,
    "verifiedUnopposedDayVirtuesWithHourBlade": $verifiedUnopposedDayVirtuesWithHourBlade,
    "depletedDayBladeWealthTargets": $depletedDayBladeWithWealth,
    "verifiedDepletedDayBladeWithWealth": (truth($stage)
        ? relation(get($depletedDayBladeWithWealth, "length"), ">", 0)
        : absent),
    "pardonDay": $pardonDay,
    "pardonDayObserved": (get($natal, "day") == $pardonDay),
  };
  return absent;
}
