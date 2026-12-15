// GENERATED from src/features/fortune/control/ziwei-year-encounters.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v57_ziwei_year_encounters_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v57_ziwei_year_encounters_all = (dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  return (truth(invoke($values, "includes", <dynamic>[false]))
      ? false
      : (truth(invoke($values, "includes", <dynamic>[absent])) ? absent : true));
};
dynamic v57_ziwei_year_encounters_any = (dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  return (truth(invoke($values, "includes", <dynamic>[true]))
      ? true
      : (truth(invoke($values, "includes", <dynamic>[absent])) ? absent : false));
};
dynamic v57_ziwei_year_encounters_invert = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return (truth(($value == absent)) ? absent : (!truth($value)));
};
dynamic v57_ziwei_year_encounters_sameSeat = (dynamic self, List argv) {
  dynamic $a = arg(argv, 0);
  dynamic $b = arg(argv, 1);
  return ((truth(($a == absent)) || truth(($b == absent))) ? absent : ($a == $b));
};
dynamic v57_ziwei_year_encounters_contact = (dynamic self, List argv) {
  dynamic $a = arg(argv, 0);
  dynamic $b = arg(argv, 1);
  return ((truth($a) && truth($b)) ? callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[$a, $b]) : absent);
};
dynamic v57_ziwei_year_encounters_isAspect = (dynamic self, List argv) {
  dynamic $relation = arg(argv, 0);
  return (truth(($relation == absent)) ? absent : invoke(<dynamic>["冲", "三合"], "includes", <dynamic>[$relation]));
};
dynamic v57_ziwei_year_encounters_isOpposed = (dynamic self, List argv) {
  dynamic $relation = arg(argv, 0);
  return (truth(($relation == absent)) ? absent : ($relation == "冲"));
};
dynamic v57_ziwei_year_encounters_seenHere = (dynamic self, List argv) {
  dynamic $rows = arg(argv, 0);
  dynamic $branch = arg(argv, 1);
  return callFn(v57_ziwei_year_encounters_any, <dynamic>[
    invoke($rows, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (((truth(($branch != absent)) && truth((get($row, "expectedBranch") != absent))) &&
                truth((get($row, "expectedBranch") != $branch)))
            ? false
            : callFn(v57_ziwei_year_encounters_sameSeat, <dynamic>[get($row, "branch"), $branch]));
      },
    ]),
  ]);
};
dynamic v57_ziwei_year_encounters_atPalace = (dynamic self, List argv) {
  dynamic $rows = arg(argv, 0);
  dynamic $branch = arg(argv, 1);
  return (truth($branch)
      ? invoke(
          invoke($rows, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "branch") == $branch);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              final temp1 = arg(argv, 0);
              dynamic $star = get(temp1, "star");
              dynamic $branch = get(temp1, "branch");
              return <String, dynamic>{"star": $star, "branch": $branch};
            },
          ],
        )
      : <dynamic>[]);
};
dynamic v57_ziwei_year_encounters_quanshuYearEncountersPolicy = <String, dynamic>{
  "profile": "quanshu-cry-void-doujun-year-encounters-v1",
  "cryVoid": "verified-birth-cry-void-at-real-limits-and-explicit-seat-or-lu-branches",
  "cryVoidAspects":
      "one-verified-native-star-guards-a-limit-and-the-other-opposes-or-trines-that-or-the-distinct-partner-limit",
  "cryVoidLuAspects":
      "a-verified-native-star-guards-a-limit-and-each-lu-layer-is-tested-separately-for-opposition-or-trine",
  "cryingMourning": "source-natal-cry-and-yearly-four-flying-mourning-conjoin-at-the-native-cry-seat",
  "cryingMourningLimit": "one-star-guards-the-actual-limit-and-the-other-opposes-or-trines-that-seat",
  "cryingMourningSplit": "verified-native-cry-and-yearly-mourning-guard-distinct-active-limits-in-one-lunar-year-slice",
  "cryingMourningNanyang": "quanshu-nanyangtang-cry-mourning-cases-v1",
  "cryingMourningQuanji": "quanji-taixuan-tianzhang-life-and-six-harmony-cry-v1",
  "doujun": "three-layer-local-named-support-with-no-known-local-sha-and-first-month-sha",
  "doujunAnnualYangTuo": "separate-verified-annual-yang-tuo-at-opening-and-at-the-actual-month-palace",
  "doujunNamedStarLayer": "quanshu-doujun-verified-natal-named-layers-v1",
  "time": "confirm-first-month-at-lunar-midnight-and-all-three-opening-seats-before-carrying-into-a-clipped-window",
  "monthReview": "quanshu-doujun-year-month-review-v1",
};
dynamic v57_ziwei_year_encounters_quanjiLifeCryMourning(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $birthYearBranch = arg(argv, 1);
  dynamic $mourningBranch = arg(argv, 2);
  dynamic $birth = get(get($natal, "rawDates"), "lunarDate");
  if ((truth(get($birth, "isLeap")) ||
      truth((callFn(v29_ziwei_birth_major_anchor_verifiedLunarBirthDay, <dynamic>[$natal]) == absent)))) {
    return absent;
  }
  dynamic $branchAt = (dynamic self, List argv) {
    dynamic $index = arg(argv, 0);
    return get(v57_ziwei_year_encounters_branches, keyOf(remainder(plus(remainder($index, 12), 12), 12)));
  };
  dynamic $tianzhangIndex = (1 - get($birth, "lunarMonth"));
  dynamic $birthHourIndex = invoke(v57_ziwei_year_encounters_branches, "indexOf", <dynamic>[
    get(get(get(get($natal, "rawDates"), "chineseDate"), "hourly"), keyOf(1)),
  ]);
  dynamic $lifeBranch = callFn($branchAt, <dynamic>[
    (plus($tianzhangIndex, invoke(v57_ziwei_year_encounters_branches, "indexOf", <dynamic>["卯"])) - $birthHourIndex),
  ]);
  dynamic $cryBranch = callFn($branchAt, <dynamic>[
    (1 - invoke(v57_ziwei_year_encounters_branches, "indexOf", <dynamic>[$birthYearBranch])),
  ]);
  return <String, dynamic>{
    "tianzhangBranch": callFn($branchAt, <dynamic>[$tianzhangIndex]),
    "lifeBranch": $lifeBranch,
    "cryBranch": $cryBranch,
    "mourningBranch": $mourningBranch,
    "cryRelation": callFn(v57_ziwei_year_encounters_contact, <dynamic>[$lifeBranch, $cryBranch]),
    "mourningRelation": callFn(v57_ziwei_year_encounters_contact, <dynamic>[$lifeBranch, $mourningBranch]),
  };
  return absent;
}

dynamic v57_ziwei_year_encounters_quanshuYearEncounters(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $limits = arg(argv, 1);
  dynamic $window = arg(argv, 2);
  dynamic $months = arg(argv, 3);
  dynamic $readYearOpening = arg(argv, 4);
  dynamic $birthTimeKnown = defaultValue(arg(argv, 5), () => false);
  if (!truth(get($limits, "ready"))) {
    return <String, dynamic>{"ready": false};
  }
  final temp2 = $limits;
  dynamic $lunarYear = get(temp2, "lunarYear");
  dynamic $annualBranch = get(temp2, "annualBranch");
  dynamic $decadalBranch = get(temp2, "decadalBranch");
  dynamic $minorBranch = get(temp2, "minorBranch");
  dynamic $birthStem = get(temp2, "birthStem");
  dynamic $natalLucunBranch = get(temp2, "natalLucunBranch");
  dynamic $verifiedMajorBranches = get(temp2, "verifiedMajorBranches");
  dynamic $relief = get(temp2, "relief");
  dynamic $adverse = get(temp2, "adverse");
  dynamic $verifiedDecadal = (truth((maybeGet(get($limits, "sourceDecadal"), "verified") == true))
      ? get(get($limits, "sourceDecadal"), "branch")
      : absent);
  dynamic $verifiedMinor = (truth((maybeGet(get($limits, "sourceMinor"), "verified") == true))
      ? get(get($limits, "sourceMinor"), "branch")
      : absent);
  dynamic $annualStem = get("甲乙丙丁戊己庚辛壬癸", keyOf(remainder(plus($lunarYear, 6), 10)));
  dynamic $verifiedNatalLucun = maybeGet(
    invoke(get($limits, "verifiedBellNatalAid"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "star") == "禄存");
      },
    ]),
    "branch",
  );
  dynamic $luStar = (dynamic self, List argv) {
    dynamic $stem = arg(argv, 0);
    return get(
      invoke(callFn(v30_ziwei_quanshu_quanshuTransformations, <dynamic>[$stem]), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "kind") == "禄");
        },
      ]),
      "star",
    );
  };
  dynamic $natalLuStar = callFn($luStar, <dynamic>[$birthStem]);
  dynamic $annualLuStar = callFn($luStar, <dynamic>[$annualStem]);
  dynamic $annualLuYangTuo = callFn(v30_ziwei_quanshu_quanshuLuYangTuo, <dynamic>[$annualStem]);
  dynamic $lu = <dynamic>[
    <String, dynamic>{"label": "本命禄存", "star": "禄存", "branch": $verifiedNatalLucun},
    <String, dynamic>{"label": "流年禄存", "star": "禄存", "branch": get($annualLuYangTuo, "lucunBranch")},
    <String, dynamic>{
      "label": "生年干化禄",
      "star": $natalLuStar,
      "branch": get(get($limits, "birthAnchoredMajorBranches"), keyOf($natalLuStar)),
    },
    <String, dynamic>{
      "label": "流年干化禄候选",
      "star": $annualLuStar,
      "branch": get(get($limits, "birthAnchoredMajorBranches"), keyOf($annualLuStar)),
    },
  ];
  dynamic $scopeContacts = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    return <String, dynamic>{
      "annual": callFn(v57_ziwei_year_encounters_contact, <dynamic>[$branch, $annualBranch]),
      "decadal": callFn(v57_ziwei_year_encounters_contact, <dynamic>[$branch, $verifiedDecadal]),
      "minor": callFn(v57_ziwei_year_encounters_contact, <dynamic>[$branch, $verifiedMinor]),
    };
  };
  dynamic $annualFourFlying = get(callFn(v34_ziwei_kongjie_quanshuFourFlying, <dynamic>[$lunarYear]), "placements");
  dynamic $mourningBranch = maybeGet(
    invoke($annualFourFlying, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "name") == "丧门");
      },
    ]),
    "branch",
  );
  dynamic $birthYearBranch = get(get(get(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1));
  dynamic $cries = invoke(
    callFn(v45_ziwei_source_year_quanshuVerifiedKuXu, <dynamic>[$natal, $birthYearBranch]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        dynamic $branch = (truth(get($row, "verified")) ? get($row, "branch") : absent);
        dynamic $guarded = callFn(v57_ziwei_year_encounters_any, <dynamic>[
          <dynamic>[
            callFn(v57_ziwei_year_encounters_sameSeat, <dynamic>[$branch, $verifiedDecadal]),
            callFn(v57_ziwei_year_encounters_sameSeat, <dynamic>[$branch, $verifiedMinor]),
          ],
        ]);
        dynamic $luContacts = invoke($lu, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $entry = arg(argv, 0);
            return <String, dynamic>{
              ...fields($entry),
              "relation": callFn(v57_ziwei_year_encounters_contact, <dynamic>[$branch, get($entry, "branch")]),
              "atSeat": callFn(v57_ziwei_year_encounters_sameSeat, <dynamic>[$branch, get($entry, "branch")]),
            };
          },
        ]);
        return <String, dynamic>{
          "star": get($row, "star"),
          "branch": $branch,
          ...fields(callFn($scopeContacts, <dynamic>[$branch])),
          "guarded": $guarded,
          "luContacts": $luContacts,
          "exception": callFn(v57_ziwei_year_encounters_all, <dynamic>[
            <dynamic>[
              $guarded,
              (truth(($branch == absent)) ? absent : invoke("丑卯申", "includes", <dynamic>[$branch])),
            ],
          ]),
          "guardedLu": callFn(v57_ziwei_year_encounters_all, <dynamic>[
            <dynamic>[
              $guarded,
              callFn(v57_ziwei_year_encounters_any, <dynamic>[
                invoke($luContacts, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $entry = arg(argv, 0);
                    return get($entry, "atSeat");
                  },
                ]),
              ]),
            ],
          ]),
          "guardedLuAspect": callFn(v57_ziwei_year_encounters_all, <dynamic>[
            <dynamic>[
              $guarded,
              callFn(v57_ziwei_year_encounters_any, <dynamic>[
                invoke($luContacts, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $entry = arg(argv, 0);
                    return callFn(v57_ziwei_year_encounters_isAspect, <dynamic>[get($entry, "relation")]);
                  },
                ]),
              ]),
            ],
          ]),
        };
        return absent;
      },
    ],
  );
  final temp3 = valuesOf($cries).toList();
  dynamic $cry = arg(temp3, 0);
  dynamic $voidStar = arg(temp3, 1);
  dynamic $cryVoidDoubleGuards = invoke($cries, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return <String, dynamic>{
        "star": get($row, "star"),
        "branch": get($row, "branch"),
        "candidate": callFn(v57_ziwei_year_encounters_all, <dynamic>[
          <dynamic>[
            get($row, "exception"),
            callFn(v57_ziwei_year_encounters_sameSeat, <dynamic>[get($row, "branch"), $verifiedDecadal]),
            callFn(v57_ziwei_year_encounters_sameSeat, <dynamic>[get($row, "branch"), $verifiedMinor]),
          ],
        ]),
      };
    },
  ]);
  dynamic $cryVoidNativeLuExceptionGuards = invoke($cryVoidDoubleGuards, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return <String, dynamic>{
        ...fields($row),
        "candidate": callFn(v57_ziwei_year_encounters_all, <dynamic>[
          <dynamic>[
            get($row, "candidate"),
            callFn(v57_ziwei_year_encounters_sameSeat, <dynamic>[get($row, "branch"), $verifiedNatalLucun]),
          ],
        ]),
      };
    },
  ]);
  dynamic $cryVoidNativeLuExceptionDoubleGuardCandidate = callFn(v57_ziwei_year_encounters_any, <dynamic>[
    invoke($cryVoidNativeLuExceptionGuards, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "candidate");
      },
    ]),
  ]);
  dynamic $confirmedCryVoid = invoke($cryVoidNativeLuExceptionGuards, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "candidate") == true);
    },
  ]);
  dynamic $cryVoidNativeLuExceptionDoubleGuardWitness = both(
    $confirmedCryVoid,
    () => <String, dynamic>{
      "star": get($confirmedCryVoid, "star"),
      "branch": get($confirmedCryVoid, "branch"),
      "nativeLucun": $verifiedNatalLucun,
    },
  );
  dynamic $cryVoidNamedPalaceGuards = invoke($cryVoidDoubleGuards, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return <String, dynamic>{
        ...fields($row),
        "candidate": callFn(v57_ziwei_year_encounters_all, <dynamic>[
          <dynamic>[
            get($row, "candidate"),
            callFn(v57_ziwei_year_encounters_invert, <dynamic>[
              callFn(v57_ziwei_year_encounters_sameSeat, <dynamic>[get($row, "branch"), $natalLucunBranch]),
            ]),
          ],
        ]),
      };
    },
  ]);
  dynamic $cryVoidNamedPalaceDoubleGuardCandidate = callFn(v57_ziwei_year_encounters_any, <dynamic>[
    invoke($cryVoidNamedPalaceGuards, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "candidate");
      },
    ]),
  ]);
  dynamic $confirmedNamedPalace = invoke($cryVoidNamedPalaceGuards, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "candidate") == true);
    },
  ]);
  dynamic $cryVoidNamedPalaceDoubleGuardWitness = both(
    $confirmedNamedPalace,
    () => <String, dynamic>{"star": get($confirmedNamedPalace, "star"), "branch": get($confirmedNamedPalace, "branch")},
  );
  dynamic $cryVoidExceptionCandidate = callFn(v57_ziwei_year_encounters_any, <dynamic>[
    invoke($cries, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "exception");
      },
    ]),
  ]);
  dynamic $cryVoidNativeLuAtVerifiedLimitCandidate = callFn(v57_ziwei_year_encounters_all, <dynamic>[
    <dynamic>[
      callFn(v57_ziwei_year_encounters_any, <dynamic>[
        invoke($cries, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v57_ziwei_year_encounters_all, <dynamic>[
              <dynamic>[
                get($row, "exception"),
                callFn(v57_ziwei_year_encounters_sameSeat, <dynamic>[get($row, "branch"), $verifiedNatalLucun]),
              ],
            ]);
          },
        ]),
      ]),
      ($cryVoidNativeLuExceptionDoubleGuardCandidate != true),
    ],
  ]);
  dynamic $cryVoidNamedPalaceAtVerifiedLimitCandidate = callFn(v57_ziwei_year_encounters_all, <dynamic>[
    <dynamic>[
      $cryVoidExceptionCandidate,
      ($cryVoidNativeLuExceptionDoubleGuardCandidate != true),
      ($cryVoidNamedPalaceDoubleGuardCandidate != true),
      ($cryVoidNativeLuAtVerifiedLimitCandidate != true),
    ],
  ]);
  dynamic $coLocated = callFn(v57_ziwei_year_encounters_sameSeat, <dynamic>[
    get($cry, "branch"),
    get($voidStar, "branch"),
  ]);
  dynamic $cryVoidMinorCoGuardCandidate = callFn(v57_ziwei_year_encounters_all, <dynamic>[
    <dynamic>[
      $coLocated,
      callFn(v57_ziwei_year_encounters_sameSeat, <dynamic>[get($cry, "branch"), $verifiedMinor]),
    ],
  ]);
  dynamic $cryVoidBothStarsDoubleGuardCandidate = callFn(v57_ziwei_year_encounters_all, <dynamic>[
    <dynamic>[
      $cryVoidMinorCoGuardCandidate,
      callFn(v57_ziwei_year_encounters_sameSeat, <dynamic>[get($cry, "branch"), $verifiedDecadal]),
    ],
  ]);
  dynamic $cryVoidBothStarsDoubleGuardWitness = (truth(($cryVoidBothStarsDoubleGuardCandidate == true))
      ? <String, dynamic>{
          "branch": get($cry, "branch"),
          "stars": <dynamic>[get($cry, "star"), get($voidStar, "star")],
        }
      : absent);
  dynamic $bothVoidStarsAtLimits = callFn(v57_ziwei_year_encounters_all, <dynamic>[
    <dynamic>[get($cry, "guarded"), get($voidStar, "guarded")],
  ]);
  dynamic $cryVoidSplitCandidate = callFn(v57_ziwei_year_encounters_all, <dynamic>[
    <dynamic>[
      callFn(v57_ziwei_year_encounters_invert, <dynamic>[$coLocated]),
      $bothVoidStarsAtLimits,
    ],
  ]);
  dynamic $decadeIndex = (truth(($verifiedDecadal == absent))
      ? absent
      : invoke(v57_ziwei_year_encounters_branches, "indexOf", <dynamic>[$verifiedDecadal]));
  dynamic $decadeNeighbors = (truth(($decadeIndex == absent))
      ? absent
      : <dynamic>[
          invoke(v57_ziwei_year_encounters_branches, "at", <dynamic>[($decadeIndex - 1)]),
          get(
            v57_ziwei_year_encounters_branches,
            keyOf(remainder(plus($decadeIndex, 1), get(v57_ziwei_year_encounters_branches, "length"))),
          ),
        ]);
  dynamic $cryVoidDadeFlankedDecadalCandidate = callFn(v57_ziwei_year_encounters_all, <dynamic>[
    <dynamic>[
      callFn(v57_ziwei_year_encounters_invert, <dynamic>[$coLocated]),
      ...valuesOf(
        invoke($cries, "map", <dynamic>[
          (dynamic self, List argv) {
            final temp4 = arg(argv, 0);
            dynamic $branch = get(temp4, "branch");
            return ((truth(($branch == absent)) || truth(($decadeNeighbors == absent)))
                ? absent
                : invoke($decadeNeighbors, "includes", <dynamic>[$branch]));
          },
        ]),
      ),
    ],
  ]);
  dynamic $cryVoidDadeFlankedDecadalWitness = (truth(($cryVoidDadeFlankedDecadalCandidate == true))
      ? <String, dynamic>{
          "decadalBranch": $verifiedDecadal,
          "flanks": invoke($cries, "map", <dynamic>[
            (dynamic self, List argv) {
              final temp5 = arg(argv, 0);
              dynamic $star = get(temp5, "star");
              dynamic $branch = get(temp5, "branch");
              return <String, dynamic>{"star": $star, "branch": $branch};
            },
          ]),
        }
      : absent);
  dynamic $limitSeats = <dynamic>[
    <dynamic>["decadal", $verifiedDecadal],
    <dynamic>["minor", $verifiedMinor],
  ];
  dynamic $cryVoidLimitContacts = invoke($limitSeats, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp6 = valuesOf(arg(argv, 0)).toList();
      dynamic $guardScope = arg(temp6, 0);
      dynamic $guardBranch = arg(temp6, 1);
      return invoke($limitSeats, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          final temp7 = valuesOf(arg(argv, 0)).toList();
          dynamic $aspectScope = arg(temp7, 0);
          dynamic $aspectBranch = arg(temp7, 1);
          return invoke(
            <dynamic>[
              <dynamic>[$cry, $voidStar],
              <dynamic>[$voidStar, $cry],
            ],
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                final temp8 = valuesOf(arg(argv, 0)).toList();
                dynamic $guard = arg(temp8, 0);
                dynamic $aspect = arg(temp8, 1);
                return <String, dynamic>{
                  "guardScope": $guardScope,
                  "guardBranch": $guardBranch,
                  "guardStar": get($guard, "star"),
                  "aspectScope": $aspectScope,
                  "aspectLimitBranch": $aspectBranch,
                  "aspectStar": get($aspect, "star"),
                  "aspectBranch": get($aspect, "branch"),
                  "aspectRelation": get($aspect, keyOf($aspectScope)),
                  "candidate": callFn(v57_ziwei_year_encounters_all, <dynamic>[
                    <dynamic>[
                      callFn(v57_ziwei_year_encounters_sameSeat, <dynamic>[get($guard, "branch"), $guardBranch]),
                      callFn(v57_ziwei_year_encounters_isAspect, <dynamic>[get($aspect, keyOf($aspectScope))]),
                      (truth(($guardScope == $aspectScope))
                          ? true
                          : callFn(v57_ziwei_year_encounters_invert, <dynamic>[
                              callFn(v57_ziwei_year_encounters_sameSeat, <dynamic>[$guardBranch, $aspectBranch]),
                            ])),
                    ],
                  ]),
                };
              },
            ],
          );
        },
      ]);
    },
  ]);
  dynamic $cryMourningCandidate = callFn(v57_ziwei_year_encounters_sameSeat, <dynamic>[
    get($cry, "branch"),
    $mourningBranch,
  ]);
  dynamic $cryMourningMinorCoGuardCandidate = callFn(v57_ziwei_year_encounters_all, <dynamic>[
    <dynamic>[
      $cryMourningCandidate,
      callFn(v57_ziwei_year_encounters_sameSeat, <dynamic>[get($cry, "branch"), $verifiedMinor]),
    ],
  ]);
  dynamic $cryMourningAnnualCoGuardCandidate = callFn(v57_ziwei_year_encounters_all, <dynamic>[
    <dynamic>[$cryMourningCandidate, ($cryMourningMinorCoGuardCandidate != true)],
  ]);
  dynamic $cryMourningLimitContacts = invoke($limitSeats, "map", <dynamic>[
    (dynamic self, List argv) {
      final temp9 = valuesOf(arg(argv, 0)).toList();
      dynamic $scope = arg(temp9, 0);
      dynamic $branch = arg(temp9, 1);
      dynamic $cryRelation = callFn(v57_ziwei_year_encounters_contact, <dynamic>[$branch, get($cry, "branch")]);
      dynamic $mourningRelation = callFn(v57_ziwei_year_encounters_contact, <dynamic>[$branch, $mourningBranch]);
      dynamic $candidate = callFn(v57_ziwei_year_encounters_any, <dynamic>[
        <dynamic>[
          callFn(v57_ziwei_year_encounters_all, <dynamic>[
            <dynamic>[
              callFn(v57_ziwei_year_encounters_sameSeat, <dynamic>[$branch, get($cry, "branch")]),
              callFn(v57_ziwei_year_encounters_isAspect, <dynamic>[$mourningRelation]),
            ],
          ]),
          callFn(v57_ziwei_year_encounters_all, <dynamic>[
            <dynamic>[
              callFn(v57_ziwei_year_encounters_sameSeat, <dynamic>[$branch, $mourningBranch]),
              callFn(v57_ziwei_year_encounters_isAspect, <dynamic>[$cryRelation]),
            ],
          ]),
        ],
      ]);
      return <String, dynamic>{
        "scope": $scope,
        "branch": $branch,
        "cryRelation": $cryRelation,
        "mourningRelation": $mourningRelation,
        "candidate": $candidate,
      };
      return absent;
    },
  ]);
  dynamic $minorCryRelation = callFn(v57_ziwei_year_encounters_contact, <dynamic>[$verifiedMinor, get($cry, "branch")]);
  dynamic $minorMourningRelation = callFn(v57_ziwei_year_encounters_contact, <dynamic>[
    $verifiedMinor,
    $mourningBranch,
  ]);
  dynamic $cryMourningNanyangMinorCandidate = callFn(v57_ziwei_year_encounters_all, <dynamic>[
    <dynamic>[
      callFn(v57_ziwei_year_encounters_sameSeat, <dynamic>[$verifiedMinor, $mourningBranch]),
      callFn(v57_ziwei_year_encounters_isOpposed, <dynamic>[$minorCryRelation]),
    ],
  ]);
  dynamic $life = maybeGet(
    invoke(get($natal, "palaces"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "name") == "命宫");
      },
    ]),
    "earthlyBranch",
  );
  dynamic $lifeCryRelation = callFn(v57_ziwei_year_encounters_contact, <dynamic>[$life, get($cry, "branch")]);
  dynamic $lifeMourningRelation = callFn(v57_ziwei_year_encounters_contact, <dynamic>[$life, $mourningBranch]);
  dynamic $cryMourningNanyangLifeCandidate = callFn(v57_ziwei_year_encounters_all, <dynamic>[
    <dynamic>[
      callFn(v57_ziwei_year_encounters_sameSeat, <dynamic>[$life, get($cry, "branch")]),
      callFn(v57_ziwei_year_encounters_isOpposed, <dynamic>[$lifeMourningRelation]),
    ],
  ]);
  dynamic $quanjiLife = (truth($birthTimeKnown)
      ? callFn(v57_ziwei_year_encounters_quanjiLifeCryMourning, <dynamic>[$natal, $birthYearBranch, $mourningBranch])
      : absent);
  dynamic $cryMourningQuanjiLifeAspectCandidate = callFn(v57_ziwei_year_encounters_all, <dynamic>[
    <dynamic>[
      callFn(v57_ziwei_year_encounters_isAspect, <dynamic>[maybeGet($quanjiLife, "cryRelation")]),
      callFn(v57_ziwei_year_encounters_isAspect, <dynamic>[maybeGet($quanjiLife, "mourningRelation")]),
    ],
  ]);
  dynamic $cryMourningNanyangWitnesses = <dynamic>[
    ...valuesOf(
      (truth(($cryMourningNanyangMinorCandidate == true))
          ? <dynamic>[
              <String, dynamic>{
                "scope": "minor",
                "branch": $verifiedMinor,
                "cryRelation": $minorCryRelation,
                "mourningRelation": $minorMourningRelation,
              },
            ]
          : <dynamic>[]),
    ),
    ...valuesOf(
      (truth(($cryMourningNanyangLifeCandidate == true))
          ? <dynamic>[
              <String, dynamic>{
                "scope": "natal",
                "branch": $life,
                "cryRelation": $lifeCryRelation,
                "mourningRelation": $lifeMourningRelation,
              },
            ]
          : <dynamic>[]),
    ),
  ];
  dynamic $splitGuards = invoke($limitSeats, "map", <dynamic>[
    (dynamic self, List argv) {
      final temp10 = valuesOf(arg(argv, 0)).toList();
      dynamic $cryScope = arg(temp10, 0);
      dynamic $crySeat = arg(temp10, 1);
      dynamic $index = arg(argv, 1);
      final temp11 = valuesOf(get($limitSeats, keyOf((1 - $index)))).toList();
      dynamic $mourningScope = arg(temp11, 0);
      dynamic $mourningSeat = arg(temp11, 1);
      return <String, dynamic>{
        "cryScope": $cryScope,
        "crySeat": $crySeat,
        "mourningScope": $mourningScope,
        "mourningSeat": $mourningSeat,
        "candidate": callFn(v57_ziwei_year_encounters_all, <dynamic>[
          <dynamic>[
            callFn(v57_ziwei_year_encounters_invert, <dynamic>[$cryMourningCandidate]),
            callFn(v57_ziwei_year_encounters_sameSeat, <dynamic>[get($cry, "branch"), $crySeat]),
            callFn(v57_ziwei_year_encounters_sameSeat, <dynamic>[$mourningBranch, $mourningSeat]),
          ],
        ]),
      };
      return absent;
    },
  ]);
  dynamic $dadeFourFlying = invoke(
    invoke($annualFourFlying, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return invoke(<dynamic>["丧门", "吊客", "白虎"], "includes", <dynamic>[get($row, "name")]);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp12 = arg(argv, 0);
        dynamic $star = get(temp12, "name");
        dynamic $branch = get(temp12, "branch");
        return <String, dynamic>{
          "star": $star,
          "branch": $branch,
          "relation": callFn(v57_ziwei_year_encounters_contact, <dynamic>[get($voidStar, "branch"), $branch]),
        };
      },
    ],
  );
  dynamic $cryMourningDadeSplitFourFlyingCandidate = callFn(v57_ziwei_year_encounters_all, <dynamic>[
    <dynamic>[
      $cryVoidSplitCandidate,
      callFn(v57_ziwei_year_encounters_sameSeat, <dynamic>[get($voidStar, "branch"), $mourningBranch]),
      callFn(v57_ziwei_year_encounters_isAspect, <dynamic>[
        callFn(v57_ziwei_year_encounters_contact, <dynamic>[get($cry, "branch"), $mourningBranch]),
      ]),
      ...valuesOf(
        invoke($dadeFourFlying, "map", <dynamic>[
          (dynamic self, List argv) {
            final temp13 = arg(argv, 0);
            dynamic $relation = get(temp13, "relation");
            return (truth(($relation == absent))
                ? absent
                : invoke(<dynamic>["守", "冲", "三合"], "includes", <dynamic>[$relation]));
          },
        ]),
      ),
    ],
  ]);
  dynamic $cryMourningDadeSplitFourFlyingWitness = (truth(($cryMourningDadeSplitFourFlyingCandidate == true))
      ? <String, dynamic>{
          "cry": <String, dynamic>{
            "branch": get($cry, "branch"),
            "scope": (truth((get($cry, "branch") == $verifiedDecadal)) ? "decadal" : "minor"),
          },
          "voidStar": <String, dynamic>{
            "branch": get($voidStar, "branch"),
            "scope": (truth((get($voidStar, "branch") == $verifiedDecadal)) ? "decadal" : "minor"),
          },
          "fourFlying": $dadeFourFlying,
        }
      : absent);
  dynamic $expectedZiwei = callFn(v29_ziwei_birth_major_anchor_quanshuZiweiBirthAnchor, <dynamic>[
    $natal,
    (truth(($verifiedDecadal == absent)) ? absent : get($natal, "fiveElementsClass")),
  ]);
  dynamic $archivedZiwei = get($verifiedMajorBranches, keyOf("紫微"));
  dynamic $ziweiBirthAnchorVerified = ((truth(($expectedZiwei == absent)) || truth(($archivedZiwei == absent)))
      ? absent
      : ($expectedZiwei == $archivedZiwei));
  dynamic $namedSupport = invoke($relief, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $group = arg(argv, 0);
      return (truth((get($group, "name") == "魁钺无序组"))
          ? invoke(get($limits, "verifiedBellNatalAid"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "star") == "魁钺组");
              },
            ])
          : invoke(get($group, "stars"), "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return <String, dynamic>{
                  "star": get($row, "star"),
                  "branch": ((truth((get($group, "name") == "紫微天府")) && truth(($ziweiBirthAnchorVerified != true)))
                      ? absent
                      : get($row, "branch")),
                };
              },
            ]));
    },
  ]);
  dynamic $namedSha = invoke($adverse, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $group = arg(argv, 0);
      return invoke(get($group, "stars"), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return <String, dynamic>{
            "star": (truth((get($group, "name") == "归档火铃")) ? plus("归档", get($row, "star")) : get($row, "star")),
            "branch": (truth((get($group, "name") == "羊陀"))
                ? maybeGet(
                    invoke(get($limits, "verifiedNatalYangTuo"), "find", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $star = arg(argv, 0);
                        return (get($star, "star") == get($row, "star"));
                      },
                    ]),
                    "branch",
                  )
                : (truth((get($group, "name") == "伤使"))
                      ? maybeGet(
                          invoke(get($limits, "verifiedShangShi"), "find", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $star = arg(argv, 0);
                              return (get($star, "star") == get($row, "star"));
                            },
                          ]),
                          "branch",
                        )
                      : get($row, "branch"))),
            "expectedBranch": ((truth((get($group, "name") == "羊陀")) || truth((get($group, "name") == "伤使")))
                ? get($row, "branch")
                : absent),
          };
        },
      ]);
    },
  ]);
  dynamic $mingNamedSha = <dynamic>[
    ...valuesOf(
      invoke($namedSha, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (!truth(invoke(get($row, "star"), "startsWith", <dynamic>["归档"])));
        },
      ]),
    ),
    ...valuesOf(get($limits, "quanshuFixedFireBell")),
  ];
  dynamic $annualSha = <dynamic>[
    <String, dynamic>{"star": "流年擎羊", "branch": get($annualLuYangTuo, "qingyangBranch")},
    <String, dynamic>{"star": "流年陀罗", "branch": get($annualLuYangTuo, "tuoluoBranch")},
  ];
  dynamic $conditionsAt = (dynamic self, List argv) {
    dynamic $label = arg(argv, 0);
    dynamic $branch = arg(argv, 1);
    return <String, dynamic>{
      "label": $label,
      "branch": $branch,
      "support": callFn(v57_ziwei_year_encounters_atPalace, <dynamic>[$namedSupport, $branch]),
      "sha": callFn(v57_ziwei_year_encounters_atPalace, <dynamic>[$namedSha, $branch]),
      "mingSha": callFn(v57_ziwei_year_encounters_atPalace, <dynamic>[$mingNamedSha, $branch]),
      "favorable": callFn(v57_ziwei_year_encounters_all, <dynamic>[
        <dynamic>[
          callFn(v57_ziwei_year_encounters_seenHere, <dynamic>[$namedSupport, $branch]),
          callFn(v57_ziwei_year_encounters_invert, <dynamic>[
            callFn(v57_ziwei_year_encounters_seenHere, <dynamic>[$namedSha, $branch]),
          ]),
        ],
      ]),
      "mingFavorable": callFn(v57_ziwei_year_encounters_all, <dynamic>[
        <dynamic>[
          callFn(v57_ziwei_year_encounters_seenHere, <dynamic>[$namedSupport, $branch]),
          callFn(v57_ziwei_year_encounters_invert, <dynamic>[
            callFn(v57_ziwei_year_encounters_seenHere, <dynamic>[$mingNamedSha, $branch]),
          ]),
        ],
      ]),
    };
  };
  dynamic $yearLayers = <dynamic>[
    callFn($conditionsAt, <dynamic>["太岁", $annualBranch]),
    callFn($conditionsAt, <dynamic>["大限", $verifiedDecadal]),
    callFn($conditionsAt, <dynamic>["小限", $verifiedMinor]),
  ];
  dynamic $yearSupportCandidate = callFn(v57_ziwei_year_encounters_all, <dynamic>[
    invoke($yearLayers, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "favorable");
      },
    ]),
  ]);
  dynamic $index = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    return maybeGet(
      invoke(get($natal, "palaces"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "earthlyBranch") == $branch);
        },
      ]),
      "index",
    );
  };
  dynamic $annualIndex = callFn($index, <dynamic>[$annualBranch]);
  dynamic $doujun = (truth(($annualIndex == absent))
      ? absent
      : callFn(v45_ziwei_source_year_quanshuDoujunCondition, <dynamic>[
          $natal,
          $annualIndex,
          $annualIndex,
          $lunarYear,
          "yearly",
          callFn($index, <dynamic>[$verifiedDecadal]),
          callFn($index, <dynamic>[$verifiedMinor]),
        ]));
  dynamic $firstInstant = (truth(maybeGet($doujun, "ready"))
      ? invoke(dateFn, "parse", <dynamic>[get($doujun, "yearStart")])
      : absent);
  dynamic $includesFirstInstant = (truth(($firstInstant == absent))
      ? absent
      : both(
          relation(get($window, "start"), "<=", $firstInstant),
          () => relation($firstInstant, "<", get($window, "end")),
        ));
  dynamic $startedEarlier = both(($firstInstant != absent), () => relation($firstInstant, "<", get($window, "start")));
  dynamic $yearOpening = (truth($startedEarlier) ? maybeCall($readYearOpening, <dynamic>[$firstInstant]) : absent);
  dynamic $openingSeatsMatch = (truth($startedEarlier)
      ? both(
          $yearOpening,
          () => callFn(v57_ziwei_year_encounters_all, <dynamic>[
            <dynamic>[
              (get($yearOpening, "lunarYear") == $lunarYear),
              callFn(v57_ziwei_year_encounters_sameSeat, <dynamic>[get($yearOpening, "annualBranch"), $annualBranch]),
              callFn(v57_ziwei_year_encounters_sameSeat, <dynamic>[
                get($yearOpening, "decadalBranch"),
                $verifiedDecadal,
              ]),
              callFn(v57_ziwei_year_encounters_sameSeat, <dynamic>[get($yearOpening, "minorBranch"), $verifiedMinor]),
            ],
          ]),
        )
      : callFn(v57_ziwei_year_encounters_all, <dynamic>[
          <dynamic>[$includesFirstInstant, ((truth($verifiedDecadal) && truth($verifiedMinor)) ? true : absent)],
        ]));
  dynamic $firstMonth = absent;
  if (((truth(($includesFirstInstant == true)) || truth(($openingSeatsMatch == true))) &&
      truth(($firstInstant != absent)))) {
    ($firstMonth = (truth($startedEarlier)
        ? get(
            callFn(v58_ziwei_doujun_months_buildQuanshuDoujunMonths, <dynamic>[
              <String, dynamic>{"start": $firstInstant, "end": plus($firstInstant, 1)},
              $natal,
            ]),
            keyOf(0),
          )
        : invoke($months, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                both(
                  both(
                    (get(get($row, "data"), "lunarYear") == $lunarYear),
                    () => (get(get($row, "data"), "lunarMonth") == 1),
                  ),
                  () => (!truth(get(get($row, "data"), "leap"))),
                ),
                () => (get($row, "start") == $firstInstant),
              );
            },
          ])));
  }
  dynamic $doujunBranch = (truth(maybeGet($doujun, "ready")) ? get($doujun, "doujunBranch") : absent);
  dynamic $verifiedMonth =
      ((((((((truth(maybeGet($doujun, "ready")) && truth(maybeGet(maybeGet($firstMonth, "data"), "ready"))) &&
                              truth((get(get($firstMonth, "data"), "branch") == $doujunBranch))) &&
                          truth((get(get($firstMonth, "data"), "doujunBranch") == $doujunBranch))) &&
                      truth((get(get($firstMonth, "data"), "annualBranch") == $annualBranch))) &&
                  truth((get(get($firstMonth, "data"), "birthMonthBasis") == get($doujun, "birthMonthBasis")))) &&
              truth((get(get($firstMonth, "data"), "birthMonth") == get($doujun, "birthMonth")))) &&
          truth((invoke(dateFn, "parse", <dynamic>[get(get($firstMonth, "data"), "nativeStart")]) == $firstInstant)))
      ? get($firstMonth, "data")
      : absent);
  dynamic $doujunSha = callFn(v57_ziwei_year_encounters_atPalace, <dynamic>[$namedSha, $doujunBranch]);
  dynamic $mingDoujunSha = callFn(v57_ziwei_year_encounters_atPalace, <dynamic>[$mingNamedSha, $doujunBranch]);
  dynamic $doujunAnnualSha = callFn(v57_ziwei_year_encounters_atPalace, <dynamic>[$annualSha, $doujunBranch]);
  dynamic $openingCandidate = callFn(v57_ziwei_year_encounters_all, <dynamic>[
    <dynamic>[$yearSupportCandidate, $openingSeatsMatch, (truth($verifiedMonth) ? true : absent)],
  ]);
  dynamic $doujunYearContrastCandidate = callFn(v57_ziwei_year_encounters_all, <dynamic>[
    <dynamic>[
      $openingCandidate,
      callFn(v57_ziwei_year_encounters_seenHere, <dynamic>[$namedSha, $doujunBranch]),
    ],
  ]);
  dynamic $doujunYearAnnualShaCandidate = callFn(v57_ziwei_year_encounters_all, <dynamic>[
    <dynamic>[
      $openingCandidate,
      callFn(v57_ziwei_year_encounters_seenHere, <dynamic>[$annualSha, $doujunBranch]),
      ...valuesOf(
        invoke($yearLayers, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v57_ziwei_year_encounters_invert, <dynamic>[
              callFn(v57_ziwei_year_encounters_seenHere, <dynamic>[$annualSha, get($row, "branch")]),
            ]);
          },
        ]),
      ),
    ],
  ]);
  dynamic $mingYearSupportCandidate = callFn(v57_ziwei_year_encounters_all, <dynamic>[
    invoke($yearLayers, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "mingFavorable");
      },
    ]),
  ]);
  dynamic $mingOpeningCandidate = callFn(v57_ziwei_year_encounters_all, <dynamic>[
    <dynamic>[$mingYearSupportCandidate, $openingSeatsMatch, (truth($verifiedMonth) ? true : absent)],
  ]);
  dynamic $doujunMingYearContrastCandidate = callFn(v57_ziwei_year_encounters_all, <dynamic>[
    <dynamic>[
      $mingOpeningCandidate,
      callFn(v57_ziwei_year_encounters_seenHere, <dynamic>[$mingNamedSha, $doujunBranch]),
    ],
  ]);
  dynamic $doujunMingYearAnnualShaCandidate = callFn(v57_ziwei_year_encounters_all, <dynamic>[
    <dynamic>[
      $mingOpeningCandidate,
      callFn(v57_ziwei_year_encounters_seenHere, <dynamic>[$annualSha, $doujunBranch]),
      ...valuesOf(
        invoke($yearLayers, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v57_ziwei_year_encounters_invert, <dynamic>[
              callFn(v57_ziwei_year_encounters_seenHere, <dynamic>[$annualSha, get($row, "branch")]),
            ]);
          },
        ]),
      ),
    ],
  ]);
  dynamic $monthlyReviews = (truth($verifiedMonth)
      ? invoke($months, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp14 = arg(argv, 0);
            dynamic $start = get(temp14, "start");
            dynamic $end = get(temp14, "end");
            dynamic $data = get(temp14, "data");
            dynamic $at = invoke(mathClass, "max", <dynamic>[$start, get($window, "start")]);
            dynamic $until = invoke(mathClass, "min", <dynamic>[$end, get($window, "end")]);
            if (((((((!truth(get($data, "ready")) || truth((get($data, "lunarYear") != $lunarYear))) ||
                                truth((get($data, "doujunBranch") != $doujunBranch))) ||
                            truth((get($data, "birthMonthBasis") != get($verifiedMonth, "birthMonthBasis")))) ||
                        truth((get($data, "birthMonth") != get($verifiedMonth, "birthMonth")))) ||
                    truth((get($data, "annualBranch") != $annualBranch))) ||
                truth(relation($at, ">=", $until)))) {
              return <dynamic>[];
            }
            dynamic $shaGuard = callFn(v57_ziwei_year_encounters_seenHere, <dynamic>[$namedSha, get($data, "branch")]);
            dynamic $mingShaGuard = callFn(v57_ziwei_year_encounters_seenHere, <dynamic>[
              $mingNamedSha,
              get($data, "branch"),
            ]);
            dynamic $annualShaGuard = callFn(v57_ziwei_year_encounters_seenHere, <dynamic>[
              $annualSha,
              get($data, "branch"),
            ]);
            return <dynamic>[
              <String, dynamic>{
                "start": $at,
                "end": $until,
                "data": <String, dynamic>{
                  "profile": get(v57_ziwei_year_encounters_quanshuYearEncountersPolicy, "monthReview"),
                  "lunarYear": $lunarYear,
                  "limitPlacementProof": v32_ziwei_growth_stages_quanshuLimitPlacementProof,
                  "doujunNamedStarLayerProof": get(
                    v57_ziwei_year_encounters_quanshuYearEncountersPolicy,
                    "doujunNamedStarLayer",
                  ),
                  "lunarMonth": get($data, "lunarMonth"),
                  "branch": get($data, "branch"),
                  "palaceIndex": get($data, "palaceIndex"),
                  "birthMonth": get($data, "birthMonth"),
                  "birthMonthBasis": get($data, "birthMonthBasis"),
                  "birthLeapMonth": get($data, "birthLeapMonth"),
                  "nativeStart": get($data, "nativeStart"),
                  "nativeEnd": get($data, "nativeEnd"),
                  "support": callFn(v57_ziwei_year_encounters_atPalace, <dynamic>[$namedSupport, get($data, "branch")]),
                  "sha": callFn(v57_ziwei_year_encounters_atPalace, <dynamic>[$namedSha, get($data, "branch")]),
                  "annualSha": callFn(v57_ziwei_year_encounters_atPalace, <dynamic>[$annualSha, get($data, "branch")]),
                  "shaGuard": $shaGuard,
                  "annualShaGuard": $annualShaGuard,
                  "quanshuFixedFireBellProfile": v31_ziwei_firebell_positions_quanshuFixedFireBellProfile,
                  "mingSha": callFn(v57_ziwei_year_encounters_atPalace, <dynamic>[$mingNamedSha, get($data, "branch")]),
                  "mingShaGuard": $mingShaGuard,
                  "natalShaReviewCandidate": callFn(v57_ziwei_year_encounters_all, <dynamic>[
                    <dynamic>[$doujunYearContrastCandidate, $shaGuard],
                  ]),
                  "annualShaReviewCandidate": callFn(v57_ziwei_year_encounters_all, <dynamic>[
                    <dynamic>[$doujunYearAnnualShaCandidate, $annualShaGuard],
                  ]),
                  "mingNatalShaReviewCandidate": callFn(v57_ziwei_year_encounters_all, <dynamic>[
                    <dynamic>[$doujunMingYearContrastCandidate, $mingShaGuard],
                  ]),
                  "mingAnnualShaReviewCandidate": callFn(v57_ziwei_year_encounters_all, <dynamic>[
                    <dynamic>[$doujunMingYearAnnualShaCandidate, $annualShaGuard],
                  ]),
                },
              },
            ];
            return absent;
          },
        ])
      : <dynamic>[]);
  return <String, dynamic>{
    "ready": true,
    "profile": get(v57_ziwei_year_encounters_quanshuYearEncountersPolicy, "profile"),
    "lunarYear": $lunarYear,
    "annualBranch": $annualBranch,
    "decadalBranch": $decadalBranch,
    "minorBranch": $minorBranch,
    "limitPlacementProof": v32_ziwei_growth_stages_quanshuLimitPlacementProof,
    "sourceDecadal": get($limits, "sourceDecadal"),
    "doujunNamedStarLayerProof": get(v57_ziwei_year_encounters_quanshuYearEncountersPolicy, "doujunNamedStarLayer"),
    "kuXuPlacementProof": get(v45_ziwei_source_year_quanshuYearPolicy, "kuXuPlacement"),
    "cries": $cries,
    "mourningBranch": $mourningBranch,
    "mourningAtLimits": callFn($scopeContacts, <dynamic>[$mourningBranch]),
    "cryMourningCandidate": $cryMourningCandidate,
    "cryMourningLimitContacts": $cryMourningLimitContacts,
    "cryMourningMinorCoGuardCandidate": $cryMourningMinorCoGuardCandidate,
    "cryMourningAnnualCoGuardCandidate": $cryMourningAnnualCoGuardCandidate,
    "cryMourningLimitAspectCandidate": callFn(v57_ziwei_year_encounters_any, <dynamic>[
      invoke($cryMourningLimitContacts, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "candidate");
        },
      ]),
    ]),
    "cryMourningNanyangProfile": get(v57_ziwei_year_encounters_quanshuYearEncountersPolicy, "cryingMourningNanyang"),
    "cryMourningNanyangMinorCandidate": $cryMourningNanyangMinorCandidate,
    "cryMourningNanyangLifeCandidate": $cryMourningNanyangLifeCandidate,
    "cryMourningNanyangWitnesses": $cryMourningNanyangWitnesses,
    "cryMourningQuanjiProfile": (truth($quanjiLife)
        ? get(v57_ziwei_year_encounters_quanshuYearEncountersPolicy, "cryingMourningQuanji")
        : absent),
    "cryMourningQuanjiLifeAspectCandidate": $cryMourningQuanjiLifeAspectCandidate,
    "cryMourningQuanjiLifeWitness": (truth(($cryMourningQuanjiLifeAspectCandidate == true)) ? $quanjiLife : absent),
    "cryMourningSplitLimitsCandidate": callFn(v57_ziwei_year_encounters_any, <dynamic>[
      invoke($splitGuards, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "candidate");
        },
      ]),
    ]),
    "cryMourningSplitGuards": invoke($splitGuards, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "candidate") == true);
      },
    ]),
    "cryMourningDadeSplitFourFlyingCandidate": $cryMourningDadeSplitFourFlyingCandidate,
    "cryMourningDadeSplitFourFlyingWitness": $cryMourningDadeSplitFourFlyingWitness,
    "cryVoidTogetherCandidate": callFn(v57_ziwei_year_encounters_all, <dynamic>[
      <dynamic>[$coLocated, $bothVoidStarsAtLimits],
    ]),
    "cryVoidSplitCandidate": $cryVoidSplitCandidate,
    "cryVoidDadeFlankedDecadalCandidate": $cryVoidDadeFlankedDecadalCandidate,
    "cryVoidDadeFlankedDecadalWitness": $cryVoidDadeFlankedDecadalWitness,
    "cryVoidMinorCoGuardCandidate": $cryVoidMinorCoGuardCandidate,
    "cryVoidBothStarsDoubleGuardCandidate": $cryVoidBothStarsDoubleGuardCandidate,
    "cryVoidBothStarsDoubleGuardWitness": $cryVoidBothStarsDoubleGuardWitness,
    "cryVoidLimitWitnesses": invoke($cryVoidLimitContacts, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "candidate") == true);
      },
    ]),
    "cryVoidSameLimitAspectCandidate": callFn(v57_ziwei_year_encounters_any, <dynamic>[
      invoke(
        invoke($cryVoidLimitContacts, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "guardScope") == get($row, "aspectScope"));
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get($row, "candidate");
          },
        ],
      ),
    ]),
    "cryVoidOtherLimitAspectCandidate": callFn(v57_ziwei_year_encounters_any, <dynamic>[
      invoke(
        invoke($cryVoidLimitContacts, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "guardScope") != get($row, "aspectScope"));
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get($row, "candidate");
          },
        ],
      ),
    ]),
    "cryVoidExceptionCandidate": $cryVoidExceptionCandidate,
    "cryVoidLuCandidate": callFn(v57_ziwei_year_encounters_any, <dynamic>[
      invoke($cries, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "guardedLu");
        },
      ]),
    ]),
    "cryVoidLuAspectCandidate": callFn(v57_ziwei_year_encounters_any, <dynamic>[
      invoke($cries, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "guardedLuAspect");
        },
      ]),
    ]),
    "cryVoidNativeLuExceptionDoubleGuardCandidate": $cryVoidNativeLuExceptionDoubleGuardCandidate,
    "cryVoidNativeLuExceptionDoubleGuardWitness": $cryVoidNativeLuExceptionDoubleGuardWitness,
    "cryVoidNamedPalaceDoubleGuardCandidate": $cryVoidNamedPalaceDoubleGuardCandidate,
    "cryVoidNamedPalaceDoubleGuardWitness": $cryVoidNamedPalaceDoubleGuardWitness,
    "cryVoidNativeLuAtVerifiedLimitCandidate": $cryVoidNativeLuAtVerifiedLimitCandidate,
    "cryVoidNamedPalaceAtVerifiedLimitCandidate": $cryVoidNamedPalaceAtVerifiedLimitCandidate,
    "yearLayers": $yearLayers,
    "yearSupportCandidate": $yearSupportCandidate,
    "doujunBranch": $doujunBranch,
    "doujunSha": $doujunSha,
    "doujunAnnualSha": $doujunAnnualSha,
    "includesFirstInstant": $includesFirstInstant,
    "openingSeatsMatch": $openingSeatsMatch,
    "yearOpening": $yearOpening,
    "ziweiBirthAnchorVerified": $ziweiBirthAnchorVerified,
    "birthMonth": maybeGet($verifiedMonth, "birthMonth"),
    "birthMonthBasis": maybeGet($verifiedMonth, "birthMonthBasis"),
    "birthLeapMonth": maybeGet($verifiedMonth, "birthLeapMonth"),
    "firstMonth": both(
      $verifiedMonth,
      () => <String, dynamic>{"start": get($verifiedMonth, "nativeStart"), "end": get($verifiedMonth, "nativeEnd")},
    ),
    "doujunYearContrastCandidate": $doujunYearContrastCandidate,
    "doujunYearAnnualShaCandidate": $doujunYearAnnualShaCandidate,
    "quanshuFixedFireBellProfile": v31_ziwei_firebell_positions_quanshuFixedFireBellProfile,
    "mingYearSupportCandidate": $mingYearSupportCandidate,
    "mingDoujunSha": $mingDoujunSha,
    "doujunMingYearContrastCandidate": $doujunMingYearContrastCandidate,
    "doujunMingYearAnnualShaCandidate": $doujunMingYearAnnualShaCandidate,
    "monthlyReviews": $monthlyReviews,
  };
  return absent;
}
