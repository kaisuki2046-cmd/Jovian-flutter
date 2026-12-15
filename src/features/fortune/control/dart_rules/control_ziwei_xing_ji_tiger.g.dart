// GENERATED from src/features/fortune/control/ziwei-xing-ji-tiger.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v55_ziwei_xing_ji_tiger_sight = <dynamic>["守", "冲", "三合"];
dynamic v55_ziwei_xing_ji_tiger_all = (dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  return (truth(invoke($values, "includes", <dynamic>[false]))
      ? false
      : (truth(invoke($values, "includes", <dynamic>[absent])) ? absent : true));
};
dynamic v55_ziwei_xing_ji_tiger_any = (dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  return (truth(invoke($values, "includes", <dynamic>[true]))
      ? true
      : (truth(invoke($values, "includes", <dynamic>[absent])) ? absent : false));
};
dynamic v55_ziwei_xing_ji_tiger_contact = (dynamic self, List argv) {
  dynamic $from = arg(argv, 0);
  dynamic $to = arg(argv, 1);
  return ((truth($from) && truth($to))
      ? callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[$from, $to])
      : absent);
};
dynamic v55_ziwei_xing_ji_tiger_atSeat = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return (truth(($value == absent)) ? absent : ($value == "守"));
};
dynamic v55_ziwei_xing_ji_tiger_inSight = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return (truth(($value == absent)) ? absent : invoke(v55_ziwei_xing_ji_tiger_sight, "includes", <dynamic>[$value]));
};
dynamic v55_ziwei_xing_ji_tiger_quanshuXingJiTigerPolicy = <String, dynamic>{
  "profile": "quanshu-xing-ji-tiger-same-limit-v1",
  "moon": "annual-tiger-at-native-parents-with-annual-sui-contact-and-source-moon-fall",
  "moonAspects":
      "source-moon-fall-with-tai-sui-guarding-parents-or-with-both-year-positions-in-separate-trines-to-parents",
  "moonSameDegree": "established-annual-parent-moon-contact-with-independently-located-natal-yang-or-tuo-at-moon",
  "lianzhen": "common-actual-limit-tianxing-and-taboo-blade-separated-by-source-layer",
  "lianzhenNatalPlacement": "quanshu-lianzhen-source-xing-ji-blade-layers-v1",
  "lianzhenMingGengTaboo": "quanshu-nanyangtang-geng-tianxiang-ji-lianzhen-v1",
  "lianzhenTiger": "sui-minor-actual-seat-with-two-distinct-diagnostic-tiger-positions",
  "qisha": "verified-life-or-body-subject-with-annual-taboo-and-named-xing-candidates",
  "qishaAnnualPair": "same-year-blade-and-taboo-target-in-one-palace-related-to-native-life-or-body-qisha",
  "qishaSupport": "separate-native-ziwei-tianxiang-lucun-contacts-in-the-same-triggered-year",
  "mingQishaLucun": "quanshu-nanyangtang-qisha-natal-lucun-v1",
  "qishaTiger": "same-natal-qisha-palace-as-year-tiger-product-bell-and-distinct-natal-or-yearly-blade",
  "qishaTigerAspect": "year-tiger-guards-qisha-while-bell-and-one-blade-share-one-opposed-or-trine-palace",
  "lifeBody": "volume-one-female-verse-distinct-native-palaces-and-both-active-limits",
  "lifeBodyAdditionalSha": "verified-natal-source-voids-and-birth-stem-ji-receiving-star-guard-life-or-body",
};
dynamic v55_ziwei_xing_ji_tiger_quanshuXingJiTiger(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $yearIndex = arg(argv, 1);
  dynamic $limits = arg(argv, 2);
  if (!truth(get($limits, "ready"))) {
    return <String, dynamic>{"ready": false};
  }
  final temp1 = $limits;
  dynamic $lunarYear = get(temp1, "lunarYear");
  dynamic $annualBranch = get(temp1, "annualBranch");
  dynamic $decadalBranch = get(temp1, "decadalBranch");
  dynamic $minorBranch = get(temp1, "minorBranch");
  dynamic $principalPositions = get(temp1, "principalPositions");
  dynamic $birthStem = get(temp1, "birthStem");
  dynamic $verifiedDecadal = (truth((maybeGet(get($limits, "sourceDecadal"), "verified") == true))
      ? get(get($limits, "sourceDecadal"), "branch")
      : absent);
  dynamic $verifiedMinor = (truth((maybeGet(get($limits, "sourceMinor"), "verified") == true))
      ? get(get($limits, "sourceMinor"), "branch")
      : absent);
  dynamic $findIndex = (dynamic self, List argv) {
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
  dynamic $tiger = callFn(v56_ziwei_tiger_layers_quanshuTigerCondition, <dynamic>[
    $natal,
    $yearIndex,
    $yearIndex,
    $lunarYear,
    "yearly",
    callFn($findIndex, <dynamic>[$decadalBranch]),
    callFn($findIndex, <dynamic>[$minorBranch]),
  ]);
  if ((!truth(get($tiger, "ready")) || truth((get($tiger, "annualBranch") != $annualBranch)))) {
    return <String, dynamic>{"ready": false};
  }
  dynamic $annualTiger = maybeGet(
    invoke(get($tiger, "fourFlying"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "name") == "白虎");
      },
    ]),
    "branch",
  );
  dynamic $natalTiger = (truth(get($tiger, "natalTigerProductVerified")) ? get($tiger, "natalTigerExpected") : absent);
  dynamic $bellBranch = (truth(get($tiger, "bellProductVerified"))
      ? get(get($tiger, "bellArchiveBranches"), keyOf(0))
      : absent);
  dynamic $nativeBody = callFn(v40_ziwei_body_limits_readQuanshuBodyNatal, <dynamic>[$natal]);
  dynamic $lifeBranch = get($tiger, "natalLifeBranch");
  dynamic $bodyBranch = (truth(get($nativeBody, "ready")) ? get($nativeBody, "bodyBranch") : absent);
  dynamic $tianxing = callFn(v30_ziwei_quanshu_quanshuTianxingCondition, <dynamic>[$natal, $yearIndex]);
  dynamic $tianxingBranch = (truth(get($tianxing, "ready")) ? get($tianxing, "tianxingBranch") : absent);
  dynamic $locate = (dynamic self, List argv) {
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
  dynamic $verifiedMajors = callFn(v30_ziwei_quanshu_quanshuVerifiedMajorPositions, <dynamic>[$locate]);
  dynamic $locateTaboo = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    return (truth(invoke($verifiedMajors, "has", <dynamic>[$star]))
        ? invoke($verifiedMajors, "get", <dynamic>[$star])
        : callFn($locate, <dynamic>[$star]));
  };
  dynamic $across = (dynamic self, List argv) {
    dynamic $focus = arg(argv, 0);
    return <String, dynamic>{
      "annual": callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[$focus, $annualBranch]),
      "decadal": callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[$focus, $decadalBranch]),
      "minor": callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[$focus, $minorBranch]),
    };
  };
  dynamic $branchSite = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    dynamic $branch = callFn($locate, <dynamic>[$star]);
    return <String, dynamic>{
      "star": $star,
      "branch": $branch,
      ...fields(callFn($across, <dynamic>[$branch])),
    };
    return absent;
  };
  dynamic $parentMoonVerified = (get(get($limits, "birthAnchoredMajorBranches"), "太阴") != absent);
  dynamic $parents = <String, dynamic>{
    "branch": get($tiger, "parentBranch"),
    "moonBranch": (truth($parentMoonVerified) ? maybeGet(get($tiger, "moon"), "branch") : absent),
    "moonGrade": (truth($parentMoonVerified) ? maybeGet(get($tiger, "moon"), "answerGrade") : absent),
    "moonFallenAtParents": (truth($parentMoonVerified) ? get($tiger, "parentMoonFallen") : absent),
    "taiSui": callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[get($tiger, "parentBranch"), $annualBranch]),
    "annualTiger": callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[get($tiger, "parentBranch"), $annualTiger]),
  };
  dynamic $trine = (dynamic self, List argv) {
    dynamic $value = arg(argv, 0);
    return (truth(($value == absent)) ? absent : ($value == "三合"));
  };
  dynamic $parentMoonTigerCandidate = callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
    <dynamic>[
      get($parents, "moonFallenAtParents"),
      callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[get($parents, "annualTiger")]),
      callFn($trine, <dynamic>[get($parents, "taiSui")]),
    ],
  ]);
  dynamic $parentMoonSuiGuardTigerTrineCandidate = callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
    <dynamic>[
      get($parents, "moonFallenAtParents"),
      callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[get($parents, "taiSui")]),
      callFn($trine, <dynamic>[get($parents, "annualTiger")]),
    ],
  ]);
  dynamic $parentMoonSuiTigerTrinesCandidate = callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
    <dynamic>[
      get($parents, "moonFallenAtParents"),
      callFn($trine, <dynamic>[get($parents, "taiSui")]),
      callFn($trine, <dynamic>[get($parents, "annualTiger")]),
    ],
  ]);
  dynamic $parentMoonYearContactsCandidate = callFn(v55_ziwei_xing_ji_tiger_any, <dynamic>[
    <dynamic>[$parentMoonTigerCandidate, $parentMoonSuiGuardTigerTrineCandidate, $parentMoonSuiTigerTrinesCandidate],
  ]);
  dynamic $starsInGroup = (dynamic self, List argv) {
    dynamic $name = arg(argv, 0);
    return fallback(
      maybeGet(
        invoke(get($limits, "adverse"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $group = arg(argv, 0);
            return (get($group, "name") == $name);
          },
        ]),
        "stars",
      ),
      () => <dynamic>[],
    );
  };
  dynamic $parentMoonAnnualSha = (truth(($parentMoonYearContactsCandidate == true))
      ? callFn(v30_ziwei_quanshu_quanshuLuYangTuo, <dynamic>[get($tiger, "annualStem")])
      : absent);
  dynamic $atParents = (dynamic self, List argv) {
    final temp2 = arg(argv, 0);
    dynamic $star = get(temp2, "star");
    dynamic $branch = get(temp2, "branch");
    return <String, dynamic>{
      "star": $star,
      "branch": $branch,
      "relation": callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[get($parents, "branch"), $branch]),
    };
  };
  dynamic $parentMoonYangTuo = (truth($parentMoonAnnualSha)
      ? <String, dynamic>{
          "natal": invoke(callFn($starsInGroup, <dynamic>["羊陀"]), "map", <dynamic>[$atParents]),
          "yearly": invoke(
            <dynamic>[
              <String, dynamic>{"star": "流年擎羊", "branch": get($parentMoonAnnualSha, "qingyangBranch")},
              <String, dynamic>{"star": "流年陀罗", "branch": get($parentMoonAnnualSha, "tuoluoBranch")},
            ],
            "map",
            <dynamic>[$atParents],
          ),
        }
      : absent);
  dynamic $parentMoonNatalSameSeatCandidate = callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
    <dynamic>[
      $parentMoonYearContactsCandidate,
      both(
        $parentMoonYangTuo,
        () => callFn(v55_ziwei_xing_ji_tiger_any, <dynamic>[
          invoke(get($parentMoonYangTuo, "natal"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[get($row, "relation")]);
            },
          ]),
        ]),
      ),
    ],
  ]);
  dynamic $lianzhen = callFn($branchSite, <dynamic>["廉贞"]);
  dynamic $verifiedQisha = get(get($limits, "birthAnchoredMajorBranches"), "七杀");
  dynamic $qisha = <String, dynamic>{
    "star": "七杀",
    "branch": $verifiedQisha,
    ...fields(callFn($across, <dynamic>[$verifiedQisha])),
  };
  dynamic $tianxingAtLianzhen = callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[
    get($lianzhen, "branch"),
    $tianxingBranch,
  ]);
  dynamic $tianxingAtQisha = callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[get($qisha, "branch"), $tianxingBranch]);
  dynamic $lianGuarded = callFn(v55_ziwei_xing_ji_tiger_any, <dynamic>[
    <dynamic>[
      callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[
        callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[get($lianzhen, "branch"), $verifiedDecadal]),
      ]),
      callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[
        callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[get($lianzhen, "branch"), $verifiedMinor]),
      ]),
    ],
  ]);
  dynamic $layers = invoke(get($tiger, "yang"), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $blade = arg(argv, 0);
      dynamic $stem = (truth((get($blade, "layer") == "natal")) ? $birthStem : get($tiger, "annualStem"));
      dynamic $tabooStar = maybeGet(
        invoke(callFn(v30_ziwei_quanshu_quanshuTransformations, <dynamic>[$stem]), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "kind") == "忌");
          },
        ]),
        "star",
      );
      dynamic $tabooBranch = (truth($tabooStar) ? callFn($locateTaboo, <dynamic>[$tabooStar]) : absent);
      dynamic $lianBlade = callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[
        get($lianzhen, "branch"),
        get($blade, "branch"),
      ]);
      dynamic $lianTaboo = callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[get($lianzhen, "branch"), $tabooBranch]);
      return <String, dynamic>{
        "layer": get($blade, "layer"),
        "stem": $stem,
        "bladeBranch": get($blade, "branch"),
        "tabooStar": $tabooStar,
        "tabooBranch": $tabooBranch,
        "lianBlade": $lianBlade,
        "lianTaboo": $lianTaboo,
        "qishaBlade": callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[get($qisha, "branch"), get($blade, "branch")]),
        "qishaTaboo": callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[get($qisha, "branch"), $tabooBranch]),
        "lianzhenXingJiBladeCandidate": callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
          <dynamic>[
            $lianGuarded,
            callFn(v55_ziwei_xing_ji_tiger_inSight, <dynamic>[$tianxingAtLianzhen]),
            callFn(v55_ziwei_xing_ji_tiger_inSight, <dynamic>[$lianBlade]),
            callFn(v55_ziwei_xing_ji_tiger_inSight, <dynamic>[$lianTaboo]),
          ],
        ]),
      };
      return absent;
    },
  ]);
  dynamic $yearly = invoke($layers, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "layer") == "yearly");
    },
  ]);
  dynamic $natalLayer = invoke($layers, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "layer") == "natal");
    },
  ]);
  dynamic $verifiedLianzhen = get($limits, "verifiedLianzhenBranch");
  dynamic $bladePlacement = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "earthlyBranch") == maybeGet($natalLayer, "bladeBranch"));
    },
  ]);
  dynamic $verifiedNatalBlade =
      (truth(
        maybeInvoke(maybeGet($bladePlacement, "minorStars"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "name") == "擎羊");
          },
        ]),
      )
      ? get($bladePlacement, "earthlyBranch")
      : absent);
  dynamic $natalTabooStar = maybeGet($natalLayer, "tabooStar");
  dynamic $verifiedNatalTaboo = (truth(($natalTabooStar == absent))
      ? absent
      : (truth(invoke(objectClass, "hasOwn", <dynamic>[get($limits, "verifiedMajorBranches"), $natalTabooStar]))
            ? get(get($limits, "verifiedMajorBranches"), keyOf($natalTabooStar))
            : callFn($locate, <dynamic>[$natalTabooStar])));
  dynamic $mingGengTabooBranch = get(get($limits, "verifiedMajorBranches"), "天相");
  dynamic $mingLianGuarded = callFn(v55_ziwei_xing_ji_tiger_any, <dynamic>[
    <dynamic>[
      callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[
        callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[$verifiedLianzhen, $verifiedDecadal]),
      ]),
      callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[
        callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[$verifiedLianzhen, $verifiedMinor]),
      ]),
    ],
  ]);
  dynamic $mingGengXingJi = invoke(
    <dynamic>[
      <String, dynamic>{
        "layer": "natal",
        "stem": $birthStem,
        "bladeBranch": maybeGet(
          invoke(get($limits, "verifiedNatalYangTuo"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "star") == "擎羊");
            },
          ]),
          "branch",
        ),
      },
      <String, dynamic>{
        "layer": "yearly",
        "stem": get($tiger, "annualStem"),
        "bladeBranch": maybeGet($yearly, "bladeBranch"),
      },
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp3 = arg(argv, 0);
        dynamic $layer = get(temp3, "layer");
        dynamic $stem = get(temp3, "stem");
        dynamic $bladeBranch = get(temp3, "bladeBranch");
        dynamic $tianxing = callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[$verifiedLianzhen, $tianxingBranch]);
        dynamic $blade = callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[$verifiedLianzhen, $bladeBranch]);
        dynamic $taboo = callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[$verifiedLianzhen, $mingGengTabooBranch]);
        return <String, dynamic>{
          "layer": $layer,
          "stem": $stem,
          "branch": $verifiedLianzhen,
          "tianxing": <String, dynamic>{"branch": $tianxingBranch, "relation": $tianxing},
          "blade": <String, dynamic>{"branch": $bladeBranch, "relation": $blade},
          "taboo": <String, dynamic>{"star": "天相", "branch": $mingGengTabooBranch, "relation": $taboo},
          "candidate": callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
            <dynamic>[
              ($stem == "庚"),
              $mingLianGuarded,
              callFn(v55_ziwei_xing_ji_tiger_inSight, <dynamic>[$tianxing]),
              callFn(v55_ziwei_xing_ji_tiger_inSight, <dynamic>[$blade]),
              callFn(v55_ziwei_xing_ji_tiger_inSight, <dynamic>[$taboo]),
            ],
          ]),
        };
        return absent;
      },
    ],
  );
  final temp4 = valuesOf($mingGengXingJi).toList();
  dynamic $mingGengNatal = arg(temp4, 0);
  dynamic $mingGengYearly = arg(temp4, 1);
  dynamic $lianzhenDoubleGuardWithTianxing = callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
    <dynamic>[
      callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[
        callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[$verifiedLianzhen, $verifiedDecadal]),
      ]),
      callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[
        callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[$verifiedLianzhen, $verifiedMinor]),
      ]),
      callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[
        callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[$verifiedLianzhen, $tianxingBranch]),
      ]),
    ],
  ]);
  dynamic $lianzhenNatalDoubleGuardCandidate = callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
    <dynamic>[
      $lianzhenDoubleGuardWithTianxing,
      callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[
        callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[$verifiedLianzhen, $verifiedNatalTaboo]),
      ]),
      callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[
        callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[$verifiedLianzhen, $verifiedNatalBlade]),
      ]),
    ],
  ]);
  dynamic $mingGengNatalOpposition = callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[
    $verifiedLianzhen,
    get(get($limits, "birthAnchoredMajorBranches"), "天相"),
  ]);
  dynamic $lianzhenMingGengNatalTabooOpposedDoubleGuardCandidate = callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
    <dynamic>[
      $lianzhenDoubleGuardWithTianxing,
      ($birthStem == "庚"),
      callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[
        callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[
          $verifiedLianzhen,
          get(get($mingGengNatal, "blade"), "branch"),
        ]),
      ]),
      (truth(($mingGengNatalOpposition == absent)) ? absent : ($mingGengNatalOpposition == "冲")),
    ],
  ]);
  dynamic $lianzhenNatalDoubleGuardWitness = (truth(($lianzhenNatalDoubleGuardCandidate == true))
      ? <String, dynamic>{
          "branch": $verifiedLianzhen,
          "birthStem": $birthStem,
          "tabooStar": $natalTabooStar,
          "tianxingBranch": $tianxingBranch,
          "bladeBranch": $verifiedNatalBlade,
        }
      : absent);
  dynamic $lianzhenYearSelfJiBladeDoubleGuardCandidate = callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
    <dynamic>[
      $lianzhenDoubleGuardWithTianxing,
      (truth((maybeGet($yearly, "stem") == absent))
          ? absent
          : both((get($yearly, "stem") == "丙"), () => (get($yearly, "tabooStar") == "廉贞"))),
      callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[
        callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[$verifiedLianzhen, maybeGet($yearly, "tabooBranch")]),
      ]),
      callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[
        callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[$verifiedLianzhen, maybeGet($yearly, "bladeBranch")]),
      ]),
    ],
  ]);
  dynamic $lianzhenYearSelfJiBladeDoubleGuardWitness = (truth(($lianzhenYearSelfJiBladeDoubleGuardCandidate == true))
      ? <String, dynamic>{
          "branch": $verifiedLianzhen,
          "annualStem": maybeGet($yearly, "stem"),
          "tabooStar": maybeGet($yearly, "tabooStar"),
          "tabooBranch": maybeGet($yearly, "tabooBranch"),
          "tianxingBranch": $tianxingBranch,
          "bladeBranch": maybeGet($yearly, "bladeBranch"),
        }
      : absent);
  dynamic $yearlyWenqu = ((truth((maybeGet($yearly, "stem") == "己")) && truth((get($yearly, "tabooStar") == "文曲")))
      ? callFn($locate, <dynamic>["文曲"])
      : absent);
  dynamic $lianzhenYearWenquBladeAtBothLimits = callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
    <dynamic>[
      $lianzhenDoubleGuardWithTianxing,
      (truth((maybeGet($yearly, "stem") == absent))
          ? absent
          : both((get($yearly, "stem") == "己"), () => (get($yearly, "tabooStar") == "文曲"))),
      callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[
        callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[$verifiedLianzhen, maybeGet($yearly, "bladeBranch")]),
      ]),
    ],
  ]);
  dynamic $lianzhenYearWenquRelation = callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[
    $verifiedLianzhen,
    $yearlyWenqu,
  ]);
  dynamic $lianzhenYearWenquWitness = <String, dynamic>{
    "branch": $verifiedLianzhen,
    "annualStem": maybeGet($yearly, "stem"),
    "tabooStar": maybeGet($yearly, "tabooStar"),
    "tabooBranch": $yearlyWenqu,
    "tianxingBranch": $tianxingBranch,
    "bladeBranch": maybeGet($yearly, "bladeBranch"),
  };
  dynamic $lianzhenYearWenquJiBladeDoubleGuardCandidate = callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
    <dynamic>[
      $lianzhenYearWenquBladeAtBothLimits,
      callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[$lianzhenYearWenquRelation]),
    ],
  ]);
  dynamic $lianzhenYearWenquJiBladeDoubleGuardWitness = (truth(($lianzhenYearWenquJiBladeDoubleGuardCandidate == true))
      ? $lianzhenYearWenquWitness
      : absent);
  dynamic $lianzhenYearWenquJiOpposedDoubleGuardCandidate = callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
    <dynamic>[
      $lianzhenYearWenquBladeAtBothLimits,
      (truth(($lianzhenYearWenquRelation == absent)) ? absent : ($lianzhenYearWenquRelation == "冲")),
    ],
  ]);
  dynamic $lianzhenYearWenquJiOpposedDoubleGuardWitness =
      (truth(($lianzhenYearWenquJiOpposedDoubleGuardCandidate == true))
      ? <String, dynamic>{...fields($lianzhenYearWenquWitness), "tabooRelation": "冲"}
      : absent);
  dynamic $lianzhenNatalSelfJiAnnualBladeCandidate = callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
    <dynamic>[
      $lianGuarded,
      ($birthStem == "丙"),
      callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[$tianxingAtLianzhen]),
      (truth((maybeGet($natalLayer, "tabooStar") == absent)) ? absent : (get($natalLayer, "tabooStar") == "廉贞")),
      callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[maybeGet($natalLayer, "lianTaboo")]),
      (truth((maybeGet($yearly, "lianBlade") == absent)) ? absent : (get($yearly, "lianBlade") == "冲")),
    ],
  ]);
  dynamic $lianzhenNatalSelfJiAnnualBladeWitness = (truth(($lianzhenNatalSelfJiAnnualBladeCandidate == true))
      ? <String, dynamic>{
          "branch": get($lianzhen, "branch"),
          "birthStem": $birthStem,
          "tabooStar": maybeGet($natalLayer, "tabooStar"),
          "tabooBranch": maybeGet($natalLayer, "tabooBranch"),
          "tianxingBranch": $tianxingBranch,
          "annualStem": maybeGet($yearly, "stem"),
          "annualBladeBranch": maybeGet($yearly, "bladeBranch"),
        }
      : absent);
  dynamic $qishaAtLife = callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[
    callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[get($qisha, "branch"), $lifeBranch]),
  ]);
  dynamic $qishaAtBody = callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[
    callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[get($qisha, "branch"), $bodyBranch]),
  ]);
  dynamic $qishaSubject = (truth((get(get(get($tiger, "principalSeatProof"), "qisha"), "verified") == true))
      ? callFn(v55_ziwei_xing_ji_tiger_any, <dynamic>[
          <dynamic>[$qishaAtLife, $qishaAtBody],
        ])
      : absent);
  dynamic $qishaAnnualTrigger = callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
    <dynamic>[
      $qishaSubject,
      callFn(v55_ziwei_xing_ji_tiger_inSight, <dynamic>[get($qisha, "annual")]),
      callFn(v55_ziwei_xing_ji_tiger_inSight, <dynamic>[maybeGet($yearly, "qishaTaboo")]),
    ],
  ]);
  dynamic $qishaSamePalaceAnnualJiBladeCandidate = callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
    <dynamic>[
      $qishaSubject,
      callFn(v55_ziwei_xing_ji_tiger_inSight, <dynamic>[maybeGet($yearly, "qishaTaboo")]),
      callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[
        callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[
          maybeGet($yearly, "bladeBranch"),
          maybeGet($yearly, "tabooBranch"),
        ]),
      ]),
    ],
  ]);
  dynamic $natalLucunBranch = maybeGet(
    invoke(get($limits, "verifiedBellNatalAid"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "star") == "禄存");
      },
    ]),
    "branch",
  );
  dynamic $support = invoke(
    <dynamic>[
      <String, dynamic>{"star": "紫微", "branch": get(get($limits, "verifiedMajorBranches"), "紫微")},
      <String, dynamic>{"star": "天相", "branch": get(get($limits, "verifiedMajorBranches"), "天相")},
      <String, dynamic>{"star": "本命禄存", "branch": $natalLucunBranch},
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          ...fields(callFn($across, <dynamic>[get($row, "branch")])),
          "qishaRelation": callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[
            get($qisha, "branch"),
            get($row, "branch"),
          ]),
        };
      },
    ],
  );
  dynamic $qishaTianxingJiCandidate = callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
    <dynamic>[
      $qishaAnnualTrigger,
      callFn(v55_ziwei_xing_ji_tiger_inSight, <dynamic>[$tianxingAtQisha]),
    ],
  ]);
  dynamic $qishaAnnualBladeJiCandidate = callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
    <dynamic>[
      $qishaAnnualTrigger,
      callFn(v55_ziwei_xing_ji_tiger_inSight, <dynamic>[maybeGet($yearly, "qishaBlade")]),
    ],
  ]);
  dynamic $qishaXingJiCandidate = callFn(v55_ziwei_xing_ji_tiger_any, <dynamic>[
    <dynamic>[$qishaTianxingJiCandidate, $qishaAnnualBladeJiCandidate, $qishaSamePalaceAnnualJiBladeCandidate],
  ]);
  dynamic $qishaSupportSeen = callFn(v55_ziwei_xing_ji_tiger_any, <dynamic>[
    invoke($support, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return callFn(v55_ziwei_xing_ji_tiger_inSight, <dynamic>[get($row, "qishaRelation")]);
      },
    ]),
  ]);
  dynamic $qishaSupportState = (truth(($qishaSupportSeen == absent))
      ? "unverified"
      : (truth($qishaSupportSeen) ? "seen" : "outside"));
  dynamic $qishaXingJiEvidence = (truth(($qishaXingJiCandidate == true))
      ? $qishaSupportState
      : (truth(($qishaXingJiCandidate == false)) ? "no-trigger" : absent));
  dynamic $mingTabooAgreement = both($yearly, () => (truth((get($yearly, "stem") == "庚")) ? absent : true));
  dynamic $mingTabooStar = maybeGet($yearly, "tabooStar");
  dynamic $mingTabooBranch = (truth(($mingTabooStar == absent))
      ? absent
      : (truth(invoke(objectClass, "hasOwn", <dynamic>[get($limits, "verifiedMajorBranches"), $mingTabooStar]))
            ? get(get($limits, "verifiedMajorBranches"), keyOf($mingTabooStar))
            : callFn($locate, <dynamic>[$mingTabooStar])));
  dynamic $mingTabooRelation = callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[
    get($qisha, "branch"),
    $mingTabooBranch,
  ]);
  dynamic $mingQishaNatalLucunWithAnnualOpposition = callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
    <dynamic>[
      $mingTabooAgreement,
      $qishaSamePalaceAnnualJiBladeCandidate,
      (truth(($mingTabooRelation == absent)) ? absent : ($mingTabooRelation == "冲")),
      callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[
        callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[$mingTabooBranch, maybeGet($yearly, "bladeBranch")]),
      ]),
      callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[
        callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[get($qisha, "branch"), $natalLucunBranch]),
      ]),
    ],
  ]);
  dynamic $taiSuiGuardsQisha = callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[get($qisha, "annual")]);
  dynamic $mingQishaNatalLucunSameSeatCandidate = callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
    <dynamic>[$mingQishaNatalLucunWithAnnualOpposition, $taiSuiGuardsQisha],
  ]);
  dynamic $mingQishaNatalLucunOffTaiSuiCandidate = callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
    <dynamic>[
      $mingQishaNatalLucunWithAnnualOpposition,
      (truth(($taiSuiGuardsQisha == absent)) ? absent : (!truth($taiSuiGuardsQisha))),
    ],
  ]);
  dynamic $mingQishaNatalLucunSeat = <String, dynamic>{
    "branch": get($qisha, "branch"),
    "birthStem": $birthStem,
    "annualStem": maybeGet($yearly, "stem"),
    "tabooStar": maybeGet($yearly, "tabooStar"),
    "tabooBranch": maybeGet($yearly, "tabooBranch"),
    "bladeBranch": maybeGet($yearly, "bladeBranch"),
  };
  dynamic $mingQishaNatalLucunWitness = (truth(($mingQishaNatalLucunSameSeatCandidate == true))
      ? $mingQishaNatalLucunSeat
      : absent);
  dynamic $mingQishaNatalLucunOffTaiSuiWitness = (truth(($mingQishaNatalLucunOffTaiSuiCandidate == true))
      ? <String, dynamic>{
          ...fields($mingQishaNatalLucunSeat),
          "annualBranch": $annualBranch,
          "annualRelation": get($qisha, "annual"),
        }
      : absent);
  dynamic $localContacts = (dynamic self, List argv) {
    dynamic $row = arg(argv, 0);
    return <String, dynamic>{
      ...fields($row),
      "lifeContact": callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[$lifeBranch, get($row, "branch")]),
      "bodyContact": callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[$bodyBranch, get($row, "branch")]),
    };
  };
  dynamic $nativeBlades = invoke(callFn($starsInGroup, <dynamic>["羊陀"]), "map", <dynamic>[
    (dynamic self, List argv) {
      final temp5 = arg(argv, 0);
      dynamic $star = get(temp5, "star");
      dynamic $branch = get(temp5, "branch");
      return callFn($localContacts, <dynamic>[
        <String, dynamic>{"star": $star, "branch": $branch},
      ]);
    },
  ]);
  dynamic $nativeSha = <dynamic>[
    ...valuesOf($nativeBlades),
    ...valuesOf(
      invoke(callFn($starsInGroup, <dynamic>["归档火铃"]), "map", <dynamic>[
        (dynamic self, List argv) {
          final temp6 = arg(argv, 0);
          dynamic $star = get(temp6, "star");
          dynamic $branch = get(temp6, "branch");
          return callFn($localContacts, <dynamic>[
            <String, dynamic>{"star": plus("归档", $star), "branch": $branch},
          ]);
        },
      ]),
    ),
  ];
  dynamic $nativeAdditionalSha = invoke(callFn($starsInGroup, <dynamic>["古空劫"]), "map", <dynamic>[
    (dynamic self, List argv) {
      final temp7 = arg(argv, 0);
      dynamic $star = get(temp7, "star");
      dynamic $branch = get(temp7, "branch");
      return callFn($localContacts, <dynamic>[
        <String, dynamic>{"star": $star, "branch": $branch},
      ]);
    },
  ]);
  if (truth(maybeGet($natalLayer, "tabooStar"))) {
    invoke($nativeAdditionalSha, "push", <dynamic>[
      callFn($localContacts, <dynamic>[
        <String, dynamic>{
          "star": get($natalLayer, "tabooStar"),
          "branch": get($natalLayer, "tabooBranch"),
          "stem": $birthStem,
        },
      ]),
    ]);
  }
  dynamic $acrossVerifiedLimits = (dynamic self, List argv) {
    dynamic $focus = arg(argv, 0);
    return <String, dynamic>{
      ...fields(callFn($across, <dynamic>[$focus])),
      "minor": callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[$focus, $verifiedMinor]),
    };
  };
  dynamic $lifeContact = callFn($acrossVerifiedLimits, <dynamic>[$lifeBranch]);
  dynamic $bodyContact = callFn($acrossVerifiedLimits, <dynamic>[$bodyBranch]);
  dynamic $pairedLimitVisits = (dynamic self, List argv) {
    dynamic $lifeDecadal = arg(argv, 0);
    dynamic $bodyDecadal = arg(argv, 1);
    return callFn(v55_ziwei_xing_ji_tiger_any, <dynamic>[
      <dynamic>[
        callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
          <dynamic>[
            callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[$lifeDecadal]),
            callFn(v55_ziwei_xing_ji_tiger_inSight, <dynamic>[get($bodyContact, "minor")]),
          ],
        ]),
        callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
          <dynamic>[
            callFn(v55_ziwei_xing_ji_tiger_inSight, <dynamic>[$lifeDecadal]),
            callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[get($bodyContact, "minor")]),
          ],
        ]),
        callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
          <dynamic>[
            callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[$bodyDecadal]),
            callFn(v55_ziwei_xing_ji_tiger_inSight, <dynamic>[get($lifeContact, "minor")]),
          ],
        ]),
        callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
          <dynamic>[
            callFn(v55_ziwei_xing_ji_tiger_inSight, <dynamic>[$bodyDecadal]),
            callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[get($lifeContact, "minor")]),
          ],
        ]),
      ],
    ]);
  };
  dynamic $femaleSourceFrame = (truth((get($natal, "gender") == "女"))
      ? true
      : (truth((get($natal, "gender") == "男")) ? false : absent));
  dynamic $separateLifeAndBody = (truth(($bodyBranch == absent)) ? absent : ($lifeBranch != $bodyBranch));
  dynamic $lifeBodyLimits = callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
    <dynamic>[
      $femaleSourceFrame,
      $separateLifeAndBody,
      callFn($pairedLimitVisits, <dynamic>[get($lifeContact, "decadal"), get($bodyContact, "decadal")]),
    ],
  ]);
  dynamic $guardsBothPalaces = (dynamic self, List argv) {
    dynamic $rows = arg(argv, 0);
    return callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
      <dynamic>[
        callFn(v55_ziwei_xing_ji_tiger_any, <dynamic>[
          invoke($rows, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[get($row, "lifeContact")]);
            },
          ]),
        ]),
        callFn(v55_ziwei_xing_ji_tiger_any, <dynamic>[
          invoke($rows, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[get($row, "bodyContact")]);
            },
          ]),
        ]),
      ],
    ]);
  };
  dynamic $lifeBodyShaCandidate = callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
    <dynamic>[
      $lifeBodyLimits,
      callFn($guardsBothPalaces, <dynamic>[$nativeSha]),
    ],
  ]);
  dynamic $lifeBodyAdditionalShaCandidate = callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
    <dynamic>[
      $lifeBodyLimits,
      callFn($guardsBothPalaces, <dynamic>[
        <dynamic>[...valuesOf($nativeSha), ...valuesOf($nativeAdditionalSha)],
      ]),
      callFn(v55_ziwei_xing_ji_tiger_any, <dynamic>[
        invoke($nativeAdditionalSha, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v55_ziwei_xing_ji_tiger_any, <dynamic>[
              <dynamic>[
                callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[get($row, "lifeContact")]),
                callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[get($row, "bodyContact")]),
              ],
            ]);
          },
        ]),
      ]),
    ],
  ]);
  dynamic $lifeBodyMingFixedFireBell = invoke(get($limits, "quanshuFixedFireBell"), "map", <dynamic>[$localContacts]);
  dynamic $lifeBodyMingFixedShaCandidate = callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
    <dynamic>[
      $lifeBodyLimits,
      callFn($guardsBothPalaces, <dynamic>[
        <dynamic>[
          ...valuesOf($nativeBlades),
          ...valuesOf($nativeAdditionalSha),
          ...valuesOf($lifeBodyMingFixedFireBell),
        ],
      ]),
      callFn(v55_ziwei_xing_ji_tiger_any, <dynamic>[
        invoke($lifeBodyMingFixedFireBell, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v55_ziwei_xing_ji_tiger_any, <dynamic>[
              <dynamic>[
                callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[get($row, "lifeContact")]),
                callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[get($row, "bodyContact")]),
              ],
            ]);
          },
        ]),
      ]),
    ],
  ]);
  dynamic $lifeBodyMingFixedPairVerified = callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
    <dynamic>[
      $femaleSourceFrame,
      $separateLifeAndBody,
      callFn($guardsBothPalaces, <dynamic>[$lifeBodyMingFixedFireBell]),
      callFn($pairedLimitVisits, <dynamic>[
        callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[$lifeBranch, $verifiedDecadal]),
        callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[$bodyBranch, $verifiedDecadal]),
      ]),
    ],
  ]);
  dynamic $qishaTiger = callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[get($qisha, "branch"), $annualTiger]);
  dynamic $qishaBellConditions = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    dynamic $relation = callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[get($qisha, "branch"), $branch]);
    dynamic $atSeatWithTiger = callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
      <dynamic>[
        callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[$qishaTiger]),
        callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[$relation]),
      ],
    ]);
    dynamic $aspectWithTiger = callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
      <dynamic>[
        callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[$qishaTiger]),
        (truth(($relation == absent)) ? absent : invoke(<dynamic>["冲", "三合"], "includes", <dynamic>[$relation])),
      ],
    ]);
    return <String, dynamic>{
      "branch": $branch,
      "relation": $relation,
      "natalBladeAtSeat": callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
        <dynamic>[
          $atSeatWithTiger,
          callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[maybeGet($natalLayer, "qishaBlade")]),
        ],
      ]),
      "annualBladeAtSeat": callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
        <dynamic>[
          $atSeatWithTiger,
          callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[maybeGet($yearly, "qishaBlade")]),
        ],
      ]),
      "natalBladeAtAspect": callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
        <dynamic>[
          $aspectWithTiger,
          callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[
            callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[$branch, maybeGet($natalLayer, "bladeBranch")]),
          ]),
        ],
      ]),
      "annualBladeAtAspect": callFn(v55_ziwei_xing_ji_tiger_all, <dynamic>[
        <dynamic>[
          $aspectWithTiger,
          callFn(v55_ziwei_xing_ji_tiger_atSeat, <dynamic>[
            callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[$branch, maybeGet($yearly, "bladeBranch")]),
          ]),
        ],
      ]),
    };
    return absent;
  };
  dynamic $archiveBell = callFn($qishaBellConditions, <dynamic>[$bellBranch]);
  dynamic $jielanBell = callFn($qishaBellConditions, <dynamic>[
    maybeGet(
      maybeInvoke(get($limits, "jielanFireBell"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "star") == "铃星");
        },
      ]),
      "branch",
    ),
  ]);
  dynamic $quanshuFixedBell = callFn($qishaBellConditions, <dynamic>[
    get(get(get($limits, "quanshuFixedFireBell"), keyOf(1)), "branch"),
  ]);
  dynamic $qishaJielanBellTigerCandidate = callFn(v55_ziwei_xing_ji_tiger_any, <dynamic>[
    <dynamic>[
      get($jielanBell, "natalBladeAtSeat"),
      get($jielanBell, "annualBladeAtSeat"),
      get($jielanBell, "natalBladeAtAspect"),
      get($jielanBell, "annualBladeAtAspect"),
    ],
  ]);
  dynamic $qishaQuanshuFixedBellTigerCandidate = callFn(v55_ziwei_xing_ji_tiger_any, <dynamic>[
    <dynamic>[
      get($quanshuFixedBell, "natalBladeAtSeat"),
      get($quanshuFixedBell, "annualBladeAtSeat"),
      get($quanshuFixedBell, "natalBladeAtAspect"),
      get($quanshuFixedBell, "annualBladeAtAspect"),
    ],
  ]);
  dynamic $lianzhenAnnualTiger = callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[
    get($lianzhen, "branch"),
    $annualTiger,
  ]);
  dynamic $lianzhenNatalTiger = callFn(v55_ziwei_xing_ji_tiger_contact, <dynamic>[
    get($lianzhen, "branch"),
    $natalTiger,
  ]);
  return <String, dynamic>{
    "ready": true,
    "profile": get(v55_ziwei_xing_ji_tiger_quanshuXingJiTigerPolicy, "profile"),
    "lunarYear": $lunarYear,
    "annualBranch": $annualBranch,
    "decadalBranch": $decadalBranch,
    "minorBranch": $minorBranch,
    "principalSeatProof": get($tiger, "principalSeatProof"),
    "ziweiBirthAnchorVerified": get($limits, "ziweiBirthAnchorVerified"),
    "parents": $parents,
    "lianzhen": $lianzhen,
    "qisha": $qisha,
    "layers": $layers,
    "tianxingBranch": $tianxingBranch,
    "tianxingPlacementProof": (truth(get($tianxing, "ready")) ? get($tianxing, "tianxingPlacementProof") : absent),
    "tianxingAtLianzhen": $tianxingAtLianzhen,
    "tianxingAtQisha": $tianxingAtQisha,
    "annualTiger": $annualTiger,
    "natalTiger": $natalTiger,
    "bellBranch": $bellBranch,
    "lifeBranch": $lifeBranch,
    "bodyBranch": $bodyBranch,
    "lifeContact": $lifeContact,
    "bodyContact": $bodyContact,
    "nativeSha": $nativeSha,
    "nativeAdditionalSha": $nativeAdditionalSha,
    "lifeBodyShaCandidate": $lifeBodyShaCandidate,
    "lifeBodyAdditionalShaCandidate": $lifeBodyAdditionalShaCandidate,
    "lifeBodyMingFixedFireBell": $lifeBodyMingFixedFireBell,
    "lifeBodyMingFixedShaCandidate": $lifeBodyMingFixedShaCandidate,
    "lifeBodyMingFixedPairVerified": $lifeBodyMingFixedPairVerified,
    "qishaAtLife": $qishaAtLife,
    "qishaAtBody": $qishaAtBody,
    "qishaTiger": $qishaTiger,
    "qishaBell": get($archiveBell, "relation"),
    "support": $support,
    "lianzhenAnnualTiger": $lianzhenAnnualTiger,
    "lianzhenNatalTiger": $lianzhenNatalTiger,
    "parentMoonTigerCandidate": $parentMoonTigerCandidate,
    "parentMoonSuiGuardTigerTrineCandidate": $parentMoonSuiGuardTigerTrineCandidate,
    "parentMoonSuiTigerTrinesCandidate": $parentMoonSuiTigerTrinesCandidate,
    "parentMoonYearContactsCandidate": $parentMoonYearContactsCandidate,
    "parentMoonNatalSameSeatCandidate": $parentMoonNatalSameSeatCandidate,
    "parentMoonEvidence": (truth(($parentMoonYearContactsCandidate == true))
        ? <String, dynamic>{
            "volume2Grade": maybeGet(get($tiger, "moon"), "volume2Grade"),
            "volume3Grade": maybeGet(get($tiger, "moon"), "volume3Grade"),
            "calendar": get($tiger, "parentMoonCalendar"),
            "yangTuo": $parentMoonYangTuo,
          }
        : absent),
    "lianzhenNatalXingJiBladeCandidate": maybeGet($natalLayer, "lianzhenXingJiBladeCandidate"),
    "lianzhenYearXingJiBladeCandidate": maybeGet($yearly, "lianzhenXingJiBladeCandidate"),
    "lianzhenNatalPlacementProof": get(v55_ziwei_xing_ji_tiger_quanshuXingJiTigerPolicy, "lianzhenNatalPlacement"),
    "lianzhenMingGengTabooProfile": get(v55_ziwei_xing_ji_tiger_quanshuXingJiTigerPolicy, "lianzhenMingGengTaboo"),
    "lianzhenMingGengNatalXingJiBladeCandidate": get($mingGengNatal, "candidate"),
    "lianzhenMingGengNatalTabooOpposedDoubleGuardCandidate": $lianzhenMingGengNatalTabooOpposedDoubleGuardCandidate,
    "lianzhenMingGengYearXingJiBladeCandidate": get($mingGengYearly, "candidate"),
    "lianzhenMingGengXingJiWitnesses": invoke($mingGengXingJi, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "candidate") == true);
      },
    ]),
    "lianzhenNatalDoubleGuardCandidate": $lianzhenNatalDoubleGuardCandidate,
    "lianzhenNatalDoubleGuardWitness": $lianzhenNatalDoubleGuardWitness,
    "lianzhenYearSelfJiBladeDoubleGuardCandidate": $lianzhenYearSelfJiBladeDoubleGuardCandidate,
    "lianzhenYearSelfJiBladeDoubleGuardWitness": $lianzhenYearSelfJiBladeDoubleGuardWitness,
    "lianzhenYearWenquJiBladeDoubleGuardCandidate": $lianzhenYearWenquJiBladeDoubleGuardCandidate,
    "lianzhenYearWenquJiBladeDoubleGuardWitness": $lianzhenYearWenquJiBladeDoubleGuardWitness,
    "lianzhenYearWenquJiOpposedDoubleGuardCandidate": $lianzhenYearWenquJiOpposedDoubleGuardCandidate,
    "lianzhenYearWenquJiOpposedDoubleGuardWitness": $lianzhenYearWenquJiOpposedDoubleGuardWitness,
    "lianzhenNatalSelfJiAnnualBladeCandidate": $lianzhenNatalSelfJiAnnualBladeCandidate,
    "lianzhenNatalSelfJiAnnualBladeWitness": $lianzhenNatalSelfJiAnnualBladeWitness,
    "lianzhenAtSuiMinor": get($tiger, "lianzhenAnnualTigerTrineCandidate"),
    "qishaTianxingJiCandidate": $qishaTianxingJiCandidate,
    "qishaAnnualBladeJiCandidate": $qishaAnnualBladeJiCandidate,
    "qishaSamePalaceAnnualJiBladeCandidate": $qishaSamePalaceAnnualJiBladeCandidate,
    "qishaXingJiEvidence": $qishaXingJiEvidence,
    "mingQishaLucunPolicy": get(v55_ziwei_xing_ji_tiger_quanshuXingJiTigerPolicy, "mingQishaLucun"),
    "mingQishaNatalLucunSameSeatCandidate": $mingQishaNatalLucunSameSeatCandidate,
    "mingQishaNatalLucunWitness": $mingQishaNatalLucunWitness,
    "mingQishaNatalLucunOffTaiSuiCandidate": $mingQishaNatalLucunOffTaiSuiCandidate,
    "mingQishaNatalLucunOffTaiSuiWitness": $mingQishaNatalLucunOffTaiSuiWitness,
    "qishaNatalBladeTigerCandidate": get($archiveBell, "natalBladeAtSeat"),
    "qishaYearBladeTigerCandidate": get($archiveBell, "annualBladeAtSeat"),
    "qishaNatalBladeAspectTigerCandidate": get($archiveBell, "natalBladeAtAspect"),
    "qishaYearBladeAspectTigerCandidate": get($archiveBell, "annualBladeAtAspect"),
    "jielanFireBellProfile": v31_ziwei_firebell_positions_jielanFireBellProfile,
    "jielanBell": $jielanBell,
    "qishaJielanBellTigerCandidate": $qishaJielanBellTigerCandidate,
    "quanshuFixedFireBellProfile": v31_ziwei_firebell_positions_quanshuFixedFireBellProfile,
    "quanshuFixedBell": $quanshuFixedBell,
    "qishaQuanshuFixedBellTigerCandidate": $qishaQuanshuFixedBellTigerCandidate,
    "qishaQuanshuFixedNatalBladeTigerCandidate": get($quanshuFixedBell, "natalBladeAtSeat"),
  };
  return absent;
}
