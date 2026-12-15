// GENERATED from src/features/fortune/control/bazi-smth-officer-mix.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v79_bazi_smth_officer_mix_columns = <dynamic>["year", "month", "day", "hour"];
dynamic v79_bazi_smth_officer_mix_prosperous = <dynamic>["长生", "临官", "帝旺"];
dynamic v79_bazi_smth_officer_mix_smthOfficerMixPolicy = <String, dynamic>{
  "profile": "smth-volume-seven-officer-mix-v1",
  "archive": "explicit-bazi-luck-gender-with-unique-recomputed-schedule-and-birth-clock",
  "positions": "four-natal-columns-with-exact-stem-placements; moving-stem-or-branch-main-qi",
  "prosperity": "month-or-hour-only-growth-phase-candidate; not-an-effect-or-use-decision",
};
dynamic v79_bazi_smth_officer_mix_controlsDayMaster(dynamic self, List argv) {
  dynamic $role = arg(argv, 0);
  return either((get($role, "god") == "正官"), () => (get($role, "god") == "七杀"));
  return absent;
}

dynamic v79_bazi_smth_officer_mix_baziSmthOfficerMix(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $yearPillar = arg(argv, 1);
  dynamic $luck = arg(argv, 2);
  dynamic $archivedGender = arg(argv, 3);
  dynamic $priorLuckPillar = arg(argv, 4);
  dynamic $profile = get(v79_bazi_smth_officer_mix_smthOfficerMixPolicy, "profile");
  if (truth(($archivedGender != "female"))) {
    return <String, dynamic>{
      "profile": $profile,
      "verifiedFemaleArchive": (truth(($archivedGender == "male")) ? false : absent),
    };
  }
  dynamic $dayMaster = get(get($natal, "day"), keyOf(0));
  dynamic $native = invoke(
    invoke(v79_bazi_smth_officer_mix_columns, "flatMap", <dynamic>[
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
    <dynamic>[v79_bazi_smth_officer_mix_controlsDayMaster],
  );
  dynamic $kinds = construct(setFn, <dynamic>[
    invoke($native, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "god");
      },
    ]),
  ]);
  dynamic $natalKind = (truth((get($kinds, "size") == 1)) ? get(get($native, keyOf(0)), "god") : absent);
  dynamic $natalPattern = (truth(($natalKind == "正官"))
      ? "officer_only"
      : (truth(($natalKind == "七杀")) ? "killer_only" : (truth(get($kinds, "size")) ? "mixed" : "absent")));
  dynamic $phaseEvidence = invoke(
    <dynamic>[
      ...valuesOf(
        construct(setFn, <dynamic>[
          invoke($native, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "stem");
            },
          ]),
        ]),
      ),
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $stem = arg(argv, 0);
        dynamic $positions = invoke(v79_bazi_smth_officer_mix_columns, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $column = arg(argv, 0);
            return <String, dynamic>{
              "column": $column,
              "pillar": get($natal, keyOf($column)),
              "phase": get(
                callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($natal, keyOf($column)), $stem]),
                "phase",
              ),
            };
          },
        ]);
        dynamic $monthPhase = maybeGet(
          invoke($positions, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "column") == "month");
            },
          ]),
          "phase",
        );
        dynamic $hourPhase = maybeGet(
          invoke($positions, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "column") == "hour");
            },
          ]),
          "phase",
        );
        dynamic $monthSupport = both(
          ($monthPhase != absent),
          () => invoke(v79_bazi_smth_officer_mix_prosperous, "includes", <dynamic>[$monthPhase]),
        );
        dynamic $hourOnlySupport = both(
          both(
            both(
              ($hourPhase != absent),
              () => invoke(v79_bazi_smth_officer_mix_prosperous, "includes", <dynamic>[$hourPhase]),
            ),
            () => invoke($native, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both((get($row, "column") == "hour"), () => (get($row, "stem") == $stem));
              },
            ]),
          ),
          () => (!truth(
            invoke($positions, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  both((get($row, "column") != "hour"), () => (get($row, "phase") != absent)),
                  () => invoke(v79_bazi_smth_officer_mix_prosperous, "includes", <dynamic>[get($row, "phase")]),
                );
              },
            ]),
          )),
        );
        return <String, dynamic>{
          "stem": $stem,
          "positions": $positions,
          "monthSupport": $monthSupport,
          "hourOnlySupport": $hourOnlySupport,
        };
        return absent;
      },
    ],
  );
  dynamic $moving = invoke(
    <dynamic>[
      ...valuesOf(callFn(v33_bazi_calculation_baziColumnRoles, <dynamic>["annual", $yearPillar, $dayMaster])),
      ...valuesOf(
        (truth((get($luck, "status") == "confirmed"))
            ? callFn(v33_bazi_calculation_baziColumnRoles, <dynamic>["decadal", get($luck, "pillar"), $dayMaster])
            : <dynamic>[]),
      ),
    ],
    "filter",
    <dynamic>[v79_bazi_smth_officer_mix_controlsDayMaster],
  );
  dynamic $sameKind = invoke($moving, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "god") == $natalKind), () => (get($row, "placement") != "other_hidden"));
    },
  ]);
  dynamic $differentKind = invoke($moving, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both($natalKind, () => (get($row, "god") != $natalKind));
    },
  ]);
  dynamic $openDifferentKind = invoke($differentKind, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "placement") != "other_hidden");
    },
  ]);
  dynamic $transitionBranches = ((truth((get($luck, "status") == "confirmed")) && truth($priorLuckPillar))
      ? plus(get($priorLuckPillar, keyOf(1)), get(get($luck, "pillar"), keyOf(1)))
      : absent);
  dynamic $sourceRemainderStem = (truth(($transitionBranches == "午未"))
      ? "丁"
      : (truth(($transitionBranches == "子丑")) ? "癸" : absent));
  dynamic $sourceRemainderRole = both(
    $sourceRemainderStem,
    () => invoke($differentKind, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          both((get($row, "column") == "decadal"), () => (get($row, "placement") == "other_hidden")),
          () => (get($row, "stem") == $sourceRemainderStem),
        );
      },
    ]),
  );
  dynamic $continuedSeasonOfficer = ((truth($priorLuckPillar) && truth($sourceRemainderRole))
      ? <String, dynamic>{"priorLuckPillar": $priorLuckPillar, "role": $sourceRemainderRole}
      : absent);
  dynamic $natalSeats = construct(setFn, <dynamic>[
    invoke($native, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "column");
      },
    ]),
  ]);
  dynamic $natalVisibleSeats = construct(setFn, <dynamic>[
    invoke(
      invoke($native, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "placement") != "other_hidden");
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "column");
        },
      ],
    ),
  ]);
  dynamic $singleNatalSeat = both((get($natalSeats, "size") == 1), () => (get($natalVisibleSeats, "size") == 1));
  dynamic $twoOfficerSeatsWithoutKiller = (truth((get($luck, "status") == "unavailable"))
      ? absent
      : both(
          both(
            both(both(($natalKind == "正官"), () => $singleNatalSeat), () => relation(get($sameKind, "length"), ">", 0)),
            () =>
                (get(
                  construct(setFn, <dynamic>[
                    invoke($moving, "map", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return get($row, "column");
                      },
                    ]),
                  ]),
                  "size",
                ) ==
                1),
          ),
          () => (get($differentKind, "length") == 0),
        ));
  dynamic $fixedAuthorityCount = both((get($luck, "status") == "confirmed"), () => (get($moving, "length") == 0));
  dynamic $soleOfficerSeatWithoutKiller = (truth((get($luck, "status") == "unavailable"))
      ? absent
      : both(both($fixedAuthorityCount, () => ($natalKind == "正官")), () => $singleNatalSeat));
  dynamic $soleKillerSeatWithoutOfficer = (truth((get($luck, "status") == "unavailable"))
      ? absent
      : both(both($fixedAuthorityCount, () => ($natalKind == "七杀")), () => $singleNatalSeat));
  dynamic $twoNatalOfficerSeatsWithoutKiller = (truth((get($luck, "status") == "unavailable"))
      ? absent
      : both(
          both(both($fixedAuthorityCount, () => ($natalKind == "正官")), () => (get($natalSeats, "size") == 2)),
          () => (get($natalVisibleSeats, "size") == 2),
        ));
  dynamic $multiplePureNatalKillerSeats = (truth((get($luck, "status") == "unavailable"))
      ? absent
      : both(
          both(
            both((get($luck, "status") == "confirmed"), () => ($natalKind == "七杀")),
            () => relation(get($natalVisibleSeats, "size"), ">=", 2),
          ),
          () => (get($differentKind, "length") == 0),
        ));
  return <String, dynamic>{
    "profile": $profile,
    "verifiedFemaleArchive": true,
    "dayMaster": $dayMaster,
    "yearPillar": $yearPillar,
    "luckStatus": get($luck, "status"),
    "luckPillar": (truth((get($luck, "status") == "confirmed")) ? get($luck, "pillar") : absent),
    "natalPattern": $natalPattern,
    "natalKind": $natalKind,
    "nativePositions": $native,
    "phaseEvidence": $phaseEvidence,
    "natalProsperityCandidate": callFn(booleanFn, <dynamic>[
      both(
        $natalKind,
        () => invoke($phaseEvidence, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return either(get($row, "monthSupport"), () => get($row, "hourOnlySupport"));
          },
        ]),
      ),
    ]),
    "sameKind": $sameKind,
    "differentKind": $differentKind,
    "annualOppositeCandidate": invoke($openDifferentKind, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "column") == "annual");
      },
    ]),
    "luckOppositeCandidate": (truth((get($luck, "status") == "unavailable"))
        ? absent
        : invoke($openDifferentKind, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "column") == "decadal");
            },
          ])),
    "luckSeasonRemainderOpposite": (truth((get($luck, "status") == "unavailable"))
        ? absent
        : callFn(booleanFn, <dynamic>[$continuedSeasonOfficer])),
    "continuedSeasonOfficer": $continuedSeasonOfficer,
    "twoOfficerSeatsWithoutKiller": $twoOfficerSeatsWithoutKiller,
    "soleOfficerSeatWithoutKiller": $soleOfficerSeatWithoutKiller,
    "soleKillerSeatWithoutOfficer": $soleKillerSeatWithoutOfficer,
    "twoNatalOfficerSeatsWithoutKiller": $twoNatalOfficerSeatsWithoutKiller,
    "multiplePureNatalKillerSeats": $multiplePureNatalKillerSeats,
    "useVerified": false,
    "effectiveMixVerified": false,
  };
  return absent;
}
