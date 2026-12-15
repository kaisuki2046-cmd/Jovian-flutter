// GENERATED from src/features/fortune/control/ziwei-body-limit-encounters.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v39_ziwei_body_limit_encounters_all = (dynamic self, List argv) {
  dynamic $states = arg(argv, 0);
  return (truth(invoke($states, "includes", <dynamic>[false]))
      ? false
      : (truth(invoke($states, "includes", <dynamic>[absent])) ? absent : true));
};
dynamic v39_ziwei_body_limit_encounters_any = (dynamic self, List argv) {
  dynamic $states = arg(argv, 0);
  return (truth(invoke($states, "includes", <dynamic>[true]))
      ? true
      : (truth(invoke($states, "includes", <dynamic>[absent])) ? absent : false));
};
dynamic v39_ziwei_body_limit_encounters_invert = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return (truth(($value == absent)) ? absent : (!truth($value)));
};
dynamic v39_ziwei_body_limit_encounters_relation = (dynamic self, List argv) {
  dynamic $from = arg(argv, 0);
  dynamic $to = arg(argv, 1);
  return ((truth($from) && truth($to))
      ? callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[$from, $to])
      : absent);
};
dynamic v39_ziwei_body_limit_encounters_guarded = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return (truth(($value == absent)) ? absent : ($value == "守"));
};
dynamic v39_ziwei_body_limit_encounters_visible = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return (truth(($value == absent)) ? absent : invoke(<dynamic>["守", "冲", "三合"], "includes", <dynamic>[$value]));
};
dynamic v39_ziwei_body_limit_encounters_isRelation = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  dynamic $expected = arg(argv, 1);
  return (truth(($value == absent)) ? absent : ($value == $expected));
};
dynamic v39_ziwei_body_limit_encounters_jielanFlowSha = <String, dynamic>{
  "寅午戌": "亥子丑",
  "亥卯未": "申酉戌",
  "申子辰": "巳午未",
  "巳酉丑": "寅卯辰",
};
dynamic v39_ziwei_body_limit_encounters_quanshuBodyLimitEncounterPolicy = <String, dynamic>{
  "profile": "quanshu-tanlang-qisha-limit-encounters-v1",
  "bodyLife": "two-active-limits-with-a-guard-and-a-separate-verified-life-body-assignment",
  "bodyLifeAspects": "distinct-active-limits-assign-one-trine-and-one-opposition-to-verified-life-and-body",
  "flowingSha": "volume-three-annual-blade-and-tuo-positions-separate-from-natal-overlap",
  "jielanFlowSha": "jielan-four-annual-directional-sha-groups-v1",
  "annualTiger": "volume-two-yearly-white-tiger-in-the-actual-qisha-limit-seat",
  "imperialLu": "ziwei-and-four-labelled-lu-coordinate-candidates",
  "tanlang": "actual-limit-guard-plus-verified-tianxing-and-one-taboo-layer",
};
dynamic v39_ziwei_body_limit_encounters_jielanFlowShaBranches(dynamic self, List argv) {
  dynamic $annualBranch = arg(argv, 0);
  dynamic $group = both(
    (get($annualBranch, "length") == 1),
    () => invoke(
      invoke(objectClass, "entries", <dynamic>[v39_ziwei_body_limit_encounters_jielanFlowSha]),
      "find",
      <dynamic>[
        (dynamic self, List argv) {
          final temp1 = valuesOf(arg(argv, 0)).toList();
          dynamic $branches = arg(temp1, 0);
          return invoke($branches, "includes", <dynamic>[$annualBranch]);
        },
      ],
    ),
  );
  return (truth($group) ? <dynamic>[...valuesOf(get($group, keyOf(1)))] : absent);
  return absent;
}

dynamic v39_ziwei_body_limit_encounters_quanshuBodyLimitEncounters(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $yearIndex = arg(argv, 1);
  dynamic $limits = arg(argv, 2);
  if (!truth(get($limits, "ready"))) {
    return <String, dynamic>{"ready": false};
  }
  final temp2 = $limits;
  dynamic $lunarYear = get(temp2, "lunarYear");
  dynamic $annualBranch = get(temp2, "annualBranch");
  dynamic $birthStem = get(temp2, "birthStem");
  dynamic $natalLucunBranch = get(temp2, "natalLucunBranch");
  dynamic $principalPositions = get(temp2, "principalPositions");
  dynamic $decadalBranch = (truth((maybeGet(get($limits, "sourceDecadal"), "verified") == true))
      ? get(get($limits, "sourceDecadal"), "branch")
      : absent);
  dynamic $minorBranch = (truth((maybeGet(get($limits, "sourceMinor"), "verified") == true))
      ? get(get($limits, "sourceMinor"), "branch")
      : absent);
  dynamic $annualStem = get("甲乙丙丁戊己庚辛壬癸", keyOf(remainder(plus($lunarYear, 6), 10)));
  dynamic $annualLuYangTuo = callFn(v30_ziwei_quanshu_quanshuLuYangTuo, <dynamic>[$annualStem]);
  dynamic $natalLuYangTuo = callFn(v30_ziwei_quanshu_quanshuLuYangTuo, <dynamic>[$birthStem]);
  dynamic $principal = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    return maybeGet(
      invoke($principalPositions, "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "star") == $star);
        },
      ]),
      "branch",
    );
  };
  dynamic $verifiedMajors = callFn(v30_ziwei_quanshu_quanshuVerifiedMajorPositions, <dynamic>[
    (dynamic self, List argv) {
      dynamic $star = arg(argv, 0);
      dynamic $branch = callFn($principal, <dynamic>[$star]);
      return (truth(
            maybeInvoke(
              maybeGet(
                invoke(get($natal, "palaces"), "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $palace = arg(argv, 0);
                    return (get($palace, "earthlyBranch") == $branch);
                  },
                ]),
                "majorStars",
              ),
              "some",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "name") == $star);
                },
              ],
            ),
          )
          ? $branch
          : absent);
      return absent;
    },
  ]);
  dynamic $locate = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    return (truth(invoke($verifiedMajors, "has", <dynamic>[$star]))
        ? invoke($verifiedMajors, "get", <dynamic>[$star])
        : callFn($principal, <dynamic>[$star]));
  };
  dynamic $target = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    return <String, dynamic>{
      "branch": $branch,
      "annual": callFn(v39_ziwei_body_limit_encounters_relation, <dynamic>[$branch, $annualBranch]),
      "decadal": callFn(v39_ziwei_body_limit_encounters_relation, <dynamic>[$branch, $decadalBranch]),
      "minor": callFn(v39_ziwei_body_limit_encounters_relation, <dynamic>[$branch, $minorBranch]),
    };
  };
  dynamic $limitGuard = (dynamic self, List argv) {
    dynamic $row = arg(argv, 0);
    return callFn(v39_ziwei_body_limit_encounters_any, <dynamic>[
      <dynamic>[
        callFn(v39_ziwei_body_limit_encounters_guarded, <dynamic>[get($row, "decadal")]),
        callFn(v39_ziwei_body_limit_encounters_guarded, <dynamic>[get($row, "minor")]),
      ],
    ]);
  };
  dynamic $transformation = (dynamic self, List argv) {
    dynamic $stem = arg(argv, 0);
    dynamic $kind = arg(argv, 1);
    dynamic $star = get(
      invoke(callFn(v30_ziwei_quanshu_quanshuTransformations, <dynamic>[$stem]), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "kind") == $kind);
        },
      ]),
      "star",
    );
    return <String, dynamic>{
      "star": $star,
      "branch": callFn($locate, <dynamic>[$star]),
    };
    return absent;
  };
  dynamic $tanlang = callFn($target, <dynamic>[
    callFn($locate, <dynamic>["贪狼"]),
  ]);
  dynamic $tanlangGuarded = callFn($limitGuard, <dynamic>[$tanlang]);
  dynamic $tianxing = callFn(v30_ziwei_quanshu_quanshuTianxingCondition, <dynamic>[$natal, $yearIndex]);
  dynamic $tianxingBranch = (truth(get($tianxing, "ready")) ? get($tianxing, "tianxingBranch") : absent);
  dynamic $tanlangXing = callFn(v39_ziwei_body_limit_encounters_relation, <dynamic>[
    get($tanlang, "branch"),
    $tianxingBranch,
  ]);
  dynamic $taboos = invoke(
    <dynamic>[
      <String, dynamic>{
        "label": "生年干化忌",
        ...fields(callFn($transformation, <dynamic>[$birthStem, "忌"])),
      },
      <String, dynamic>{
        "label": "流年干化忌候选",
        ...fields(callFn($transformation, <dynamic>[$annualStem, "忌"])),
      },
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          "relation": callFn(v39_ziwei_body_limit_encounters_relation, <dynamic>[
            get($tanlang, "branch"),
            get($row, "branch"),
          ]),
        };
      },
    ],
  );
  dynamic $tanlangXingAtLimit = callFn(v39_ziwei_body_limit_encounters_all, <dynamic>[
    <dynamic>[
      $tanlangGuarded,
      callFn(v39_ziwei_body_limit_encounters_visible, <dynamic>[$tanlangXing]),
    ],
  ]);
  dynamic $natalTaboo = get($taboos, keyOf(0));
  dynamic $nativeYangTuo = invoke(get($limits, "verifiedNatalYangTuo"), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return <String, dynamic>{
        ...fields($row),
        "relation": callFn(v39_ziwei_body_limit_encounters_relation, <dynamic>[
          get($tanlang, "branch"),
          get($row, "branch"),
        ]),
      };
    },
  ]);
  final temp3 = valuesOf($nativeYangTuo).toList();
  dynamic $nativeYang = arg(temp3, 0);
  dynamic $tanlangMingNatalYangJiAspectCandidate = callFn(v39_ziwei_body_limit_encounters_all, <dynamic>[
    <dynamic>[
      $tanlangGuarded,
      (truth((get($tanlang, "branch") == absent))
          ? absent
          : invoke(<dynamic>["巳", "亥"], "includes", <dynamic>[get($tanlang, "branch")])),
      ((truth((get($natalTaboo, "branch") == absent)) || truth((get($nativeYang, "branch") == absent)))
          ? absent
          : (get($natalTaboo, "branch") == get($nativeYang, "branch"))),
      (truth((get($nativeYang, "relation") == absent))
          ? absent
          : invoke(<dynamic>["冲", "三合"], "includes", <dynamic>[get($nativeYang, "relation")])),
    ],
  ]);
  dynamic $tanlangMingNatalYangJiAspectWitness = (truth(($tanlangMingNatalYangJiAspectCandidate == true))
      ? <String, dynamic>{
          "tanlangBranch": get($tanlang, "branch"),
          "birthStem": $birthStem,
          "yangBranch": get($nativeYang, "branch"),
          "tabooStar": get($natalTaboo, "star"),
          "relation": get($nativeYang, "relation"),
        }
      : absent);
  dynamic $tanlangMingXingJiAliasesCandidate = callFn(v39_ziwei_body_limit_encounters_all, <dynamic>[
    <dynamic>[
      $tanlangGuarded,
      ...valuesOf(
        invoke($nativeYangTuo, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v39_ziwei_body_limit_encounters_visible, <dynamic>[get($row, "relation")]);
          },
        ]),
      ),
    ],
  ]);
  dynamic $tanlangMingXingJiAliasesWitness = (truth(($tanlangMingXingJiAliasesCandidate == true))
      ? <String, dynamic>{"branch": get($tanlang, "branch"), "yangTuo": $nativeYangTuo}
      : absent);
  dynamic $tanlangMingNatalYangTuoJiCandidate = callFn(v39_ziwei_body_limit_encounters_all, <dynamic>[
    <dynamic>[
      $tanlangGuarded,
      (truth((get($tanlang, "branch") == absent))
          ? absent
          : invoke(<dynamic>["巳", "亥"], "includes", <dynamic>[get($tanlang, "branch")])),
      ...valuesOf(
        invoke($nativeYangTuo, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v39_ziwei_body_limit_encounters_visible, <dynamic>[get($row, "relation")]);
          },
        ]),
      ),
      callFn(v39_ziwei_body_limit_encounters_visible, <dynamic>[get($natalTaboo, "relation")]),
    ],
  ]);
  dynamic $tanlangMingNatalYangTuoJiWitness = (truth(($tanlangMingNatalYangTuoJiCandidate == true))
      ? <String, dynamic>{
          "branch": get($tanlang, "branch"),
          "birthStem": $birthStem,
          "yangTuo": $nativeYangTuo,
          "taboo": $natalTaboo,
        }
      : absent);
  dynamic $qisha = callFn($target, <dynamic>[
    callFn($locate, <dynamic>["七杀"]),
  ]);
  dynamic $qishaGrade = (truth(get($qisha, "branch"))
      ? callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>["七杀", get($qisha, "branch")])
      : absent);
  dynamic $qishaGuarded = callFn($limitGuard, <dynamic>[$qisha]);
  dynamic $bodyNatal = callFn(v40_ziwei_body_limits_readQuanshuBodyNatal, <dynamic>[$natal]);
  dynamic $life = callFn($target, <dynamic>[
    (truth(get($bodyNatal, "ready")) ? get($bodyNatal, "lifeBranch") : absent),
  ]);
  dynamic $body = callFn($target, <dynamic>[
    (truth(get($bodyNatal, "ready")) ? get($bodyNatal, "bodyBranch") : absent),
  ]);
  dynamic $lifeBodySame = ((truth((get($life, "branch") == absent)) || truth((get($body, "branch") == absent)))
      ? absent
      : (get($life, "branch") == get($body, "branch")));
  dynamic $qishaLife = callFn(v39_ziwei_body_limit_encounters_relation, <dynamic>[
    get($qisha, "branch"),
    get($life, "branch"),
  ]);
  dynamic $qishaBody = callFn(v39_ziwei_body_limit_encounters_relation, <dynamic>[
    get($qisha, "branch"),
    get($body, "branch"),
  ]);
  dynamic $limitsAttend = (dynamic self, List argv) {
    dynamic $decadal = arg(argv, 0);
    dynamic $minor = arg(argv, 1);
    return callFn(v39_ziwei_body_limit_encounters_all, <dynamic>[
      <dynamic>[
        callFn(v39_ziwei_body_limit_encounters_visible, <dynamic>[$decadal]),
        callFn(v39_ziwei_body_limit_encounters_visible, <dynamic>[$minor]),
        callFn(v39_ziwei_body_limit_encounters_any, <dynamic>[
          <dynamic>[
            callFn(v39_ziwei_body_limit_encounters_guarded, <dynamic>[$decadal]),
            callFn(v39_ziwei_body_limit_encounters_guarded, <dynamic>[$minor]),
          ],
        ]),
      ],
    ]);
  };
  dynamic $qishaAtLifeOrBody = callFn(v39_ziwei_body_limit_encounters_any, <dynamic>[
    <dynamic>[
      callFn(v39_ziwei_body_limit_encounters_guarded, <dynamic>[$qishaLife]),
      callFn(v39_ziwei_body_limit_encounters_guarded, <dynamic>[$qishaBody]),
    ],
  ]);
  dynamic $qishaBodyLife = callFn(v39_ziwei_body_limit_encounters_all, <dynamic>[
    <dynamic>[
      $qishaAtLifeOrBody,
      callFn(v39_ziwei_body_limit_encounters_any, <dynamic>[
        <dynamic>[
          callFn($limitsAttend, <dynamic>[get($life, "decadal"), get($body, "minor")]),
          callFn($limitsAttend, <dynamic>[get($body, "decadal"), get($life, "minor")]),
        ],
      ]),
    ],
  ]);
  dynamic $lifeTarget = <String, dynamic>{"label": "命宫", ...fields($life)};
  dynamic $bodyTarget = <String, dynamic>{"label": "身宫", ...fields($body)};
  dynamic $sharedTarget = <String, dynamic>{"label": "身命同宫", ...fields($life)};
  dynamic $aspectPairs = (truth(($lifeBodySame == true))
      ? <dynamic>[
          <dynamic>[$sharedTarget, $sharedTarget],
        ]
      : <dynamic>[
          <dynamic>[$lifeTarget, $bodyTarget],
          <dynamic>[$bodyTarget, $lifeTarget],
        ]);
  dynamic $bodyLifeAspects = invoke($aspectPairs, "map", <dynamic>[
    (dynamic self, List argv) {
      final temp4 = valuesOf(arg(argv, 0)).toList();
      dynamic $decadalTarget = arg(temp4, 0);
      dynamic $minorTarget = arg(temp4, 1);
      dynamic $decadalRelation = get($decadalTarget, "decadal");
      dynamic $minorRelation = get($minorTarget, "minor");
      return <String, dynamic>{
        "decadal": <String, dynamic>{
          "target": get($decadalTarget, "label"),
          "targetBranch": get($decadalTarget, "branch"),
          "branch": $decadalBranch,
          "relation": $decadalRelation,
        },
        "minor": <String, dynamic>{
          "target": get($minorTarget, "label"),
          "targetBranch": get($minorTarget, "branch"),
          "branch": $minorBranch,
          "relation": $minorRelation,
        },
        "candidate": callFn(v39_ziwei_body_limit_encounters_any, <dynamic>[
          <dynamic>[
            callFn(v39_ziwei_body_limit_encounters_all, <dynamic>[
              <dynamic>[
                callFn(v39_ziwei_body_limit_encounters_isRelation, <dynamic>[$decadalRelation, "三合"]),
                callFn(v39_ziwei_body_limit_encounters_isRelation, <dynamic>[$minorRelation, "冲"]),
              ],
            ]),
            callFn(v39_ziwei_body_limit_encounters_all, <dynamic>[
              <dynamic>[
                callFn(v39_ziwei_body_limit_encounters_isRelation, <dynamic>[$decadalRelation, "冲"]),
                callFn(v39_ziwei_body_limit_encounters_isRelation, <dynamic>[$minorRelation, "三合"]),
              ],
            ]),
          ],
        ]),
      };
      return absent;
    },
  ]);
  dynamic $distinctLimits = ((truth(($decadalBranch == absent)) || truth(($minorBranch == absent)))
      ? absent
      : ($decadalBranch != $minorBranch));
  dynamic $qishaBodyLifeAspectCandidate = callFn(v39_ziwei_body_limit_encounters_all, <dynamic>[
    <dynamic>[
      $qishaAtLifeOrBody,
      $distinctLimits,
      callFn(v39_ziwei_body_limit_encounters_any, <dynamic>[
        invoke($bodyLifeAspects, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get($row, "candidate");
          },
        ]),
      ]),
    ],
  ]);
  dynamic $ziweiBranch = callFn($locate, <dynamic>["紫微"]);
  dynamic $qishaZiwei = callFn(v39_ziwei_body_limit_encounters_relation, <dynamic>[
    get($qisha, "branch"),
    $ziweiBranch,
  ]);
  dynamic $verifiedNatalLucun =
      (truth(
        maybeInvoke(
          maybeGet(
            invoke(get($natal, "palaces"), "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $palace = arg(argv, 0);
                return (get($palace, "earthlyBranch") == $natalLucunBranch);
              },
            ]),
            "minorStars",
          ),
          "some",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $star = arg(argv, 0);
              return (get($star, "name") == "禄存");
            },
          ],
        ),
      )
      ? $natalLucunBranch
      : absent);
  dynamic $lu = invoke(
    <dynamic>[
      <String, dynamic>{"label": "本命禄存", "star": "禄存", "branch": $verifiedNatalLucun},
      <String, dynamic>{"label": "流年禄存", "star": "禄存", "branch": get($annualLuYangTuo, "lucunBranch")},
      <String, dynamic>{
        "label": "生年干化禄",
        ...fields(callFn($transformation, <dynamic>[$birthStem, "禄"])),
      },
      <String, dynamic>{
        "label": "流年干化禄候选",
        ...fields(callFn($transformation, <dynamic>[$annualStem, "禄"])),
      },
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          "relation": callFn(v39_ziwei_body_limit_encounters_relation, <dynamic>[
            get($qisha, "branch"),
            get($row, "branch"),
          ]),
        };
      },
    ],
  );
  dynamic $imperialLu = callFn(v39_ziwei_body_limit_encounters_all, <dynamic>[
    <dynamic>[
      callFn(v39_ziwei_body_limit_encounters_visible, <dynamic>[$qishaZiwei]),
      callFn(v39_ziwei_body_limit_encounters_any, <dynamic>[
        invoke($lu, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v39_ziwei_body_limit_encounters_visible, <dynamic>[get($row, "relation")]);
          },
        ]),
      ]),
    ],
  ]);
  dynamic $qishaImperialLuBodyLifeConflictCandidate = callFn(v39_ziwei_body_limit_encounters_all, <dynamic>[
    <dynamic>[
      $qishaGuarded,
      $qishaBodyLifeAspectCandidate,
      callFn(v39_ziwei_body_limit_encounters_guarded, <dynamic>[$qishaZiwei]),
      callFn(v39_ziwei_body_limit_encounters_guarded, <dynamic>[
        callFn(v39_ziwei_body_limit_encounters_relation, <dynamic>[get($qisha, "branch"), $verifiedNatalLucun]),
      ]),
    ],
  ]);
  dynamic $qishaImperialLuBodyLifeConflictWitness = (truth(($qishaImperialLuBodyLifeConflictCandidate == true))
      ? <String, dynamic>{
          "branch": get($qisha, "branch"),
          "ziweiBranch": $ziweiBranch,
          "lucunBranch": $verifiedNatalLucun,
          "limits": invoke($bodyLifeAspects, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "candidate") == true);
            },
          ]),
        }
      : absent);
  dynamic $flowSha = invoke(
    <dynamic>[
      <String, dynamic>{
        "star": "流年擎羊",
        "branch": get($annualLuYangTuo, "qingyangBranch"),
        "natalBranch": get($natalLuYangTuo, "qingyangBranch"),
      },
      <String, dynamic>{
        "star": "流年陀罗",
        "branch": get($annualLuYangTuo, "tuoluoBranch"),
        "natalBranch": get($natalLuYangTuo, "tuoluoBranch"),
      },
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          "relation": callFn(v39_ziwei_body_limit_encounters_relation, <dynamic>[
            get($qisha, "branch"),
            get($row, "branch"),
          ]),
          "repeatsNatal": (get($row, "branch") == get($row, "natalBranch")),
        };
      },
    ],
  );
  dynamic $flowShaSeen = callFn(v39_ziwei_body_limit_encounters_any, <dynamic>[
    invoke($flowSha, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return callFn(v39_ziwei_body_limit_encounters_visible, <dynamic>[get($row, "relation")]);
      },
    ]),
  ]);
  dynamic $jielanShaBranches = callFn(v39_ziwei_body_limit_encounters_jielanFlowShaBranches, <dynamic>[$annualBranch]);
  dynamic $jielanShaAtMinor = ((truth($jielanShaBranches) && truth($minorBranch))
      ? invoke($jielanShaBranches, "includes", <dynamic>[$minorBranch])
      : absent);
  dynamic $qishaJielanMinorFlowShaCandidate = callFn(v39_ziwei_body_limit_encounters_all, <dynamic>[
    <dynamic>[
      callFn(v39_ziwei_body_limit_encounters_guarded, <dynamic>[get($qisha, "minor")]),
      $jielanShaAtMinor,
    ],
  ]);
  dynamic $knownBodyLifeSha = invoke(
    <dynamic>[
      ...valuesOf(
        invoke(
          invoke(get($limits, "adverse"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $group = arg(argv, 0);
              return invoke(<dynamic>["羊陀", "古空劫", "伤使"], "includes", <dynamic>[get($group, "name")]);
            },
          ]),
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $group = arg(argv, 0);
              return get($group, "stars");
            },
          ],
        ),
      ),
      ...valuesOf(get($limits, "jielanFireBell")),
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp5 = arg(argv, 0);
        dynamic $star = get(temp5, "star");
        dynamic $branch = get(temp5, "branch");
        return <String, dynamic>{
          "star": $star,
          "branch": $branch,
          "bodyRelation": callFn(v39_ziwei_body_limit_encounters_relation, <dynamic>[get($body, "branch"), $branch]),
          "lifeRelation": callFn(v39_ziwei_body_limit_encounters_relation, <dynamic>[get($life, "branch"), $branch]),
        };
      },
    ],
  );
  dynamic $qishaBodyLifeJielanMinorShaCandidate = callFn(v39_ziwei_body_limit_encounters_all, <dynamic>[
    <dynamic>[
      $qishaJielanMinorFlowShaCandidate,
      callFn(v39_ziwei_body_limit_encounters_any, <dynamic>[
        <dynamic>[$qishaBodyLife, $qishaBodyLifeAspectCandidate],
      ]),
      callFn(v39_ziwei_body_limit_encounters_any, <dynamic>[
        invoke($knownBodyLifeSha, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v39_ziwei_body_limit_encounters_guarded, <dynamic>[get($row, "bodyRelation")]);
          },
        ]),
      ]),
      callFn(v39_ziwei_body_limit_encounters_any, <dynamic>[
        invoke($knownBodyLifeSha, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v39_ziwei_body_limit_encounters_isRelation, <dynamic>[get($row, "lifeRelation"), "三合"]);
          },
        ]),
      ]),
    ],
  ]);
  dynamic $qishaBodyLifeJielanMinorShaWitness = (truth(($qishaBodyLifeJielanMinorShaCandidate == true))
      ? <String, dynamic>{
          "minorBranch": $minorBranch,
          "bodyBranch": get($body, "branch"),
          "lifeBranch": get($life, "branch"),
          "bodyGuards": invoke($knownBodyLifeSha, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "bodyRelation") == "守");
            },
          ]),
          "lifeTrines": invoke($knownBodyLifeSha, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "lifeRelation") == "三合");
            },
          ]),
        }
      : absent);
  dynamic $jielanCompanion = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    dynamic $branch = maybeGet(
      invoke(get($limits, "jielanFireBell"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "star") == $star);
        },
      ]),
      "branch",
    );
    return callFn(v39_ziwei_body_limit_encounters_all, <dynamic>[
      <dynamic>[
        $qishaBodyLifeJielanMinorShaCandidate,
        $qishaBodyLifeAspectCandidate,
        callFn(v39_ziwei_body_limit_encounters_guarded, <dynamic>[$qishaBody]),
        callFn(v39_ziwei_body_limit_encounters_guarded, <dynamic>[
          callFn(v39_ziwei_body_limit_encounters_relation, <dynamic>[get($body, "branch"), $branch]),
        ]),
        callFn(v39_ziwei_body_limit_encounters_isRelation, <dynamic>[
          callFn(v39_ziwei_body_limit_encounters_relation, <dynamic>[get($life, "branch"), $branch]),
          "三合",
        ]),
      ],
    ]);
    return absent;
  };
  dynamic $qishaBodyLifeJielanBellCandidate = callFn($jielanCompanion, <dynamic>["铃星"]);
  dynamic $qishaBirthPosition = get(get($limits, "birthAnchoredMajorBranches"), "七杀");
  dynamic $qishaBirthVerified = ((truth(($qishaBirthPosition == absent)) || truth((get($qisha, "branch") == absent)))
      ? absent
      : ($qishaBirthPosition == get($qisha, "branch")));
  dynamic $qishaBodyLifeJielanFireCandidate = callFn(v39_ziwei_body_limit_encounters_all, <dynamic>[
    <dynamic>[
      callFn($jielanCompanion, <dynamic>["火星"]),
      $qishaBirthVerified,
    ],
  ]);
  dynamic $tigerBranch = get(
    invoke(get(callFn(v34_ziwei_kongjie_quanshuFourFlying, <dynamic>[$lunarYear]), "placements"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "name") == "白虎");
      },
    ]),
    "branch",
  );
  dynamic $annualTiger = <String, dynamic>{
    "branch": $tigerBranch,
    "relation": callFn(v39_ziwei_body_limit_encounters_relation, <dynamic>[get($qisha, "branch"), $tigerBranch]),
  };
  dynamic $annualTigerAtQisha = callFn(v39_ziwei_body_limit_encounters_guarded, <dynamic>[
    get($annualTiger, "relation"),
  ]);
  return <String, dynamic>{
    "ready": true,
    "profile": get(v39_ziwei_body_limit_encounters_quanshuBodyLimitEncounterPolicy, "profile"),
    "lunarYear": $lunarYear,
    "annualStem": $annualStem,
    "tanlang": $tanlang,
    "tianxingBranch": $tianxingBranch,
    "tianxingPlacementProof": (truth(get($tianxing, "ready")) ? get($tianxing, "tianxingPlacementProof") : absent),
    "tanlangXing": $tanlangXing,
    "taboos": $taboos,
    "tanlangNatalXingJiCandidate": callFn(v39_ziwei_body_limit_encounters_all, <dynamic>[
      <dynamic>[
        $tanlangXingAtLimit,
        callFn(v39_ziwei_body_limit_encounters_visible, <dynamic>[get(get($taboos, keyOf(0)), "relation")]),
      ],
    ]),
    "tanlangYearXingJiCandidate": callFn(v39_ziwei_body_limit_encounters_all, <dynamic>[
      <dynamic>[
        $tanlangXingAtLimit,
        callFn(v39_ziwei_body_limit_encounters_visible, <dynamic>[get(get($taboos, keyOf(1)), "relation")]),
      ],
    ]),
    "tanlangMingNatalYangJiAspectCandidate": $tanlangMingNatalYangJiAspectCandidate,
    "tanlangMingNatalYangJiAspectWitness": $tanlangMingNatalYangJiAspectWitness,
    "tanlangMingNatalYangTuoJiCandidate": $tanlangMingNatalYangTuoJiCandidate,
    "tanlangMingNatalYangTuoJiWitness": $tanlangMingNatalYangTuoJiWitness,
    "tanlangMingXingJiAliasesCandidate": $tanlangMingXingJiAliasesCandidate,
    "tanlangMingXingJiAliasesWitness": $tanlangMingXingJiAliasesWitness,
    "qisha": $qisha,
    "qishaGrade": $qishaGrade,
    "life": $life,
    "body": $body,
    "lifeBodySame": $lifeBodySame,
    "qishaLife": $qishaLife,
    "qishaBody": $qishaBody,
    "ziweiBranch": $ziweiBranch,
    "qishaZiwei": $qishaZiwei,
    "lu": $lu,
    "flowSha": $flowSha,
    "annualTiger": $annualTiger,
    "qishaSeparateBodyLifeCandidate": callFn(v39_ziwei_body_limit_encounters_all, <dynamic>[
      <dynamic>[
        $qishaBodyLife,
        callFn(v39_ziwei_body_limit_encounters_invert, <dynamic>[$lifeBodySame]),
      ],
    ]),
    "qishaSharedBodyLifeCandidate": callFn(v39_ziwei_body_limit_encounters_all, <dynamic>[
      <dynamic>[$qishaBodyLife, $lifeBodySame],
    ]),
    "qishaBodyLifeAspectCandidate": $qishaBodyLifeAspectCandidate,
    "qishaBodyLifeAspectWitnesses": (truth(($qishaBodyLifeAspectCandidate == true))
        ? invoke($bodyLifeAspects, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "candidate") == true);
            },
          ])
        : <dynamic>[]),
    "qishaBodyLifeRepeatCandidate": callFn(v39_ziwei_body_limit_encounters_all, <dynamic>[
      <dynamic>[
        $qishaBodyLife,
        callFn(v39_ziwei_body_limit_encounters_any, <dynamic>[
          invoke($flowSha, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v39_ziwei_body_limit_encounters_all, <dynamic>[
                <dynamic>[
                  get($row, "repeatsNatal"),
                  callFn(v39_ziwei_body_limit_encounters_visible, <dynamic>[get($row, "relation")]),
                ],
              ]);
            },
          ]),
        ]),
      ],
    ]),
    "qishaBodyLifeJielanMinorShaCandidate": $qishaBodyLifeJielanMinorShaCandidate,
    "qishaBodyLifeJielanMinorShaWitness": $qishaBodyLifeJielanMinorShaWitness,
    "qishaBodyLifeJielanBellCandidate": $qishaBodyLifeJielanBellCandidate,
    "qishaBodyLifeJielanFireCandidate": $qishaBodyLifeJielanFireCandidate,
    "qishaBirthAnchorProof": (truth(($qishaBirthVerified == true))
        ? v29_ziwei_birth_major_anchor_quanshuZiweiBirthAnchorProof
        : absent),
    "qishaPlainLimitCandidate": callFn(v39_ziwei_body_limit_encounters_all, <dynamic>[
      <dynamic>[
        $qishaGuarded,
        callFn(v39_ziwei_body_limit_encounters_invert, <dynamic>[
          callFn(v39_ziwei_body_limit_encounters_any, <dynamic>[
            <dynamic>[$imperialLu, $flowShaSeen, $annualTigerAtQisha],
          ]),
        ]),
      ],
    ]),
    "qishaImperialLuCandidate": callFn(v39_ziwei_body_limit_encounters_all, <dynamic>[
      <dynamic>[$qishaGuarded, $imperialLu],
    ]),
    "qishaImperialLuBodyLifeConflictCandidate": $qishaImperialLuBodyLifeConflictCandidate,
    "qishaImperialLuBodyLifeConflictWitness": $qishaImperialLuBodyLifeConflictWitness,
    "qishaFlowShaCandidate": callFn(v39_ziwei_body_limit_encounters_all, <dynamic>[
      <dynamic>[$qishaGuarded, $flowShaSeen],
    ]),
    "jielanFlowShaProfile": get(v39_ziwei_body_limit_encounters_quanshuBodyLimitEncounterPolicy, "jielanFlowSha"),
    "jielanShaBranches": $jielanShaBranches,
    "qishaJielanMinorFlowShaCandidate": $qishaJielanMinorFlowShaCandidate,
    "qishaAnnualTigerGuardCandidate": callFn(v39_ziwei_body_limit_encounters_all, <dynamic>[
      <dynamic>[$qishaGuarded, $annualTigerAtQisha],
    ]),
  };
  return absent;
}
