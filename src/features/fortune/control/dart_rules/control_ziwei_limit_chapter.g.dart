// GENERATED from src/features/fortune/control/ziwei-limit-chapter.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v43_ziwei_limit_chapter_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v43_ziwei_limit_chapter_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v43_ziwei_limit_chapter_hour = 3600000;
dynamic v43_ziwei_limit_chapter_day = (24 * v43_ziwei_limit_chapter_hour);
dynamic v43_ziwei_limit_chapter_beijingOffset = (8 * v43_ziwei_limit_chapter_hour);
dynamic v43_ziwei_limit_chapter_modBranch = (dynamic self, List argv) {
  dynamic $index = arg(argv, 0);
  return remainder(plus(remainder($index, 12), 12), 12);
};
dynamic v43_ziwei_limit_chapter_flyingShaDestinations = <String, dynamic>{
  "寅午戌": "亥卯未",
  "申子辰": "巳酉丑",
  "亥卯未": "申子辰",
  "巳酉丑": "寅午戌",
};
dynamic v43_ziwei_limit_chapter_chapterSupport = <dynamic>["紫微", "天府", "天同", "太阳", "太阴", "文昌", "文曲", "禄存"];
dynamic v43_ziwei_limit_chapter_chapterRelief = <dynamic>["紫微", "天同", "天梁", "贪狼"];
dynamic v43_ziwei_limit_chapter_around = <dynamic>["守", "冲", "三合"];
dynamic v43_ziwei_limit_chapter_allKnown = (dynamic self, List argv) {
  dynamic $checks = argv.skip(0).toList();
  return (truth(invoke($checks, "includes", <dynamic>[false]))
      ? false
      : (truth(invoke($checks, "includes", <dynamic>[absent])) ? absent : true));
};
dynamic v43_ziwei_limit_chapter_anyKnown = (dynamic self, List argv) {
  dynamic $checks = arg(argv, 0);
  return (truth(invoke($checks, "includes", <dynamic>[true]))
      ? true
      : (truth(invoke($checks, "includes", <dynamic>[absent])) ? absent : false));
};
dynamic v43_ziwei_limit_chapter_quanshuLimitChapterPolicy = <String, dynamic>{
  "profile": "quanshu-limit-chapter-atomic-v1",
  "starPlacementProof": "quanshu-nanyangtang-limit-chapter-star-layers-v1",
  "natalBladePlacementProof": "quanshu-natal-yang-tuo-and-lucun-auxiliary-layer-v1",
  "shangShiPlacementProof": "quanshu-shangshi-native-palaces-adjective-layer-v1",
  "limitPlacementProof": v32_ziwei_growth_stages_quanshuLimitPlacementProof,
  "year": "native-lunar-year-both-limits-split-at-every-boundary",
  "month": "source-doujun-month-only-where-verified",
  "day": "product-civil-day-seat-candidate-not-source-day-interpretation",
  "jielanDay": "jielan-doujun-month-seat-day-count-shared-civil-interval-v1",
  "jielanHour": "jielan-daily-seat-zi-hour-forward-shared-civil-interval-v1",
  "flanks": "both-immediate-neighbors-of-one-actual-upper-seat-from-one-verified-pair",
  "pairedTaboo": "source-birth-or-annual-taboo-recipient-and-named-native-sha-guard-the-same-actual-month-or-day-seat",
  "flyingSha": "volume-two-transmitted-annual-branch-group-without-individual-name-assignment",
  "boshi": "nanyang-natal-lucun-boshi-sequence-verified-before-tai-sui-seat",
  "exit": "full-native-limit-end-in-window-no-invented-advance-duration",
  "verifiedMajorSeats":
      "nanyang-birth-day-ziwei-anchor-and-major-sequence-before-counting-seat-dignities-or-taboo-recipients",
  "outcome": "named-witnesses-without-count-based-auspiciousness-or-rescue",
};
dynamic v43_ziwei_limit_chapter_quanshuLateZiStart(dynamic self, List argv) {
  dynamic $at = arg(argv, 0);
  return plus(
    ((invoke(mathClass, "floor", <dynamic>[
              (plus($at, v43_ziwei_limit_chapter_beijingOffset) / v43_ziwei_limit_chapter_day),
            ]) *
            v43_ziwei_limit_chapter_day) -
        v43_ziwei_limit_chapter_beijingOffset),
    (23 * v43_ziwei_limit_chapter_hour),
  );
  return absent;
}

dynamic v43_ziwei_limit_chapter_quanshuAnnualFlyingShaBranches(dynamic self, List argv) {
  dynamic $lunarYear = arg(argv, 0);
  if (((!truth(invoke(numberFn, "isInteger", <dynamic>[$lunarYear])) || truth(relation($lunarYear, "<", 1))) ||
      truth(relation($lunarYear, ">", 9999)))) {
    throw construct(errorFn, <dynamic>["Invalid source lunar year"]);
  }
  dynamic $yearBranch = get(
    v43_ziwei_limit_chapter_branches,
    keyOf(remainder(plus(remainder(($lunarYear - 4), 12), 12), 12)),
  );
  dynamic $destinations = get(
    invoke(invoke(objectClass, "entries", <dynamic>[v43_ziwei_limit_chapter_flyingShaDestinations]), "find", <dynamic>[
      (dynamic self, List argv) {
        final temp1 = valuesOf(arg(argv, 0)).toList();
        dynamic $years = arg(temp1, 0);
        return invoke($years, "includes", <dynamic>[$yearBranch]);
      },
    ]),
    keyOf(1),
  );
  return <dynamic>[...valuesOf($destinations)];
  return absent;
}

dynamic v43_ziwei_limit_chapter_quanshuLimitChapter(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $frame = arg(argv, 1);
  dynamic $native = callFn(v30_ziwei_quanshu_readQuanshuNatal, <dynamic>[$natal]);
  dynamic $palace = (dynamic self, List argv) {
    dynamic $index = arg(argv, 0);
    return invoke(get($natal, "palaces"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "index") == $index);
      },
    ]);
  };
  dynamic $yearPalace = callFn($palace, <dynamic>[get($frame, "yearIndex")]);
  dynamic $decade = callFn($palace, <dynamic>[get($frame, "decadalIndex")]);
  dynamic $minor = callFn($palace, <dynamic>[get($frame, "minorIndex")]);
  dynamic $annualOrdinal = (get($frame, "lunarYear") - 4);
  if (((((truth((get($native, "status") != "ready")) ||
                  !truth(invoke(numberFn, "isInteger", <dynamic>[get($frame, "lunarYear")]))) ||
              truth(relation(get($frame, "lunarYear"), "<", 1))) ||
          truth(relation(get($frame, "lunarYear"), ">", 9998))) ||
      truth(
        (maybeGet($yearPalace, "earthlyBranch") !=
            get(v43_ziwei_limit_chapter_branches, keyOf(remainder(plus(remainder($annualOrdinal, 12), 12), 12)))),
      ))) {
    return <String, dynamic>{"ready": false, "reason": "unverified_limit_year_basis"};
  }
  dynamic $annualStem = get(
    v43_ziwei_limit_chapter_stems,
    keyOf(remainder(plus(remainder($annualOrdinal, 10), 10), 10)),
  );
  dynamic $annual = callFn(v30_ziwei_quanshu_quanshuLuYangTuo, <dynamic>[$annualStem]);
  dynamic $sourceVoids = callFn(v34_ziwei_kongjie_quanshuKongJiePositions, <dynamic>[$natal]);
  dynamic $skyBranch = (truth(get($sourceVoids, "ready"))
      ? get($sourceVoids, "skyBranch")
      : (truth(hasKey($sourceVoids, "verifiedSkyBranch")) ? get($sourceVoids, "verifiedSkyBranch") : absent));
  dynamic $robberyBranch = (truth(get($sourceVoids, "ready"))
      ? get($sourceVoids, "robberyBranch")
      : (truth(hasKey($sourceVoids, "verifiedRobberyBranch")) ? get($sourceVoids, "verifiedRobberyBranch") : absent));
  dynamic $natalVoids = <dynamic>[
    <String, dynamic>{"star": "天空", "branch": $skyBranch},
    <String, dynamic>{"star": "地劫", "branch": $robberyBranch},
  ];
  dynamic $yearSha = <dynamic>[
    <String, dynamic>{"star": "流年擎羊", "branch": get($annual, "qingyangBranch")},
    <String, dynamic>{"star": "流年陀罗", "branch": get($annual, "tuoluoBranch")},
  ];
  dynamic $firebell = callFn(v41_ziwei_firebell_quanshuFireBellCondition, <dynamic>[
    $natal,
    get($frame, "yearIndex"),
    get($frame, "yearIndex"),
    get($frame, "lunarYear"),
    "yearly",
    get($frame, "decadalIndex"),
    get($frame, "minorIndex"),
  ]);
  dynamic $birthYearBranch = get(get(get(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1));
  dynamic $verifiedBirthYearBranch =
      ($birthYearBranch ==
      get(
        v43_ziwei_limit_chapter_branches,
        keyOf(remainder(plus(remainder((get($native, "birthYear") - 4), 12), 12), 12)),
      ));
  dynamic $fixedFireBell = (truth($verifiedBirthYearBranch)
      ? get(
          callFn(v31_ziwei_firebell_positions_quanshuFireBellAnchors, <dynamic>[$birthYearBranch]),
          "engineNamedAnchors",
        )
      : absent);
  dynamic $sourceMinor = (truth($verifiedBirthYearBranch)
      ? callFn(v30_ziwei_quanshu_quanshuMinorLimit, <dynamic>[
          $birthYearBranch,
          get($natal, "gender"),
          plus((get($frame, "lunarYear") - get($native, "birthYear")), 1),
        ])
      : absent);
  dynamic $sourceMinorVerified = ((truth($sourceMinor) && truth($minor))
      ? (get($sourceMinor, "branch") == get($minor, "earthlyBranch"))
      : absent);
  final temp2 = callFn(v32_ziwei_growth_stages_quanshuLifeBureau, <dynamic>[$natal, $native]);
  dynamic $verifiedLifeBureau = get(temp2, "verifiedLifeBureau");
  dynamic $sourceDecadal = callFn(v32_ziwei_growth_stages_quanshuDecadalVerification, <dynamic>[
    $natal,
    $native,
    $decade,
    get($frame, "lunarYear"),
    $verifiedLifeBureau,
  ]);
  dynamic $verifiedDecade = (truth((maybeGet($sourceDecadal, "verified") == true)) ? $decade : absent);
  dynamic $archived = construct(mapFn, <dynamic>[]);
  for (final loop3 in valuesOf(get($natal, "palaces"))) {
    dynamic $row = loop3;
    {
      for (final loop4 in valuesOf(<dynamic>["majorStars", "minorStars", "adjectiveStars"])) {
        dynamic $layer = loop4;
        {
          for (final loop5 in valuesOf(get($row, keyOf($layer)))) {
            dynamic $star = loop5;
            {
              invoke($archived, "set", <dynamic>[
                get($star, "name"),
                (truth(invoke($archived, "has", <dynamic>[get($star, "name")]))
                    ? absent
                    : <String, dynamic>{"branch": get($row, "earthlyBranch"), "layer": $layer}),
              ]);
            }
          }
        }
      }
    }
  }
  dynamic $archiveMajor = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    dynamic $at = invoke($archived, "get", <dynamic>[$star]);
    return (truth((maybeGet($at, "layer") == "majorStars")) ? get($at, "branch") : absent);
    return absent;
  };
  final temp6 = callFn(v29_ziwei_birth_major_anchor_quanshuBirthAnchoredMajorPositions, <dynamic>[
    $natal,
    $verifiedLifeBureau,
    $archiveMajor,
  ]);
  dynamic $majorPlacements = get(temp6, "positions");
  dynamic $ziweiBirthAnchorVerified = get(temp6, "ziweiBirthAnchorVerified");
  dynamic $unverifiedMajorStars = invoke(v30_ziwei_quanshu_quanshuMajorStarNames, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $star = arg(argv, 0);
      return (invoke($majorPlacements, "get", <dynamic>[$star]) == absent);
    },
  ]);
  dynamic $majorsVerified = both(
    (get($unverifiedMajorStars, "length") == 0),
    () =>
        (invoke(get($natal, "palaces"), "reduce", <dynamic>[
          (dynamic self, List argv) {
            dynamic $sum = arg(argv, 0);
            dynamic $row = arg(argv, 1);
            return plus($sum, get(get($row, "majorStars"), "length"));
          },
          0,
        ]) ==
        get(v30_ziwei_quanshu_quanshuMajorStarNames, "length")),
  );
  dynamic $verifiedAuxiliary = (dynamic self, List argv) {
    dynamic $row = arg(argv, 0);
    dynamic $placement = invoke($archived, "get", <dynamic>[get($row, "star")]);
    return <String, dynamic>{
      ...fields($row),
      "branch":
          ((truth((maybeGet($placement, "layer") == "minorStars")) &&
              truth((get($placement, "branch") == get($row, "branch"))))
          ? get($row, "branch")
          : absent),
    };
    return absent;
  };
  dynamic $natalBlades = invoke(
    <dynamic>[
      <String, dynamic>{"star": "擎羊", "branch": get($native, "qingyangBranch")},
      <String, dynamic>{"star": "陀罗", "branch": get($native, "tuoluoBranch")},
    ],
    "map",
    <dynamic>[$verifiedAuxiliary],
  );
  dynamic $natalSha = <dynamic>[...valuesOf($natalBlades), ...valuesOf($natalVoids)];
  dynamic $natalShaComplete = invoke($natalSha, "every", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "branch") != absent);
    },
  ]);
  dynamic $auxiliarySeats = get(
    callFn(v35_ziwei_source_support_quanshuAuxiliaryPositions, <dynamic>[
      get($native, "birthMonth"),
      get($native, "birthHour"),
      get($native, "birthStem"),
    ]),
    "named",
  );
  dynamic $natalAuxiliary = invoke($auxiliarySeats, "map", <dynamic>[$verifiedAuxiliary]);
  dynamic $lucunSeat = <String, dynamic>{"star": "禄存", "branch": get($native, "lucunBranch")};
  dynamic $natalLucun = callFn($verifiedAuxiliary, <dynamic>[$lucunSeat]);
  dynamic $unverifiedAuxiliaryStars = invoke(
    invoke($natalAuxiliary, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "branch") == absent);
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
  dynamic $majorSupports = invoke(
    invoke(v30_ziwei_quanshu_quanshuMajorStarNames, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return invoke(v43_ziwei_limit_chapter_chapterSupport, "includes", <dynamic>[$star]);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return <String, dynamic>{
          "star": $star,
          "branch": invoke($majorPlacements, "get", <dynamic>[$star]),
        };
      },
    ],
  );
  dynamic $supports = <dynamic>[...valuesOf($majorSupports), ...valuesOf($natalAuxiliary), $natalLucun];
  dynamic $locate = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    return <String, dynamic>{
      "star": $star,
      "branch": fallback(
        invoke($majorPlacements, "get", <dynamic>[$star]),
        () => maybeGet(
          invoke($natalAuxiliary, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "star") == $star);
            },
          ]),
          "branch",
        ),
      ),
    };
  };
  dynamic $tabooForStem = (dynamic self, List argv) {
    dynamic $stem = arg(argv, 0);
    return callFn($locate, <dynamic>[
      get(
        invoke(callFn(v30_ziwei_quanshu_quanshuTransformations, <dynamic>[$stem]), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "kind") == "忌");
          },
        ]),
        "star",
      ),
    ]);
  };
  dynamic $natalTaboo = callFn($tabooForStem, <dynamic>[get($native, "birthStem")]);
  dynamic $annualTabooCandidate = callFn($tabooForStem, <dynamic>[$annualStem]);
  dynamic $mingNatalTaboo = callFn($locate, <dynamic>[
    callFn(v30_ziwei_quanshu_quanshuMingTabooStar, <dynamic>[get($native, "birthStem")]),
  ]);
  dynamic $forSeat = (dynamic self, List argv) {
    dynamic $seat = arg(argv, 0);
    if (!truth($seat)) {
      return absent;
    }
    dynamic $relation = (dynamic self, List argv) {
      dynamic $branch = arg(argv, 0);
      return callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[get($seat, "earthlyBranch"), $branch]);
    };
    dynamic $contacts = (dynamic self, List argv) {
      dynamic $rows = arg(argv, 0);
      return invoke($rows, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          if (truth((get($row, "branch") == absent))) {
            return <dynamic>[];
          }
          dynamic $at = callFn($relation, <dynamic>[get($row, "branch")]);
          return (truth(invoke(v43_ziwei_limit_chapter_around, "includes", <dynamic>[$at]))
              ? <dynamic>[
                  <String, dynamic>{"star": get($row, "star"), "branch": get($row, "branch"), "relation": $at},
                ]
              : <dynamic>[]);
          return absent;
        },
      ]);
    };
    dynamic $taboo = (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return <String, dynamic>{
        ...fields($row),
        "relation": (truth(get($row, "branch")) ? callFn($relation, <dynamic>[get($row, "branch")]) : absent),
      };
    };
    dynamic $grades = invoke(
      invoke(get($seat, "majorStars"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (invoke($majorPlacements, "get", <dynamic>[get($row, "name")]) == get($seat, "earthlyBranch"));
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return <String, dynamic>{
            "star": get($row, "name"),
            "grade": callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>[
              get($row, "name"),
              get($seat, "earthlyBranch"),
            ]),
          };
        },
      ],
    );
    dynamic $namedNativeSha = callFn($contacts, <dynamic>[$natalSha]);
    dynamic $archiveFireBell = (truth(get($firebell, "ready"))
        ? callFn($contacts, <dynamic>[get($firebell, "archivedFireBell")])
        : absent);
    dynamic $mingFixedFireBell = both($fixedFireBell, () => callFn($contacts, <dynamic>[$fixedFireBell]));
    dynamic $mingFireBellAtSeat = maybeInvoke($mingFixedFireBell, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "relation") == "守");
      },
    ]);
    dynamic $natalJi = callFn($taboo, <dynamic>[$natalTaboo]);
    dynamic $mingNatalJi = callFn($taboo, <dynamic>[$mingNatalTaboo]);
    dynamic $yearJi = callFn($taboo, <dynamic>[$annualTabooCandidate]);
    dynamic $nativeShaAtSeat =
        (truth(
          invoke($namedNativeSha, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "relation") == "守");
            },
          ]),
        )
        ? true
        : (truth($natalShaComplete) ? false : absent));
    dynamic $localSha = (dynamic self, List argv) {
      dynamic $ji = arg(argv, 0);
      return callFn(v43_ziwei_limit_chapter_anyKnown, <dynamic>[
        <dynamic>[$nativeShaAtSeat, (truth((get($ji, "relation") == absent)) ? absent : (get($ji, "relation") == "守"))],
      ]);
    };
    return <String, dynamic>{
      "branch": get($seat, "earthlyBranch"),
      "natalName": get($seat, "name"),
      "grades": $grades,
      "namedNativeSha": $namedNativeSha,
      "archiveFireBell": $archiveFireBell,
      "mingFixedFireBell": $mingFixedFireBell,
      "mingFireBellAtSeat": $mingFireBellAtSeat,
      "annualSha": callFn($contacts, <dynamic>[$yearSha]),
      "natalJi": $natalJi,
      "mingNatalJi": $mingNatalJi,
      "annualJiCandidate": $yearJi,
      "nativeShaAtSeat": $nativeShaAtSeat,
      "localSourceSha": callFn($localSha, <dynamic>[$natalJi]),
      "mingLocalSourceSha": callFn($localSha, <dynamic>[$mingNatalJi]),
      "namedSupport": callFn($contacts, <dynamic>[$supports]),
    };
    return absent;
  };
  dynamic $decadal = callFn($forSeat, <dynamic>[$verifiedDecade]);
  dynamic $yearly = callFn($forSeat, <dynamic>[$yearPalace]);
  dynamic $minorLayer = callFn($forSeat, <dynamic>[(truth(($sourceMinorVerified == true)) ? $minor : absent)]);
  dynamic $shangShiPositions = invoke(
    callFn(v45_ziwei_source_year_quanshuShangShiPalaces, <dynamic>[get($native, "lifeIndex")]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp7 = arg(argv, 0);
        dynamic $star = get(temp7, "star");
        dynamic $name = get(temp7, "name");
        dynamic $index = get(temp7, "index");
        dynamic $expected = callFn($palace, <dynamic>[$index]);
        dynamic $placement = invoke($archived, "get", <dynamic>[$star]);
        dynamic $verified = both(
          both(
            both($verifiedBirthYearBranch, () => (maybeGet($expected, "name") == $name)),
            () => (maybeGet($placement, "layer") == "adjectiveStars"),
          ),
          () => (get($placement, "branch") == get($expected, "earthlyBranch")),
        );
        return <String, dynamic>{"star": $star, "branch": (truth($verified) ? get($placement, "branch") : absent)};
        return absent;
      },
    ],
  );
  dynamic $annualShangShiGuard = callFn(v43_ziwei_limit_chapter_anyKnown, <dynamic>[
    invoke($shangShiPositions, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (truth((get($row, "branch") == absent)) ? absent : (get($row, "branch") == maybeGet($yearly, "branch")));
      },
    ]),
  ]);
  dynamic $annualShangShiGuards = (truth(($annualShangShiGuard == absent))
      ? absent
      : invoke($shangShiPositions, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "branch") != absent), () => (get($row, "branch") == maybeGet($yearly, "branch")));
          },
        ]));
  dynamic $natalBoshi = invoke(
    <dynamic>["将军", "奏书"],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return <String, dynamic>{
          "star": $star,
          "branch": callFn(v44_ziwei_kongjie_limits_quanshuVerifiedBoshiPosition, <dynamic>[
            $natal,
            get($native, "birthStem"),
            $star,
          ]),
        };
      },
    ],
  );
  dynamic $annualBoshiGuards = invoke($natalBoshi, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "branch") != absent), () => (get($row, "branch") == maybeGet($yearly, "branch")));
    },
  ]);
  dynamic $knownAnnualBoshi = callFn(v43_ziwei_limit_chapter_anyKnown, <dynamic>[
    invoke($natalBoshi, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (truth((get($row, "branch") == absent)) ? absent : (get($row, "branch") == maybeGet($yearly, "branch")));
      },
    ]),
  ]);
  dynamic $annualFlyingShaBranches = callFn(v43_ziwei_limit_chapter_quanshuAnnualFlyingShaBranches, <dynamic>[
    get($frame, "lunarYear"),
  ]);
  dynamic $flankingPairs = <dynamic>[
    <String, dynamic>{"group": "伤使", "stars": $shangShiPositions},
    <String, dynamic>{"group": "空劫", "stars": (truth(get($sourceVoids, "ready")) ? $natalVoids : absent)},
    <String, dynamic>{"group": "本命羊陀", "stars": $natalBlades},
  ];
  dynamic $flanks = invoke(
    <dynamic>[
      <dynamic>["decadal", maybeGet($decadal, "branch")],
      <dynamic>["minor", maybeGet($minorLayer, "branch")],
      <dynamic>["yearly", maybeGet($yearly, "branch")],
    ],
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        final temp8 = valuesOf(arg(argv, 0)).toList();
        dynamic $scope = arg(temp8, 0);
        dynamic $branch = arg(temp8, 1);
        return invoke($flankingPairs, "map", <dynamic>[
          (dynamic self, List argv) {
            final temp9 = arg(argv, 0);
            dynamic $group = get(temp9, "group");
            dynamic $stars = get(temp9, "stars");
            dynamic $index = (truth(($branch == absent))
                ? absent
                : invoke(v43_ziwei_limit_chapter_branches, "indexOf", <dynamic>[$branch]));
            dynamic $candidate = ((truth(($index == absent)) || !truth($stars))
                ? absent
                : callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
                    ...valuesOf(
                      invoke(
                        <dynamic>[
                          invoke(v43_ziwei_limit_chapter_branches, "at", <dynamic>[($index - 1)]),
                          get(v43_ziwei_limit_chapter_branches, keyOf(remainder(plus($index, 1), 12))),
                        ],
                        "map",
                        <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $neighbor = arg(argv, 0);
                            return callFn(v43_ziwei_limit_chapter_anyKnown, <dynamic>[
                              invoke($stars, "map", <dynamic>[
                                (dynamic self, List argv) {
                                  dynamic $row = arg(argv, 0);
                                  return (truth((get($row, "branch") == absent))
                                      ? absent
                                      : (get($row, "branch") == $neighbor));
                                },
                              ]),
                            ]);
                          },
                        ],
                      ),
                    ),
                  ]));
            return <String, dynamic>{
              "scope": $scope,
              "branch": $branch,
              "group": $group,
              "stars": $stars,
              "candidate": $candidate,
            };
            return absent;
          },
        ]);
      },
    ],
  );
  dynamic $monthly = callFn($forSeat, <dynamic>[
    callFn($palace, <dynamic>[get($frame, "monthIndex")]),
  ]);
  dynamic $daily = callFn($forSeat, <dynamic>[
    callFn($palace, <dynamic>[get($frame, "dayIndex")]),
  ]);
  dynamic $phase = (truth($verifiedDecade)
      ? callFn(v30_ziwei_quanshu_quanshuLimitPhase, <dynamic>[
          $natal,
          get($verifiedDecade, "index"),
          get($frame, "age"),
          get($frame, "at"),
        ])
      : absent);
  dynamic $endAt = (truth(maybeGet($phase, "ready"))
      ? invoke(dateFn, "parse", <dynamic>[get($phase, "stageEnd")])
      : absent);
  dynamic $exitInWindow = (truth(($endAt == absent))
      ? absent
      : both(relation(get($frame, "at"), "<", $endAt), () => relation($endAt, "<", get($frame, "windowEnd"))));
  dynamic $guardedSupport = maybeInvoke(maybeGet($decadal, "namedSupport"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "relation") == "守");
    },
  ]);
  dynamic $namedAuxiliarySeats = <dynamic>[...valuesOf($auxiliarySeats), $lucunSeat];
  dynamic $archivedDecadalAuxiliaryNames = construct(setFn, <dynamic>[
    maybeInvoke(maybeGet($verifiedDecade, "minorStars"), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "name");
      },
    ]),
  ]);
  dynamic $decadalAuxiliariesVerified = both(
    both($verifiedDecade, () => $guardedSupport),
    () => invoke(
      invoke($namedAuxiliarySeats, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return either(
            (get($row, "branch") == get($verifiedDecade, "earthlyBranch")),
            () => invoke($archivedDecadalAuxiliaryNames, "has", <dynamic>[get($row, "star")]),
          );
        },
      ]),
      "every",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return invoke($guardedSupport, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $verified = arg(argv, 0);
              return (get($verified, "star") == get($row, "star"));
            },
          ]);
        },
      ],
    ),
  );
  dynamic $namedGuardRosterKnown = both(
    ($decadalAuxiliariesVerified == true),
    () => invoke($majorSupports, "every", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "branch") != absent);
      },
    ]),
  );
  dynamic $decadalMultipleSupportAtSeat =
      ((truth($guardedSupport) &&
          truth(
            relation(
              get(
                construct(setFn, <dynamic>[
                  invoke($guardedSupport, "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return get($row, "star");
                    },
                  ]),
                ]),
                "size",
              ),
              ">=",
              2,
            ),
          ))
      ? true
      : (truth($namedGuardRosterKnown) ? false : absent));
  dynamic $exitNamedGuards = callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
    $exitInWindow,
    (truth($decadal)
        ? invoke(<dynamic>[...valuesOf("寅申巳亥子午")], "includes", <dynamic>[get($decadal, "branch")])
        : absent),
    ...valuesOf(
      invoke(
        <dynamic>["紫微", "天府", "文昌", "禄存"],
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $star = arg(argv, 0);
            dynamic $branch = maybeGet(
              invoke($supports, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "star") == $star);
                },
              ]),
              "branch",
            );
            return ((truth($branch) && truth($decadal)) ? ($branch == get($decadal, "branch")) : absent);
            return absent;
          },
        ],
      ),
    ),
    (truth((maybeGet($decadal, "nativeShaAtSeat") == absent)) ? absent : (!truth(get($decadal, "nativeShaAtSeat")))),
    (truth((maybeGet($decadal, "mingFireBellAtSeat") == absent))
        ? absent
        : (!truth(get($decadal, "mingFireBellAtSeat")))),
    (truth((maybeGet(maybeGet($decadal, "mingNatalJi"), "branch") == absent))
        ? absent
        : (get(get($decadal, "mingNatalJi"), "relation") != "守")),
  ]);
  dynamic $upperContacts = <dynamic>[
    maybeGet($decadal, "nativeShaAtSeat"),
    maybeGet($minorLayer, "nativeShaAtSeat"),
    maybeGet($yearly, "nativeShaAtSeat"),
    maybeInvoke(maybeGet($yearly, "annualSha"), "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "relation") == "守");
      },
    ]),
  ];
  dynamic $upperSha = callFn(v43_ziwei_limit_chapter_anyKnown, <dynamic>[$upperContacts]);
  dynamic $upperFlankCandidate = callFn(v43_ziwei_limit_chapter_anyKnown, <dynamic>[
    invoke($flanks, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "candidate");
      },
    ]),
  ]);
  dynamic $observedFallen = maybeInvoke(maybeGet($decadal, "grades"), "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "grade") == "陷");
    },
  ]);
  dynamic $localFallen =
      ((truth(maybeGet($phase, "ready")) && (truth(($observedFallen == true)) || truth($majorsVerified)))
      ? $observedFallen
      : absent);
  dynamic $withoutNamedGuard = (truth(maybeGet($guardedSupport, "length"))
      ? false
      : (truth($namedGuardRosterKnown) ? true : absent));
  dynamic $exitFallenWithoutNamedGuardCandidate = callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
    $exitInWindow,
    $localFallen,
    $withoutNamedGuard,
    callFn(v43_ziwei_limit_chapter_anyKnown, <dynamic>[
      <dynamic>[maybeGet($decadal, "nativeShaAtSeat"), maybeGet($decadal, "mingFireBellAtSeat")],
    ]),
  ]);
  dynamic $exitFallenWithoutNamedGuardWitness =
      (((truth(($exitFallenWithoutNamedGuardCandidate == true)) && truth($decadal)) && truth(maybeGet($phase, "ready")))
      ? <String, dynamic>{
          "branch": get($decadal, "branch"),
          "stageEnd": get($phase, "stageEnd"),
          "fallen": invoke(get($decadal, "grades"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "grade") == "陷");
            },
          ]),
          "sha": invoke(
            <dynamic>[
              ...valuesOf(get($decadal, "namedNativeSha")),
              ...valuesOf(fallback(get($decadal, "mingFixedFireBell"), () => <dynamic>[])),
            ],
            "filter",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "relation") == "守");
              },
            ],
          ),
          "supportAspects": invoke(get($decadal, "namedSupport"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "relation") != "守");
            },
          ]),
        }
      : absent);
  dynamic $mingNatalLu = callFn($locate, <dynamic>[
    get(get(callFn(v30_ziwei_quanshu_quanshuTransformations, <dynamic>[get($native, "birthStem")]), keyOf(0)), "star"),
  ]);
  dynamic $noDecadeHuaLu = ((truth($decadal) && truth((get($mingNatalLu, "branch") != absent)))
      ? (!truth(
          invoke(v43_ziwei_limit_chapter_around, "includes", <dynamic>[
            callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[
              get($decadal, "branch"),
              get($mingNatalLu, "branch"),
            ]),
          ]),
        ))
      : absent);
  dynamic $fewKnownDecadalSupports = both(
    $decadal,
    () => callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
      relation(get(get($decadal, "namedSupport"), "length"), "<=", 1),
      ...valuesOf(
        invoke(
          invoke($namedAuxiliarySeats, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return invoke(v43_ziwei_limit_chapter_around, "includes", <dynamic>[
                callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[
                  get($decadal, "branch"),
                  get($row, "branch"),
                ]),
              ]);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (truth(
                    (maybeGet(
                          invoke($supports, "find", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $verified = arg(argv, 0);
                              return (get($verified, "star") == get($row, "star"));
                            },
                          ]),
                          "branch",
                        ) ==
                        get($row, "branch")),
                  )
                  ? true
                  : absent);
            },
          ],
        ),
      ),
    ]),
  );
  dynamic $exitMingFewNamedSupportsCandidate = callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
    $exitFallenWithoutNamedGuardCandidate,
    $fewKnownDecadalSupports,
    $noDecadeHuaLu,
  ]);
  dynamic $overlappingLimits = callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
    $localFallen,
    maybeGet($decadal, "localSourceSha"),
    maybeGet($minorLayer, "nativeShaAtSeat"),
  ]);
  dynamic $overlappingMingAnnualBladeAtDecadalCandidate = callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
    $localFallen,
    callFn(v43_ziwei_limit_chapter_anyKnown, <dynamic>[
      <dynamic>[maybeGet($decadal, "mingLocalSourceSha"), maybeGet($decadal, "mingFireBellAtSeat")],
    ]),
    maybeInvoke(maybeGet($decadal, "annualSha"), "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "relation") == "守");
      },
    ]),
    maybeGet($minorLayer, "nativeShaAtSeat"),
  ]);
  dynamic $annualFlyingShaAtDecadal = both(
    $decadal,
    () => invoke($annualFlyingShaBranches, "includes", <dynamic>[get($decadal, "branch")]),
  );
  dynamic $overlappingMingFlyingShaCandidate = callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
    $localFallen,
    maybeGet($decadal, "nativeShaAtSeat"),
    maybeGet($minorLayer, "nativeShaAtSeat"),
    $annualFlyingShaAtDecadal,
  ]);
  dynamic $overlappingMingFlyingShaWitness =
      (((truth(($overlappingMingFlyingShaCandidate == true)) && truth($decadal)) && truth($minorLayer))
      ? <String, dynamic>{
          "annualBranch": get($yearPalace, "earthlyBranch"),
          "decadalBranch": get($decadal, "branch"),
          "minorBranch": get($minorLayer, "branch"),
          "groupBranches": $annualFlyingShaBranches,
          "decadalFallen": invoke(get($decadal, "grades"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "grade") == "陷");
            },
          ]),
          "decadalSha": invoke(get($decadal, "namedNativeSha"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "relation") == "守");
            },
          ]),
          "minorSha": invoke(get($minorLayer, "namedNativeSha"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "relation") == "守");
            },
          ]),
        }
      : absent);
  dynamic $brightNamedMajors = (((truth($majorsVerified) && truth(maybeGet($phase, "ready"))) && truth($decadal))
      ? both(
          relation(get(get($decadal, "grades"), "length"), ">", 0),
          () => invoke(get($decadal, "grades"), "every", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                invoke(v43_ziwei_limit_chapter_chapterSupport, "includes", <dynamic>[get($row, "star")]),
                () => invoke(<dynamic>["庙", "旺", "地"], "includes", <dynamic>[fallback(get($row, "grade"), () => "")]),
              );
            },
          ]),
        )
      : absent);
  dynamic $noLocalSha = (truth((maybeGet($decadal, "localSourceSha") == absent))
      ? absent
      : (!truth(get($decadal, "localSourceSha"))));
  dynamic $archiveIsClear = both(
    maybeGet($decadal, "archiveFireBell"),
    () => (!truth(
      invoke(get($decadal, "archiveFireBell"), "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "relation") == "守");
        },
      ]),
    )),
  );
  dynamic $cleanSeatCandidate =
      (((truth(($brightNamedMajors != absent)) && truth(($archiveIsClear != absent))) && truth(($noLocalSha != absent)))
      ? callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[$brightNamedMajors, $noLocalSha, $archiveIsClear])
      : absent);
  dynamic $noMingLocalSha = (truth((maybeGet($decadal, "mingLocalSourceSha") == absent))
      ? absent
      : (!truth(get($decadal, "mingLocalSourceSha"))));
  dynamic $mingIsClear = (truth((maybeGet($decadal, "mingFireBellAtSeat") == absent))
      ? absent
      : (!truth(get($decadal, "mingFireBellAtSeat"))));
  dynamic $cleanSeatMingFixedCandidate = callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
    $brightNamedMajors,
    $noMingLocalSha,
    $mingIsClear,
  ]);
  dynamic $namedAuxiliaryRoster = (truth($verifiedDecade)
      ? callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
          invoke(
            <dynamic>[...valuesOf($archivedDecadalAuxiliaryNames)],
            "every",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $name = arg(argv, 0);
                return invoke($namedAuxiliarySeats, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "star") == $name);
                  },
                ]);
              },
            ],
          ),
          either($decadalAuxiliariesVerified, () => absent),
        ])
      : absent);
  dynamic $shangShiOutsideDecade = (truth($verifiedDecade)
      ? callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
          ...valuesOf(
            invoke($shangShiPositions, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (truth((get($row, "branch") == absent))
                    ? absent
                    : (get($row, "branch") != get($verifiedDecade, "earthlyBranch")));
              },
            ]),
          ),
        ])
      : absent);
  dynamic $cleanSeatMingNamedRosterCandidate = callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
    $cleanSeatMingFixedCandidate,
    $namedAuxiliaryRoster,
    $shangShiOutsideDecade,
  ]);
  dynamic $fourHelpersGuard = both(
    $decadal,
    () => callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
      ...valuesOf(
        invoke($natalAuxiliary, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (truth((get($row, "branch") == absent)) ? absent : (get($row, "branch") == get($decadal, "branch")));
          },
        ]),
      ),
    ]),
  );
  dynamic $isBright = (dynamic self, List argv) {
    dynamic $grade = arg(argv, 0);
    return (truth(($grade == absent)) ? absent : invoke(<dynamic>["庙", "旺", "地"], "includes", <dynamic>[$grade]));
  };
  dynamic $literaryStarsBright = both(
    $decadal,
    () => callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
      callFn($isBright, <dynamic>[
        callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>["文昌", get($decadal, "branch")]),
      ]),
      callFn($isBright, <dynamic>[
        callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>["文曲", get($decadal, "branch")]),
      ]),
    ]),
  );
  dynamic $knownBrightSeat = (((truth($majorsVerified) && truth(maybeGet($phase, "ready"))) && truth($decadal))
      ? callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
          ...valuesOf(
            invoke(get($decadal, "grades"), "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return callFn($isBright, <dynamic>[get($row, "grade")]);
              },
            ]),
          ),
        ])
      : absent);
  dynamic $cleanSeatMingFourHelpersCandidate = callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
    $fourHelpersGuard,
    $literaryStarsBright,
    $knownBrightSeat,
    $noMingLocalSha,
    $mingIsClear,
    $shangShiOutsideDecade,
  ]);
  dynamic $atDecade = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    return ((truth(($branch == absent)) || truth(($decadal == absent)))
        ? absent
        : ($branch == get($decadal, "branch")));
  };
  dynamic $cleanSeatMingLucunHuaLuCandidate = callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
    both($decadal, () => invoke("寅申巳亥子午", "includes", <dynamic>[get($decadal, "branch")])),
    callFn($atDecade, <dynamic>[get($natalLucun, "branch")]),
    callFn($atDecade, <dynamic>[get($mingNatalLu, "branch")]),
    $knownBrightSeat,
    $noMingLocalSha,
    $mingIsClear,
    $shangShiOutsideDecade,
  ]);
  dynamic $cleanSeatMingLucunHuaLuWitness = ((truth(($cleanSeatMingLucunHuaLuCandidate == true)) && truth($decadal))
      ? <String, dynamic>{
          "branch": get($decadal, "branch"),
          "stem": get($native, "birthStem"),
          "lucun": $natalLucun,
          "recipient": $mingNatalLu,
        }
      : absent);
  dynamic $exitMingFourHelpersCandidate = callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
    $exitInWindow,
    $cleanSeatMingFourHelpersCandidate,
  ]);
  dynamic $overlappingMingFixedShaCandidate = callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
    $localFallen,
    callFn(v43_ziwei_limit_chapter_anyKnown, <dynamic>[
      <dynamic>[maybeGet($decadal, "mingLocalSourceSha"), maybeGet($decadal, "mingFireBellAtSeat")],
    ]),
    (truth(($sourceMinorVerified == true)) ? true : absent),
    callFn(v43_ziwei_limit_chapter_anyKnown, <dynamic>[
      <dynamic>[maybeGet($minorLayer, "nativeShaAtSeat"), maybeGet($minorLayer, "mingFireBellAtSeat")],
    ]),
    callFn(v43_ziwei_limit_chapter_anyKnown, <dynamic>[
      <dynamic>[maybeGet($yearly, "mingLocalSourceSha"), maybeGet($yearly, "mingFireBellAtSeat"), $annualShangShiGuard],
    ]),
    callFn(v43_ziwei_limit_chapter_anyKnown, <dynamic>[
      <dynamic>[
        maybeGet($decadal, "mingFireBellAtSeat"),
        maybeGet($minorLayer, "mingFireBellAtSeat"),
        maybeGet($yearly, "mingFireBellAtSeat"),
      ],
    ]),
  ]);
  dynamic $minorMingBellAtSeat = maybeInvoke(maybeGet($minorLayer, "mingFixedFireBell"), "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "star") == "铃星"), () => (get($row, "relation") == "守"));
    },
  ]);
  dynamic $overlappingMingNamedShaCandidate = callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
    $overlappingMingFixedShaCandidate,
    maybeGet($decadal, "nativeShaAtSeat"),
    maybeGet($yearly, "nativeShaAtSeat"),
    $minorMingBellAtSeat,
  ]);
  dynamic $mingNatalTabooAtDecadal = (truth((maybeGet(maybeGet($decadal, "mingNatalJi"), "branch") == absent))
      ? absent
      : (get(get($decadal, "mingNatalJi"), "relation") == "守"));
  dynamic $overlappingMingNatalTabooWithAnnualShangShiCandidate = callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
    $localFallen,
    $mingNatalTabooAtDecadal,
    maybeGet($minorLayer, "nativeShaAtSeat"),
    $annualShangShiGuard,
  ]);
  dynamic $overlappingMingNatalTabooAndMinorBellCandidate = callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
    $overlappingMingFixedShaCandidate,
    $mingNatalTabooAtDecadal,
    maybeGet($yearly, "nativeShaAtSeat"),
    $minorMingBellAtSeat,
  ]);
  dynamic $annualMingFireBellContext = callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
    $overlappingMingFixedShaCandidate,
    maybeGet($decadal, "nativeShaAtSeat"),
    maybeGet($minorLayer, "nativeShaAtSeat"),
  ]);
  dynamic $annualMingFireAtSeat = maybeInvoke(maybeGet($yearly, "mingFixedFireBell"), "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "star") == "火星"), () => (get($row, "relation") == "守"));
    },
  ]);
  dynamic $annualMingBellAtSeat = maybeInvoke(maybeGet($yearly, "mingFixedFireBell"), "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "star") == "铃星"), () => (get($row, "relation") == "守"));
    },
  ]);
  dynamic $overlappingMingAnnualFireCandidate = callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
    $annualMingFireBellContext,
    $annualMingFireAtSeat,
  ]);
  dynamic $overlappingMingAnnualBellCandidate = callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
    $annualMingFireBellContext,
    $annualMingBellAtSeat,
  ]);
  dynamic $annualMingNatalTabooAtSeat = (truth((maybeGet(maybeGet($yearly, "mingNatalJi"), "relation") == absent))
      ? absent
      : (get(get($yearly, "mingNatalJi"), "relation") == "守"));
  dynamic $overlappingMingAnnualNatalShaGuardCandidate = callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
    $localFallen,
    maybeGet($decadal, "nativeShaAtSeat"),
    maybeGet($minorLayer, "nativeShaAtSeat"),
    callFn(v43_ziwei_limit_chapter_anyKnown, <dynamic>[
      <dynamic>[maybeGet($yearly, "nativeShaAtSeat"), $annualMingNatalTabooAtSeat],
    ]),
  ]);
  dynamic $overlappingMingAnnualBoshiCandidate = callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
    $localFallen,
    maybeGet($decadal, "nativeShaAtSeat"),
    maybeGet($minorLayer, "nativeShaAtSeat"),
    $knownAnnualBoshi,
  ]);
  dynamic $overlappingMingAnnualNatalShaGuardWitness =
      ((((truth(($overlappingMingAnnualNatalShaGuardCandidate == true)) && truth($decadal)) && truth($minorLayer)) &&
          truth($yearly))
      ? <String, dynamic>{
          "annualBranch": get($yearly, "branch"),
          "decadalBranch": get($decadal, "branch"),
          "minorBranch": get($minorLayer, "branch"),
          "annualSha": invoke(get($yearly, "namedNativeSha"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "relation") == "守");
            },
          ]),
          "natalTaboo": (truth(($annualMingNatalTabooAtSeat == true)) ? get($yearly, "mingNatalJi") : absent),
        }
      : absent);
  dynamic $dailyLayersReady = both(
    both(both(both(both(maybeGet($phase, "ready"), () => $decadal), () => $minorLayer), () => $yearly), () => $monthly),
    () => $daily,
  );
  dynamic $lowerTabooContacts = invoke(
    <dynamic>[
      <dynamic>["monthly", $monthly],
      <dynamic>["daily", $daily],
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp10 = valuesOf(arg(argv, 0)).toList();
        dynamic $scope = arg(temp10, 0);
        dynamic $seat = arg(temp10, 1);
        dynamic $taboos = <dynamic>[
          <String, dynamic>{"layer": "生年", "stem": get($native, "birthStem"), ...fields(maybeGet($seat, "natalJi"))},
          <String, dynamic>{"layer": "流年", "stem": $annualStem, ...fields(maybeGet($seat, "annualJiCandidate"))},
        ];
        dynamic $seatedTaboo = callFn(v43_ziwei_limit_chapter_anyKnown, <dynamic>[
          invoke($taboos, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (truth((get($row, "relation") == absent)) ? absent : (get($row, "relation") == "守"));
            },
          ]),
        ]);
        return <String, dynamic>{
          "scope": $scope,
          "branch": maybeGet($seat, "branch"),
          "sha": maybeInvoke(maybeGet($seat, "namedNativeSha"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "relation") == "守");
            },
          ]),
          "taboos": invoke($taboos, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "relation") == "守");
            },
          ]),
          "candidate": callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
            maybeGet($seat, "nativeShaAtSeat"),
            $seatedTaboo,
          ]),
        };
        return absent;
      },
    ],
  );
  dynamic $dailyGuardedTabooCandidate = (truth($dailyLayersReady)
      ? callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
          callFn(v43_ziwei_limit_chapter_anyKnown, <dynamic>[
            <dynamic>[$upperSha, $upperFlankCandidate],
          ]),
          callFn(v43_ziwei_limit_chapter_anyKnown, <dynamic>[
            invoke($lowerTabooContacts, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "candidate");
              },
            ]),
          ]),
        ])
      : absent);
  dynamic $lateZi = callFn(v43_ziwei_limit_chapter_quanshuLateZiStart, <dynamic>[get($frame, "at")]);
  dynamic $lunarDate =
      (((((truth((get($frame, "dayEnd") != absent)) &&
                      truth(relation(get($frame, "at"), "<", get($frame, "dayEnd")))) &&
                  truth(relation(get($frame, "dayEnd"), "<=", plus($lateZi, v43_ziwei_limit_chapter_hour)))) &&
              truth((get($native, "birthMonthBasis") == "regular-month"))) &&
          truth($monthly))
      ? callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[get($frame, "at")])
      : absent);
  dynamic $sourceMonth =
      (((truth($lunarDate) && truth((invoke($lunarDate, "getYear", <dynamic>[]) == get($frame, "lunarYear")))) &&
          truth(relation(invoke($lunarDate, "getMonth", <dynamic>[]), ">", 0)))
      ? invoke($lunarDate, "getMonth", <dynamic>[])
      : absent);
  dynamic $sourceDay = (truth(($sourceMonth == absent)) ? absent : maybeInvoke($lunarDate, "getDay", <dynamic>[]));
  dynamic $sourceMonthBranch = (truth(($sourceMonth == absent))
      ? absent
      : get(
          v43_ziwei_limit_chapter_branches,
          keyOf(
            callFn(v43_ziwei_limit_chapter_modBranch, <dynamic>[
              (plus(
                    invoke(v43_ziwei_limit_chapter_branches, "indexOf", <dynamic>[
                      get(
                        callFn(v45_ziwei_source_year_quanshuDoujunPosition, <dynamic>[
                          get($frame, "lunarYear"),
                          get($native, "birthMonth"),
                          get($native, "birthHour"),
                        ]),
                        "doujunBranch",
                      ),
                    ]),
                    $sourceMonth,
                  ) -
                  1),
            ]),
          ),
        ));
  dynamic $sourceMonthly = (truth(($sourceMonthBranch == maybeGet($monthly, "branch"))) ? $monthly : absent);
  dynamic $jielanDaySeat = (dynamic self, List argv) {
    dynamic $monthSeat = arg(argv, 0);
    dynamic $lunarDay = arg(argv, 1);
    if ((!truth($monthSeat) || truth(($lunarDay == absent)))) {
      return absent;
    }
    dynamic $branch = get(
      v43_ziwei_limit_chapter_branches,
      keyOf(
        callFn(v43_ziwei_limit_chapter_modBranch, <dynamic>[
          (plus(invoke(v43_ziwei_limit_chapter_branches, "indexOf", <dynamic>[get($monthSeat, "branch")]), $lunarDay) -
              1),
        ]),
      ),
    );
    return callFn($forSeat, <dynamic>[
      invoke(get($natal, "palaces"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "earthlyBranch") == $branch);
        },
      ]),
    ]);
    return absent;
  };
  dynamic $jielanDaily = callFn($jielanDaySeat, <dynamic>[$sourceMonthly, $sourceDay]);
  dynamic $jielanDayCandidate = (dynamic self, List argv) {
    dynamic $monthSeat = arg(argv, 0);
    dynamic $daySeat = arg(argv, 1);
    return (((truth($daySeat) && truth(maybeGet($phase, "ready"))) && truth($monthSeat))
        ? callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
            (truth(($sourceMinorVerified == true)) ? true : absent),
            callFn(v43_ziwei_limit_chapter_anyKnown, <dynamic>[
              <dynamic>[$upperSha, $upperFlankCandidate],
            ]),
            get($monthSeat, "nativeShaAtSeat"),
            get($daySeat, "nativeShaAtSeat"),
          ])
        : absent);
  };
  dynamic $civilDayCandidate = callFn($jielanDayCandidate, <dynamic>[$sourceMonthly, $jielanDaily]);
  dynamic $nextDate = ((truth($lunarDate) && truth(relation(get($frame, "at"), ">=", $lateZi)))
      ? callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[plus($lateZi, v43_ziwei_limit_chapter_hour)])
      : absent);
  dynamic $nextMonthNumber = maybeInvoke($nextDate, "getMonth", <dynamic>[]);
  dynamic $regularMonthRollover = both(
    both(($sourceMonth != absent), () => ($nextMonthNumber == plus($sourceMonth, 1))),
    () => (maybeInvoke($nextDate, "getDay", <dynamic>[]) == 1),
  );
  dynamic $nextMonthly =
      ((truth($sourceMonthly) && truth((maybeInvoke($nextDate, "getYear", <dynamic>[]) == get($frame, "lunarYear"))))
      ? (truth(($nextMonthNumber == $sourceMonth))
            ? $sourceMonthly
            : (truth($regularMonthRollover)
                  ? callFn($forSeat, <dynamic>[
                      invoke(get($natal, "palaces"), "find", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return (get($row, "earthlyBranch") ==
                              get(
                                v43_ziwei_limit_chapter_branches,
                                keyOf(
                                  callFn(v43_ziwei_limit_chapter_modBranch, <dynamic>[
                                    plus(
                                      invoke(v43_ziwei_limit_chapter_branches, "indexOf", <dynamic>[
                                        get($sourceMonthly, "branch"),
                                      ]),
                                      1,
                                    ),
                                  ]),
                                ),
                              ));
                        },
                      ]),
                    ])
                  : absent))
      : absent);
  dynamic $nextDay = callFn($jielanDaySeat, <dynamic>[$nextMonthly, maybeInvoke($nextDate, "getDay", <dynamic>[])]);
  dynamic $beforeLateZi = both((get($frame, "dayEnd") != absent), () => relation(get($frame, "dayEnd"), "<=", $lateZi));
  dynamic $agreedDayCandidate = (dynamic self, List argv) {
    dynamic $civil = arg(argv, 0);
    dynamic $next = arg(argv, 1);
    return ((truth($beforeLateZi) || truth(($civil == $next))) ? $civil : absent);
  };
  dynamic $jielanDailyShaCandidate = callFn($agreedDayCandidate, <dynamic>[
    $civilDayCandidate,
    callFn($jielanDayCandidate, <dynamic>[$nextMonthly, $nextDay]),
  ]);
  dynamic $lateZiDay = both(
    both($nextDay, () => $nextDate),
    () => <String, dynamic>{
      "lunarDay": invoke($nextDate, "getDay", <dynamic>[]),
      "dayBranch": get($nextDay, "branch"),
      "daySha": invoke(get($nextDay, "namedNativeSha"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "relation") == "守");
        },
      ]),
      ...fields(
        both(
          both($regularMonthRollover, () => $nextMonthly),
          () => <String, dynamic>{
            "lunarMonth": $nextMonthNumber,
            "monthBranch": get($nextMonthly, "branch"),
            "monthSha": invoke(get($nextMonthly, "namedNativeSha"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "relation") == "守");
              },
            ]),
          },
        ),
      ),
    },
  );
  dynamic $jielanFireBell = (truth(get($firebell, "ready")) ? get($firebell, "jielanFireBell") : absent);
  dynamic $jielanFireBellAt = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    return (truth(($branch == absent))
        ? absent
        : maybeInvoke($jielanFireBell, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "branch") == $branch);
            },
          ]));
  };
  dynamic $monthFireBell = callFn($jielanFireBellAt, <dynamic>[maybeGet($monthly, "branch")]);
  dynamic $dayFireBell = callFn($jielanFireBellAt, <dynamic>[maybeGet($jielanDaily, "branch")]);
  dynamic $jielanFireBellCandidate = (dynamic self, List argv) {
    dynamic $monthSeat = arg(argv, 0);
    dynamic $daySeat = arg(argv, 1);
    dynamic $monthGuards = arg(argv, 2);
    dynamic $dayGuards = arg(argv, 3);
    if (((!truth($daySeat) || !truth(maybeGet($phase, "ready"))) || !truth($monthSeat))) {
      return absent;
    }
    dynamic $monthFireBellGuards = both($monthGuards, () => relation(get($monthGuards, "length"), ">", 0));
    dynamic $dayFireBellGuards = both($dayGuards, () => relation(get($dayGuards, "length"), ">", 0));
    return callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
      (truth(($sourceMinorVerified == true)) ? true : absent),
      callFn(v43_ziwei_limit_chapter_anyKnown, <dynamic>[
        <dynamic>[$upperSha, $upperFlankCandidate],
      ]),
      callFn(v43_ziwei_limit_chapter_anyKnown, <dynamic>[
        <dynamic>[get($monthSeat, "nativeShaAtSeat"), $monthFireBellGuards],
      ]),
      callFn(v43_ziwei_limit_chapter_anyKnown, <dynamic>[
        <dynamic>[get($daySeat, "nativeShaAtSeat"), $dayFireBellGuards],
      ]),
      callFn(v43_ziwei_limit_chapter_anyKnown, <dynamic>[
        <dynamic>[$monthFireBellGuards, $dayFireBellGuards],
      ]),
    ]);
    return absent;
  };
  dynamic $civilDayFireBellCandidate = callFn($jielanFireBellCandidate, <dynamic>[
    $sourceMonthly,
    $jielanDaily,
    $monthFireBell,
    $dayFireBell,
  ]);
  dynamic $nextMonthFireBell = callFn($jielanFireBellAt, <dynamic>[maybeGet($nextMonthly, "branch")]);
  dynamic $nextDayFireBell = callFn($jielanFireBellAt, <dynamic>[maybeGet($nextDay, "branch")]);
  dynamic $jielanDailyFireBellCandidate = callFn($agreedDayCandidate, <dynamic>[
    $civilDayFireBellCandidate,
    callFn($jielanFireBellCandidate, <dynamic>[$nextMonthly, $nextDay, $nextMonthFireBell, $nextDayFireBell]),
  ]);
  dynamic $hourSeat = (dynamic self, List argv) {
    dynamic $dayBranch = arg(argv, 0);
    dynamic $timeIndex = arg(argv, 1);
    dynamic $branch = get(
      v43_ziwei_limit_chapter_branches,
      keyOf(
        callFn(v43_ziwei_limit_chapter_modBranch, <dynamic>[
          plus(invoke(v43_ziwei_limit_chapter_branches, "indexOf", <dynamic>[$dayBranch]), $timeIndex),
        ]),
      ),
    );
    dynamic $guards = invoke(
      <dynamic>[...valuesOf($natalSha), ...valuesOf(fallback($jielanFireBell, () => <dynamic>[]))],
      "filter",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "branch") == $branch);
        },
      ],
    );
    return <String, dynamic>{"dayBranch": $dayBranch, "branch": $branch, "guards": $guards};
    return absent;
  };
  dynamic $dayEnd = get($frame, "dayEnd");
  dynamic $jielanHourlyWitnesses =
      ((((truth(($dayEnd != absent)) && truth($jielanDaily)) && truth($sourceMonthly)) &&
          (truth(($jielanDailyShaCandidate == true)) || truth(($jielanDailyFireBellCandidate == true))))
      ? invoke(
          invoke(arrayFn, "from", <dynamic>[
            <String, dynamic>{"length": 13},
            (dynamic self, List argv) {
              dynamic $_ = arg(argv, 0);
              dynamic $index = arg(argv, 1);
              dynamic $shichenStart = plus(
                ($lateZi - v43_ziwei_limit_chapter_day),
                (($index * 2) * v43_ziwei_limit_chapter_hour),
              );
              dynamic $start = invoke(mathClass, "max", <dynamic>[get($frame, "at"), $shichenStart]);
              dynamic $end = invoke(mathClass, "min", <dynamic>[
                $dayEnd,
                plus($shichenStart, (2 * v43_ziwei_limit_chapter_hour)),
              ]);
              if (truth(relation($start, ">=", $end))) {
                return absent;
              }
              dynamic $timeIndex = remainder($index, 12);
              dynamic $civil = <String, dynamic>{
                "lunarMonth": $sourceMonth,
                "lunarDay": $sourceDay,
                "monthBranch": get($sourceMonthly, "branch"),
                ...fields(callFn($hourSeat, <dynamic>[get($jielanDaily, "branch"), $timeIndex])),
              };
              dynamic $ziStart =
                  ((((truth(relation($start, ">=", $lateZi)) && truth($nextDay)) && truth($nextMonthly)) &&
                      truth($nextDate))
                  ? <String, dynamic>{
                      "lunarMonth": $nextMonthNumber,
                      "lunarDay": invoke($nextDate, "getDay", <dynamic>[]),
                      "monthBranch": get($nextMonthly, "branch"),
                      ...fields(callFn($hourSeat, <dynamic>[get($nextDay, "branch"), $timeIndex])),
                    }
                  : absent);
              if ((!truth(get(get($civil, "guards"), "length")) ||
                  (truth(relation($start, ">=", $lateZi)) &&
                      !truth(maybeGet(maybeGet($ziStart, "guards"), "length"))))) {
                return absent;
              }
              return <String, dynamic>{
                "start": $start,
                "end": $end,
                "hourBranch": get(v43_ziwei_limit_chapter_branches, keyOf($timeIndex)),
                "civil": $civil,
                "ziStart": $ziStart,
              };
              return absent;
            },
          ]),
          "filter",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return ($row != absent);
            },
          ],
        )
      : <dynamic>[]);
  dynamic $openingAt = (truth((get($frame, "dayEnd") == absent))
      ? absent
      : callFn(v30_ziwei_quanshu_quanshuLunarMidnight, <dynamic>[get($frame, "lunarYear"), 1]));
  dynamic $isOpeningDay = (truth(($openingAt == absent))
      ? absent
      : both(
          relation(get($frame, "at"), ">=", $openingAt),
          () => relation(get($frame, "at"), "<", plus($openingAt, (24 * 3600000))),
        ));
  dynamic $openingDoujun =
      ((truth(($isOpeningDay == true)) && truth((get($native, "birthMonthBasis") == "regular-month")))
      ? get(
          callFn(v45_ziwei_source_year_quanshuDoujunPosition, <dynamic>[
            get($frame, "lunarYear"),
            get($native, "birthMonth"),
            get($native, "birthHour"),
          ]),
          "doujunBranch",
        )
      : absent);
  dynamic $commonOpeningDay = both(
    both(
      both(both(($isOpeningDay == true), () => ($openingAt != absent)), () => (get($frame, "dayEnd") != absent)),
      () => relation(get($frame, "dayEnd"), ">", get($frame, "at")),
    ),
    () => relation(get($frame, "dayEnd"), "<=", plus($openingAt, (23 * 3600000))),
  );
  dynamic $openingDayVerified =
      ((((truth($commonOpeningDay) && truth($openingDoujun)) && truth($monthly)) && truth($daily))
      ? both((get($monthly, "branch") == $openingDoujun), () => (get($daily, "branch") == $openingDoujun))
      : absent);
  dynamic $mingOpeningShaCandidate = (truth($dailyLayersReady)
      ? callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
          $isOpeningDay,
          $openingDayVerified,
          (truth(($sourceMinorVerified == true)) ? true : absent),
          get($monthly, "mingFireBellAtSeat"),
          callFn(v43_ziwei_limit_chapter_anyKnown, <dynamic>[
            <dynamic>[
              $upperSha,
              $upperFlankCandidate,
              get($decadal, "mingFireBellAtSeat"),
              get($minorLayer, "mingFireBellAtSeat"),
              get($yearly, "mingFireBellAtSeat"),
            ],
          ]),
        ])
      : absent);
  dynamic $openingMonthAtMinor = ((truth($monthly) && truth($minorLayer))
      ? (get($monthly, "branch") == get($minorLayer, "branch"))
      : absent);
  dynamic $mingOpeningMinorBellCandidate = callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
    $mingOpeningShaCandidate,
    $minorMingBellAtSeat,
    $openingMonthAtMinor,
  ]);
  dynamic $minorMingFireAtSeat = maybeInvoke(maybeGet($minorLayer, "mingFixedFireBell"), "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "star") == "火星"), () => (get($row, "relation") == "守"));
    },
  ]);
  dynamic $mingOpeningMinorFireCandidate = callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
    $mingOpeningShaCandidate,
    $minorMingFireAtSeat,
    $openingMonthAtMinor,
  ]);
  dynamic $mingOpeningMinorNatalShaCandidate = (truth($dailyLayersReady)
      ? callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
          $isOpeningDay,
          $openingDayVerified,
          $openingMonthAtMinor,
          get($minorLayer, "nativeShaAtSeat"),
        ])
      : absent);
  dynamic $mingOpeningMinorNatalShaWitness =
      ((truth(($mingOpeningMinorNatalShaCandidate == true)) && truth($minorLayer))
      ? <String, dynamic>{
          "branch": get($minorLayer, "branch"),
          "guards": invoke(get($minorLayer, "namedNativeSha"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "relation") == "守");
            },
          ]),
        }
      : absent);
  return <String, dynamic>{
    "ready": true,
    "profile": get(v43_ziwei_limit_chapter_quanshuLimitChapterPolicy, "profile"),
    "lunarYear": get($frame, "lunarYear"),
    "annualStem": $annualStem,
    "ziweiBirthAnchorVerified": $ziweiBirthAnchorVerified,
    "unverifiedMajorStars": $unverifiedMajorStars,
    "starPlacementProof": get(v43_ziwei_limit_chapter_quanshuLimitChapterPolicy, "starPlacementProof"),
    "limitPlacementProof": v32_ziwei_growth_stages_quanshuLimitPlacementProof,
    "natalBladePlacementProof": get(v43_ziwei_limit_chapter_quanshuLimitChapterPolicy, "natalBladePlacementProof"),
    "shangShiPlacementProof": get(v43_ziwei_limit_chapter_quanshuLimitChapterPolicy, "shangShiPlacementProof"),
    "unverifiedAuxiliaryStars": $unverifiedAuxiliaryStars,
    "sourceDecadal": $sourceDecadal,
    "sourceSkyReady": ($skyBranch != absent),
    "sourceRobberyReady": ($robberyBranch != absent),
    "decadal": $decadal,
    "yearly": $yearly,
    "minor": $minorLayer,
    "monthly": $monthly,
    "daily": $daily,
    "cleanSeatCandidate": $cleanSeatCandidate,
    "quanshuFixedFireBellProfile": (truth($fixedFireBell)
        ? v31_ziwei_firebell_positions_quanshuFixedFireBellProfile
        : absent),
    "sourceMinor": both(
      $sourceMinor,
      () => <String, dynamic>{...fields($sourceMinor), "verified": $sourceMinorVerified},
    ),
    "cleanSeatMingFixedCandidate": $cleanSeatMingFixedCandidate,
    "cleanSeatMingFourHelpersCandidate": $cleanSeatMingFourHelpersCandidate,
    "cleanSeatMingNamedRosterCandidate": $cleanSeatMingNamedRosterCandidate,
    "cleanSeatMingLucunHuaLuCandidate": $cleanSeatMingLucunHuaLuCandidate,
    "cleanSeatMingLucunHuaLuWitness": $cleanSeatMingLucunHuaLuWitness,
    "cleanSeatMingFourHelpersWitness": ((truth(($cleanSeatMingFourHelpersCandidate == true)) && truth($decadal))
        ? <String, dynamic>{
            "branch": get($decadal, "branch"),
            "helpers": $natalAuxiliary,
            "grades": get($decadal, "grades"),
          }
        : absent),
    "overlappingMingFixedShaCandidate": $overlappingMingFixedShaCandidate,
    "overlappingMingNamedShaCandidate": $overlappingMingNamedShaCandidate,
    "overlappingMingAnnualFireCandidate": $overlappingMingAnnualFireCandidate,
    "overlappingMingAnnualBellCandidate": $overlappingMingAnnualBellCandidate,
    "overlappingMingAnnualBladeAtDecadalCandidate": $overlappingMingAnnualBladeAtDecadalCandidate,
    "overlappingMingNatalTabooAndMinorBellCandidate": $overlappingMingNatalTabooAndMinorBellCandidate,
    "overlappingMingNatalTabooWithAnnualShangShiCandidate": $overlappingMingNatalTabooWithAnnualShangShiCandidate,
    "overlappingMingAnnualNatalShaGuardCandidate": $overlappingMingAnnualNatalShaGuardCandidate,
    "overlappingMingAnnualNatalShaGuardWitness": $overlappingMingAnnualNatalShaGuardWitness,
    "dailyShaCandidate": (truth($dailyLayersReady)
        ? callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
            $upperSha,
            get($monthly, "nativeShaAtSeat"),
            get($daily, "nativeShaAtSeat"),
          ])
        : absent),
    "dailyFlankedShaCandidate": (truth($dailyLayersReady)
        ? callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
            $upperFlankCandidate,
            get($monthly, "nativeShaAtSeat"),
            get($daily, "nativeShaAtSeat"),
          ])
        : absent),
    "dailyGuardedTabooCandidate": $dailyGuardedTabooCandidate,
    "jielanDayProfile": get(v43_ziwei_limit_chapter_quanshuLimitChapterPolicy, "jielanDay"),
    "jielanDailyShaCandidate": $jielanDailyShaCandidate,
    "jielanDailyShaWitness": (((truth(($jielanDailyShaCandidate == true)) && truth($monthly)) && truth($jielanDaily))
        ? <String, dynamic>{
            "lunarMonth": $sourceMonth,
            "lunarDay": $sourceDay,
            "monthBranch": get($monthly, "branch"),
            "dayBranch": get($jielanDaily, "branch"),
            "productDayBranch": maybeGet($daily, "branch"),
            "monthSha": invoke(get($monthly, "namedNativeSha"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "relation") == "守");
              },
            ]),
            "daySha": invoke(get($jielanDaily, "namedNativeSha"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "relation") == "守");
              },
            ]),
            ...fields(both($lateZiDay, () => <String, dynamic>{"lateZiAlternative": $lateZiDay})),
          }
        : absent),
    "jielanFireBellProfile": (truth(get($firebell, "ready")) ? get($firebell, "jielanFireBellProfile") : absent),
    "jielanDailyFireBellCandidate": $jielanDailyFireBellCandidate,
    "jielanHourVerified": false,
    "jielanHourlyWitnesses": $jielanHourlyWitnesses,
    "jielanDailyFireBellWitness":
        (((truth(($jielanDailyFireBellCandidate == true)) && truth($monthly)) && truth($jielanDaily))
        ? <String, dynamic>{
            "lunarMonth": $sourceMonth,
            "lunarDay": $sourceDay,
            "monthBranch": get($monthly, "branch"),
            "dayBranch": get($jielanDaily, "branch"),
            "productDayBranch": maybeGet($daily, "branch"),
            "monthFireBell": $monthFireBell,
            "dayFireBell": $dayFireBell,
            "monthSha": invoke(get($monthly, "namedNativeSha"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "relation") == "守");
              },
            ]),
            "daySha": invoke(get($jielanDaily, "namedNativeSha"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "relation") == "守");
              },
            ]),
            ...fields(
              both(
                $lateZiDay,
                () => <String, dynamic>{
                  "lateZiAlternative": <String, dynamic>{
                    ...fields($lateZiDay),
                    "dayFireBell": $nextDayFireBell,
                    ...fields(
                      both($regularMonthRollover, () => <String, dynamic>{"monthFireBell": $nextMonthFireBell}),
                    ),
                  },
                },
              ),
            ),
          }
        : absent),
    "mingOpeningShaCandidate": $mingOpeningShaCandidate,
    "mingOpeningMinorBellCandidate": $mingOpeningMinorBellCandidate,
    "mingOpeningMinorFireCandidate": $mingOpeningMinorFireCandidate,
    "mingOpeningMinorNatalShaCandidate": $mingOpeningMinorNatalShaCandidate,
    "mingOpeningMinorNatalShaWitness": $mingOpeningMinorNatalShaWitness,
    "mingOpeningSha": ((truth(($mingOpeningShaCandidate == true)) && truth(maybeGet($monthly, "mingFixedFireBell")))
        ? <String, dynamic>{
            "branch": get($monthly, "branch"),
            "guards": invoke(get($monthly, "mingFixedFireBell"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "relation") == "守");
              },
            ]),
          }
        : absent),
    "guardedTabooWitnesses": (truth(($dailyGuardedTabooCandidate == true))
        ? invoke($lowerTabooContacts, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "candidate") == true);
            },
          ])
        : <dynamic>[]),
    "upperFlankCandidate": $upperFlankCandidate,
    "flankWitnesses": invoke($flanks, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "candidate") == true);
      },
    ]),
    "overlappingShaCandidate": callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
      $overlappingLimits,
      (truth($decadal) ? relation(get(get($decadal, "annualSha"), "length"), ">", 0) : absent),
    ]),
    "overlappingAnnualSeatShaCandidate": callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
      $overlappingLimits,
      maybeGet($yearly, "nativeShaAtSeat"),
    ]),
    "overlappingAnnualShangShiCandidate": callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
      $overlappingLimits,
      $annualShangShiGuard,
    ]),
    "overlappingAnnualFlyingShaCandidate": callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
      $overlappingLimits,
      $annualFlyingShaAtDecadal,
    ]),
    "overlappingMingFlyingShaCandidate": $overlappingMingFlyingShaCandidate,
    "overlappingMingFlyingShaWitness": $overlappingMingFlyingShaWitness,
    "overlappingAnnualBoshiCandidate": callFn(v43_ziwei_limit_chapter_allKnown, <dynamic>[
      $overlappingLimits,
      $knownAnnualBoshi,
    ]),
    "overlappingMingAnnualBoshiCandidate": $overlappingMingAnnualBoshiCandidate,
    "annualBoshiGuards": $annualBoshiGuards,
    "annualShangShiGuards": $annualShangShiGuards,
    "annualFlyingShaBranches": $annualFlyingShaBranches,
    "stageStart": (truth(maybeGet($phase, "ready")) ? get($phase, "stageStart") : absent),
    "stageEnd": (truth(maybeGet($phase, "ready")) ? get($phase, "stageEnd") : absent),
    "exitInWindow": $exitInWindow,
    "decadalMultipleSupportAtSeat": $decadalMultipleSupportAtSeat,
    "exitNamedGuards": $exitNamedGuards,
    "exitFallenWithoutNamedGuardCandidate": $exitFallenWithoutNamedGuardCandidate,
    "exitFallenWithoutNamedGuardWitness": $exitFallenWithoutNamedGuardWitness,
    "exitMingFewNamedSupportsCandidate": $exitMingFewNamedSupportsCandidate,
    "exitMingFourHelpersCandidate": $exitMingFourHelpersCandidate,
    "lifeBranch": get($native, "lifeBranch"),
    "lifeReliefStars": maybeInvoke(
      maybeInvoke(maybeGet(callFn($palace, <dynamic>[get($native, "lifeIndex")]), "majorStars"), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "name");
        },
      ]),
      "filter",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $star = arg(argv, 0);
          return both(
            invoke(v43_ziwei_limit_chapter_chapterRelief, "includes", <dynamic>[$star]),
            () => (invoke($majorPlacements, "get", <dynamic>[$star]) == get($native, "lifeBranch")),
          );
        },
      ],
    ),
  };
  return absent;
}
