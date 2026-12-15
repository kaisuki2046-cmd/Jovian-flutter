// GENERATED from src/features/fortune/control/ziwei-shangshi-limits.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v59_ziwei_shangshi_limits_visible = <dynamic>["守", "冲", "三合"];
dynamic v59_ziwei_shangshi_limits_quanshuShangShiDiagramBranches = <String, dynamic>{
  "天伤": "子辰卯午未",
  "天使": "丑卯辰酉戌",
  "both": "寅申巳亥",
};
dynamic v59_ziwei_shangshi_limits_all = (dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  return (truth(invoke($values, "includes", <dynamic>[false]))
      ? false
      : (truth(invoke($values, "includes", <dynamic>[absent])) ? absent : true));
};
dynamic v59_ziwei_shangshi_limits_any = (dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  return (truth(invoke($values, "includes", <dynamic>[true]))
      ? true
      : (truth(invoke($values, "includes", <dynamic>[absent])) ? absent : false));
};
dynamic v59_ziwei_shangshi_limits_seatRelation = (dynamic self, List argv) {
  dynamic $focus = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  return ((truth($focus) && truth($target))
      ? callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[$focus, $target])
      : absent);
};
dynamic v59_ziwei_shangshi_limits_seated = (dynamic self, List argv) {
  dynamic $relation = arg(argv, 0);
  return (truth(($relation == absent)) ? absent : ($relation == "守"));
};
dynamic v59_ziwei_shangshi_limits_inArea = (dynamic self, List argv) {
  dynamic $relation = arg(argv, 0);
  return (truth(($relation == absent))
      ? absent
      : invoke(v59_ziwei_shangshi_limits_visible, "includes", <dynamic>[$relation]));
};
dynamic v59_ziwei_shangshi_limits_inAspect = (dynamic self, List argv) {
  dynamic $relation = arg(argv, 0);
  return (truth(($relation == absent)) ? absent : either(($relation == "冲"), () => ($relation == "三合")));
};
dynamic v59_ziwei_shangshi_limits_quanshuShangShiLimitPolicy = <String, dynamic>{
  "profile": "quanshu-shangshi-limit-branches-v2",
  "year": "same-candidate-and-native-lunar-year-limit-intersection",
  "mingEnvoyJumenJi": "quanshu-nanyangtang-envoy-annual-ding-jumen-ji-v1",
  "tianshang": "one-limit-seated-with-verified-annual-contact",
  "tianshi": "annual-and-two-limits-all-seated-at-verified-envoy-palace",
  "positions": "source-bound-shang-shi-relief-pairs-and-labelled-archive-fire",
  "mixedRelief": "one-named-support-guards-and-a-different-source-group-aspects-the-same-palace",
  "annualFire": "annual-yang-and-archive-fire-share-one-palace-with-verified-jumen-and-tianji-contacts",
  "fireComparison": v31_ziwei_firebell_positions_jielanFireBellProfile,
  "empty":
      "absence-only-with-fourteen-major-seats-rechecked-on-the-nanyang-sequence-and-four-source-assistants-plus-lucun",
};
dynamic v59_ziwei_shangshi_limits_quanshuShangShiLimits(dynamic self, List argv) {
  dynamic $limits = arg(argv, 0);
  if (!truth(get($limits, "ready"))) {
    return <String, dynamic>{"ready": false};
  }
  dynamic $fire = maybeInvoke(
    maybeGet(
      invoke(get($limits, "adverse"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $group = arg(argv, 0);
          return (get($group, "name") == "归档火铃");
        },
      ]),
      "stars",
    ),
    "find",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "star") == "火星");
      },
    ],
  );
  dynamic $jielanFire = maybeInvoke(get($limits, "jielanFireBell"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "star") == "火星");
    },
  ]);
  dynamic $quanshuFixedFire = get(get($limits, "quanshuFixedFireBell"), keyOf(0));
  dynamic $sheep = invoke(get($limits, "verifiedNatalYangTuo"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "star") == "擎羊");
    },
  ]);
  dynamic $annualStem = get("甲乙丙丁戊己庚辛壬癸", keyOf(remainder(plus(get($limits, "lunarYear"), 6), 10)));
  dynamic $annualYangTuo = callFn(v30_ziwei_quanshu_quanshuLuYangTuo, <dynamic>[$annualStem]);
  dynamic $annualSheepBranch = get($annualYangTuo, "qingyangBranch");
  dynamic $diagramAdverse = <dynamic>[
    ...valuesOf(
      invoke(get($limits, "verifiedNatalYangTuo"), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return <String, dynamic>{"star": get($row, "star"), "branch": get($row, "branch"), "layer": "本命"};
        },
      ]),
    ),
    <String, dynamic>{"star": "擎羊", "branch": $annualSheepBranch, "layer": "流年"},
    <String, dynamic>{"star": "陀罗", "branch": get($annualYangTuo, "tuoluoBranch"), "layer": "流年"},
  ];
  dynamic $checkedPosition = (dynamic self, List argv) {
    dynamic $row = arg(argv, 0);
    return (truth(
          invoke(objectClass, "hasOwn", <dynamic>[get($limits, "birthAnchoredMajorBranches"), get($row, "star")]),
        )
        ? get(get($limits, "birthAnchoredMajorBranches"), keyOf(get($row, "star")))
        : get($row, "branch"));
  };
  dynamic $verifiedNobleBranches = construct(setFn, <dynamic>[
    invoke(
      invoke(get($limits, "verifiedBellNatalAid"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both((get($row, "star") == "魁钺组"), () => (get($row, "branch") != absent));
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "branch");
        },
      ],
    ),
  ]);
  dynamic $inventory = <dynamic>[
    ...valuesOf(
      invoke(get($limits, "principalPositions"), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return <String, dynamic>{
            ...fields($row),
            "branch": callFn($checkedPosition, <dynamic>[$row]),
          };
        },
      ]),
    ),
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
  ];
  dynamic $principalInventoryComplete = invoke($inventory, "every", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "branch") != absent);
    },
  ]);
  dynamic $unverifiedMajorStars = invoke(
    invoke(invoke(objectClass, "entries", <dynamic>[get($limits, "birthAnchoredMajorBranches")]), "filter", <dynamic>[
      (dynamic self, List argv) {
        final temp2 = valuesOf(arg(argv, 0)).toList();
        dynamic $branch = arg(temp2, 1);
        return ($branch == absent);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp1 = valuesOf(arg(argv, 0)).toList();
        dynamic $star = arg(temp1, 0);
        return $star;
      },
    ],
  );
  dynamic $adverseStars = <dynamic>[
    <String, dynamic>{"star": "擎羊", "branch": maybeGet($sheep, "branch")},
    ...valuesOf(
      invoke(
        <dynamic>["巨门", "天机"],
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $star = arg(argv, 0);
            return <String, dynamic>{
              "star": $star,
              "branch": maybeGet(
                invoke($inventory, "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "star") == $star);
                  },
                ]),
                "branch",
              ),
            };
          },
        ],
      ),
    ),
  ];
  dynamic $forAnchor = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    dynamic $branch = maybeGet(
      invoke(get($limits, "verifiedShangShi"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "star") == $star);
        },
      ]),
      "branch",
    );
    dynamic $annualRelation = callFn(v59_ziwei_shangshi_limits_seatRelation, <dynamic>[
      $branch,
      get($limits, "annualBranch"),
    ]);
    dynamic $decadalRelation = callFn(v59_ziwei_shangshi_limits_seatRelation, <dynamic>[
      $branch,
      (truth((maybeGet(get($limits, "sourceDecadal"), "verified") == true))
          ? get(get($limits, "sourceDecadal"), "branch")
          : absent),
    ]);
    dynamic $minorRelation = callFn(v59_ziwei_shangshi_limits_seatRelation, <dynamic>[
      $branch,
      (truth((maybeGet(get($limits, "sourceMinor"), "verified") == true))
          ? get(get($limits, "sourceMinor"), "branch")
          : absent),
    ]);
    dynamic $limitAtSeat = <dynamic>[
      callFn(v59_ziwei_shangshi_limits_seated, <dynamic>[$decadalRelation]),
      callFn(v59_ziwei_shangshi_limits_seated, <dynamic>[$minorRelation]),
    ];
    dynamic $arrival = (truth(($star == "天伤"))
        ? callFn(v59_ziwei_shangshi_limits_all, <dynamic>[
            <dynamic>[
              callFn(v59_ziwei_shangshi_limits_inArea, <dynamic>[$annualRelation]),
              callFn(v59_ziwei_shangshi_limits_any, <dynamic>[$limitAtSeat]),
            ],
          ])
        : callFn(v59_ziwei_shangshi_limits_all, <dynamic>[
            <dynamic>[
              callFn(v59_ziwei_shangshi_limits_seated, <dynamic>[$annualRelation]),
              ...valuesOf($limitAtSeat),
            ],
          ]));
    dynamic $localPrincipals = (truth($branch)
        ? invoke(
            invoke($inventory, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "branch") == $branch);
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "star");
              },
            ],
          )
        : absent);
    dynamic $noLocalPrincipals = (truth(maybeGet($localPrincipals, "length"))
        ? false
        : ((truth($branch) && truth($principalInventoryComplete)) ? true : absent));
    dynamic $relief = invoke(get($limits, "relief"), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $group = arg(argv, 0);
        dynamic $stars = invoke(get($group, "stars"), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            dynamic $verifiedBranch =
                ((truth((get($group, "name") == "魁钺无序组")) &&
                    !truth(invoke($verifiedNobleBranches, "has", <dynamic>[get($row, "branch")])))
                ? absent
                : callFn($checkedPosition, <dynamic>[$row]));
            return <String, dynamic>{
              "star": get($row, "star"),
              "branch": $verifiedBranch,
              "relation": callFn(v59_ziwei_shangshi_limits_seatRelation, <dynamic>[$branch, $verifiedBranch]),
            };
            return absent;
          },
        ]);
        return <String, dynamic>{
          "name": get($group, "name"),
          "stars": $stars,
          "present": callFn(v59_ziwei_shangshi_limits_all, <dynamic>[
            invoke($stars, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return callFn(v59_ziwei_shangshi_limits_inArea, <dynamic>[get($row, "relation")]);
              },
            ]),
          ]),
        };
        return absent;
      },
    ]);
    dynamic $reliefStars = invoke($relief, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $group = arg(argv, 0);
        return invoke(get($group, "stars"), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return <String, dynamic>{...fields($row), "group": get($group, "name")};
          },
        ]);
      },
    ]);
    dynamic $imperialPair = invoke($relief, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $group = arg(argv, 0);
        return (get($group, "name") == "紫微天府");
      },
    ]);
    dynamic $auxiliaryPairs = invoke($relief, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $group = arg(argv, 0);
        return (get($group, "name") != "紫微天府");
      },
    ]);
    dynamic $twoAuxiliaryPairs = callFn(v59_ziwei_shangshi_limits_any, <dynamic>[
      invoke($auxiliaryPairs, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $first = arg(argv, 0);
          dynamic $index = arg(argv, 1);
          return invoke(invoke($auxiliaryPairs, "slice", <dynamic>[plus($index, 1)]), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $second = arg(argv, 0);
              return callFn(v59_ziwei_shangshi_limits_all, <dynamic>[
                <dynamic>[get($first, "present"), get($second, "present")],
              ]);
            },
          ]);
        },
      ]),
    ]);
    dynamic $mingNamedReliefCandidate = callFn(v59_ziwei_shangshi_limits_all, <dynamic>[
      <dynamic>[
        callFn(v59_ziwei_shangshi_limits_seated, <dynamic>[$annualRelation]),
        ...valuesOf($limitAtSeat),
        maybeGet($imperialPair, "present"),
        both(
          $imperialPair,
          () => callFn(v59_ziwei_shangshi_limits_any, <dynamic>[
            invoke(get($imperialPair, "stars"), "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return callFn(v59_ziwei_shangshi_limits_seated, <dynamic>[get($row, "relation")]);
              },
            ]),
          ]),
        ),
        $twoAuxiliaryPairs,
      ],
    ]);
    dynamic $crossGroupRelief = invoke($reliefStars, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $guard = arg(argv, 0);
        return invoke(
          invoke($reliefStars, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $aspect = arg(argv, 0);
              return (get($aspect, "group") != get($guard, "group"));
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $aspect = arg(argv, 0);
              return <String, dynamic>{
                "guard": $guard,
                "aspect": $aspect,
                "candidate": callFn(v59_ziwei_shangshi_limits_all, <dynamic>[
                  <dynamic>[
                    callFn(v59_ziwei_shangshi_limits_seated, <dynamic>[get($guard, "relation")]),
                    callFn(v59_ziwei_shangshi_limits_inAspect, <dynamic>[get($aspect, "relation")]),
                  ],
                ]),
              };
            },
          ],
        );
      },
    ]);
    final temp3 = valuesOf(
      invoke($adverseStars, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return <String, dynamic>{
            ...fields($row),
            "relation": callFn(v59_ziwei_shangshi_limits_seatRelation, <dynamic>[$branch, get($row, "branch")]),
          };
        },
      ]),
    ).toList();
    dynamic $natalSheep = arg(temp3, 0);
    dynamic $jumen = arg(temp3, 1);
    dynamic $tianji = arg(temp3, 2);
    dynamic $annualSheep = <String, dynamic>{
      "branch": $annualSheepBranch,
      "relation": callFn(v59_ziwei_shangshi_limits_seatRelation, <dynamic>[$branch, $annualSheepBranch]),
    };
    dynamic $checkFire = (dynamic self, List argv) {
      dynamic $label = arg(argv, 0);
      dynamic $fireBranch = arg(argv, 1);
      dynamic $fire = <String, dynamic>{
        "star": $label,
        "branch": $fireBranch,
        "relation": callFn(v59_ziwei_shangshi_limits_seatRelation, <dynamic>[$branch, $fireBranch]),
      };
      dynamic $required = callFn(v59_ziwei_shangshi_limits_all, <dynamic>[
        <dynamic>[
          $arrival,
          $noLocalPrincipals,
          callFn(v59_ziwei_shangshi_limits_inArea, <dynamic>[get($fire, "relation")]),
          callFn(v59_ziwei_shangshi_limits_inArea, <dynamic>[get($jumen, "relation")]),
          callFn(v59_ziwei_shangshi_limits_inArea, <dynamic>[get($tianji, "relation")]),
        ],
      ]);
      dynamic $annualSamePalace = (truth(($fireBranch == absent)) ? absent : ($fireBranch == $annualSheepBranch));
      return <String, dynamic>{
        "fire": $fire,
        "withNatalSheep": callFn(v59_ziwei_shangshi_limits_all, <dynamic>[
          <dynamic>[
            $required,
            callFn(v59_ziwei_shangshi_limits_inArea, <dynamic>[get($natalSheep, "relation")]),
          ],
        ]),
        "withAnnualSheep": callFn(v59_ziwei_shangshi_limits_all, <dynamic>[
          <dynamic>[$required, $annualSamePalace],
        ]),
      };
      return absent;
    };
    dynamic $archived = callFn($checkFire, <dynamic>["归档火星", maybeGet($fire, "branch")]);
    dynamic $jielan = callFn($checkFire, <dynamic>["《捷览》火星", maybeGet($jielanFire, "branch")]);
    dynamic $nanyang = callFn($checkFire, <dynamic>["南阳堂明刊火星", get($quanshuFixedFire, "branch")]);
    dynamic $xuAdverse = ((truth(($star == "天使")) && truth(($branch == "戌")))
        ? invoke($diagramAdverse, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "branch") == $branch);
            },
          ])
        : <dynamic>[]);
    dynamic $diagram = (truth($branch)
        ? <String, dynamic>{
            "listedForStar": invoke(
              get(v59_ziwei_shangshi_limits_quanshuShangShiDiagramBranches, keyOf($star)),
              "includes",
              <dynamic>[$branch],
            ),
            "sharedLabel": invoke(
              get(v59_ziwei_shangshi_limits_quanshuShangShiDiagramBranches, "both"),
              "includes",
              <dynamic>[$branch],
            ),
            "haiSidebar": ($branch == "亥"),
            "wuBodyBranch": ((truth(($star == "天伤")) && truth(($branch == "午"))) ? get($limits, "bodyBranch") : absent),
            "wuBodyRelation": ((truth(($star == "天伤")) && truth(($branch == "午")))
                ? callFn(v59_ziwei_shangshi_limits_seatRelation, <dynamic>[$branch, get($limits, "bodyBranch")])
                : absent),
            "xuAdverse": $xuAdverse,
          }
        : absent);
    dynamic $xuDiagramCandidate = callFn(v59_ziwei_shangshi_limits_all, <dynamic>[
      <dynamic>[
        (truth(($branch == absent)) ? absent : both(($star == "天使"), () => ($branch == "戌"))),
        $arrival,
        callFn(v59_ziwei_shangshi_limits_any, <dynamic>[
          invoke($diagramAdverse, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v59_ziwei_shangshi_limits_seated, <dynamic>[
                callFn(v59_ziwei_shangshi_limits_seatRelation, <dynamic>[$branch, get($row, "branch")]),
              ]);
            },
          ]),
        ]),
      ],
    ]);
    return <String, dynamic>{
      "star": $star,
      "branch": $branch,
      "annualRelation": $annualRelation,
      "decadalRelation": $decadalRelation,
      "minorRelation": $minorRelation,
      "arrival": $arrival,
      "localPrincipals": $localPrincipals,
      "noLocalPrincipals": $noLocalPrincipals,
      "relief": $relief,
      "adverse": <dynamic>[$natalSheep, get($archived, "fire"), $jumen, $tianji],
      "jielan": $jielan,
      "nanyang": $nanyang,
      "diagram": $diagram,
      "xuDiagramCandidate": $xuDiagramCandidate,
      "crossGroupReliefWitnesses": (truth(($arrival == true))
          ? invoke($crossGroupRelief, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "candidate");
              },
            ])
          : <dynamic>[]),
      "annualSheep": $annualSheep,
      "reliefCandidate": callFn(v59_ziwei_shangshi_limits_all, <dynamic>[
        <dynamic>[
          $arrival,
          callFn(v59_ziwei_shangshi_limits_any, <dynamic>[
            invoke($relief, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "present");
              },
            ]),
          ]),
        ],
      ]),
      "mingNamedReliefCandidate": $mingNamedReliefCandidate,
      "crossGroupReliefCandidate": callFn(v59_ziwei_shangshi_limits_all, <dynamic>[
        <dynamic>[
          $arrival,
          callFn(v59_ziwei_shangshi_limits_any, <dynamic>[
            invoke($crossGroupRelief, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "candidate");
              },
            ]),
          ]),
        ],
      ]),
      "adverseCandidate": get($archived, "withNatalSheep"),
      "annualFirePairCandidate": get($archived, "withAnnualSheep"),
      "jielanFireCandidate": callFn(v59_ziwei_shangshi_limits_any, <dynamic>[
        <dynamic>[get($jielan, "withNatalSheep"), get($jielan, "withAnnualSheep")],
      ]),
      "quanshuFixedFireCandidate": callFn(v59_ziwei_shangshi_limits_any, <dynamic>[
        <dynamic>[get($nanyang, "withNatalSheep"), get($nanyang, "withAnnualSheep")],
      ]),
    };
    return absent;
  };
  dynamic $tianshang = callFn($forAnchor, <dynamic>["天伤"]);
  dynamic $tianshi = callFn($forAnchor, <dynamic>["天使"]);
  dynamic $tianshangTripleGuard = callFn(v59_ziwei_shangshi_limits_all, <dynamic>[
    invoke(
      <dynamic>[
        get($tianshang, "annualRelation"),
        get($tianshang, "decadalRelation"),
        get($tianshang, "minorRelation"),
      ],
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $relation = arg(argv, 0);
          return (truth(($relation == absent)) ? absent : ($relation == "守"));
        },
      ],
    ),
  ]);
  dynamic $tianshangFire = get(get($tianshang, "nanyang"), "fire");
  dynamic $tianshangFireRelation = get($tianshangFire, "relation");
  dynamic $tianshangDirectFire = (truth(($tianshangFireRelation == absent))
      ? absent
      : invoke(<dynamic>["守", "冲"], "includes", <dynamic>[$tianshangFireRelation]));
  dynamic $tianshangMingAnnualFireYangDoubleGuardCandidate = callFn(v59_ziwei_shangshi_limits_all, <dynamic>[
    <dynamic>[$tianshangTripleGuard, get(get($tianshang, "nanyang"), "withAnnualSheep"), $tianshangDirectFire],
  ]);
  final temp4 = valuesOf(get($tianshang, "adverse")).toList();
  dynamic $tianshangNatalYang = arg(temp4, 0);
  dynamic $tianshangJumen = arg(temp4, 2);
  dynamic $tianshangTianji = arg(temp4, 3);
  dynamic $tianshangMingNatalFireYangDoubleGuardCandidate = callFn(v59_ziwei_shangshi_limits_all, <dynamic>[
    <dynamic>[
      $tianshangTripleGuard,
      get(get($tianshang, "nanyang"), "withNatalSheep"),
      callFn(v59_ziwei_shangshi_limits_any, <dynamic>[
        <dynamic>[
          $tianshangDirectFire,
          callFn(v59_ziwei_shangshi_limits_seated, <dynamic>[get($tianshangNatalYang, "relation")]),
        ],
      ]),
    ],
  ]);
  dynamic $tianshangMingNatalFireYangDoubleGuardWitness =
      (truth(($tianshangMingNatalFireYangDoubleGuardCandidate == true))
      ? <String, dynamic>{
          "branch": get($tianshang, "branch"),
          "yang": $tianshangNatalYang,
          "fire": $tianshangFire,
          "jumen": $tianshangJumen,
          "tianji": $tianshangTianji,
        }
      : absent);
  dynamic $jumen = invoke(get($tianshi, "adverse"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "star") == "巨门");
    },
  ]);
  dynamic $tianshiMingAnnualJumenJiCandidate = callFn(v59_ziwei_shangshi_limits_all, <dynamic>[
    <dynamic>[
      get($tianshi, "arrival"),
      get($tianshi, "noLocalPrincipals"),
      ($annualStem == "丁"),
      callFn(v59_ziwei_shangshi_limits_inAspect, <dynamic>[maybeGet($jumen, "relation")]),
      callFn(v59_ziwei_shangshi_limits_seated, <dynamic>[get(get($tianshi, "annualSheep"), "relation")]),
      callFn(v59_ziwei_shangshi_limits_inAspect, <dynamic>[get(get(get($tianshi, "nanyang"), "fire"), "relation")]),
    ],
  ]);
  dynamic $tianshiMingAnnualJumenJiWitness = (truth(($tianshiMingAnnualJumenJiCandidate == true))
      ? <String, dynamic>{
          "branch": get($tianshi, "branch"),
          "annualStem": $annualStem,
          "jumen": $jumen,
          "fire": get(get($tianshi, "nanyang"), "fire"),
          "yang": <String, dynamic>{"star": "流年擎羊", ...fields(get($tianshi, "annualSheep"))},
        }
      : absent);
  return <String, dynamic>{
    "ready": true,
    "profile": get(v59_ziwei_shangshi_limits_quanshuShangShiLimitPolicy, "profile"),
    "lunarYear": get($limits, "lunarYear"),
    "ziweiBirthAnchorVerified": get($limits, "ziweiBirthAnchorVerified"),
    "limitPlacementProof": get($limits, "limitPlacementProof"),
    "annualBranch": get($limits, "annualBranch"),
    "decadalBranch": get($limits, "decadalBranch"),
    "minorBranch": get($limits, "minorBranch"),
    "principalInventoryComplete": $principalInventoryComplete,
    "unverifiedMajorStars": $unverifiedMajorStars,
    "tianshang": $tianshang,
    "tianshi": $tianshi,
    "tianshangReliefCandidate": get($tianshang, "reliefCandidate"),
    "tianshangAdverseCandidate": get($tianshang, "adverseCandidate"),
    "tianshiReliefCandidate": get($tianshi, "reliefCandidate"),
    "tianshiAdverseCandidate": get($tianshi, "adverseCandidate"),
    "tianshangMingNamedReliefCandidate": get($tianshang, "mingNamedReliefCandidate"),
    "tianshangMingAnnualFireYangDoubleGuardCandidate": $tianshangMingAnnualFireYangDoubleGuardCandidate,
    "tianshangMingNatalFireYangDoubleGuardCandidate": $tianshangMingNatalFireYangDoubleGuardCandidate,
    "tianshangMingNatalFireYangDoubleGuardWitness": $tianshangMingNatalFireYangDoubleGuardWitness,
    "tianshiMingNamedReliefCandidate": get($tianshi, "mingNamedReliefCandidate"),
    "tianshangCrossGroupReliefCandidate": get($tianshang, "crossGroupReliefCandidate"),
    "tianshangAnnualFirePairCandidate": get($tianshang, "annualFirePairCandidate"),
    "tianshiCrossGroupReliefCandidate": get($tianshi, "crossGroupReliefCandidate"),
    "tianshiAnnualFirePairCandidate": get($tianshi, "annualFirePairCandidate"),
    "tianshiXuDiagramCandidate": get($tianshi, "xuDiagramCandidate"),
    "jielanFireBellProfile": v31_ziwei_firebell_positions_jielanFireBellProfile,
    "tianshangJielanFireCandidate": get($tianshang, "jielanFireCandidate"),
    "tianshiJielanFireCandidate": get($tianshi, "jielanFireCandidate"),
    "quanshuFixedFireBellProfile": v31_ziwei_firebell_positions_quanshuFixedFireBellProfile,
    "tianshangQuanshuFixedFireCandidate": get($tianshang, "quanshuFixedFireCandidate"),
    "tianshiQuanshuFixedFireCandidate": get($tianshi, "quanshuFixedFireCandidate"),
    "tianshiMingJumenJiProfile": get(v59_ziwei_shangshi_limits_quanshuShangShiLimitPolicy, "mingEnvoyJumenJi"),
    "tianshiMingAnnualJumenJiCandidate": $tianshiMingAnnualJumenJiCandidate,
    "tianshiMingAnnualJumenJiWitness": $tianshiMingAnnualJumenJiWitness,
  };
  return absent;
}
