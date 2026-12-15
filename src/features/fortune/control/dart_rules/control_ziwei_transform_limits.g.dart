// GENERATED from src/features/fortune/control/ziwei-transform-limits.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v46_ziwei_transform_limits_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v46_ziwei_transform_limits_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v46_ziwei_transform_limits_visible = <dynamic>["守", "冲", "三合"];
dynamic v46_ziwei_transform_limits_aspects = <dynamic>["冲", "三合"];
dynamic v46_ziwei_transform_limits_any = (dynamic self, List argv) {
  dynamic $states = arg(argv, 0);
  return (truth(invoke($states, "includes", <dynamic>[true]))
      ? true
      : ((!truth(get($states, "length")) || truth(invoke($states, "includes", <dynamic>[absent]))) ? absent : false));
};
dynamic v46_ziwei_transform_limits_all = (dynamic self, List argv) {
  dynamic $states = arg(argv, 0);
  return (truth(invoke($states, "includes", <dynamic>[false]))
      ? false
      : (truth(invoke($states, "includes", <dynamic>[absent])) ? absent : true));
};
dynamic v46_ziwei_transform_limits_volumeTwoTabooCases = <String, dynamic>{
  "天同": <String, dynamic>{"relief": "戌", "birthStem": "丁"},
  "巨门": <String, dynamic>{"relief": "辰", "birthStem": "辛"},
  "太阳": <String, dynamic>{"relief": "寅卯辰巳午", "fallen": "子丑戌亥"},
  "太阴": <String, dynamic>{"relief": "酉戌亥子", "fallen": "卯辰巳午"},
};
dynamic v46_ziwei_transform_limits_listedSeat = (dynamic self, List argv) {
  dynamic $positions = arg(argv, 0);
  dynamic $branch = arg(argv, 1);
  return (truth(($positions == absent))
      ? false
      : (truth(($branch == absent)) ? absent : invoke($positions, "includes", <dynamic>[$branch])));
};
dynamic v46_ziwei_transform_limits_quanshuTransformLimitPolicy = <String, dynamic>{
  "profile": "quanshu-transform-limits-v1",
  "scope": "same-candidate-and-half-open-year-limit-intersection",
  "table": "separate-natal-year-and-limit-palace-stem-candidates",
  "relation": "same-seat-and-explicit-geometry-no-mixed-stem-triples",
  "luGathering": "named-helper-pair-or-same-emitter-ke-quan-and-distinct-natal-yang-tuo-or-fire-taboo",
  "tianjiLu": "actual-tianji-guard-with-natal-ke-quan-and-separate-hua-lu-or-lucun",
  "tianjiNatalLucunPlacement": "quanshu-native-minor-lucun-v1",
  "tianjiAside": "actual-opposition-or-trine-with-jumen-and-a-same-layer-yang-tuo-pair",
  "mixedSha": "quanshu-quan-lu-ji-named-contact-palaces-v3",
  "namedShaLayers": "quanshu-transform-native-blade-envoy-layers-v1",
  "tabooCases": "volume-two-named-relief-birth-stems-and-fallen-luminaries-at-actual-limit",
  "lianzhenWater": "quanshu-hai-lianzhen-with-natal-year-nayin-water-v1",
  "quanAspect": "same-contact-palace-within-decadal-opposition-or-trine",
  "tabooFollowup": "quanshu-taboo-followup-same-emitters-and-named-positions-v2",
  "natalLuminaryJi": "quanshu-ming-natal-luminary-ji-v1",
};
dynamic v46_ziwei_transform_limits_quanshuTransformLimits(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $frame = arg(argv, 1);
  dynamic $basis = callFn(v30_ziwei_quanshu_readQuanshuNatal, <dynamic>[$natal]);
  dynamic $ordinal = (get($frame, "lunarYear") - 4);
  dynamic $annual = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "index") == get($frame, "yearIndex"));
    },
  ]);
  if ((((((truth((get($basis, "status") != "ready")) ||
                      truth(
                        (get(get(get(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1)) !=
                            get(
                              v46_ziwei_transform_limits_branches,
                              keyOf(remainder(plus(remainder((get($basis, "birthYear") - 4), 12), 12), 12)),
                            )),
                      )) ||
                  !truth(invoke(numberFn, "isInteger", <dynamic>[get($frame, "lunarYear")]))) ||
              truth(relation(get($frame, "lunarYear"), "<", 1))) ||
          truth(relation(get($frame, "lunarYear"), ">", 9998))) ||
      truth(
        (maybeGet($annual, "earthlyBranch") !=
            get(v46_ziwei_transform_limits_branches, keyOf(remainder(plus(remainder($ordinal, 12), 12), 12)))),
      ))) {
    return <String, dynamic>{"ready": false};
  }
  final temp1 = $annual;
  dynamic $annualBranch = get(temp1, "earthlyBranch");
  dynamic $annualStem = get(v46_ziwei_transform_limits_stems, keyOf(remainder(plus(remainder($ordinal, 10), 10), 10)));
  dynamic $birthYearPillar = plus(
    get($basis, "birthStem"),
    get(get(get(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1)),
  );
  dynamic $birthYearNaYin = get(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$birthYearPillar]), "naYin");
  final temp2 = callFn(v32_ziwei_growth_stages_quanshuLifeBureau, <dynamic>[$natal, $basis]);
  dynamic $lifePalacePillar = get(temp2, "lifePalacePillar");
  dynamic $lifePalaceNaYin = get(temp2, "lifePalaceNaYin");
  dynamic $verifiedLifeBureau = get(temp2, "verifiedLifeBureau");
  dynamic $decade = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "index") == get($frame, "decadalIndex"));
    },
  ]);
  dynamic $minor = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "index") == get($frame, "minorIndex"));
    },
  ]);
  if (((truth((get($frame, "decadalIndex") != absent)) && !truth($decade)) ||
      (truth((get($frame, "minorIndex") != absent)) && !truth($minor)))) {
    return <String, dynamic>{"ready": false};
  }
  dynamic $sourceDecadal = callFn(v32_ziwei_growth_stages_quanshuDecadalVerification, <dynamic>[
    $natal,
    $basis,
    $decade,
    get($frame, "lunarYear"),
    $verifiedLifeBureau,
  ]);
  dynamic $sourceDecadalVerified = (maybeGet($sourceDecadal, "verified") == true);
  dynamic $sourceMinor = callFn(v30_ziwei_quanshu_quanshuMinorLimit, <dynamic>[
    get($birthYearPillar, keyOf(1)),
    get($natal, "gender"),
    plus((get($frame, "lunarYear") - get($basis, "birthYear")), 1),
  ]);
  dynamic $sourceMinorVerified = ((truth($sourceMinor) && truth($minor))
      ? (get($sourceMinor, "branch") == get($minor, "earthlyBranch"))
      : absent);
  dynamic $unique = (dynamic self, List argv) {
    dynamic $positions = arg(argv, 0);
    return (truth((get($positions, "length") == 1)) ? get($positions, keyOf(0)) : absent);
  };
  dynamic $archive = construct(mapFn, <dynamic>[]);
  for (final loop3 in valuesOf(get($natal, "palaces"))) {
    dynamic $palace = loop3;
    {
      for (final loop4 in valuesOf(<dynamic>["majorStars", "minorStars", "adjectiveStars"])) {
        dynamic $layer = loop4;
        {
          for (final loop5 in valuesOf(get($palace, keyOf($layer)))) {
            final temp6 = loop5;
            dynamic $name = get(temp6, "name");
            {
              invoke($archive, "set", <dynamic>[
                $name,
                (truth(invoke($archive, "has", <dynamic>[$name]))
                    ? absent
                    : <String, dynamic>{"branch": get($palace, "earthlyBranch"), "layer": $layer}),
              ]);
            }
          }
        }
      }
    }
  }
  dynamic $verifiedMajors = callFn(v30_ziwei_quanshu_quanshuVerifiedMajorPositions, <dynamic>[
    (dynamic self, List argv) {
      dynamic $star = arg(argv, 0);
      dynamic $row = invoke($archive, "get", <dynamic>[$star]);
      return (truth((maybeGet($row, "layer") == "majorStars")) ? get($row, "branch") : absent);
      return absent;
    },
  ]);
  dynamic $aux = callFn(v35_ziwei_source_support_quanshuAuxiliaryPositions, <dynamic>[
    get($basis, "birthMonth"),
    get($basis, "birthHour"),
    get($basis, "birthStem"),
  ]);
  dynamic $verifiedAuxiliary = construct(mapFn, <dynamic>[
    invoke(get($aux, "named"), "map", <dynamic>[
      (dynamic self, List argv) {
        final temp7 = arg(argv, 0);
        dynamic $star = get(temp7, "star");
        dynamic $branch = get(temp7, "branch");
        dynamic $row = invoke($archive, "get", <dynamic>[$star]);
        return <dynamic>[
          $star,
          ((truth((maybeGet($row, "layer") == "minorStars")) && truth((get($row, "branch") == $branch)))
              ? $branch
              : absent),
        ];
        return absent;
      },
    ]),
  ]);
  dynamic $locate = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    return fallback(
      invoke($verifiedMajors, "get", <dynamic>[$star]),
      () => invoke($verifiedAuxiliary, "get", <dynamic>[$star]),
    );
    return absent;
  };
  dynamic $verifiedPalaceStem = (dynamic self, List argv) {
    dynamic $palace = arg(argv, 0);
    dynamic $expected = callFn(v32_ziwei_growth_stages_quanshuPalaceStem, <dynamic>[$basis, get($palace, "index")]);
    return (truth((get($palace, "heavenlyStem") == $expected)) ? $expected : absent);
    return absent;
  };
  dynamic $emitters = <dynamic>[
    <String, dynamic>{"layer": "natal", "stem": get($basis, "birthStem")},
    <String, dynamic>{"layer": "yearly", "stem": $annualStem},
  ];
  if ((truth($decade) && truth($sourceDecadalVerified))) {
    invoke($emitters, "push", <dynamic>[
      <String, dynamic>{
        "layer": "decadal",
        "stem": callFn($verifiedPalaceStem, <dynamic>[$decade]),
      },
    ]);
  }
  if ((truth($minor) && truth(($sourceMinorVerified == true)))) {
    invoke($emitters, "push", <dynamic>[
      <String, dynamic>{
        "layer": "minor",
        "stem": callFn($verifiedPalaceStem, <dynamic>[$minor]),
      },
    ]);
  }
  dynamic $changes = invoke($emitters, "map", <dynamic>[
    (dynamic self, List argv) {
      final temp8 = arg(argv, 0);
      dynamic $layer = get(temp8, "layer");
      dynamic $stem = get(temp8, "stem");
      return <String, dynamic>{
        "layer": $layer,
        "stem": $stem,
        "stars":
            ((truth((maybeGet($stem, "length") == 1)) &&
                truth(invoke(v46_ziwei_transform_limits_stems, "includes", <dynamic>[$stem])))
            ? invoke(callFn(v30_ziwei_quanshu_quanshuTransformations, <dynamic>[$stem]), "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return <String, dynamic>{
                    ...fields($row),
                    "branch": callFn($locate, <dynamic>[get($row, "star")]),
                  };
                },
              ])
            : <dynamic>[]),
      };
    },
  ]);
  dynamic $voids = callFn(v34_ziwei_kongjie_quanshuKongJiePositions, <dynamic>[$natal]);
  dynamic $ancientSky = (truth(get($voids, "ready"))
      ? get($voids, "skyBranch")
      : (truth(hasKey($voids, "verifiedSkyBranch")) ? get($voids, "verifiedSkyBranch") : absent));
  dynamic $robbery = (truth(get($voids, "ready"))
      ? get($voids, "robberyBranch")
      : (truth(hasKey($voids, "verifiedRobberyBranch")) ? get($voids, "verifiedRobberyBranch") : absent));
  dynamic $sourceHourVoids = <dynamic>[
    <String, dynamic>{"star": "古天空", "branch": $ancientSky},
    <String, dynamic>{"star": "地劫", "branch": $robbery},
  ];
  dynamic $firebell = callFn(v41_ziwei_firebell_quanshuFireBellCondition, <dynamic>[
    $natal,
    get($annual, "index"),
    get($annual, "index"),
    get($frame, "lunarYear"),
    "yearly",
    maybeGet($decade, "index"),
    maybeGet($minor, "index"),
  ]);
  dynamic $assistant = callFn(v45_ziwei_source_year_quanshuShangShiCondition, <dynamic>[
    $natal,
    get($annual, "index"),
    get($annual, "index"),
    get($frame, "lunarYear"),
    "yearly",
    maybeGet($decade, "index"),
    maybeGet($minor, "index"),
  ]);
  dynamic $annualSha = callFn(v30_ziwei_quanshu_quanshuLuYangTuo, <dynamic>[$annualStem]);
  dynamic $natalYangTuo = invoke(
    <dynamic>[
      <String, dynamic>{"star": "擎羊", "branch": get($basis, "qingyangBranch")},
      <String, dynamic>{"star": "陀罗", "branch": get($basis, "tuoluoBranch")},
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp9 = arg(argv, 0);
        dynamic $star = get(temp9, "star");
        dynamic $branch = get(temp9, "branch");
        dynamic $stored = invoke($archive, "get", <dynamic>[$star]);
        return <String, dynamic>{
          "star": $star,
          "branch": ((truth((maybeGet($stored, "layer") == "minorStars")) && truth((get($stored, "branch") == $branch)))
              ? $branch
              : absent),
        };
        return absent;
      },
    ],
  );
  final temp10 = valuesOf($natalYangTuo).toList();
  dynamic $nativeYang = arg(temp10, 0);
  dynamic $envoyBranch = (truth(get($assistant, "ready"))
      ? maybeGet(
          invoke(get($assistant, "positions"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $s = arg(argv, 0);
              return (get($s, "star") == "天使");
            },
          ]),
          "branch",
        )
      : absent);
  dynamic $verifiedEnvoy = (truth((maybeGet(invoke($archive, "get", <dynamic>["天使"]), "layer") == "adjectiveStars"))
      ? $envoyBranch
      : absent);
  dynamic $suiqianHao = callFn($unique, <dynamic>[
    invoke(
      invoke(get($natal, "palaces"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $p = arg(argv, 0);
          return (get($p, "suiqian12") == "大耗");
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $p = arg(argv, 0);
          return get($p, "earthlyBranch");
        },
      ],
    ),
  ]);
  dynamic $verifiedSuiqianHao =
      ((truth($suiqianHao) &&
          truth(
            (callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[get($birthYearPillar, keyOf(1)), $suiqianHao]) ==
                "冲"),
          ))
      ? $suiqianHao
      : absent);
  dynamic $hazards = <dynamic>[
    ...valuesOf($natalYangTuo),
    <String, dynamic>{"star": "流年擎羊", "branch": get($annualSha, "qingyangBranch")},
    <String, dynamic>{"star": "流年陀罗", "branch": get($annualSha, "tuoluoBranch")},
    ...valuesOf($sourceHourVoids),
    <String, dynamic>{
      "star": "归档火星",
      "branch": (truth(get($firebell, "ready"))
          ? maybeGet(
              invoke(get($firebell, "archivedFireBell"), "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $s = arg(argv, 0);
                  return (get($s, "star") == "火星");
                },
              ]),
              "branch",
            )
          : absent),
    },
    <String, dynamic>{
      "star": "归档铃星",
      "branch": (truth(get($firebell, "ready"))
          ? maybeGet(
              invoke(get($firebell, "archivedFireBell"), "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $s = arg(argv, 0);
                  return (get($s, "star") == "铃星");
                },
              ]),
              "branch",
            )
          : absent),
    },
    <String, dynamic>{"star": "天使", "branch": $verifiedEnvoy},
    <String, dynamic>{
      "star": "博士系大耗",
      "branch": callFn(v44_ziwei_kongjie_limits_quanshuVerifiedBoshiPosition, <dynamic>[
        $natal,
        get($basis, "birthStem"),
        "大耗",
      ]),
    },
    <String, dynamic>{"star": "岁前大耗", "branch": $verifiedSuiqianHao},
  ];
  dynamic $helperPairs = <dynamic>[
    ...valuesOf(
      invoke(
        <dynamic>[
          <dynamic>["紫微", "天府"],
          <dynamic>["文昌", "文曲"],
          <dynamic>["左辅", "右弼"],
        ],
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $stars = arg(argv, 0);
            return <String, dynamic>{
              "label": invoke($stars, "join", <dynamic>[""]),
              "members": invoke($stars, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $star = arg(argv, 0);
                  return <String, dynamic>{
                    "star": $star,
                    "branch": callFn($locate, <dynamic>[$star]),
                  };
                },
              ]),
            };
          },
        ],
      ),
    ),
    <String, dynamic>{
      "label": "魁钺组",
      "members": invoke(get($aux, "noblePair"), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $branch = arg(argv, 0);
          return <String, dynamic>{"star": "魁钺组", "branch": $branch};
        },
      ]),
    },
  ];
  dynamic $helpers = invoke(
    invoke($helperPairs, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return (get($pair, "label") != "魁钺组");
      },
    ]),
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return get($pair, "members");
      },
    ],
  );
  dynamic $troubleGroup = invoke($hazards, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (!truth(invoke(<dynamic>["归档火星", "归档铃星"], "includes", <dynamic>[get($row, "star")])));
    },
  ]);
  dynamic $annualYangTuo = invoke($hazards, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(<dynamic>["流年擎羊", "流年陀罗"], "includes", <dynamic>[get($row, "star")]);
    },
  ]);
  dynamic $annualYang = invoke($annualYangTuo, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "star") == "流年擎羊");
    },
  ]);
  dynamic $archivedFireBell = invoke($hazards, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(<dynamic>["归档火星", "归档铃星"], "includes", <dynamic>[get($row, "star")]);
    },
  ]);
  dynamic $natalFourSha = <dynamic>[...valuesOf($natalYangTuo), ...valuesOf($archivedFireBell)];
  dynamic $archivedFire = invoke($archivedFireBell, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "star") == "归档火星");
    },
  ]);
  dynamic $jielanFire = (truth(get($firebell, "ready"))
      ? maybeGet(
          invoke(get($firebell, "jielanFireBell"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "star") == "火星");
            },
          ]),
          "branch",
        )
      : absent);
  dynamic $quanshuFixedFireBell = get(
    callFn(v31_ziwei_firebell_positions_quanshuFireBellAnchors, <dynamic>[get($birthYearPillar, keyOf(1))]),
    "engineNamedAnchors",
  );
  final temp11 = valuesOf($quanshuFixedFireBell).toList();
  final temp12 = arg(temp11, 0);
  dynamic $fixedFire = get(temp12, "branch");
  dynamic $fixedBell = arg(temp11, 1);
  dynamic $mingYangWithBell = (truth((get($fixedBell, "branch") != get($basis, "qingyangBranch")))
      ? false
      : (truth((get($nativeYang, "branch") == absent)) ? absent : true));
  dynamic $nativeMixedGroup = invoke($hazards, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(<dynamic>["擎羊", "归档火星", "归档铃星", "古天空"], "includes", <dynamic>[get($row, "star")]);
    },
  ]);
  dynamic $tianjiSeat = callFn($locate, <dynamic>["天机"]);
  dynamic $jumenSeat = callFn($locate, <dynamic>["巨门"]);
  dynamic $archivedLucun = invoke($archive, "get", <dynamic>["禄存"]);
  dynamic $verifiedNatalLucun =
      ((truth((maybeGet($archivedLucun, "layer") == "minorStars")) &&
          truth((get($archivedLucun, "branch") == get($basis, "lucunBranch"))))
      ? get($archivedLucun, "branch")
      : absent);
  dynamic $decadalBranch = maybeGet($decade, "earthlyBranch");
  dynamic $minorBranch = maybeGet($minor, "earthlyBranch");
  dynamic $tripleSeat = ((truth($decadalBranch) && truth($minorBranch))
      ? both(($decadalBranch == $annualBranch), () => ($minorBranch == $annualBranch))
      : absent);
  dynamic $verifiedTripleSeat = callFn(v46_ziwei_transform_limits_all, <dynamic>[
    <dynamic>[
      (truth($sourceDecadalVerified) ? ($decadalBranch == $annualBranch) : absent),
      (truth(($sourceMinorVerified == true)) ? ($minorBranch == $annualBranch) : absent),
    ],
  ]);
  dynamic $chartCategory = (truth(invoke(<dynamic>["女", "男"], "includes", <dynamic>[get($natal, "gender")]))
      ? get($natal, "gender")
      : absent);
  dynamic $selections = invoke(
    <dynamic>[
      both($decade, () => <String, dynamic>{"layer": "decadal", "branch": $decadalBranch}),
      both($minor, () => <String, dynamic>{"layer": "minor", "branch": $minorBranch}),
    ],
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $seat = arg(argv, 0);
        return (truth($seat) ? <dynamic>[$seat] : <dynamic>[]);
      },
    ],
  );
  dynamic $seats = invoke($selections, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $seat = arg(argv, 0);
      dynamic $tabooSeat = both((get($seat, "layer") == "decadal"), () => ($verifiedTripleSeat == true));
      dynamic $related = (dynamic self, List argv) {
        dynamic $branch = arg(argv, 0);
        return both(
          $branch,
          () => callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[get($seat, "branch"), $branch]),
        );
      };
      dynamic $matches = (dynamic self, List argv) {
        dynamic $branch = arg(argv, 0);
        dynamic $area = arg(argv, 1);
        dynamic $relation = callFn($related, <dynamic>[$branch]);
        return (truth(($relation == absent)) ? absent : invoke($area, "includes", <dynamic>[$relation]));
        return absent;
      };
      dynamic $presence = (dynamic self, List argv) {
        dynamic $rows = arg(argv, 0);
        dynamic $area = arg(argv, 1);
        return callFn(v46_ziwei_transform_limits_any, <dynamic>[
          invoke($rows, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn($matches, <dynamic>[get($row, "branch"), $area]);
            },
          ]),
        ]);
      };
      dynamic $wholePair = (dynamic self, List argv) {
        dynamic $rows = arg(argv, 0);
        return callFn(v46_ziwei_transform_limits_all, <dynamic>[
          invoke($rows, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn($matches, <dynamic>[get($row, "branch"), v46_ziwei_transform_limits_visible]);
            },
          ]),
        ]);
      };
      dynamic $supportPairs = invoke($helperPairs, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $pair = arg(argv, 0);
          return <String, dynamic>{
            "label": get($pair, "label"),
            "stars": invoke(get($pair, "members"), "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return <String, dynamic>{
                  ...fields($row),
                  "relation": callFn($related, <dynamic>[get($row, "branch")]),
                };
              },
            ]),
            "present": callFn(v46_ziwei_transform_limits_all, <dynamic>[
              <dynamic>[
                callFn($wholePair, <dynamic>[get($pair, "members")]),
                callFn($presence, <dynamic>[
                  get($pair, "members"),
                  <dynamic>["守"],
                ]),
              ],
            ]),
          };
        },
      ]);
      dynamic $visibleTrouble = callFn($presence, <dynamic>[$troubleGroup, v46_ziwei_transform_limits_visible]);
      dynamic $natalMixedGuard = callFn($presence, <dynamic>[
        $nativeMixedGroup,
        <dynamic>["守"],
      ]);
      dynamic $annualYangGuard = callFn($matches, <dynamic>[
        get($annualYang, "branch"),
        <dynamic>["守"],
      ]);
      dynamic $natalMixedContacts = invoke($nativeMixedGroup, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return <String, dynamic>{
            ...fields($row),
            "relation": callFn($related, <dynamic>[get($row, "branch")]),
          };
        },
      ]);
      dynamic $namedMixedContacts = invoke($natalMixedContacts, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both(
            get($row, "relation"),
            () => invoke(v46_ziwei_transform_limits_visible, "includes", <dynamic>[get($row, "relation")]),
          );
        },
      ]);
      dynamic $natalMixedPair = (truth(relation(get($namedMixedContacts, "length"), ">=", 2))
          ? true
          : (truth(
                  relation(
                    plus(
                      get($namedMixedContacts, "length"),
                      get(
                        invoke($natalMixedContacts, "filter", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $row = arg(argv, 0);
                            return (get($row, "relation") == absent);
                          },
                        ]),
                        "length",
                      ),
                    ),
                    ">=",
                    2,
                  ),
                )
                ? absent
                : false));
      dynamic $annualYangRelation = callFn($related, <dynamic>[get($annualYang, "branch")]);
      dynamic $annualYangCoStars = invoke($natalMixedContacts, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "star") != "擎羊");
        },
      ]);
      dynamic $annualYangMixedAspect = callFn(v46_ziwei_transform_limits_all, <dynamic>[
        <dynamic>[
          callFn($matches, <dynamic>[get($annualYang, "branch"), v46_ziwei_transform_limits_aspects]),
          callFn(v46_ziwei_transform_limits_any, <dynamic>[
            invoke($annualYangCoStars, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (truth((get($row, "branch") == absent))
                    ? absent
                    : (get($row, "branch") == get($annualYang, "branch")));
              },
            ]),
          ]),
        ],
      ]);
      dynamic $archivedFireSeen = callFn($matches, <dynamic>[
        get($archivedFire, "branch"),
        v46_ziwei_transform_limits_visible,
      ]);
      dynamic $jielanFireSeen = callFn($matches, <dynamic>[$jielanFire, v46_ziwei_transform_limits_visible]);
      dynamic $namedSupportSeen = callFn(v46_ziwei_transform_limits_any, <dynamic>[
        invoke($supportPairs, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get($row, "present");
          },
        ]),
      ]);
      dynamic $nativeYangTuoSeen = callFn($wholePair, <dynamic>[$natalYangTuo]);
      dynamic $yearYangTuoSeen = callFn($wholePair, <dynamic>[$annualYangTuo]);
      dynamic $tianjiAtLimit = callFn($matches, <dynamic>[
        $tianjiSeat,
        <dynamic>["守"],
      ]);
      dynamic $tianjiAspect = callFn(v46_ziwei_transform_limits_all, <dynamic>[
        <dynamic>[
          callFn($matches, <dynamic>[
            $tianjiSeat,
            <dynamic>["冲", "三合"],
          ]),
          callFn($matches, <dynamic>[$jumenSeat, v46_ziwei_transform_limits_visible]),
        ],
      ]);
      dynamic $tianjiNatalYangTuo = callFn(v46_ziwei_transform_limits_all, <dynamic>[
        <dynamic>[$tianjiAspect, $nativeYangTuoSeen],
      ]);
      dynamic $tianjiYearYangTuo = callFn(v46_ziwei_transform_limits_all, <dynamic>[
        <dynamic>[$tianjiAspect, $yearYangTuoSeen],
      ]);
      dynamic $groups = invoke($changes, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $group = arg(argv, 0);
          dynamic $stars = invoke(get($group, "stars"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return <String, dynamic>{
                ...fields($row),
                "relation": callFn($related, <dynamic>[get($row, "branch")]),
              };
            },
          ]);
          dynamic $reads = (dynamic self, List argv) {
            dynamic $kind = arg(argv, 0);
            dynamic $area = arg(argv, 1);
            return callFn($matches, <dynamic>[
              maybeGet(
                invoke($stars, "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $star = arg(argv, 0);
                    return (get($star, "kind") == $kind);
                  },
                ]),
                "branch",
              ),
              $area,
            ]);
          };
          dynamic $lu = callFn($reads, <dynamic>[
            "禄",
            <dynamic>["守"],
          ]);
          dynamic $ji = callFn($reads, <dynamic>[
            "忌",
            <dynamic>["守"],
          ]);
          dynamic $jiLuQuan = callFn(v46_ziwei_transform_limits_all, <dynamic>[
            <dynamic>[
              $ji,
              $lu,
              callFn($reads, <dynamic>[
                "权",
                <dynamic>["守"],
              ]),
            ],
          ]);
          dynamic $jiNatalShaGuard = callFn(v46_ziwei_transform_limits_all, <dynamic>[
            <dynamic>[$jiLuQuan, $natalMixedGuard],
          ]);
          dynamic $jiYearYangGuard = callFn(v46_ziwei_transform_limits_all, <dynamic>[
            <dynamic>[$jiLuQuan, $annualYangGuard],
          ]);
          dynamic $jiNatalShaPair = callFn(v46_ziwei_transform_limits_all, <dynamic>[
            <dynamic>[$jiLuQuan, $natalMixedPair],
          ]);
          dynamic $jiYearYangMixedAspect = callFn(v46_ziwei_transform_limits_all, <dynamic>[
            <dynamic>[$jiLuQuan, $annualYangMixedAspect],
          ]);
          dynamic $jiYearYangMixedWitnesses = (truth(($jiYearYangMixedAspect == true))
              ? <dynamic>[
                  <String, dynamic>{...fields($annualYang), "relation": $annualYangRelation},
                  ...valuesOf(
                    invoke($annualYangCoStars, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return (get($row, "branch") == get($annualYang, "branch"));
                      },
                    ]),
                  ),
                ]
              : absent);
          dynamic $tabooStar = invoke($stars, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "kind") == "忌");
            },
          ]);
          dynamic $tabooCase = both(
            $tabooStar,
            () => get(v46_ziwei_transform_limits_volumeTwoTabooCases, keyOf(get($tabooStar, "star"))),
          );
          dynamic $reliefBirthStem = maybeGet($tabooCase, "birthStem");
          dynamic $jiVolumeTwoRelief = both(
            $tabooStar,
            () => callFn(v46_ziwei_transform_limits_all, <dynamic>[
              <dynamic>[
                $ji,
                callFn(v46_ziwei_transform_limits_listedSeat, <dynamic>[
                  maybeGet($tabooCase, "relief"),
                  get($tabooStar, "branch"),
                ]),
                either(($reliefBirthStem == absent), () => (get($basis, "birthStem") == $reliefBirthStem)),
              ],
            ]),
          );
          dynamic $jiVolumeTwoBirthStemRelief = (truth(($reliefBirthStem == absent)) ? false : $jiVolumeTwoRelief);
          dynamic $jiVolumeTwoFallen = both(
            $tabooStar,
            () => callFn(v46_ziwei_transform_limits_all, <dynamic>[
              <dynamic>[
                $ji,
                callFn(v46_ziwei_transform_limits_listedSeat, <dynamic>[
                  maybeGet($tabooCase, "fallen"),
                  get($tabooStar, "branch"),
                ]),
              ],
            ]),
          );
          dynamic $tabooGrade = (truth(maybeGet($tabooStar, "branch"))
              ? callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>[
                  get($tabooStar, "star"),
                  get($tabooStar, "branch"),
                ])
              : absent);
          dynamic $mixedTabooSummaryGrade = (truth(($jiLuQuan == true)) ? $tabooGrade : absent);
          dynamic $jiVolumeTwoTemple = callFn(v46_ziwei_transform_limits_all, <dynamic>[
            <dynamic>[$ji, (truth(($tabooGrade == absent)) ? absent : ($tabooGrade == "庙"))],
          ]);
          dynamic $jiLianzhenHaiWaterYear = callFn(v46_ziwei_transform_limits_all, <dynamic>[
            <dynamic>[
              $ji,
              both($tabooStar, () => (get($tabooStar, "star") == "廉贞")),
              (truth((maybeGet($tabooStar, "branch") == absent)) ? absent : (get($tabooStar, "branch") == "亥")),
              (truth(($birthYearNaYin == absent)) ? absent : invoke($birthYearNaYin, "endsWith", <dynamic>["水"])),
            ],
          ]);
          dynamic $quanSha = callFn(v46_ziwei_transform_limits_all, <dynamic>[
            <dynamic>[
              callFn($reads, <dynamic>[
                "权",
                <dynamic>["守"],
              ]),
              $visibleTrouble,
            ],
          ]);
          dynamic $quan = invoke($stars, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $star = arg(argv, 0);
              return (get($star, "kind") == "权");
            },
          ]);
          dynamic $quanAspectSha =
              ((truth((get($seat, "layer") != "decadal")) || truth((maybeGet($quan, "relation") == absent)))
              ? absent
              : (truth(invoke(v46_ziwei_transform_limits_aspects, "includes", <dynamic>[get($quan, "relation")]))
                    ? callFn(v46_ziwei_transform_limits_any, <dynamic>[
                        invoke($troubleGroup, "map", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $row = arg(argv, 0);
                            return (truth((get($row, "branch") == absent))
                                ? absent
                                : (get($row, "branch") == get($quan, "branch")));
                          },
                        ]),
                      ])
                    : false));
          dynamic $quanAspectHazards = (truth(($quanAspectSha == true))
              ? invoke(
                  invoke($troubleGroup, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get($row, "branch") == maybeGet($quan, "branch"));
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return <String, dynamic>{...fields($row), "relation": maybeGet($quan, "relation")};
                    },
                  ],
                )
              : absent);
          dynamic $tabooBenefics = ((truth($tabooSeat) && truth(($ji == true)))
              ? invoke($stars, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "kind") != "忌");
                  },
                ])
              : absent);
          dynamic $keQuanVisible = callFn(v46_ziwei_transform_limits_all, <dynamic>[
            <dynamic>[
              callFn($reads, <dynamic>["科", v46_ziwei_transform_limits_visible]),
              callFn($reads, <dynamic>["权", v46_ziwei_transform_limits_visible]),
            ],
          ]);
          dynamic $tianjiKeQuan = callFn(v46_ziwei_transform_limits_all, <dynamic>[
            <dynamic>[$tianjiAtLimit, $keQuanVisible],
          ]);
          dynamic $tianjiSanHua = callFn(v46_ziwei_transform_limits_all, <dynamic>[
            <dynamic>[
              $tianjiKeQuan,
              callFn($reads, <dynamic>["禄", v46_ziwei_transform_limits_visible]),
            ],
          ]);
          dynamic $lucunBranch = (truth((get($group, "layer") == "natal"))
              ? $verifiedNatalLucun
              : (truth((get($group, "layer") == "yearly")) ? get($annualSha, "lucunBranch") : absent));
          dynamic $tianjiLucun = (truth(($lucunBranch == absent))
              ? absent
              : <String, dynamic>{
                  "star": (truth((get($group, "layer") == "natal")) ? "本命禄存" : "流年禄存"),
                  "branch": $lucunBranch,
                  "relation": callFn($related, <dynamic>[$lucunBranch]),
                });
          dynamic $tianjiLucunKeQuan = both(
            $tianjiLucun,
            () => callFn(v46_ziwei_transform_limits_all, <dynamic>[
              <dynamic>[
                $tianjiKeQuan,
                callFn($matches, <dynamic>[get($tianjiLucun, "branch"), v46_ziwei_transform_limits_visible]),
              ],
            ]),
          );
          dynamic $luKeQuan = callFn(v46_ziwei_transform_limits_all, <dynamic>[
            <dynamic>[$lu, $keQuanVisible],
          ]);
          dynamic $luSupportPair = callFn(v46_ziwei_transform_limits_all, <dynamic>[
            <dynamic>[$lu, $namedSupportSeen],
          ]);
          dynamic $luNatalYangTuo = callFn(v46_ziwei_transform_limits_all, <dynamic>[
            <dynamic>[$lu, $nativeYangTuoSeen],
          ]);
          dynamic $luFireTaboo = callFn(v46_ziwei_transform_limits_all, <dynamic>[
            <dynamic>[
              $lu,
              $archivedFireSeen,
              callFn($reads, <dynamic>["忌", v46_ziwei_transform_limits_visible]),
            ],
          ]);
          dynamic $luJielanFireTaboo = callFn(v46_ziwei_transform_limits_all, <dynamic>[
            <dynamic>[
              $lu,
              $jielanFireSeen,
              callFn($reads, <dynamic>["忌", v46_ziwei_transform_limits_visible]),
            ],
          ]);
          dynamic $luQuanshuFixedFireTaboo = (truth((get($group, "layer") == "natal"))
              ? callFn(v46_ziwei_transform_limits_all, <dynamic>[
                  <dynamic>[
                    $lu,
                    callFn($matches, <dynamic>[$fixedFire, v46_ziwei_transform_limits_visible]),
                    callFn($reads, <dynamic>["忌", v46_ziwei_transform_limits_visible]),
                    ((truth((get($seat, "layer") == "decadal")) || truth(($sourceMinorVerified == true)))
                        ? true
                        : absent),
                  ],
                ])
              : absent);
          dynamic $jiMingYangBellAspect = (truth((get($group, "layer") == "natal"))
              ? callFn(v46_ziwei_transform_limits_all, <dynamic>[
                  <dynamic>[
                    $jiLuQuan,
                    $mingYangWithBell,
                    callFn($matches, <dynamic>[get($fixedBell, "branch"), v46_ziwei_transform_limits_aspects]),
                    ((truth((get($seat, "layer") == "decadal")) || truth(($sourceMinorVerified == true)))
                        ? true
                        : absent),
                  ],
                ])
              : absent);
          dynamic $jiMingYangBellAspectWitnesses = (truth(($jiMingYangBellAspect == true))
              ? <dynamic>[
                  <String, dynamic>{
                    ...fields($nativeYang),
                    "relation": callFn($related, <dynamic>[get($nativeYang, "branch")]),
                  },
                  <String, dynamic>{
                    ...fields($fixedBell),
                    "relation": callFn($related, <dynamic>[get($fixedBell, "branch")]),
                  },
                ]
              : absent);
          return <String, dynamic>{
            "layer": get($group, "layer"),
            "stem": get($group, "stem"),
            "stars": $stars,
            "lu": $lu,
            "ji": $ji,
            "jiLuQuan": $jiLuQuan,
            "jiSha": callFn(v46_ziwei_transform_limits_any, <dynamic>[
              <dynamic>[$jiNatalShaGuard, $jiYearYangGuard, $jiNatalShaPair, $jiYearYangMixedAspect],
            ]),
            "jiMingYangBellAspect": $jiMingYangBellAspect,
            "jiMingYangBellAspectWitnesses": $jiMingYangBellAspectWitnesses,
            "jiNatalShaGuard": $jiNatalShaGuard,
            "jiYearYangGuard": $jiYearYangGuard,
            "jiNatalShaPair": $jiNatalShaPair,
            "jiYearYangMixedAspect": $jiYearYangMixedAspect,
            "jiYearYangMixedWitnesses": $jiYearYangMixedWitnesses,
            "mixedTabooSummaryGrade": $mixedTabooSummaryGrade,
            "jiVolumeTwoRelief": $jiVolumeTwoRelief,
            "jiVolumeTwoBirthStemRelief": $jiVolumeTwoBirthStemRelief,
            "jiVolumeTwoFallen": $jiVolumeTwoFallen,
            "jiVolumeTwoTemple": $jiVolumeTwoTemple,
            "jiLianzhenHaiWaterYear": $jiLianzhenHaiWaterYear,
            "reliefBirthStem": (truth(($jiVolumeTwoRelief == true)) ? $reliefBirthStem : absent),
            "quanSha": $quanSha,
            "quanAspectSha": $quanAspectSha,
            "quanAspectHazards": $quanAspectHazards,
            "tabooBenefics": $tabooBenefics,
            "tianjiSanHua": $tianjiSanHua,
            "tianjiLucun": $tianjiLucun,
            "tianjiLucunKeQuan": $tianjiLucunKeQuan,
            "luKeQuan": $luKeQuan,
            "luSupportPair": $luSupportPair,
            "luNatalYangTuo": $luNatalYangTuo,
            "luFireTaboo": $luFireTaboo,
            "luJielanFireTaboo": $luJielanFireTaboo,
            "luQuanshuFixedFireTaboo": $luQuanshuFixedFireTaboo,
          };
          return absent;
        },
      ]);
      dynamic $natalTabooBenefics = maybeGet(
        invoke($groups, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $group = arg(argv, 0);
            return (get($group, "layer") == "natal");
          },
        ]),
        "tabooBenefics",
      );
      dynamic $tabooHelperPairs = invoke($supportPairs, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $pair = arg(argv, 0);
          return (get($pair, "label") != "魁钺组");
        },
      ]);
      dynamic $tabooFollowup =
          ((truth($tabooSeat) &&
              truth(
                invoke($groups, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $group = arg(argv, 0);
                    return (get($group, "ji") == true);
                  },
                ]),
              ))
          ? <String, dynamic>{
              "fourSha": invoke($natalFourSha, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return <String, dynamic>{
                    ...fields($row),
                    "relation": callFn($related, <dynamic>[get($row, "branch")]),
                  };
                },
              ]),
              "fourShaGuard": callFn(v46_ziwei_transform_limits_all, <dynamic>[
                invoke($natalFourSha, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return callFn($matches, <dynamic>[
                      get($row, "branch"),
                      <dynamic>["守"],
                    ]);
                  },
                ]),
              ]),
              "fourShaVisible": callFn($wholePair, <dynamic>[$natalFourSha]),
              "yangFireBellSky": $natalMixedContacts,
              "yangFireBellSkyGuard": callFn(v46_ziwei_transform_limits_all, <dynamic>[
                invoke($nativeMixedGroup, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return callFn($matches, <dynamic>[
                      get($row, "branch"),
                      <dynamic>["守"],
                    ]);
                  },
                ]),
              ]),
              "yangFireBellSkyVisible": callFn($wholePair, <dynamic>[$nativeMixedGroup]),
              "helperPairs": invoke($tabooHelperPairs, "map", <dynamic>[
                (dynamic self, List argv) {
                  final temp13 = arg(argv, 0);
                  dynamic $label = get(temp13, "label");
                  dynamic $stars = get(temp13, "stars");
                  return <String, dynamic>{
                    "label": $label,
                    "stars": $stars,
                    "guards": callFn(v46_ziwei_transform_limits_all, <dynamic>[
                      invoke($stars, "map", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return callFn($matches, <dynamic>[
                            get($row, "branch"),
                            <dynamic>["守"],
                          ]);
                        },
                      ]),
                    ]),
                    "visible": callFn($wholePair, <dynamic>[$stars]),
                  };
                },
              ]),
              "natalAssembly": (truth($natalTabooBenefics)
                  ? <String, dynamic>{
                      "beneficsGuard": callFn(v46_ziwei_transform_limits_all, <dynamic>[
                        invoke($natalTabooBenefics, "map", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $row = arg(argv, 0);
                            return callFn($matches, <dynamic>[
                              get($row, "branch"),
                              <dynamic>["守"],
                            ]);
                          },
                        ]),
                      ]),
                      "beneficsVisible": callFn($wholePair, <dynamic>[$natalTabooBenefics]),
                      "helpersVisible": callFn(v46_ziwei_transform_limits_all, <dynamic>[
                        invoke($tabooHelperPairs, "map", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $pair = arg(argv, 0);
                            return callFn($wholePair, <dynamic>[get($pair, "stars")]);
                          },
                        ]),
                      ]),
                    }
                  : absent),
            }
          : absent);
      dynamic $mixedTabooContext =
          (truth(
            invoke($groups, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $group = arg(argv, 0);
                return (get($group, "jiLuQuan") == true);
              },
            ]),
          )
          ? <String, dynamic>{
              "namedPositions": $natalMixedContacts,
              "allNamedGuard": callFn(v46_ziwei_transform_limits_all, <dynamic>[
                invoke($natalMixedContacts, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return callFn($matches, <dynamic>[
                      get($row, "branch"),
                      <dynamic>["守"],
                    ]);
                  },
                ]),
              ]),
              "allNamedVisible": callFn($wholePair, <dynamic>[$natalMixedContacts]),
              "sourceHourVoidContacts": invoke($sourceHourVoids, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return <String, dynamic>{
                    ...fields($row),
                    "relation": callFn($related, <dynamic>[get($row, "branch")]),
                  };
                },
              ]),
              "bothSourceHourVoidsOutside": callFn(v46_ziwei_transform_limits_all, <dynamic>[
                invoke($sourceHourVoids, "map", <dynamic>[
                  (dynamic self, List argv) {
                    final temp14 = arg(argv, 0);
                    dynamic $branch = get(temp14, "branch");
                    dynamic $seen = callFn($matches, <dynamic>[$branch, v46_ziwei_transform_limits_visible]);
                    return (truth(($seen == absent)) ? absent : (!truth($seen)));
                    return absent;
                  },
                ]),
              ]),
              "modernSkyPositions": (truth(get($voids, "ready"))
                  ? invoke(get($voids, "modernSkyBranches"), "map", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $branch = arg(argv, 0);
                        return <String, dynamic>{
                          "star": "今法天空",
                          "branch": $branch,
                          "relation": callFn($related, <dynamic>[$branch]),
                        };
                      },
                    ])
                  : absent),
              "helperPairs": invoke($supportPairs, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $pair = arg(argv, 0);
                  return invoke(<dynamic>["紫微天府", "文昌文曲"], "includes", <dynamic>[get($pair, "label")]);
                },
              ]),
            }
          : absent);
      return <String, dynamic>{
        ...fields($seat),
        "groups": $groups,
        "supportPairs": $supportPairs,
        "namedMixedContacts": $namedMixedContacts,
        "hazards": invoke($hazards, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return <String, dynamic>{
              ...fields($row),
              "relation": callFn($related, <dynamic>[get($row, "branch")]),
            };
          },
        ]),
        "helpers": invoke($helpers, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return <String, dynamic>{
              ...fields($row),
              "relation": callFn($related, <dynamic>[get($row, "branch")]),
            };
          },
        ]),
        "tabooFollowup": $tabooFollowup,
        "mixedTabooContext": $mixedTabooContext,
        "jielanFire": <String, dynamic>{
          "branch": $jielanFire,
          "relation": callFn($related, <dynamic>[$jielanFire]),
        },
        "quanshuFixedFire": <String, dynamic>{
          "branch": $fixedFire,
          "relation": callFn($related, <dynamic>[$fixedFire]),
        },
        "tianjiNatalYangTuo": $tianjiNatalYangTuo,
        "tianjiYearYangTuo": $tianjiYearYangTuo,
        "tianji": <String, dynamic>{
          "star": "天机",
          "branch": $tianjiSeat,
          "relation": callFn($related, <dynamic>[$tianjiSeat]),
        },
        "jumen": <String, dynamic>{
          "star": "巨门",
          "branch": $jumenSeat,
          "relation": callFn($related, <dynamic>[$jumenSeat]),
        },
      };
      return absent;
    },
  ]);
  dynamic $minorSeat = invoke($seats, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $seat = arg(argv, 0);
      return (get($seat, "layer") == "minor");
    },
  ]);
  dynamic $decadeSeat = invoke($seats, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $seat = arg(argv, 0);
      return (get($seat, "layer") == "decadal");
    },
  ]);
  dynamic $verifiedDecadeSeat = (truth($sourceDecadalVerified) ? $decadeSeat : absent);
  dynamic $rawNatalAtDecade = maybeInvoke(maybeGet($decadeSeat, "groups"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "layer") == "natal");
    },
  ]);
  dynamic $natalAtDecade = (truth($sourceDecadalVerified) ? $rawNatalAtDecade : absent);
  dynamic $natalQuanAtDecade = maybeInvoke(maybeGet($natalAtDecade, "stars"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "kind") == "权");
    },
  ]);
  dynamic $pojunBranch = callFn($locate, <dynamic>["破军"]);
  dynamic $decadalNatalQuanPojunHaoCandidate = callFn(v46_ziwei_transform_limits_all, <dynamic>[
    <dynamic>[
      (truth(($natalQuanAtDecade == absent)) ? absent : (get($natalQuanAtDecade, "star") != "破军")),
      ((truth(maybeGet($natalQuanAtDecade, "branch")) && truth($pojunBranch))
          ? (get($natalQuanAtDecade, "branch") == $pojunBranch)
          : absent),
      (truth((maybeGet($natalQuanAtDecade, "relation") == absent))
          ? absent
          : invoke(v46_ziwei_transform_limits_visible, "includes", <dynamic>[get($natalQuanAtDecade, "relation")])),
    ],
  ]);
  dynamic $decadalNatalQuanPojunHaoWitness = (truth(($decadalNatalQuanPojunHaoCandidate == true))
      ? <String, dynamic>{
          "stem": get($basis, "birthStem"),
          "quanStar": maybeGet($natalQuanAtDecade, "star"),
          "branch": $pojunBranch,
          "decadalBranch": $decadalBranch,
          "relation": maybeGet($natalQuanAtDecade, "relation"),
        }
      : absent);
  dynamic $tianshang = invoke($archive, "get", <dynamic>["天伤"]);
  dynamic $servant = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $palace = arg(argv, 0);
      return (get($palace, "index") == remainder(plus(get($basis, "lifeIndex"), 5), 12));
    },
  ]);
  dynamic $tianshangBranch =
      (((truth((maybeGet($tianshang, "layer") == "adjectiveStars")) && truth((maybeGet($servant, "name") == "仆役"))) &&
          truth((get($tianshang, "branch") == get($servant, "earthlyBranch"))))
      ? get($tianshang, "branch")
      : absent);
  dynamic $decadalNatalQuanTianShangHaoCandidate = callFn(v46_ziwei_transform_limits_all, <dynamic>[
    <dynamic>[
      ((truth(maybeGet($natalQuanAtDecade, "branch")) && truth($tianshangBranch))
          ? (get($natalQuanAtDecade, "branch") == $tianshangBranch)
          : absent),
      (truth((maybeGet($natalQuanAtDecade, "relation") == absent))
          ? absent
          : invoke(v46_ziwei_transform_limits_visible, "includes", <dynamic>[get($natalQuanAtDecade, "relation")])),
    ],
  ]);
  dynamic $decadalNatalQuanTianShangHaoWitness = (truth(($decadalNatalQuanTianShangHaoCandidate == true))
      ? <String, dynamic>{
          "stem": get($basis, "birthStem"),
          "quanStar": maybeGet($natalQuanAtDecade, "star"),
          "branch": $tianshangBranch,
          "decadalBranch": $decadalBranch,
          "relation": maybeGet($natalQuanAtDecade, "relation"),
        }
      : absent);
  dynamic $quanNamedAssembly = invoke(
    <dynamic>[
      ...valuesOf($natalYangTuo),
      <String, dynamic>{"star": "破军", "branch": $pojunBranch},
      <String, dynamic>{"star": "天伤", "branch": $tianshangBranch},
      <String, dynamic>{"star": "天使", "branch": $verifiedEnvoy},
      <String, dynamic>{"star": "古天空", "branch": $ancientSky},
      <String, dynamic>{"star": "地劫", "branch": $robbery},
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          "relation": ((truth($verifiedDecadeSeat) && truth(get($row, "branch")))
              ? callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[
                  get($verifiedDecadeSeat, "branch"),
                  get($row, "branch"),
                ])
              : absent),
        };
      },
    ],
  );
  dynamic $natalQuanGuardsDecade = (truth((maybeGet($natalQuanAtDecade, "relation") == absent))
      ? absent
      : (get($natalQuanAtDecade, "relation") == "守"));
  dynamic $reachesDecade = (dynamic self, List argv) {
    final temp15 = arg(argv, 0);
    dynamic $relation = get(temp15, "relation");
    return (truth(($relation == absent))
        ? absent
        : invoke(v46_ziwei_transform_limits_visible, "includes", <dynamic>[$relation]));
  };
  dynamic $decadalNatalQuanNamedAssemblyCandidate = callFn(v46_ziwei_transform_limits_all, <dynamic>[
    <dynamic>[
      $natalQuanGuardsDecade,
      both($natalQuanAtDecade, () => (get($natalQuanAtDecade, "star") != "破军")),
      ...valuesOf(invoke($quanNamedAssembly, "map", <dynamic>[$reachesDecade])),
    ],
  ]);
  dynamic $shangShiAssembly = invoke($quanNamedAssembly, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "star") != "破军");
    },
  ]);
  dynamic $decadalNatalQuanShangShiAssemblyCandidate = callFn(v46_ziwei_transform_limits_all, <dynamic>[
    <dynamic>[
      $natalQuanGuardsDecade,
      ($decadalNatalQuanNamedAssemblyCandidate != true),
      ...valuesOf(invoke($shangShiAssembly, "map", <dynamic>[$reachesDecade])),
    ],
  ]);
  dynamic $pojunAssembly = invoke($quanNamedAssembly, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "star") != "天伤");
    },
  ]);
  dynamic $decadalNatalQuanPojunAssemblyCandidate = callFn(v46_ziwei_transform_limits_all, <dynamic>[
    <dynamic>[
      $natalQuanGuardsDecade,
      both($natalQuanAtDecade, () => (get($natalQuanAtDecade, "star") != "破军")),
      ($decadalNatalQuanNamedAssemblyCandidate != true),
      ...valuesOf(invoke($pojunAssembly, "map", <dynamic>[$reachesDecade])),
    ],
  ]);
  dynamic $decadalNatalQuanNamedAssemblyWitness = (truth(($decadalNatalQuanNamedAssemblyCandidate == true))
      ? <String, dynamic>{
          "stem": get($basis, "birthStem"),
          "quanStar": maybeGet($natalQuanAtDecade, "star"),
          "decadalBranch": maybeGet($verifiedDecadeSeat, "branch"),
          "companions": $quanNamedAssembly,
        }
      : absent);
  dynamic $decadalNatalQuanShangShiAssemblyWitness = (truth(($decadalNatalQuanShangShiAssemblyCandidate == true))
      ? <String, dynamic>{
          "stem": get($basis, "birthStem"),
          "quanStar": maybeGet($natalQuanAtDecade, "star"),
          "decadalBranch": maybeGet($verifiedDecadeSeat, "branch"),
          "companions": $shangShiAssembly,
        }
      : absent);
  dynamic $decadalNatalQuanPojunAssemblyWitness = (truth(($decadalNatalQuanPojunAssemblyCandidate == true))
      ? <String, dynamic>{
          "stem": get($basis, "birthStem"),
          "quanStar": maybeGet($natalQuanAtDecade, "star"),
          "decadalBranch": maybeGet($verifiedDecadeSeat, "branch"),
          "companions": $pojunAssembly,
        }
      : absent);
  dynamic $eitherVerifiedLimit = (dynamic self, List argv) {
    dynamic $select = arg(argv, 0);
    return callFn(v46_ziwei_transform_limits_any, <dynamic>[
      <dynamic>[
        both($verifiedDecadeSeat, () => callFn($select, <dynamic>[$verifiedDecadeSeat])),
        ((truth(($sourceMinorVerified == true)) && truth($minorSeat))
            ? callFn($select, <dynamic>[$minorSeat])
            : absent),
      ],
    ]);
  };
  dynamic $natalLuminaryJiRelief = (dynamic self, List argv) {
    dynamic $birthStem = arg(argv, 0);
    return callFn(v46_ziwei_transform_limits_all, <dynamic>[
      <dynamic>[
        (get($basis, "birthStem") == $birthStem),
        callFn($eitherVerifiedLimit, <dynamic>[
          (dynamic self, List argv) {
            dynamic $seat = arg(argv, 0);
            return maybeGet(
              invoke(get($seat, "groups"), "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "layer") == "natal");
                },
              ]),
              "jiVolumeTwoRelief",
            );
          },
        ]),
      ],
    ]);
  };
  dynamic $sunNatalJiReliefGuard = callFn($natalLuminaryJiRelief, <dynamic>["甲"]);
  dynamic $moonNatalJiReliefGuard = callFn($natalLuminaryJiRelief, <dynamic>["乙"]);
  dynamic $natalLuminaryNeedsBirthAnchor = either(
    ($sunNatalJiReliefGuard == true),
    () => ($moonNatalJiReliefGuard == true),
  );
  dynamic $natalQuanNeedsBirthAnchor = either(
    either(
      ($decadalNatalQuanNamedAssemblyCandidate == true),
      () => ($decadalNatalQuanShangShiAssemblyCandidate == true),
    ),
    () => ($decadalNatalQuanPojunAssemblyCandidate == true),
  );
  dynamic $expectedZiwei = ((truth($natalLuminaryNeedsBirthAnchor) || truth($natalQuanNeedsBirthAnchor))
      ? callFn(v29_ziwei_birth_major_anchor_quanshuZiweiBirthAnchor, <dynamic>[$natal, $verifiedLifeBureau])
      : absent);
  dynamic $birthAnchorProof =
      ((truth(($expectedZiwei != absent)) && truth(($expectedZiwei == invoke($verifiedMajors, "get", <dynamic>["紫微"]))))
      ? v29_ziwei_birth_major_anchor_quanshuZiweiBirthAnchorProof
      : absent);
  dynamic $natalLuminaryJiBirthAnchorProof = (truth($natalLuminaryNeedsBirthAnchor) ? $birthAnchorProof : absent);
  dynamic $decadalNatalQuanBirthAnchorProof = (truth($natalQuanNeedsBirthAnchor) ? $birthAnchorProof : absent);
  dynamic $natalLianzhenHaiBothWaterGuard = callFn(v46_ziwei_transform_limits_all, <dynamic>[
    <dynamic>[
      (get($basis, "birthStem") == "丙"),
      (truth(($verifiedLifeBureau == absent)) ? absent : ($verifiedLifeBureau == "水二局")),
      callFn($eitherVerifiedLimit, <dynamic>[
        (dynamic self, List argv) {
          dynamic $seat = arg(argv, 0);
          return maybeGet(
            invoke(get($seat, "groups"), "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "layer") == "natal");
              },
            ]),
            "jiLianzhenHaiWaterYear",
          );
        },
      ]),
    ],
  ]);
  dynamic $femaleChart = (truth(($chartCategory == absent)) ? absent : ($chartCategory == "女"));
  dynamic $natalTransformStars = get(
    invoke($changes, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "layer") == "natal");
      },
    ]),
    "stars",
  );
  dynamic $natalLu = invoke($natalTransformStars, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "kind") == "禄");
    },
  ]);
  dynamic $natalLuKeQuan = invoke($natalTransformStars, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "kind") != "忌");
    },
  ]);
  dynamic $careerIndex = remainder(plus(get($basis, "lifeIndex"), 4), 12);
  dynamic $career = invoke(get($natal, "palaces"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "name") == "官禄");
    },
  ]);
  dynamic $verifiedCareer =
      ((truth((get($career, "length") == 1)) && truth((get(get($career, keyOf(0)), "index") == $careerIndex)))
      ? get(get($career, keyOf(0)), "earthlyBranch")
      : absent);
  dynamic $isCareer = both(
    $decade,
    () =>
        (truth((get($decade, "index") != $careerIndex)) ? false : (truth(($verifiedCareer == absent)) ? absent : true)),
  );
  dynamic $isLife = (truth(($decadalBranch == absent)) ? absent : ($decadalBranch == get($basis, "lifeBranch")));
  dynamic $body = (((truth(($decadalBranch != absent)) && !truth($isLife)) && !truth($isCareer))
      ? callFn(v40_ziwei_body_limits_readQuanshuBodyNatal, <dynamic>[$natal])
      : absent);
  dynamic $isBody = (truth((maybeGet($body, "ready") == true)) ? (get($body, "bodyBranch") == $decadalBranch) : absent);
  dynamic $femaleVerifiedDoubleGuardAtNamedPalace = callFn(v46_ziwei_transform_limits_all, <dynamic>[
    <dynamic>[
      $femaleChart,
      callFn(v46_ziwei_transform_limits_any, <dynamic>[
        <dynamic>[$isLife, $isCareer, $isBody],
      ]),
      (truth($sourceDecadalVerified) ? true : absent),
      ((truth(($sourceMinorVerified == true)) && truth(($decadalBranch != absent)))
          ? ($minorBranch == $decadalBranch)
          : absent),
    ],
  ]);
  dynamic $femaleNatalLuKeQuanDoubleGuardCandidate = callFn(v46_ziwei_transform_limits_all, <dynamic>[
    <dynamic>[
      $femaleVerifiedDoubleGuardAtNamedPalace,
      ...valuesOf(
        invoke($natalLuKeQuan, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return ((truth((get($row, "branch") == absent)) || truth(($decadalBranch == absent)))
                ? absent
                : (get($row, "branch") == $decadalBranch));
          },
        ]),
      ),
    ],
  ]);
  dynamic $namedPalace = (truth($isLife) ? "命宫" : (truth($isCareer) ? "官禄" : "身宫"));
  dynamic $femaleNatalLuKeQuanDoubleGuardWitness = (truth(($femaleNatalLuKeQuanDoubleGuardCandidate == true))
      ? <String, dynamic>{
          "branch": $decadalBranch,
          "palace": $namedPalace,
          "stem": get($basis, "birthStem"),
          "stars": $natalLuKeQuan,
        }
      : absent);
  dynamic $natalJi = maybeInvoke(maybeGet($natalAtDecade, "stars"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "kind") == "忌");
    },
  ]);
  dynamic $namedLuSha = invoke(
    <dynamic>[
      ...valuesOf($natalYangTuo),
      <String, dynamic>{"star": "火星", "branch": $fixedFire},
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          "relation": ((truth(get($row, "branch")) && truth($verifiedDecadeSeat))
              ? callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[
                  get($verifiedDecadeSeat, "branch"),
                  get($row, "branch"),
                ])
              : absent),
        };
      },
    ],
  );
  dynamic $namedLuOpposition = callFn(v46_ziwei_transform_limits_any, <dynamic>[
    invoke(
      <dynamic>[...valuesOf($namedLuSha), $natalJi],
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (truth((maybeGet($row, "relation") == absent)) ? absent : (get($row, "relation") == "冲"));
        },
      ],
    ),
  ]);
  dynamic $femaleNatalLuNamedShaDoubleGuardCandidate = callFn(v46_ziwei_transform_limits_all, <dynamic>[
    <dynamic>[
      $femaleVerifiedDoubleGuardAtNamedPalace,
      maybeGet($natalAtDecade, "luNatalYangTuo"),
      maybeGet($natalAtDecade, "luQuanshuFixedFireTaboo"),
      $namedLuOpposition,
    ],
  ]);
  dynamic $femaleNatalLuNamedShaDoubleGuardWitness = (truth(($femaleNatalLuNamedShaDoubleGuardCandidate == true))
      ? <String, dynamic>{
          "branch": $decadalBranch,
          "palace": $namedPalace,
          "stem": get($basis, "birthStem"),
          "lu": $natalLu,
          "ji": $natalJi,
          "sha": $namedLuSha,
        }
      : absent);
  dynamic $femaleNatalLuCunCoGuardCandidate = callFn(v46_ziwei_transform_limits_all, <dynamic>[
    <dynamic>[
      $femaleChart,
      (truth((get($natalLu, "branch") == absent)) ? absent : (get($natalLu, "branch") == get($basis, "lucunBranch"))),
      (truth(($verifiedNatalLucun == absent)) ? absent : true),
      callFn($eitherVerifiedLimit, <dynamic>[
        (dynamic self, List argv) {
          dynamic $seat = arg(argv, 0);
          return (get($seat, "branch") == get($basis, "lucunBranch"));
        },
      ]),
    ],
  ]);
  dynamic $femaleNatalLuCunCoGuards = (truth(($femaleNatalLuCunCoGuardCandidate == true))
      ? invoke(
          invoke($seats, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $seat = arg(argv, 0);
              return both(
                (truth((get($seat, "layer") == "decadal")) ? $sourceDecadalVerified : ($sourceMinorVerified == true)),
                () => (get($seat, "branch") == get($basis, "lucunBranch")),
              );
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $seat = arg(argv, 0);
              return <String, dynamic>{
                "scope": get($seat, "layer"),
                "branch": get($seat, "branch"),
                "stem": get($basis, "birthStem"),
                "star": get($natalLu, "star"),
              };
            },
          ],
        )
      : <dynamic>[]);
  return <String, dynamic>{
    "ready": true,
    "profile": get(v46_ziwei_transform_limits_quanshuTransformLimitPolicy, "profile"),
    "lunarYear": get($frame, "lunarYear"),
    "annualStem": $annualStem,
    "annualBranch": $annualBranch,
    "namedShaLayerProof": get(v46_ziwei_transform_limits_quanshuTransformLimitPolicy, "namedShaLayers"),
    "limitPlacementProof": v32_ziwei_growth_stages_quanshuLimitPlacementProof,
    "decadalBranch": $decadalBranch,
    "minorBranch": $minorBranch,
    "sourceDecadal": $sourceDecadal,
    "sourceMinor": both(
      $sourceMinor,
      () => <String, dynamic>{...fields($sourceMinor), "verified": $sourceMinorVerified},
    ),
    "chartCategory": $chartCategory,
    "seats": $seats,
    "tripleSeat": $tripleSeat,
    "birthYearPillar": $birthYearPillar,
    "birthYearNaYin": $birthYearNaYin,
    "lifePalacePillar": $lifePalacePillar,
    "lifePalaceNaYin": $lifePalaceNaYin,
    "verifiedLifeBureau": $verifiedLifeBureau,
    "minorLuCandidate": callFn(v46_ziwei_transform_limits_any, <dynamic>[
      fallback(
        maybeInvoke(maybeGet($minorSeat, "groups"), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get($row, "lu");
          },
        ]),
        () => <dynamic>[],
      ),
    ]),
    "minorNatalLuGuard": (truth(($sourceMinorVerified == true))
        ? maybeGet(
            maybeInvoke(maybeGet($minorSeat, "groups"), "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "layer") == "natal");
              },
            ]),
            "lu",
          )
        : absent),
    "decadalQuanShaCandidate": callFn(v46_ziwei_transform_limits_any, <dynamic>[
      fallback(
        maybeInvoke(maybeGet($verifiedDecadeSeat, "groups"), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get($row, "quanSha");
          },
        ]),
        () => <dynamic>[],
      ),
    ]),
    "decadalQuanAspectShaCandidate": callFn(v46_ziwei_transform_limits_any, <dynamic>[
      fallback(
        maybeInvoke(maybeGet($verifiedDecadeSeat, "groups"), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get($row, "quanAspectSha");
          },
        ]),
        () => <dynamic>[],
      ),
    ]),
    "decadalNatalQuanSha": maybeGet($natalAtDecade, "quanSha"),
    "decadalNatalQuanAspectSha": maybeGet($natalAtDecade, "quanAspectSha"),
    "decadalNatalQuanPojunHaoCandidate": $decadalNatalQuanPojunHaoCandidate,
    "decadalNatalQuanPojunHaoWitness": $decadalNatalQuanPojunHaoWitness,
    "decadalNatalQuanTianShangHaoCandidate": $decadalNatalQuanTianShangHaoCandidate,
    "decadalNatalQuanTianShangHaoWitness": $decadalNatalQuanTianShangHaoWitness,
    "decadalNatalQuanNamedAssemblyCandidate": $decadalNatalQuanNamedAssemblyCandidate,
    "decadalNatalQuanNamedAssemblyWitness": $decadalNatalQuanNamedAssemblyWitness,
    "decadalNatalQuanBirthAnchorProof": $decadalNatalQuanBirthAnchorProof,
    "decadalNatalQuanShangShiAssemblyCandidate": $decadalNatalQuanShangShiAssemblyCandidate,
    "decadalNatalQuanShangShiAssemblyWitness": $decadalNatalQuanShangShiAssemblyWitness,
    "decadalNatalQuanPojunAssemblyCandidate": $decadalNatalQuanPojunAssemblyCandidate,
    "decadalNatalQuanPojunAssemblyWitness": $decadalNatalQuanPojunAssemblyWitness,
    "tripleTabooCandidate": callFn(v46_ziwei_transform_limits_all, <dynamic>[
      <dynamic>[
        $verifiedTripleSeat,
        callFn(v46_ziwei_transform_limits_any, <dynamic>[
          fallback(
            maybeInvoke(maybeGet($verifiedDecadeSeat, "groups"), "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "ji");
              },
            ]),
            () => <dynamic>[],
          ),
        ]),
      ],
    ]),
    "tripleNatalJiGuard": callFn(v46_ziwei_transform_limits_all, <dynamic>[
      <dynamic>[$tripleSeat, maybeGet($rawNatalAtDecade, "ji")],
    ]),
    "tripleNatalJiVerifiedGuard": callFn(v46_ziwei_transform_limits_all, <dynamic>[
      <dynamic>[$verifiedTripleSeat, maybeGet($natalAtDecade, "ji")],
    ]),
    "tabooFollowupProfile": (truth(maybeGet($verifiedDecadeSeat, "tabooFollowup"))
        ? get(v46_ziwei_transform_limits_quanshuTransformLimitPolicy, "tabooFollowup")
        : absent),
    "femaleLuSupportCandidate": callFn(v46_ziwei_transform_limits_all, <dynamic>[
      <dynamic>[
        $femaleChart,
        callFn($eitherVerifiedLimit, <dynamic>[
          (dynamic self, List argv) {
            dynamic $seat = arg(argv, 0);
            return callFn(v46_ziwei_transform_limits_any, <dynamic>[
              invoke(get($seat, "groups"), "flatMap", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return <dynamic>[get($row, "luKeQuan"), get($row, "luSupportPair")];
                },
              ]),
            ]);
          },
        ]),
      ],
    ]),
    "femaleLuShaCandidate": callFn(v46_ziwei_transform_limits_all, <dynamic>[
      <dynamic>[
        $femaleChart,
        callFn($eitherVerifiedLimit, <dynamic>[
          (dynamic self, List argv) {
            dynamic $seat = arg(argv, 0);
            return callFn(v46_ziwei_transform_limits_any, <dynamic>[
              invoke(get($seat, "groups"), "flatMap", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return <dynamic>[get($row, "luNatalYangTuo"), get($row, "luFireTaboo")];
                },
              ]),
            ]);
          },
        ]),
      ],
    ]),
    "jielanFireBellProfile": (truth(get($firebell, "ready")) ? get($firebell, "jielanFireBellProfile") : absent),
    "femaleLuJielanFireTabooCandidate": callFn(v46_ziwei_transform_limits_all, <dynamic>[
      <dynamic>[
        $femaleChart,
        callFn($eitherVerifiedLimit, <dynamic>[
          (dynamic self, List argv) {
            dynamic $seat = arg(argv, 0);
            return callFn(v46_ziwei_transform_limits_any, <dynamic>[
              invoke(get($seat, "groups"), "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return get($row, "luJielanFireTaboo");
                },
              ]),
            ]);
          },
        ]),
      ],
    ]),
    "quanshuFixedFireBellProfile": v31_ziwei_firebell_positions_quanshuFixedFireBellProfile,
    "quanshuFixedFireBell": $quanshuFixedFireBell,
    "femaleLuQuanshuFixedFireTabooCandidate": callFn(v46_ziwei_transform_limits_all, <dynamic>[
      <dynamic>[
        $femaleChart,
        callFn($eitherVerifiedLimit, <dynamic>[
          (dynamic self, List argv) {
            dynamic $seat = arg(argv, 0);
            return maybeGet(
              invoke(get($seat, "groups"), "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "layer") == "natal");
                },
              ]),
              "luQuanshuFixedFireTaboo",
            );
          },
        ]),
      ],
    ]),
    "femaleNatalLuCunCoGuardCandidate": $femaleNatalLuCunCoGuardCandidate,
    "femaleNatalLuCunCoGuards": $femaleNatalLuCunCoGuards,
    "femaleNatalLuKeQuanDoubleGuardCandidate": $femaleNatalLuKeQuanDoubleGuardCandidate,
    "femaleNatalLuKeQuanDoubleGuardWitness": $femaleNatalLuKeQuanDoubleGuardWitness,
    "femaleNatalLuNamedShaDoubleGuardCandidate": $femaleNatalLuNamedShaDoubleGuardCandidate,
    "femaleNatalLuNamedShaDoubleGuardWitness": $femaleNatalLuNamedShaDoubleGuardWitness,
    "tianjiSanHuaCandidate": callFn($eitherVerifiedLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $seat = arg(argv, 0);
        return callFn(v46_ziwei_transform_limits_any, <dynamic>[
          invoke(get($seat, "groups"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "tianjiSanHua");
            },
          ]),
        ]);
      },
    ]),
    "tianjiNatalSanHuaCandidate": callFn($eitherVerifiedLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $seat = arg(argv, 0);
        return maybeGet(
          invoke(get($seat, "groups"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "layer") == "natal");
            },
          ]),
          "tianjiSanHua",
        );
      },
    ]),
    "tianjiNatalLucunKeQuanCandidate": callFn($eitherVerifiedLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $seat = arg(argv, 0);
        return maybeGet(
          invoke(get($seat, "groups"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "layer") == "natal");
            },
          ]),
          "tianjiLucunKeQuan",
        );
      },
    ]),
    "tianjiNatalLucunPlacementProof": (truth(($verifiedNatalLucun == absent))
        ? absent
        : get(v46_ziwei_transform_limits_quanshuTransformLimitPolicy, "tianjiNatalLucunPlacement")),
    "tianjiYearLucunKeQuanCandidate": callFn($eitherVerifiedLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $seat = arg(argv, 0);
        return maybeGet(
          invoke(get($seat, "groups"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "layer") == "yearly");
            },
          ]),
          "tianjiLucunKeQuan",
        );
      },
    ]),
    "tianjiShaAspectCandidate": callFn($eitherVerifiedLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $seat = arg(argv, 0);
        return callFn(v46_ziwei_transform_limits_any, <dynamic>[
          <dynamic>[get($seat, "tianjiNatalYangTuo"), get($seat, "tianjiYearYangTuo")],
        ]);
      },
    ]),
    "sameSourceQuanLuJiShaCandidate": callFn($eitherVerifiedLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $seat = arg(argv, 0);
        return callFn(v46_ziwei_transform_limits_any, <dynamic>[
          invoke(get($seat, "groups"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "jiSha");
            },
          ]),
        ]);
      },
    ]),
    "natalQuanLuJiShaAtLimit": callFn($eitherVerifiedLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $seat = arg(argv, 0);
        return maybeGet(
          invoke(get($seat, "groups"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "layer") == "natal");
            },
          ]),
          "jiSha",
        );
      },
    ]),
    "natalQuanLuJiMingYangBellAspectAtLimit": callFn($eitherVerifiedLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $seat = arg(argv, 0);
        return maybeGet(
          invoke(get($seat, "groups"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "layer") == "natal");
            },
          ]),
          "jiMingYangBellAspect",
        );
      },
    ]),
    "natalLuminaryJiProfile": get(v46_ziwei_transform_limits_quanshuTransformLimitPolicy, "natalLuminaryJi"),
    "natalLuminaryJiBirthAnchorProof": $natalLuminaryJiBirthAnchorProof,
    "sunNatalJiReliefGuard": $sunNatalJiReliefGuard,
    "moonNatalJiReliefGuard": $moonNatalJiReliefGuard,
    "volumeTwoNamedBirthStemJiReliefCandidate": callFn($eitherVerifiedLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $seat = arg(argv, 0);
        return callFn(v46_ziwei_transform_limits_any, <dynamic>[
          invoke(get($seat, "groups"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "jiVolumeTwoBirthStemRelief");
            },
          ]),
        ]);
      },
    ]),
    "volumeTwoTabooReliefAtLimitCandidate": callFn($eitherVerifiedLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $seat = arg(argv, 0);
        return callFn(v46_ziwei_transform_limits_any, <dynamic>[
          invoke(get($seat, "groups"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "jiVolumeTwoRelief");
            },
          ]),
        ]);
      },
    ]),
    "volumeTwoTabooFallenAtLimitCandidate": callFn($eitherVerifiedLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $seat = arg(argv, 0);
        return callFn(v46_ziwei_transform_limits_any, <dynamic>[
          invoke(get($seat, "groups"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "jiVolumeTwoFallen");
            },
          ]),
        ]);
      },
    ]),
    "volumeTwoTabooTempleAtLimitCandidate": callFn($eitherVerifiedLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $seat = arg(argv, 0);
        return callFn(v46_ziwei_transform_limits_any, <dynamic>[
          invoke(get($seat, "groups"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "jiVolumeTwoTemple");
            },
          ]),
        ]);
      },
    ]),
    "lianzhenWaterProfile": get(v46_ziwei_transform_limits_quanshuTransformLimitPolicy, "lianzhenWater"),
    "lianzhenHaiWaterYearAtLimitCandidate": callFn($eitherVerifiedLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $seat = arg(argv, 0);
        return callFn(v46_ziwei_transform_limits_any, <dynamic>[
          invoke(get($seat, "groups"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "jiLianzhenHaiWaterYear");
            },
          ]),
        ]);
      },
    ]),
    "natalLianzhenHaiBothWaterGuard": $natalLianzhenHaiBothWaterGuard,
    "mixedShaProfile": get(v46_ziwei_transform_limits_quanshuTransformLimitPolicy, "mixedSha"),
  };
  return absent;
}
