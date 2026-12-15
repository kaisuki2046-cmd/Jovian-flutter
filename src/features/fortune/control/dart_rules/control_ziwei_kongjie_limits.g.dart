// GENERATED from src/features/fortune/control/ziwei-kongjie-limits.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v44_ziwei_kongjie_limits_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v44_ziwei_kongjie_limits_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v44_ziwei_kongjie_limits_visible = <dynamic>["守", "冲", "三合"];
dynamic v44_ziwei_kongjie_limits_all = (dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  return (truth(invoke($values, "includes", <dynamic>[false]))
      ? false
      : (truth(invoke($values, "includes", <dynamic>[absent])) ? absent : true));
};
dynamic v44_ziwei_kongjie_limits_any = (dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  return (truth(invoke($values, "includes", <dynamic>[true]))
      ? true
      : (truth(invoke($values, "includes", <dynamic>[absent])) ? absent : false));
};
dynamic v44_ziwei_kongjie_limits_contact = (dynamic self, List argv) {
  dynamic $branch = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  return ((truth($branch) && truth($target))
      ? callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[$branch, $target])
      : absent);
};
dynamic v44_ziwei_kongjie_limits_atSeat = (dynamic self, List argv) {
  dynamic $relation = arg(argv, 0);
  return (truth(($relation == absent)) ? absent : ($relation == "守"));
};
dynamic v44_ziwei_kongjie_limits_inArea = (dynamic self, List argv) {
  dynamic $relation = arg(argv, 0);
  return (truth(($relation == absent))
      ? absent
      : invoke(v44_ziwei_kongjie_limits_visible, "includes", <dynamic>[$relation]));
};
dynamic v44_ziwei_kongjie_limits_inAspect = (dynamic self, List argv) {
  dynamic $relation = arg(argv, 0);
  return (truth(($relation == absent)) ? absent : either(($relation == "冲"), () => ($relation == "三合")));
};
dynamic v44_ziwei_kongjie_limits_sameBranch = (dynamic self, List argv) {
  dynamic $branch = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  return ((truth(($branch == absent)) || truth(($target == absent))) ? absent : ($branch == $target));
};
dynamic v44_ziwei_kongjie_limits_quanshuKongJieLimitPolicy = <String, dynamic>{
  "profile": "quanshu-kongjie-limit-branches-v1",
  "pairing": "verified-native-voids-and-actual-limit-seats-in-the-same-lunar-year-fragment",
  "pairAspect": "one-limit-guards-one-void-and-the-other-aspects-the-second-void-which-also-aspects-the-guarded-palace",
  "sha": "annual-yang-tuo-and-labelled-four-flying-and-natal-boshi-official",
  "taiSuiSha": "verified-native-yang-or-tuo-in-the-annual-palace-guarding-or-opposing-the-actual-robbery-limit",
  "taiSuiFireBellEnvoy": "verified-archive-fire-bell-or-source-envoy-guarding-the-annual-palace",
  "mingBoshiOfficial": "quanshu-nanyangtang-boshi-official-same-limit-v1",
  "support": "recorded-principal-groups-and-distinct-explicit-support-candidates",
  "skySupportLimits": "actual-decade-and-source-verified-small-limit-kept-separate-from-archived-geometry",
  "lucun": "separate-natal-and-year-stem-lucun-at-an-aspect-to-sky-or-guarding-its-aspecting-partner-limit",
  "partnerSkySupport": "the-other-aspecting-limit-guards-both-a-verified-principal-and-a-distinct-support-star",
};
dynamic v44_ziwei_kongjie_limits_quanshuBoshiOffsets = <String, dynamic>{"将军": 4, "奏书": 5, "大耗": 9, "官府": 11};
dynamic v44_ziwei_kongjie_limits_quanshuVerifiedBoshiPosition(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $stem = arg(argv, 1);
  dynamic $star = arg(argv, 2);
  if ((truth((get($natal, "gender") != "男")) && truth((get($natal, "gender") != "女")))) {
    return absent;
  }
  dynamic $birthLu = invoke(v44_ziwei_kongjie_limits_branches, "indexOf", <dynamic>[
    get(callFn(v30_ziwei_quanshu_quanshuLuYangTuo, <dynamic>[$stem]), "lucunBranch"),
  ]);
  dynamic $forward = (invoke("甲丙戊庚壬", "includes", <dynamic>[$stem]) == (get($natal, "gender") == "男"));
  dynamic $offset = get(v44_ziwei_kongjie_limits_quanshuBoshiOffsets, keyOf($star));
  dynamic $calculated = get(
    v44_ziwei_kongjie_limits_branches,
    keyOf(remainder(plus($birthLu, (truth($forward) ? $offset : (12 - $offset))), 12)),
  );
  dynamic $archived = invoke(get($natal, "palaces"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $palace = arg(argv, 0);
      return (get($palace, "boshi12") == $star);
    },
  ]);
  return ((truth((get($archived, "length") == 1)) &&
          truth((get(get($archived, keyOf(0)), "earthlyBranch") == $calculated)))
      ? $calculated
      : absent);
  return absent;
}

dynamic v44_ziwei_kongjie_limits_quanshuKongJieLimits(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $limits = arg(argv, 1);
  if (!truth(get($limits, "ready"))) {
    return <String, dynamic>{"ready": false};
  }
  dynamic $voids = callFn(v34_ziwei_kongjie_quanshuKongJiePositions, <dynamic>[$natal]);
  dynamic $skyBranch = (truth(get($voids, "ready"))
      ? get($voids, "skyBranch")
      : (truth(hasKey($voids, "verifiedSkyBranch")) ? get($voids, "verifiedSkyBranch") : absent));
  dynamic $robberyBranch = (truth(get($voids, "ready"))
      ? get($voids, "robberyBranch")
      : (truth(hasKey($voids, "verifiedRobberyBranch")) ? get($voids, "verifiedRobberyBranch") : absent));
  if ((truth(($skyBranch == absent)) && truth(($robberyBranch == absent)))) {
    return <String, dynamic>{"ready": false};
  }
  final temp1 = $limits;
  dynamic $lunarYear = get(temp1, "lunarYear");
  dynamic $annualBranch = get(temp1, "annualBranch");
  dynamic $decadalBranch = get(temp1, "decadalBranch");
  dynamic $minorBranch = get(temp1, "minorBranch");
  dynamic $birthStem = get(temp1, "birthStem");
  dynamic $sourceDecadal = get(temp1, "sourceDecadal");
  dynamic $verifiedDecadal = (truth((maybeGet($sourceDecadal, "verified") == true))
      ? get($sourceDecadal, "branch")
      : absent);
  dynamic $verifiedMinor = (truth((maybeGet(get($limits, "sourceMinor"), "verified") == true))
      ? get(get($limits, "sourceMinor"), "branch")
      : absent);
  dynamic $skyRobberyTogether = callFn(v44_ziwei_kongjie_limits_sameBranch, <dynamic>[$skyBranch, $robberyBranch]);
  dynamic $contacts = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    return <String, dynamic>{
      "annual": callFn(v44_ziwei_kongjie_limits_contact, <dynamic>[$branch, $annualBranch]),
      "decadal": callFn(v44_ziwei_kongjie_limits_contact, <dynamic>[$branch, $decadalBranch]),
      "minor": callFn(v44_ziwei_kongjie_limits_contact, <dynamic>[$branch, $minorBranch]),
    };
  };
  dynamic $sky = callFn($contacts, <dynamic>[$skyBranch]);
  dynamic $robbery = callFn($contacts, <dynamic>[$robberyBranch]);
  dynamic $verifiedContacts = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    return <String, dynamic>{
      "decadal": callFn(v44_ziwei_kongjie_limits_contact, <dynamic>[$branch, $verifiedDecadal]),
      "minor": callFn(v44_ziwei_kongjie_limits_contact, <dynamic>[$branch, $verifiedMinor]),
    };
  };
  dynamic $skySupportLimits = callFn($verifiedContacts, <dynamic>[$skyBranch]);
  dynamic $robberyLimits = callFn($verifiedContacts, <dynamic>[$robberyBranch]);
  dynamic $skyGuarded = callFn(v44_ziwei_kongjie_limits_any, <dynamic>[
    invoke(invoke(objectClass, "values", <dynamic>[$skySupportLimits]), "map", <dynamic>[
      v44_ziwei_kongjie_limits_atSeat,
    ]),
  ]);
  dynamic $verifiedRobberyMinor = callFn(v44_ziwei_kongjie_limits_atSeat, <dynamic>[get($robberyLimits, "minor")]);
  dynamic $verifiedRobberyDecadal = callFn(v44_ziwei_kongjie_limits_atSeat, <dynamic>[get($robberyLimits, "decadal")]);
  dynamic $robberyVerifiedLimit = callFn(v44_ziwei_kongjie_limits_any, <dynamic>[
    <dynamic>[$verifiedRobberyDecadal, $verifiedRobberyMinor],
  ]);
  dynamic $robberyVerifiedLimitScopes = invoke(
    invoke(
      <dynamic>[
        <dynamic>["decadal", $verifiedRobberyDecadal],
        <dynamic>["minor", $verifiedRobberyMinor],
      ],
      "filter",
      <dynamic>[
        (dynamic self, List argv) {
          final temp3 = valuesOf(arg(argv, 0)).toList();
          dynamic $guards = arg(temp3, 1);
          return ($guards == true);
        },
      ],
    ),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp2 = valuesOf(arg(argv, 0)).toList();
        dynamic $scope = arg(temp2, 0);
        return $scope;
      },
    ],
  );
  dynamic $taiSuiAtRobberyLimit = callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
    <dynamic>[
      $robberyVerifiedLimit,
      (truth((get($robbery, "annual") == absent))
          ? absent
          : either((get($robbery, "annual") == "守"), () => (get($robbery, "annual") == "冲"))),
    ],
  ]);
  dynamic $sharedPalace = callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
    <dynamic>[$skyRobberyTogether, $skyGuarded],
  ]);
  dynamic $splitLimits = callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
    <dynamic>[
      (truth(($skyRobberyTogether == absent)) ? absent : (!truth($skyRobberyTogether))),
      $skyGuarded,
      $robberyVerifiedLimit,
    ],
  ]);
  dynamic $voidPairRelation = callFn(v44_ziwei_kongjie_limits_contact, <dynamic>[$skyBranch, $robberyBranch]);
  dynamic $voidAspectPaths = invoke(
    <dynamic>[
      <dynamic>["古天空", $skyBranch, $skySupportLimits, "地劫", $robberyBranch, $robberyLimits],
      <dynamic>["地劫", $robberyBranch, $robberyLimits, "古天空", $skyBranch, $skySupportLimits],
    ],
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        final temp4 = valuesOf(arg(argv, 0)).toList();
        dynamic $guardStar = arg(temp4, 0);
        dynamic $guardBranch = arg(temp4, 1);
        dynamic $guard = arg(temp4, 2);
        dynamic $otherStar = arg(temp4, 3);
        dynamic $otherBranch = arg(temp4, 4);
        dynamic $other = arg(temp4, 5);
        return invoke(
          <dynamic>[
            <dynamic>["decadal", "minor"],
            <dynamic>["minor", "decadal"],
          ],
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              final temp5 = valuesOf(arg(argv, 0)).toList();
              dynamic $guardScope = arg(temp5, 0);
              dynamic $otherScope = arg(temp5, 1);
              return <String, dynamic>{
                "guardStar": $guardStar,
                "guardBranch": $guardBranch,
                "guardScope": $guardScope,
                "otherStar": $otherStar,
                "otherBranch": $otherBranch,
                "otherScope": $otherScope,
                "otherRelation": get($other, keyOf($otherScope)),
                "candidate": callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
                  <dynamic>[
                    callFn(v44_ziwei_kongjie_limits_inAspect, <dynamic>[$voidPairRelation]),
                    callFn(v44_ziwei_kongjie_limits_atSeat, <dynamic>[get($guard, keyOf($guardScope))]),
                    callFn(v44_ziwei_kongjie_limits_inAspect, <dynamic>[get($other, keyOf($otherScope))]),
                  ],
                ]),
              };
            },
          ],
        );
      },
    ],
  );
  dynamic $annualStem = get(v44_ziwei_kongjie_limits_stems, keyOf(remainder(plus(($lunarYear - 4), 10), 10)));
  dynamic $annualSha = callFn(v30_ziwei_quanshu_quanshuLuYangTuo, <dynamic>[$annualStem]);
  dynamic $atRobbery = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    dynamic $branch = arg(argv, 1);
    return <String, dynamic>{
      "star": $star,
      "branch": $branch,
      "relation": callFn(v44_ziwei_kongjie_limits_contact, <dynamic>[$robberyBranch, $branch]),
    };
  };
  dynamic $annualShaPositions = <dynamic>[
    callFn($atRobbery, <dynamic>["流年擎羊", get($annualSha, "qingyangBranch")]),
    callFn($atRobbery, <dynamic>["流年陀罗", get($annualSha, "tuoluoBranch")]),
  ];
  dynamic $annualOfficial = callFn($atRobbery, <dynamic>[
    "四飞官府",
    maybeGet(
      invoke(get(callFn(v34_ziwei_kongjie_quanshuFourFlying, <dynamic>[$lunarYear]), "placements"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "name") == "官府");
        },
      ]),
      "branch",
    ),
  ]);
  dynamic $boshiOfficial = callFn($atRobbery, <dynamic>[
    "本命博士官府",
    callFn(v44_ziwei_kongjie_limits_quanshuVerifiedBoshiPosition, <dynamic>[$natal, $birthStem, "官府"]),
  ]);
  dynamic $robberyMingBoshiOfficialGuardCandidate = callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
    <dynamic>[
      callFn(v44_ziwei_kongjie_limits_atSeat, <dynamic>[get($boshiOfficial, "relation")]),
      $robberyVerifiedLimit,
    ],
  ]);
  dynamic $robberyMingBoshiOfficialScopes = (truth(($robberyMingBoshiOfficialGuardCandidate == true))
      ? $robberyVerifiedLimitScopes
      : <dynamic>[]);
  dynamic $robberyFourFlyingOfficialDoubleGuardCandidate = callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
    <dynamic>[
      callFn(v44_ziwei_kongjie_limits_atSeat, <dynamic>[get($annualOfficial, "relation")]),
      $verifiedRobberyDecadal,
      $verifiedRobberyMinor,
    ],
  ]);
  dynamic $basis = callFn(v30_ziwei_quanshu_readQuanshuNatal, <dynamic>[$natal]);
  dynamic $bureau = (truth((get($basis, "status") == "ready"))
      ? get(callFn(v32_ziwei_growth_stages_quanshuLifeBureau, <dynamic>[$natal, $basis]), "verifiedLifeBureau")
      : absent);
  final temp6 = callFn(v29_ziwei_birth_major_anchor_quanshuBirthAnchoredMajorPositions, <dynamic>[
    $natal,
    $bureau,
    (dynamic self, List argv) {
      dynamic $star = arg(argv, 0);
      dynamic $branch = maybeGet(
        invoke(get($limits, "principalPositions"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "star") == $star);
          },
        ]),
        "branch",
      );
      return (truth(
            maybeInvoke(
              maybeGet(
                invoke(get($natal, "palaces"), "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "earthlyBranch") == $branch);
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
  dynamic $verifiedMajor = get(temp6, "positions");
  dynamic $ziweiBirthAnchorVerified = get(temp6, "ziweiBirthAnchorVerified");
  dynamic $ziweiBranch = invoke($verifiedMajor, "get", <dynamic>["紫微"]);
  dynamic $ziweiOutsideVoidException = (truth(($ziweiBranch == absent))
      ? absent
      : (!truth(invoke("卯酉", "includes", <dynamic>[$ziweiBranch]))));
  dynamic $voidsBothActualLimitsGuardCandidate = callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
    <dynamic>[$skyRobberyTogether, $verifiedRobberyDecadal, $verifiedRobberyMinor, $ziweiOutsideVoidException],
  ]);
  dynamic $voidsSeparateActualLimitsGuardCandidate = callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
    <dynamic>[$splitLimits, $ziweiOutsideVoidException],
  ]);
  dynamic $voidsZiweiMaoYouSplitTrineCandidate = callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
    <dynamic>[
      (truth(($ziweiOutsideVoidException == absent)) ? absent : (!truth($ziweiOutsideVoidException))),
      $splitLimits,
      (truth(($voidPairRelation == absent)) ? absent : ($voidPairRelation == "三合")),
      callFn(v44_ziwei_kongjie_limits_any, <dynamic>[
        <dynamic>[
          callFn(v44_ziwei_kongjie_limits_sameBranch, <dynamic>[$ziweiBranch, $skyBranch]),
          callFn(v44_ziwei_kongjie_limits_sameBranch, <dynamic>[$ziweiBranch, $robberyBranch]),
        ],
      ]),
    ],
  ]);
  dynamic $voidsZiweiMaoYouSplitTrineWitness = (truth(($voidsZiweiMaoYouSplitTrineCandidate == true))
      ? <String, dynamic>{
          "ziweiBranch": $ziweiBranch,
          "skyBranch": $skyBranch,
          "robberyBranch": $robberyBranch,
          "decadalBranch": $verifiedDecadal,
          "minorBranch": $verifiedMinor,
        }
      : absent);
  dynamic $principals = invoke(get($limits, "principalPositions"), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (truth(invoke(v30_ziwei_quanshu_quanshuMajorStarNames, "includes", <dynamic>[get($row, "star")]))
          ? <String, dynamic>{
              ...fields($row),
              "branch": invoke($verifiedMajor, "get", <dynamic>[get($row, "star")]),
            }
          : $row);
    },
  ]);
  dynamic $atSky = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    return callFn(v44_ziwei_kongjie_limits_sameBranch, <dynamic>[$branch, $skyBranch]);
  };
  dynamic $knownLocalPrincipals = invoke(
    invoke($principals, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (callFn($atSky, <dynamic>[get($row, "branch")]) == true);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "star");
      },
    ],
  );
  dynamic $independentSupport = invoke(
    <dynamic>[
      ...valuesOf(
        invoke(get($limits, "verifiedBellNatalAid"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "star") == "魁钺组");
          },
        ]),
      ),
      ...valuesOf(
        invoke(get($limits, "verifiedBellNatalAid"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "star") == "天马");
          },
        ]),
      ),
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          "relation": callFn(v44_ziwei_kongjie_limits_contact, <dynamic>[$skyBranch, get($row, "branch")]),
        };
      },
    ],
  );
  dynamic $lucunSupport = invoke(
    <dynamic>[
      <String, dynamic>{
        "star": "本命禄存",
        "branch": maybeGet(
          invoke(get($limits, "verifiedBellNatalAid"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "star") == "禄存");
            },
          ]),
          "branch",
        ),
      },
      <String, dynamic>{"star": "流年禄存", "branch": get($annualSha, "lucunBranch")},
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          "relation": callFn(v44_ziwei_kongjie_limits_contact, <dynamic>[$skyBranch, get($row, "branch")]),
        };
      },
    ],
  );
  dynamic $skyHasPrincipal = callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
    <dynamic>[
      callFn(v44_ziwei_kongjie_limits_any, <dynamic>[
        invoke(invoke(objectClass, "values", <dynamic>[$skySupportLimits]), "map", <dynamic>[
          v44_ziwei_kongjie_limits_atSeat,
        ]),
      ]),
      callFn(v44_ziwei_kongjie_limits_inArea, <dynamic>[get($sky, "annual")]),
      callFn(v44_ziwei_kongjie_limits_any, <dynamic>[
        invoke($principals, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn($atSky, <dynamic>[get($row, "branch")]);
          },
        ]),
      ]),
    ],
  ]);
  dynamic $skySupportCandidate = callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
    <dynamic>[
      $skyHasPrincipal,
      callFn(v44_ziwei_kongjie_limits_any, <dynamic>[
        invoke($independentSupport, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v44_ziwei_kongjie_limits_inArea, <dynamic>[get($row, "relation")]);
          },
        ]),
      ]),
    ],
  ]);
  dynamic $skyLuSupportCandidate = callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
    <dynamic>[
      $skyHasPrincipal,
      callFn(v44_ziwei_kongjie_limits_any, <dynamic>[
        invoke($lucunSupport, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v44_ziwei_kongjie_limits_inAspect, <dynamic>[get($row, "relation")]);
          },
        ]),
      ]),
    ],
  ]);
  dynamic $skyMainStars = invoke($principals, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(v30_ziwei_quanshu_quanshuMajorStarNames, "includes", <dynamic>[get($row, "star")]);
    },
  ]);
  dynamic $skyAssistants = fallback(
    maybeGet(
      invoke(get($limits, "relief"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $group = arg(argv, 0);
          return (get($group, "name") == "左辅右弼");
        },
      ]),
      "stars",
    ),
    () => <dynamic>[],
  );
  dynamic $skyBothLimitsAtSeat = callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
    <dynamic>[
      callFn(v44_ziwei_kongjie_limits_atSeat, <dynamic>[get($skySupportLimits, "decadal")]),
      callFn(v44_ziwei_kongjie_limits_atSeat, <dynamic>[get($skySupportLimits, "minor")]),
    ],
  ]);
  dynamic $skyAllThreeAtSeat = callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
    <dynamic>[
      callFn(v44_ziwei_kongjie_limits_atSeat, <dynamic>[get($sky, "annual")]),
      $skyBothLimitsAtSeat,
    ],
  ]);
  dynamic $localMainStars = invoke($skyMainStars, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (callFn($atSky, <dynamic>[get($row, "branch")]) == true);
    },
  ]);
  dynamic $localAssistants = invoke($skyAssistants, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (callFn($atSky, <dynamic>[get($row, "branch")]) == true);
    },
  ]);
  dynamic $mainAtSky = callFn(v44_ziwei_kongjie_limits_any, <dynamic>[
    invoke($skyMainStars, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return callFn($atSky, <dynamic>[get($row, "branch")]);
      },
    ]),
  ]);
  dynamic $assistantAtSky = callFn(v44_ziwei_kongjie_limits_any, <dynamic>[
    invoke($skyAssistants, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return callFn($atSky, <dynamic>[get($row, "branch")]);
      },
    ]),
  ]);
  dynamic $skyCoSeatedAssistantCandidate = callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
    <dynamic>[$skyAllThreeAtSeat, $mainAtSky, $assistantAtSky],
  ]);
  dynamic $skyCoSeatedAssistantWitness = (truth(($skyCoSeatedAssistantCandidate == true))
      ? <String, dynamic>{
          "branch": $skyBranch,
          "principals": invoke($localMainStars, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "star");
            },
          ]),
          "assistants": invoke($localAssistants, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "star");
            },
          ]),
        }
      : absent);
  dynamic $nobleSeats = invoke($independentSupport, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "star") == "魁钺组");
    },
  ]);
  dynamic $noblePairVerified = both(
    (get($nobleSeats, "length") == 2),
    () => invoke($nobleSeats, "every", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "branch") != absent);
      },
    ]),
  );
  dynamic $nobleAtSky = callFn(v44_ziwei_kongjie_limits_any, <dynamic>[
    invoke($nobleSeats, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return callFn(v44_ziwei_kongjie_limits_atSeat, <dynamic>[get($row, "relation")]);
      },
    ]),
  ]);
  dynamic $skyCoSeatedNobleCandidate = callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
    <dynamic>[$skyAllThreeAtSeat, $mainAtSky, (truth($noblePairVerified) ? $nobleAtSky : absent)],
  ]);
  dynamic $skyCoSeatedNobleWitness = (truth(($skyCoSeatedNobleCandidate == true))
      ? <String, dynamic>{
          "branch": $skyBranch,
          "principals": invoke($localMainStars, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "star");
            },
          ]),
          "noble": "魁钺组",
        }
      : absent);
  dynamic $skyCoSeatedMingAuxiliaryNobleCandidate = callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
    <dynamic>[$skyAllThreeAtSeat, $assistantAtSky, $nobleAtSky],
  ]);
  dynamic $skyCoSeatedMingAuxiliaryNobleWitness = (truth(($skyCoSeatedMingAuxiliaryNobleCandidate == true))
      ? <String, dynamic>{
          "branch": $skyBranch,
          "principals": invoke($localAssistants, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "star");
            },
          ]),
          "noble": "魁钺组",
        }
      : absent);
  dynamic $skyOpposedDoubleLimitNamedSupportCandidate = callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
    <dynamic>[
      (truth((get($sky, "annual") == absent)) ? absent : (get($sky, "annual") == "冲")),
      $skyBothLimitsAtSeat,
      $mainAtSky,
      callFn(v44_ziwei_kongjie_limits_any, <dynamic>[
        <dynamic>[$assistantAtSky, $nobleAtSky],
      ]),
    ],
  ]);
  dynamic $skyOpposedDoubleLimitNamedSupportWitness = (truth(($skyOpposedDoubleLimitNamedSupportCandidate == true))
      ? <String, dynamic>{
          "branch": $skyBranch,
          "annualBranch": $annualBranch,
          "principals": invoke($localMainStars, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "star");
            },
          ]),
          "support": <dynamic>[
            ...valuesOf(
              invoke($localAssistants, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return get($row, "star");
                },
              ]),
            ),
            ...valuesOf((truth(($nobleAtSky == true)) ? <dynamic>["魁钺组"] : <dynamic>[])),
          ],
        }
      : absent);
  dynamic $partnerSeats = <dynamic>[
    <dynamic>["decadal", $verifiedMinor, "minor"],
    <dynamic>["minor", $verifiedDecadal, "decadal"],
  ];
  dynamic $partnerWitnesses = (dynamic self, List argv) {
    dynamic $support = arg(argv, 0);
    return invoke($partnerSeats, "map", <dynamic>[
      (dynamic self, List argv) {
        final temp7 = valuesOf(arg(argv, 0)).toList();
        dynamic $guardScope = arg(temp7, 0);
        dynamic $supportBranch = arg(temp7, 1);
        dynamic $supportScope = arg(temp7, 2);
        return <String, dynamic>{
          "guardScope": $guardScope,
          "supportBranch": $supportBranch,
          "supportScope": $supportScope,
          "relation": get($skySupportLimits, keyOf($supportScope)),
          "principals": invoke(
            invoke($principals, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (callFn(v44_ziwei_kongjie_limits_sameBranch, <dynamic>[get($row, "branch"), $supportBranch]) ==
                    true);
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "star");
              },
            ],
          ),
          "support": invoke(
            invoke($support, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (callFn(v44_ziwei_kongjie_limits_sameBranch, <dynamic>[get($row, "branch"), $supportBranch]) ==
                    true);
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "star");
              },
            ],
          ),
          "candidate": callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
            <dynamic>[
              callFn(v44_ziwei_kongjie_limits_atSeat, <dynamic>[get($skySupportLimits, keyOf($guardScope))]),
              callFn(v44_ziwei_kongjie_limits_inArea, <dynamic>[get($sky, "annual")]),
              callFn(v44_ziwei_kongjie_limits_inAspect, <dynamic>[get($skySupportLimits, keyOf($supportScope))]),
              callFn(v44_ziwei_kongjie_limits_any, <dynamic>[
                invoke($principals, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return callFn(v44_ziwei_kongjie_limits_sameBranch, <dynamic>[get($row, "branch"), $supportBranch]);
                  },
                ]),
              ]),
              callFn(v44_ziwei_kongjie_limits_any, <dynamic>[
                invoke($support, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return callFn(v44_ziwei_kongjie_limits_sameBranch, <dynamic>[get($row, "branch"), $supportBranch]);
                  },
                ]),
              ]),
            ],
          ]),
        };
      },
    ]);
  };
  dynamic $partnerSkySupport = callFn($partnerWitnesses, <dynamic>[$independentSupport]);
  dynamic $partnerSkyLuSupport = callFn($partnerWitnesses, <dynamic>[$lucunSupport]);
  dynamic $pairedSha = invoke(
    invoke(get($limits, "adverse"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $group = arg(argv, 0);
        return invoke(<dynamic>["羊陀", "归档火铃"], "includes", <dynamic>[get($group, "name")]);
      },
    ]),
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $group = arg(argv, 0);
        return invoke(get($group, "stars"), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return <String, dynamic>{
              "star": (truth((get($group, "name") == "归档火铃")) ? plus("归档", get($row, "star")) : get($row, "star")),
              "branch": get($row, "branch"),
              "skyRelation": callFn(v44_ziwei_kongjie_limits_contact, <dynamic>[$skyBranch, get($row, "branch")]),
              "robberyRelation": callFn(v44_ziwei_kongjie_limits_contact, <dynamic>[
                $robberyBranch,
                get($row, "branch"),
              ]),
            };
          },
        ]);
      },
    ],
  );
  dynamic $natalYangTuo = fallback(
    maybeGet(
      invoke(get($limits, "adverse"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $group = arg(argv, 0);
          return (get($group, "name") == "羊陀");
        },
      ]),
      "stars",
    ),
    () => <dynamic>[],
  );
  dynamic $fourShaAtVoids = (dynamic self, List argv) {
    dynamic $fireBell = arg(argv, 0);
    dynamic $knownMinor = arg(argv, 1);
    return invoke(
      <dynamic>[
        <dynamic>["古天空", $skyBranch, $skySupportLimits],
        <dynamic>["地劫", $robberyBranch, $robberyLimits],
      ],
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          final temp8 = valuesOf(arg(argv, 0)).toList();
          dynamic $voidStar = arg(temp8, 0);
          dynamic $branch = arg(temp8, 1);
          dynamic $voidContacts = arg(temp8, 2);
          dynamic $scopes = invoke(
            <dynamic>["decadal", "minor"],
            "filter",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $scope = arg(argv, 0);
                return callFn(v44_ziwei_kongjie_limits_atSeat, <dynamic>[get($voidContacts, keyOf($scope))]);
              },
            ],
          );
          dynamic $related = invoke(
            <dynamic>[...valuesOf($natalYangTuo), ...valuesOf($fireBell)],
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                final temp9 = arg(argv, 0);
                dynamic $star = get(temp9, "star");
                dynamic $shaBranch = get(temp9, "branch");
                return <String, dynamic>{
                  "star": $star,
                  "branch": $shaBranch,
                  "relation": callFn(v44_ziwei_kongjie_limits_contact, <dynamic>[$branch, $shaBranch]),
                };
              },
            ],
          );
          dynamic $paired = callFn(v44_ziwei_kongjie_limits_any, <dynamic>[
            <dynamic>[
              $sharedPalace,
              $splitLimits,
              ...valuesOf(
                invoke(
                  invoke($voidAspectPaths, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $path = arg(argv, 0);
                      return (get($path, "guardStar") == $voidStar);
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $path = arg(argv, 0);
                      return get($path, "candidate");
                    },
                  ],
                ),
              ),
            ],
          ]);
          dynamic $candidate = callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
            <dynamic>[
              $paired,
              $knownMinor,
              callFn(v44_ziwei_kongjie_limits_any, <dynamic>[
                <dynamic>[
                  callFn(v44_ziwei_kongjie_limits_atSeat, <dynamic>[get($voidContacts, "decadal")]),
                  callFn(v44_ziwei_kongjie_limits_atSeat, <dynamic>[get($voidContacts, "minor")]),
                ],
              ]),
              ...valuesOf(
                invoke($related, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return callFn(v44_ziwei_kongjie_limits_inArea, <dynamic>[get($row, "relation")]);
                  },
                ]),
              ),
              callFn(v44_ziwei_kongjie_limits_any, <dynamic>[
                invoke($related, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (truth((get($row, "relation") == absent)) ? absent : (get($row, "relation") == "冲"));
                  },
                ]),
              ]),
            ],
          ]);
          return <String, dynamic>{
            "voidStar": $voidStar,
            "branch": $branch,
            "scopes": $scopes,
            "related": $related,
            "candidate": $candidate,
          };
          return absent;
        },
      ],
    );
  };
  dynamic $voidMingFixedFourSha = callFn($fourShaAtVoids, <dynamic>[get($limits, "quanshuFixedFireBell"), true]);
  dynamic $voidJielanFourSha = callFn($fourShaAtVoids, <dynamic>[
    get($limits, "jielanFireBell"),
    (truth((maybeGet(get($limits, "sourceMinor"), "verified") == true)) ? true : absent),
  ]);
  dynamic $fireBellEnvoy = invoke(
    invoke(get($limits, "adverse"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $group = arg(argv, 0);
        return invoke(<dynamic>["归档火铃", "伤使"], "includes", <dynamic>[get($group, "name")]);
      },
    ]),
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $group = arg(argv, 0);
        return invoke(get($group, "stars"), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return <String, dynamic>{
              "star": plus((truth((get($group, "name") == "归档火铃")) ? "归档" : "本命"), get($row, "star")),
              "branch": get($row, "branch"),
            };
          },
        ]);
      },
    ],
  );
  dynamic $guardsTaiSui = (dynamic self, List argv) {
    dynamic $row = arg(argv, 0);
    return callFn(v44_ziwei_kongjie_limits_sameBranch, <dynamic>[get($row, "branch"), $annualBranch]);
  };
  dynamic $taiSuiNamedSha = invoke(
    invoke($natalYangTuo, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (callFn($guardsTaiSui, <dynamic>[$row]) == true);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return plus("本命", get($row, "star"));
      },
    ],
  );
  dynamic $taiSuiFireBellEnvoy = invoke(
    invoke($fireBellEnvoy, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (callFn($guardsTaiSui, <dynamic>[$row]) == true);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "star");
      },
    ],
  );
  dynamic $taiSuiQuanshuFixedFireBell = invoke(get($limits, "quanshuFixedFireBell"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (callFn($guardsTaiSui, <dynamic>[$row]) == true);
    },
  ]);
  dynamic $robberyMingTaiSuiFixedFireBellDoubleGuardCandidate = callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
    <dynamic>[
      callFn(v44_ziwei_kongjie_limits_atSeat, <dynamic>[get($robbery, "annual")]),
      $verifiedRobberyDecadal,
      $verifiedRobberyMinor,
      relation(get($taiSuiQuanshuFixedFireBell, "length"), ">", 0),
    ],
  ]);
  dynamic $taiSuiNatalSha = <dynamic>[
    <String, dynamic>{"star": "古天空", "branch": $skyBranch},
    ...valuesOf(get($limits, "verifiedNatalYangTuo")),
  ];
  dynamic $robberyMingTaiSuiNatalShaDoubleGuardCandidate = callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
    <dynamic>[
      $taiSuiAtRobberyLimit,
      $verifiedRobberyDecadal,
      $verifiedRobberyMinor,
      callFn(v44_ziwei_kongjie_limits_any, <dynamic>[
        invoke($taiSuiNatalSha, "map", <dynamic>[$guardsTaiSui]),
      ]),
    ],
  ]);
  dynamic $robberyMingTaiSuiNatalShaDoubleGuardWitness =
      (truth(($robberyMingTaiSuiNatalShaDoubleGuardCandidate == true))
      ? <String, dynamic>{
          "robberyBranch": $robberyBranch,
          "annualBranch": $annualBranch,
          "annualRelation": get($robbery, "annual"),
          "guards": invoke($taiSuiNatalSha, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (callFn($guardsTaiSui, <dynamic>[$row]) == true);
            },
          ]),
        }
      : absent);
  return <String, dynamic>{
    "ready": true,
    "profile": get(v44_ziwei_kongjie_limits_quanshuKongJieLimitPolicy, "profile"),
    "limitPlacementProof": v32_ziwei_growth_stages_quanshuLimitPlacementProof,
    "sourceSkyReady": ($skyBranch != absent),
    "sourceRobberyReady": ($robberyBranch != absent),
    "sourceDecadal": $sourceDecadal,
    "lunarYear": $lunarYear,
    "annualBranch": $annualBranch,
    "decadalBranch": $decadalBranch,
    "minorBranch": $minorBranch,
    "skyBranch": $skyBranch,
    "robberyBranch": $robberyBranch,
    "sky": $sky,
    "robbery": $robbery,
    "robberyLimits": $robberyLimits,
    "robberyVerifiedLimitScopes": $robberyVerifiedLimitScopes,
    "sharedPalace": $sharedPalace,
    "splitLimits": $splitLimits,
    "pairedSha": $pairedSha,
    "annualShaPositions": $annualShaPositions,
    "annualOfficial": $annualOfficial,
    "boshiOfficial": $boshiOfficial,
    "knownLocalPrincipals": $knownLocalPrincipals,
    "independentSupport": $independentSupport,
    "skySupportLimits": $skySupportLimits,
    "skyAllThreeAtSeat": $skyAllThreeAtSeat,
    "skyCoSeatedAssistantCandidate": $skyCoSeatedAssistantCandidate,
    "skyCoSeatedAssistantWitness": $skyCoSeatedAssistantWitness,
    "skyCoSeatedNobleCandidate": $skyCoSeatedNobleCandidate,
    "skyCoSeatedNobleWitness": $skyCoSeatedNobleWitness,
    "skyCoSeatedMingAuxiliaryNobleCandidate": $skyCoSeatedMingAuxiliaryNobleCandidate,
    "skyCoSeatedMingAuxiliaryNobleWitness": $skyCoSeatedMingAuxiliaryNobleWitness,
    "skySupportBirthAnchorProof": (truth(($ziweiBirthAnchorVerified == true))
        ? v29_ziwei_birth_major_anchor_quanshuZiweiBirthAnchorProof
        : absent),
    "skyOpposedDoubleLimitNamedSupportCandidate": $skyOpposedDoubleLimitNamedSupportCandidate,
    "skyOpposedDoubleLimitNamedSupportWitness": $skyOpposedDoubleLimitNamedSupportWitness,
    "pairedVoidsCandidate": callFn(v44_ziwei_kongjie_limits_any, <dynamic>[
      <dynamic>[$sharedPalace, $splitLimits],
    ]),
    "voidsBothActualLimitsGuardCandidate": $voidsBothActualLimitsGuardCandidate,
    "voidsSeparateActualLimitsGuardCandidate": $voidsSeparateActualLimitsGuardCandidate,
    "voidsZiweiMaoYouSplitTrineCandidate": $voidsZiweiMaoYouSplitTrineCandidate,
    "voidsZiweiMaoYouSplitTrineWitness": $voidsZiweiMaoYouSplitTrineWitness,
    "voidPairRelation": $voidPairRelation,
    "voidAspectLimitsCandidate": callFn(v44_ziwei_kongjie_limits_any, <dynamic>[
      invoke($voidAspectPaths, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "candidate");
        },
      ]),
    ]),
    "voidAspectWitnesses": invoke($voidAspectPaths, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "candidate");
      },
    ]),
    "voidMingFixedFourShaCandidate": callFn(v44_ziwei_kongjie_limits_any, <dynamic>[
      invoke($voidMingFixedFourSha, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "candidate");
        },
      ]),
    ]),
    "voidMingFixedFourShaWitnesses": invoke($voidMingFixedFourSha, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "candidate") == true);
      },
    ]),
    "jielanFireBellProfile": v31_ziwei_firebell_positions_jielanFireBellProfile,
    "voidJielanFourShaCandidate": callFn(v44_ziwei_kongjie_limits_any, <dynamic>[
      invoke($voidJielanFourSha, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "candidate");
        },
      ]),
    ]),
    "voidJielanFourShaWitnesses": invoke($voidJielanFourSha, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "candidate") == true);
      },
    ]),
    "robberyShaCandidate": callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
      <dynamic>[
        $robberyVerifiedLimit,
        callFn(v44_ziwei_kongjie_limits_any, <dynamic>[
          invoke($annualShaPositions, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v44_ziwei_kongjie_limits_inArea, <dynamic>[get($row, "relation")]);
            },
          ]),
        ]),
      ],
    ]),
    "taiSuiNamedSha": $taiSuiNamedSha,
    "robberyTaiSuiShaCandidate": callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
      <dynamic>[
        $taiSuiAtRobberyLimit,
        callFn(v44_ziwei_kongjie_limits_any, <dynamic>[
          invoke($natalYangTuo, "map", <dynamic>[$guardsTaiSui]),
        ]),
      ],
    ]),
    "taiSuiFireBellEnvoy": $taiSuiFireBellEnvoy,
    "robberyTaiSuiFireBellEnvoyCandidate": callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
      <dynamic>[
        $taiSuiAtRobberyLimit,
        callFn(v44_ziwei_kongjie_limits_any, <dynamic>[
          invoke($fireBellEnvoy, "map", <dynamic>[$guardsTaiSui]),
        ]),
      ],
    ]),
    "robberyTaiSuiSkyCandidate": callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
      <dynamic>[
        $taiSuiAtRobberyLimit,
        callFn(v44_ziwei_kongjie_limits_sameBranch, <dynamic>[$skyBranch, $annualBranch]),
      ],
    ]),
    "quanshuFixedFireBellProfile": v31_ziwei_firebell_positions_quanshuFixedFireBellProfile,
    "taiSuiQuanshuFixedFireBell": $taiSuiQuanshuFixedFireBell,
    "robberyTaiSuiQuanshuFixedFireBellCandidate": callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
      <dynamic>[$taiSuiAtRobberyLimit, relation(get($taiSuiQuanshuFixedFireBell, "length"), ">", 0)],
    ]),
    "robberyMingTaiSuiFixedFireBellDoubleGuardCandidate": $robberyMingTaiSuiFixedFireBellDoubleGuardCandidate,
    "robberyMingTaiSuiNatalShaDoubleGuardCandidate": $robberyMingTaiSuiNatalShaDoubleGuardCandidate,
    "robberyMingTaiSuiNatalShaDoubleGuardWitness": $robberyMingTaiSuiNatalShaDoubleGuardWitness,
    "robberyAnnualOfficialCandidate": callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
      <dynamic>[
        $robberyVerifiedLimit,
        callFn(v44_ziwei_kongjie_limits_inArea, <dynamic>[get($annualOfficial, "relation")]),
      ],
    ]),
    "robberyFourFlyingOfficialDoubleGuardCandidate": $robberyFourFlyingOfficialDoubleGuardCandidate,
    "robberyBoshiOfficialCandidate": callFn(v44_ziwei_kongjie_limits_all, <dynamic>[
      <dynamic>[
        $robberyVerifiedLimit,
        callFn(v44_ziwei_kongjie_limits_inArea, <dynamic>[get($boshiOfficial, "relation")]),
      ],
    ]),
    "mingBoshiOfficialProfile": get(v44_ziwei_kongjie_limits_quanshuKongJieLimitPolicy, "mingBoshiOfficial"),
    "robberyMingBoshiOfficialGuardCandidate": $robberyMingBoshiOfficialGuardCandidate,
    "robberyMingBoshiOfficialScopes": $robberyMingBoshiOfficialScopes,
    "skySupportCandidate": $skySupportCandidate,
    "skyPartnerSupportCandidate": callFn(v44_ziwei_kongjie_limits_any, <dynamic>[
      invoke($partnerSkySupport, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "candidate");
        },
      ]),
    ]),
    "skyPartnerSupportWitnesses": invoke($partnerSkySupport, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "candidate");
      },
    ]),
    "lucunSupport": $lucunSupport,
    "skyLuSupportCandidate": $skyLuSupportCandidate,
    "skyPartnerLuSupportCandidate": callFn(v44_ziwei_kongjie_limits_any, <dynamic>[
      invoke($partnerSkyLuSupport, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "candidate");
        },
      ]),
    ]),
    "skyPartnerLuSupportWitnesses": invoke($partnerSkyLuSupport, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "candidate");
      },
    ]),
  };
  return absent;
}
