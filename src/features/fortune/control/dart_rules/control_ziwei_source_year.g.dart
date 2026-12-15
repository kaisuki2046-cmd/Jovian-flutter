// GENERATED from src/features/fortune/control/ziwei-source-year.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v45_ziwei_source_year_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v45_ziwei_source_year_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v45_ziwei_source_year_mod = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return remainder(plus(remainder($value, 12), 12), 12);
};
dynamic v45_ziwei_source_year_all = (dynamic self, List argv) {
  dynamic $palace = arg(argv, 0);
  return <dynamic>[
    ...valuesOf(get($palace, "majorStars")),
    ...valuesOf(get($palace, "minorStars")),
    ...valuesOf(get($palace, "adjectiveStars")),
  ];
};
dynamic v45_ziwei_source_year_majorNames = <dynamic>[
  "紫微",
  "天机",
  "太阳",
  "武曲",
  "天同",
  "廉贞",
  "天府",
  "太阴",
  "贪狼",
  "巨门",
  "天相",
  "天梁",
  "七杀",
  "破军",
];
dynamic v45_ziwei_source_year_quanshuYearPolicy = <String, dynamic>{
  "doujun": "quanshu-doujun-birth-month-hour-v1",
  "kuXu": "quanshu-kuxu-birth-year-v1",
  "kuXuPlacement": "quanshu-kuxu-birth-year-adjective-layer-v1",
  "shangShi": "quanshu-shangshi-native-palaces-v1",
  "calendar": "native-lunar-new-year-and-civil-midnight",
  "relationships": "same-opposite-trine-adjacent-separate-no-interpretation-score",
};
dynamic v45_ziwei_source_year_relation = (dynamic self, List argv) {
  dynamic $focus = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  dynamic $distance = callFn(v45_ziwei_source_year_mod, <dynamic>[
    (invoke(v45_ziwei_source_year_branches, "indexOf", <dynamic>[$target]) -
        invoke(v45_ziwei_source_year_branches, "indexOf", <dynamic>[$focus])),
  ]);
  return (truth(($distance == 0))
      ? "守"
      : (truth(($distance == 6))
            ? "冲"
            : (truth(invoke(<dynamic>[4, 8], "includes", <dynamic>[$distance]))
                  ? "三合"
                  : (truth(invoke(<dynamic>[1, 11], "includes", <dynamic>[$distance])) ? "邻宫" : "其他"))));
  return absent;
};
dynamic v45_ziwei_source_year_quanshuKuXuPositions(dynamic self, List argv) {
  dynamic $birthYearBranch = arg(argv, 0);
  if ((truth((get($birthYearBranch, "length") != 1)) ||
      !truth(invoke(v45_ziwei_source_year_branches, "includes", <dynamic>[$birthYearBranch])))) {
    throw construct(errorFn, <dynamic>["Invalid source birth-year branch"]);
  }
  dynamic $year = invoke(v45_ziwei_source_year_branches, "indexOf", <dynamic>[$birthYearBranch]);
  return <dynamic>[
    <String, dynamic>{
      "star": "天哭",
      "branch": get(v45_ziwei_source_year_branches, keyOf(callFn(v45_ziwei_source_year_mod, <dynamic>[(6 - $year)]))),
    },
    <String, dynamic>{
      "star": "天虚",
      "branch": get(
        v45_ziwei_source_year_branches,
        keyOf(callFn(v45_ziwei_source_year_mod, <dynamic>[plus(6, $year)])),
      ),
    },
  ];
  return absent;
}

dynamic v45_ziwei_source_year_quanshuVerifiedKuXu(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $birthYearBranch = arg(argv, 1);
  return invoke(callFn(v45_ziwei_source_year_quanshuKuXuPositions, <dynamic>[$birthYearBranch]), "map", <dynamic>[
    (dynamic self, List argv) {
      final temp1 = arg(argv, 0);
      dynamic $star = get(temp1, "star");
      dynamic $branch = get(temp1, "branch");
      dynamic $archived = invoke(get($natal, "palaces"), "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $palace = arg(argv, 0);
          return invoke(
            invoke(callFn(v45_ziwei_source_year_all, <dynamic>[$palace]), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $item = arg(argv, 0);
                return (get($item, "name") == $star);
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                return $palace;
              },
            ],
          );
        },
      ]);
      dynamic $verified = both(
        both((get($archived, "length") == 1), () => (get(get($archived, keyOf(0)), "earthlyBranch") == $branch)),
        () => invoke(get(get($archived, keyOf(0)), "adjectiveStars"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $item = arg(argv, 0);
            return (get($item, "name") == $star);
          },
        ]),
      );
      return <String, dynamic>{"star": $star, "branch": $branch, "verified": $verified};
      return absent;
    },
  ]);
  return absent;
}

dynamic v45_ziwei_source_year_quanshuDoujunPosition(dynamic self, List argv) {
  dynamic $lunarYear = arg(argv, 0);
  dynamic $birthMonth = arg(argv, 1);
  dynamic $birthHour = arg(argv, 2);
  if ((((((((!truth(invoke(numberFn, "isInteger", <dynamic>[$lunarYear])) || truth(relation($lunarYear, "<", 1))) ||
                          truth(relation($lunarYear, ">", 9998))) ||
                      !truth(invoke(numberFn, "isInteger", <dynamic>[$birthMonth]))) ||
                  truth(relation($birthMonth, "<", 1))) ||
              truth(relation($birthMonth, ">", 12))) ||
          truth((get($birthHour, "length") != 1))) ||
      !truth(invoke(v45_ziwei_source_year_branches, "includes", <dynamic>[$birthHour])))) {
    throw construct(errorFn, <dynamic>["Invalid source Doujun basis"]);
  }
  dynamic $annual = callFn(v45_ziwei_source_year_mod, <dynamic>[($lunarYear - 4)]);
  dynamic $month = callFn(v45_ziwei_source_year_mod, <dynamic>[($annual - ($birthMonth - 1))]);
  return <String, dynamic>{
    "annualBranch": get(v45_ziwei_source_year_branches, keyOf($annual)),
    "birthMonthStop": get(v45_ziwei_source_year_branches, keyOf($month)),
    "doujunBranch": get(
      v45_ziwei_source_year_branches,
      keyOf(
        callFn(v45_ziwei_source_year_mod, <dynamic>[
          plus($month, invoke(v45_ziwei_source_year_branches, "indexOf", <dynamic>[$birthHour])),
        ]),
      ),
    ),
  };
  return absent;
}

dynamic v45_ziwei_source_year_common(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $palaceIndex = arg(argv, 1);
  dynamic $annualIndex = arg(argv, 2);
  dynamic $lunarYear = arg(argv, 3);
  dynamic $scope = arg(argv, 4);
  dynamic $decadalIndex = arg(argv, 5);
  dynamic $minorIndex = arg(argv, 6);
  dynamic $basis = callFn(v30_ziwei_quanshu_readQuanshuNatal, <dynamic>[$natal]);
  dynamic $palace = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "index") == $palaceIndex);
    },
  ]);
  dynamic $annual = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "index") == $annualIndex);
    },
  ]);
  dynamic $decadal = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "index") == $decadalIndex);
    },
  ]);
  dynamic $minor = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "index") == $minorIndex);
    },
  ]);
  if (((((((truth((get($basis, "status") != "ready")) || !truth($palace)) || !truth($annual)) ||
                  !truth(invoke(numberFn, "isInteger", <dynamic>[$lunarYear]))) ||
              truth(relation($lunarYear, "<", 1))) ||
          truth(relation($lunarYear, ">", 9998))) ||
      !truth(invoke(<dynamic>["decadal", "minor", "yearly"], "includes", <dynamic>[$scope])))) {
    return <String, dynamic>{"ready": false, "reason": "unavailable_source_year_basis"};
  }
  dynamic $birthYearBranch = get(
    v45_ziwei_source_year_branches,
    keyOf(callFn(v45_ziwei_source_year_mod, <dynamic>[(get($basis, "birthYear") - 4)])),
  );
  dynamic $annualBranch = get(
    v45_ziwei_source_year_branches,
    keyOf(callFn(v45_ziwei_source_year_mod, <dynamic>[($lunarYear - 4)])),
  );
  if (((((((truth((get(get(get(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1)) != $birthYearBranch)) ||
                          truth((get($annual, "earthlyBranch") != $annualBranch))) ||
                      (truth(($decadalIndex != absent)) && !truth($decadal))) ||
                  (truth(($minorIndex != absent)) && !truth($minor))) ||
              (truth(($scope == "decadal")) && truth((maybeGet($decadal, "index") != $palaceIndex)))) ||
          (truth(($scope == "minor")) && truth((maybeGet($minor, "index") != $palaceIndex)))) ||
      (truth(($scope == "yearly")) && truth(($palaceIndex != $annualIndex))))) {
    return <String, dynamic>{"ready": false, "reason": "inconsistent_source_year_geometry"};
  }
  return <String, dynamic>{
    "ready": true,
    "basis": $basis,
    "palace": $palace,
    "birthYearBranch": $birthYearBranch,
    "lunarYear": $lunarYear,
    "annualBranch": $annualBranch,
    "annualStem": get(v45_ziwei_source_year_stems, keyOf(remainder(plus(remainder(($lunarYear - 4), 10), 10), 10))),
    "scope": $scope,
    "branch": get($palace, "earthlyBranch"),
    "natalName": get($palace, "name"),
    "decadalBranch": maybeGet($decadal, "earthlyBranch"),
    "minorBranch": maybeGet($minor, "earthlyBranch"),
    "allThreeSamePalace": ((truth($decadal) && truth($minor))
        ? both((get($decadal, "index") == get($minor, "index")), () => (get($minor, "index") == $annualIndex))
        : absent),
  };
  return absent;
}

dynamic v45_ziwei_source_year_metadata = (dynamic self, List argv) {
  dynamic $p = arg(argv, 0);
  return <String, dynamic>{
    "ready": true,
    "lunarYear": get($p, "lunarYear"),
    "scope": get($p, "scope"),
    "branch": get($p, "branch"),
    "natalName": get($p, "natalName"),
    "annualStem": get($p, "annualStem"),
    "annualBranch": get($p, "annualBranch"),
    "decadalBranch": get($p, "decadalBranch"),
    "minorBranch": get($p, "minorBranch"),
    "allThreeSamePalace": get($p, "allThreeSamePalace"),
    "calendarPolicy": get(v45_ziwei_source_year_quanshuYearPolicy, "calendar"),
  };
};
dynamic v45_ziwei_source_year_quanshuKuXuCondition(dynamic self, List argv) {
  dynamic $args = argv.skip(0).toList();
  dynamic $p = callFn(v45_ziwei_source_year_common, <dynamic>[...valuesOf($args)]);
  if (!truth(get($p, "ready"))) {
    return $p;
  }
  final temp2 = valuesOf($args).toList();
  dynamic $natal = arg(temp2, 0);
  dynamic $positions = callFn(v45_ziwei_source_year_quanshuVerifiedKuXu, <dynamic>[$natal, get($p, "birthYearBranch")]);
  dynamic $unverified = invoke($positions, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (!truth(get($row, "verified")));
    },
  ]);
  if (truth($unverified)) {
    return <String, dynamic>{"ready": false, "reason": "inconsistent_source_kuxu", "star": get($unverified, "star")};
  }
  dynamic $annualLu = get(callFn(v30_ziwei_quanshu_quanshuLuYangTuo, <dynamic>[get($p, "annualStem")]), "lucunBranch");
  dynamic $mourningBranch = get(
    v45_ziwei_source_year_branches,
    keyOf(
      callFn(v45_ziwei_source_year_mod, <dynamic>[
        plus(invoke(v45_ziwei_source_year_branches, "indexOf", <dynamic>[get($p, "annualBranch")]), 2),
      ]),
    ),
  );
  dynamic $related = invoke($positions, "map", <dynamic>[
    (dynamic self, List argv) {
      final temp3 = arg(argv, 0);
      dynamic $star = get(temp3, "star");
      dynamic $branch = get(temp3, "branch");
      return <String, dynamic>{
        "star": $star,
        "branch": $branch,
        "relation": callFn(v45_ziwei_source_year_relation, <dynamic>[get($p, "branch"), $branch]),
      };
    },
  ]);
  return <String, dynamic>{
    ...fields(callFn(v45_ziwei_source_year_metadata, <dynamic>[$p])),
    "profile": get(v45_ziwei_source_year_quanshuYearPolicy, "kuXu"),
    "kuXuPlacementProof": get(v45_ziwei_source_year_quanshuYearPolicy, "kuXuPlacement"),
    "birthYearBranch": get($p, "birthYearBranch"),
    "positions": $related,
    "localSourceStars": invoke(
      invoke($related, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "relation") == "守");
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
    "cryInArea": invoke($related, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          (get($row, "star") == "天哭"),
          () => invoke(<dynamic>["守", "冲", "三合"], "includes", <dynamic>[get($row, "relation")]),
        );
      },
    ]),
    "exceptionSeat": invoke("丑卯申", "includes", <dynamic>[get($p, "branch")]),
    "natalLuBranch": get(get($p, "basis"), "lucunBranch"),
    "natalLuRelation": callFn(v45_ziwei_source_year_relation, <dynamic>[
      get($p, "branch"),
      get(get($p, "basis"), "lucunBranch"),
    ]),
    "annualLuBranch": $annualLu,
    "annualLuRelation": callFn(v45_ziwei_source_year_relation, <dynamic>[get($p, "branch"), $annualLu]),
    "mourningBranch": $mourningBranch,
    "mourningRelation": callFn(v45_ziwei_source_year_relation, <dynamic>[get($p, "branch"), $mourningBranch]),
    "luInterpretation": "source-layer-unresolved",
    "encounterInterpretation": "source-contact-range-unresolved",
  };
  return absent;
}

dynamic v45_ziwei_source_year_quanshuDoujunCondition(dynamic self, List argv) {
  dynamic $args = argv.skip(0).toList();
  dynamic $p = callFn(v45_ziwei_source_year_common, <dynamic>[...valuesOf($args)]);
  if (!truth(get($p, "ready"))) {
    return $p;
  }
  final temp4 = valuesOf($args).toList();
  dynamic $natal = arg(temp4, 0);
  final temp5 = get($p, "basis");
  dynamic $birthMonth = get(temp5, "birthMonth");
  dynamic $birthHour = get(temp5, "birthHour");
  dynamic $birthMonthBasis = get(temp5, "birthMonthBasis");
  dynamic $birthLeapMonth = get(temp5, "birthLeapMonth");
  dynamic $position = callFn(v45_ziwei_source_year_quanshuDoujunPosition, <dynamic>[
    get($p, "lunarYear"),
    $birthMonth,
    $birthHour,
  ]);
  dynamic $palace = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "earthlyBranch") == get($position, "doujunBranch"));
    },
  ]);
  dynamic $yearStart = callFn(v30_ziwei_quanshu_quanshuLunarMidnight, <dynamic>[get($p, "lunarYear"), 1]);
  dynamic $yearEnd = callFn(v30_ziwei_quanshu_quanshuLunarMidnight, <dynamic>[plus(get($p, "lunarYear"), 1), 1]);
  return <String, dynamic>{
    ...fields(callFn(v45_ziwei_source_year_metadata, <dynamic>[$p])),
    "profile": get(v45_ziwei_source_year_quanshuYearPolicy, "doujun"),
    "birthMonth": $birthMonth,
    "birthHour": $birthHour,
    "birthMonthBasis": $birthMonthBasis,
    "birthLeapMonth": $birthLeapMonth,
    ...fields($position),
    "bothLimitSeatsKnown": ((truth(get($p, "decadalBranch")) && truth(get($p, "minorBranch"))) ? true : absent),
    "yearStart": invoke(construct(dateFn, <dynamic>[$yearStart]), "toISOString", <dynamic>[]),
    "yearEnd": invoke(construct(dateFn, <dynamic>[$yearEnd]), "toISOString", <dynamic>[]),
    "doujunNatalName": get($palace, "name"),
    "archivedStars": invoke(callFn(v45_ziwei_source_year_all, <dynamic>[$palace]), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return get($star, "name");
      },
    ]),
    "sourceQualities": invoke(callFn(v45_ziwei_source_year_all, <dynamic>[$palace]), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return <String, dynamic>{
          "star": get($star, "name"),
          "grade": callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>[
            get($star, "name"),
            get($palace, "earthlyBranch"),
          ]),
        };
      },
    ]),
    "interpretation": "source-year-quality-and-monthly-link-unresolved",
  };
  return absent;
}

dynamic v45_ziwei_source_year_quanshuShangShiPalaces(dynamic self, List argv) {
  dynamic $lifeIndex = arg(argv, 0);
  return <dynamic>[
    <String, dynamic>{
      "star": "天伤",
      "name": "仆役",
      "index": callFn(v45_ziwei_source_year_mod, <dynamic>[plus($lifeIndex, 5)]),
    },
    <String, dynamic>{
      "star": "天使",
      "name": "疾厄",
      "index": callFn(v45_ziwei_source_year_mod, <dynamic>[plus($lifeIndex, 7)]),
    },
  ];
  return absent;
}

dynamic v45_ziwei_source_year_quanshuShangShiCondition(dynamic self, List argv) {
  dynamic $args = argv.skip(0).toList();
  dynamic $p = callFn(v45_ziwei_source_year_common, <dynamic>[...valuesOf($args)]);
  if (!truth(get($p, "ready"))) {
    return $p;
  }
  final temp6 = valuesOf($args).toList();
  dynamic $natal = arg(temp6, 0);
  dynamic $positions = <dynamic>[];
  for (final loop7 in valuesOf(
    callFn(v45_ziwei_source_year_quanshuShangShiPalaces, <dynamic>[get(get($p, "basis"), "lifeIndex")]),
  )) {
    dynamic $row = loop7;
    {
      dynamic $palace = invoke(get($natal, "palaces"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $palace = arg(argv, 0);
          return (get($palace, "index") == get($row, "index"));
        },
      ]);
      dynamic $found = invoke(get($natal, "palaces"), "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $palace = arg(argv, 0);
          return invoke(
            invoke(callFn(v45_ziwei_source_year_all, <dynamic>[$palace]), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $star = arg(argv, 0);
                return (get($star, "name") == get($row, "star"));
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                return get($palace, "index");
              },
            ],
          );
        },
      ]);
      if (((truth((maybeGet($palace, "name") != get($row, "name"))) || truth((get($found, "length") != 1))) ||
          truth((get($found, keyOf(0)) != get($row, "index"))))) {
        return <String, dynamic>{"ready": false, "reason": "inconsistent_source_shangshi", "star": get($row, "star")};
      }
      invoke($positions, "push", <dynamic>[
        <String, dynamic>{
          "star": get($row, "star"),
          "branch": get($palace, "earthlyBranch"),
          "natalName": get($palace, "name"),
          "relation": callFn(v45_ziwei_source_year_relation, <dynamic>[
            get($p, "branch"),
            get($palace, "earthlyBranch"),
          ]),
        },
      ]);
    }
  }
  dynamic $majorsVerified = invoke(v45_ziwei_source_year_majorNames, "every", <dynamic>[
    (dynamic self, List argv) {
      dynamic $name = arg(argv, 0);
      return (get(
            invoke(get($natal, "palaces"), "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $palace = arg(argv, 0);
                return invoke(callFn(v45_ziwei_source_year_all, <dynamic>[$palace]), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $star = arg(argv, 0);
                    return (get($star, "name") == $name);
                  },
                ]);
              },
            ]),
            "length",
          ) ==
          1);
    },
  ]);
  return <String, dynamic>{
    ...fields(callFn(v45_ziwei_source_year_metadata, <dynamic>[$p])),
    "profile": get(v45_ziwei_source_year_quanshuYearPolicy, "shangShi"),
    "positions": $positions,
    "localSourceStars": invoke(
      invoke($positions, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "relation") == "守");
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
    "majorPositionsVerified": $majorsVerified,
    "localMajorStars": invoke(
      invoke(callFn(v45_ziwei_source_year_all, <dynamic>[get($p, "palace")]), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $star = arg(argv, 0);
          return invoke(v45_ziwei_source_year_majorNames, "includes", <dynamic>[get($star, "name")]);
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $star = arg(argv, 0);
          return get($star, "name");
        },
      ],
    ),
    "archivedLocalStars": invoke(callFn(v45_ziwei_source_year_all, <dynamic>[get($p, "palace")]), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return get($star, "name");
      },
    ]),
    "archivedOppositeStars": invoke(
      callFn(v45_ziwei_source_year_all, <dynamic>[
        invoke(get($natal, "palaces"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $palace = arg(argv, 0);
            return (get($palace, "index") ==
                callFn(v45_ziwei_source_year_mod, <dynamic>[plus(get(get($p, "palace"), "index"), 6)]));
          },
        ]),
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $star = arg(argv, 0);
          return get($star, "name");
        },
      ],
    ),
    "interpretation": "source-many-auspicious-and-rescue-unresolved",
  };
  return absent;
}

dynamic v45_ziwei_source_year_bindQuanshuYearScopes(dynamic self, List argv) {
  dynamic $scopes = arg(argv, 0);
  return invoke(
    invoke($scopes, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $item = arg(argv, 0);
        return invoke(<dynamic>["decadal", "minor", "yearly"], "includes", <dynamic>[get($item, "scope")]);
      },
    ]),
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $focus = arg(argv, 0);
        return invoke(
          invoke($scopes, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $item = arg(argv, 0);
              return (get($item, "scope") == "yearly");
            },
          ]),
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $year = arg(argv, 0);
              dynamic $start = invoke(mathClass, "max", <dynamic>[get($focus, "start"), get($year, "start")]);
              dynamic $end = invoke(mathClass, "min", <dynamic>[get($focus, "end"), get($year, "end")]);
              if (truth(relation($start, ">=", $end))) {
                return <dynamic>[];
              }
              dynamic $partners = invoke($scopes, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $item = arg(argv, 0);
                  return both(
                    both(
                      invoke(<dynamic>["decadal", "minor"], "includes", <dynamic>[get($item, "scope")]),
                      () => relation(get($item, "start"), "<", $end),
                    ),
                    () => relation($start, "<", get($item, "end")),
                  );
                },
              ]);
              dynamic $cuts = invoke(
                <dynamic>[
                  ...valuesOf(
                    construct(setFn, <dynamic>[
                      <dynamic>[
                        $start,
                        $end,
                        ...valuesOf(
                          invoke($partners, "flatMap", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $item = arg(argv, 0);
                              return <dynamic>[
                                invoke(mathClass, "max", <dynamic>[$start, get($item, "start")]),
                                invoke(mathClass, "min", <dynamic>[$end, get($item, "end")]),
                              ];
                            },
                          ]),
                        ),
                      ],
                    ]),
                  ),
                ],
                "sort",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $a = arg(argv, 0);
                    dynamic $b = arg(argv, 1);
                    return ($a - $b);
                  },
                ],
              );
              return invoke(invoke($cuts, "slice", <dynamic>[0, (-1)]), "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $from = arg(argv, 0);
                  dynamic $i = arg(argv, 1);
                  return <String, dynamic>{
                    "start": $from,
                    "end": get($cuts, keyOf(plus($i, 1))),
                    "focus": $focus,
                    "year": $year,
                    "decadal": invoke($partners, "find", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $item = arg(argv, 0);
                        return both(
                          both((get($item, "scope") == "decadal"), () => relation(get($item, "start"), "<=", $from)),
                          () => relation(get($cuts, keyOf(plus($i, 1))), "<=", get($item, "end")),
                        );
                      },
                    ]),
                    "minor": invoke($partners, "find", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $item = arg(argv, 0);
                        return both(
                          both((get($item, "scope") == "minor"), () => relation(get($item, "start"), "<=", $from)),
                          () => relation(get($cuts, keyOf(plus($i, 1))), "<=", get($item, "end")),
                        );
                      },
                    ]),
                  };
                },
              ]);
              return absent;
            },
          ],
        );
      },
    ],
  );
  return absent;
}
