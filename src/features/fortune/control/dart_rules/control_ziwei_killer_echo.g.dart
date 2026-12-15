// GENERATED from src/features/fortune/control/ziwei-killer-echo.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v38_ziwei_killer_echo_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v38_ziwei_killer_echo_zodiacBranch = (dynamic self, List argv) {
  dynamic $year = arg(argv, 0);
  return get(v38_ziwei_killer_echo_branches, keyOf(remainder(plus(remainder(($year - 4), 12), 12), 12)));
};
dynamic v38_ziwei_killer_echo_quanshuKillerEchoPolicy = <String, dynamic>{
  "profile": "quanshu-killer-echo-life-year-v1",
  "anchor": "natal-life-and-two-trines-with-annual-yang-tuo-both-off-palace",
  "verse": "same-annual-and-two-limit-fragment-around-native-qisha-with-a-guarding-limit",
  "grades": "volume3-explicit-source-table-does-not-resolve-prose-fallen-clause",
  "taboo": "birth-stem-and-annual-stem-extension-candidate-separated",
  "support": "named-stars-tested-around-life-and-killer-without-rescue-score",
};
dynamic v38_ziwei_killer_echo_quanshuKillerEcho(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $annual = arg(argv, 1);
  dynamic $annualBranch = arg(argv, 2);
  dynamic $limits = arg(argv, 3);
  if (truth((get($annual, "ready") != true))) {
    return <String, dynamic>{"ready": false, "reason": "unverified_annual_frame"};
  }
  dynamic $birthYearBranch = callFn(v38_ziwei_killer_echo_zodiacBranch, <dynamic>[get($annual, "birthYear")]);
  if ((truth(($birthYearBranch != get(get(get(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1)))) ||
      truth(($annualBranch != callFn(v38_ziwei_killer_echo_zodiacBranch, <dynamic>[get($annual, "lunarYear")]))))) {
    return <String, dynamic>{"ready": false, "reason": "inconsistent_year_branch"};
  }
  dynamic $uniqueBranch = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    dynamic $includeMinor = defaultValue(arg(argv, 1), () => false);
    dynamic $placements = invoke(get($natal, "palaces"), "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $palace = arg(argv, 0);
        return invoke(
          <dynamic>["majorStars", "minorStars", "adjectiveStars"],
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $layer = arg(argv, 0);
              return invoke(
                invoke(get($palace, keyOf($layer)), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "name") == $star);
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    return <String, dynamic>{"branch": get($palace, "earthlyBranch"), "layer": $layer};
                  },
                ],
              );
            },
          ],
        );
      },
    ]);
    dynamic $placement = (truth((get($placements, "length") == 1)) ? get($placements, keyOf(0)) : absent);
    return ((truth((maybeGet($placement, "layer") == "majorStars")) ||
            (truth($includeMinor) && truth((maybeGet($placement, "layer") == "minorStars"))))
        ? get($placement, "branch")
        : absent);
    return absent;
  };
  dynamic $killerBranch = invoke(
    callFn(v30_ziwei_quanshu_quanshuVerifiedMajorPositions, <dynamic>[$uniqueBranch]),
    "get",
    <dynamic>["七杀"],
  );
  if (!truth($killerBranch)) {
    return <String, dynamic>{"ready": false, "reason": "unverified_killer_position"};
  }
  final temp1 = $annual;
  dynamic $lifeBranch = get(temp1, "lifeBranch");
  dynamic $annualQingyangBranch = get(temp1, "annualQingyangBranch");
  dynamic $annualTuoluoBranch = get(temp1, "annualTuoluoBranch");
  dynamic $at = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    return <String, dynamic>{
      "lifeRelation": callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[$lifeBranch, $branch]),
      "killerRelation": callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[$killerBranch, $branch]),
      "annualRelation": callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[$annualBranch, $branch]),
    };
  };
  dynamic $positioned = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    dynamic $branch = arg(argv, 1);
    return <String, dynamic>{
      "star": $star,
      "branch": $branch,
      ...fields((truth($branch) ? callFn($at, <dynamic>[$branch]) : <String, dynamic>{})),
    };
  };
  dynamic $yang = callFn($positioned, <dynamic>["擎羊", $annualQingyangBranch]);
  dynamic $tuo = callFn($positioned, <dynamic>["陀罗", $annualTuoluoBranch]);
  dynamic $offPalace = (dynamic self, List argv) {
    dynamic $relation = arg(argv, 0);
    return either(($relation == "冲"), () => ($relation == "三合"));
  };
  dynamic $jointAnnualContact = either(
    both((get($yang, "lifeRelation") == "冲"), () => (get($tuo, "lifeRelation") == "三合")),
    () => both((get($tuo, "lifeRelation") == "冲"), () => (get($yang, "lifeRelation") == "三合")),
  );
  dynamic $killerLifeRelation = get(callFn($at, <dynamic>[$killerBranch]), "lifeRelation");
  dynamic $limitBranch = (dynamic self, List argv) {
    dynamic $index = arg(argv, 0);
    return maybeGet(
      invoke(get($natal, "palaces"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $palace = arg(argv, 0);
          return (get($palace, "index") == $index);
        },
      ]),
      "earthlyBranch",
    );
  };
  dynamic $sourceMinor = callFn(v30_ziwei_quanshu_quanshuMinorLimit, <dynamic>[
    $birthYearBranch,
    get($natal, "gender"),
    plus((get($annual, "lunarYear") - get($annual, "birthYear")), 1),
  ]);
  dynamic $archiveMinor = callFn($limitBranch, <dynamic>[maybeGet($limits, "minorIndex")]);
  dynamic $sourceMinorVerified = ((truth($sourceMinor) && truth($archiveMinor))
      ? ($archiveMinor == get($sourceMinor, "branch"))
      : absent);
  dynamic $verseSeats = invoke(
    <dynamic>[
      <dynamic>["yearly", $annualBranch],
      <dynamic>[
        "decadal",
        callFn($limitBranch, <dynamic>[maybeGet($limits, "decadalIndex")]),
      ],
      <dynamic>["minor", (truth(($sourceMinorVerified == true)) ? $archiveMinor : absent)],
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp2 = valuesOf(arg(argv, 0)).toList();
        dynamic $scope = arg(temp2, 0);
        dynamic $branch = arg(temp2, 1);
        return <String, dynamic>{
          "scope": $scope,
          "branch": $branch,
          "killerRelation": (truth($branch) ? get(callFn($at, <dynamic>[$branch]), "killerRelation") : absent),
        };
      },
    ],
  );
  dynamic $versePlacements = invoke($verseSeats, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return get($row, "killerRelation");
    },
  ]);
  dynamic $supportedNatal = either(($killerLifeRelation == "守"), () => ($killerLifeRelation == "三合"));
  dynamic $annualBladesAtKiller = both(
    callFn($offPalace, <dynamic>[get($yang, "killerRelation")]),
    () => callFn($offPalace, <dynamic>[get($tuo, "killerRelation")]),
  );
  dynamic $actualLimitEchoCandidate =
      (((!truth($supportedNatal) || !truth($annualBladesAtKiller)) ||
          truth(invoke($versePlacements, "includes", <dynamic>["其他"])))
      ? false
      : (truth(invoke($versePlacements, "includes", <dynamic>[absent]))
            ? absent
            : invoke(invoke($verseSeats, "slice", <dynamic>[1]), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "killerRelation") == "守");
                },
              ])));
  dynamic $flowQishaBranches = callFn(v39_ziwei_body_limit_encounters_jielanFlowShaBranches, <dynamic>[$annualBranch]);
  dynamic $verifiedSeats = invoke($verseSeats, "slice", <dynamic>[1]);
  dynamic $qishaGuards = invoke($verifiedSeats, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "killerRelation") == "守");
    },
  ]);
  dynamic $sourceJiaGui = both(
    both(
      both(
        both(
          both(
            both((get($annual, "birthStem") == "甲"), () => (get($annual, "annualStem") == "癸")),
            () => (get($annual, "tuoluoBranch") == "丑"),
          ),
          () => ($annualQingyangBranch == get($annual, "tuoluoBranch")),
        ),
        () => invoke(<dynamic>["守", "冲", "三合"], "includes", <dynamic>[fallback(get($yang, "lifeRelation"), () => "")]),
      ),
      () => $supportedNatal,
    ),
    () => (maybeInvoke($flowQishaBranches, "includes", <dynamic>[$killerBranch]) == true),
  );
  dynamic $jielanJiaGuiKillerEchoCandidate = both(
    $sourceJiaGui,
    () => (truth(relation(get($qishaGuards, "length"), ">", 0))
        ? true
        : (truth(
                invoke($verifiedSeats, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "killerRelation") == absent);
                  },
                ]),
              )
              ? absent
              : false)),
  );
  dynamic $sheepInMaoYou = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    return invoke("卯酉", "includes", <dynamic>[$branch]);
  };
  dynamic $taboo = (dynamic self, List argv) {
    dynamic $stem = arg(argv, 0);
    dynamic $layer = arg(argv, 1);
    final temp3 = invoke(callFn(v30_ziwei_quanshu_quanshuTransformations, <dynamic>[$stem]), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "kind") == "忌");
      },
    ]);
    dynamic $star = get(temp3, "star");
    dynamic $branch = callFn($uniqueBranch, <dynamic>[$star, true]);
    return <String, dynamic>{
      ...fields(callFn($positioned, <dynamic>[$star, $branch])),
      "layer": $layer,
      "stem": $stem,
      "atAnnualQingyang": (truth($branch) ? ($branch == $annualQingyangBranch) : absent),
      "atAnnualTuoluo": (truth($branch) ? ($branch == $annualTuoluoBranch) : absent),
    };
    return absent;
  };
  dynamic $support = callFn(v35_ziwei_source_support_readQuanshuSupportNatal, <dynamic>[$natal]);
  dynamic $auxiliaryPositions = (truth(get($support, "ready"))
      ? invoke(
          invoke(get($support, "sourcePositions"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return invoke(<dynamic>["左辅", "右弼", "文昌", "文曲", "魁钺组"], "includes", <dynamic>[get($row, "star")]);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn($positioned, <dynamic>[get($row, "star"), get($row, "branch")]);
            },
          ],
        )
      : absent);
  return <String, dynamic>{
    "ready": true,
    "profile": get(v38_ziwei_killer_echo_quanshuKillerEchoPolicy, "profile"),
    "lunarYear": get($annual, "lunarYear"),
    "annualStem": get($annual, "annualStem"),
    "annualBranch": $annualBranch,
    "lifeBranch": $lifeBranch,
    "birthYearBranch": $birthYearBranch,
    "birthHour": get(get(get(get($natal, "rawDates"), "chineseDate"), "hourly"), keyOf(1)),
    "killerBranch": $killerBranch,
    "killerLifeRelation": $killerLifeRelation,
    "killerSourceSeatVerified": true,
    "killerGrade": callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>["七杀", $killerBranch]),
    "annualYangTuo": <dynamic>[
      <String, dynamic>{
        ...fields($yang),
        "grade": callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>[get($yang, "star"), $annualQingyangBranch]),
      },
      <String, dynamic>{
        ...fields($tuo),
        "grade": callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>[get($tuo, "star"), $annualTuoluoBranch]),
      },
    ],
    "jointAnnualContact": $jointAnnualContact,
    "verseSeats": $verseSeats,
    "actualLimitEchoCandidate": $actualLimitEchoCandidate,
    "natalQingyangBranch": get($annual, "qingyangBranch"),
    "sourceMinor": both(
      $sourceMinor,
      () => <String, dynamic>{...fields($sourceMinor), "verified": $sourceMinorVerified},
    ),
    "jielanFlowShaProfile": get(v39_ziwei_body_limit_encounters_quanshuBodyLimitEncounterPolicy, "jielanFlowSha"),
    "jielanJiaGuiKillerEchoCandidate": $jielanJiaGuiKillerEchoCandidate,
    "jielanJiaGuiKillerEchoWitness": (truth(($jielanJiaGuiKillerEchoCandidate == true))
        ? <String, dynamic>{
            "birthStem": get($annual, "birthStem"),
            "annualStem": get($annual, "annualStem"),
            "lifeBranch": $lifeBranch,
            "killerBranch": $killerBranch,
            "sharedShaBranch": $annualQingyangBranch,
            "shaLifeRelation": get($yang, "lifeRelation"),
            "flowQishaBranches": $flowQishaBranches,
            "guards": invoke($qishaGuards, "map", <dynamic>[
              (dynamic self, List argv) {
                final temp4 = arg(argv, 0);
                dynamic $scope = get(temp4, "scope");
                dynamic $branch = get(temp4, "branch");
                return <String, dynamic>{"scope": $scope, "branch": $branch};
              },
            ]),
          }
        : absent),
    "natalQingyangInMaoYou": callFn($sheepInMaoYou, <dynamic>[get($annual, "qingyangBranch")]),
    "annualQingyangInMaoYou": callFn($sheepInMaoYou, <dynamic>[$annualQingyangBranch]),
    "lifeInMaoYou": callFn($sheepInMaoYou, <dynamic>[$lifeBranch]),
    "tabooPositions": <dynamic>[
      callFn($taboo, <dynamic>[get($annual, "birthStem"), "natal"]),
      callFn($taboo, <dynamic>[get($annual, "annualStem"), "annual_candidate"]),
    ],
    "rescuePositions": <dynamic>[
      callFn($positioned, <dynamic>[
        "紫微",
        callFn($uniqueBranch, <dynamic>["紫微"]),
      ]),
      callFn($positioned, <dynamic>[
        "天相",
        callFn($uniqueBranch, <dynamic>["天相"]),
      ]),
      <String, dynamic>{
        ...fields(callFn($positioned, <dynamic>["禄存", get($annual, "lucunBranch")])),
        "layer": "natal",
      },
      <String, dynamic>{
        ...fields(callFn($positioned, <dynamic>["禄存", get($annual, "annualLucunBranch")])),
        "layer": "annual",
      },
    ],
    "auxiliaryPositions": $auxiliaryPositions,
  };
  return absent;
}
