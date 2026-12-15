// GENERATED from src/features/fortune/control/ziwei-tiger-layers.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v56_ziwei_tiger_layers_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v56_ziwei_tiger_layers_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v56_ziwei_tiger_layers_mod = (dynamic self, List argv) {
  dynamic $n = arg(argv, 0);
  return remainder(plus(remainder($n, 12), 12), 12);
};
dynamic v56_ziwei_tiger_layers_relation = (dynamic self, List argv) {
  dynamic $from = arg(argv, 0);
  dynamic $to = arg(argv, 1);
  if ((truth(($from == absent)) || truth(($to == absent)))) {
    return absent;
  }
  dynamic $distance = callFn(v56_ziwei_tiger_layers_mod, <dynamic>[
    (invoke(v56_ziwei_tiger_layers_branches, "indexOf", <dynamic>[$to]) -
        invoke(v56_ziwei_tiger_layers_branches, "indexOf", <dynamic>[$from])),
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
dynamic v56_ziwei_tiger_layers_quanshuTigerPolicy = <String, dynamic>{
  "profile": "quanshu-tiger-annual-native-layers-v1",
  "annual": "volume2-four-flying-tiger-is-sui-plus8-not-annual-life-local",
  "natalTiger": "iztro-suiqian12-birth-year-product-only-not-proven-original-layer",
  "moon": "volume1-answer-explicit-seats-separate-from-volume3-brightness",
  "principalSeats": "volume2-star-sequence-verified-against-unique-natal-ziwei-and-tianfu",
  "moonCalendar": "imperial-liuren-calendar-day-labels-with-real-lunar-month-end",
  "bell": "unique-archive-and-product-hour-check-only-source-hour-unverified",
  "minor": "volume2-birth-year-start-male-forward-female-backward-lunar-year-one",
  "contact": "same-opposite-trine-adjacent-other-separated-no-invented-encounter-range",
  "calendar": "native-lunar-new-year-and-civil-midnight",
};
dynamic v56_ziwei_tiger_layers_quanshuMoonAnswerSeat(dynamic self, List argv) {
  dynamic $branch = arg(argv, 0);
  if ((truth((get($branch, "length") != 1)) ||
      !truth(invoke(v56_ziwei_tiger_layers_branches, "includes", <dynamic>[$branch])))) {
    throw construct(errorFn, <dynamic>["Invalid Moon source branch"]);
  }
  return <String, dynamic>{
    "branch": $branch,
    "answerGrade": (truth(invoke("卯辰巳午未", "includes", <dynamic>[$branch]))
        ? "陷地"
        : (truth(invoke("酉戌亥子丑", "includes", <dynamic>[$branch])) ? "得垣" : absent)),
    "volume2Grade": (truth(invoke("子丑寅酉戌亥", "includes", <dynamic>[$branch]))
        ? "庙"
        : (truth(invoke("卯辰巳午", "includes", <dynamic>[$branch])) ? "陷" : "利")),
    "volume3Grade": callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>["太阴", $branch]),
  };
  return absent;
}

dynamic v56_ziwei_tiger_layers_moonCalendarPoints = <String, dynamic>{"1": "朔", "8": "上弦", "15": "望", "23": "下弦"};
dynamic v56_ziwei_tiger_layers_birthMoonCalendar(dynamic self, List argv) {
  dynamic $date = arg(argv, 0);
  final temp1 = $date;
  dynamic $lunarYear = get(temp1, "lunarYear");
  dynamic $lunarMonth = get(temp1, "lunarMonth");
  dynamic $lunarDay = get(temp1, "lunarDay");
  dynamic $isLeap = get(temp1, "isLeap");
  dynamic $monthDays = callFn(v30_ziwei_quanshu_quanshuLunarMonthDays, <dynamic>[
    $lunarYear,
    (truth($isLeap) ? (-$lunarMonth) : $lunarMonth),
  ]);
  if ((((truth(($monthDays == absent)) || !truth(invoke(numberFn, "isInteger", <dynamic>[$lunarDay]))) ||
          truth(relation($lunarDay, "<", 1))) ||
      truth(relation($lunarDay, ">", $monthDays)))) {
    return absent;
  }
  return <String, dynamic>{
    "lunarMonth": $lunarMonth,
    "lunarDay": $lunarDay,
    "isLeap": $isLeap,
    "monthDays": $monthDays,
    "point": (truth(($lunarDay == $monthDays))
        ? "晦"
        : get(v56_ziwei_tiger_layers_moonCalendarPoints, keyOf($lunarDay))),
  };
  return absent;
}

dynamic v56_ziwei_tiger_layers_quanshuTigerCondition(dynamic self, List argv) {
  dynamic $args = argv.skip(0).toList();
  final temp2 = valuesOf($args).toList();
  dynamic $natal = arg(temp2, 0);
  dynamic $palaceIndex = arg(temp2, 1);
  dynamic $annualIndex = arg(temp2, 2);
  dynamic $lunarYear = arg(temp2, 3);
  dynamic $scope = arg(temp2, 4);
  dynamic $decadalIndex = arg(temp2, 5);
  dynamic $minorIndex = arg(temp2, 6);
  dynamic $basis = callFn(v30_ziwei_quanshu_readQuanshuNatal, <dynamic>[$natal]);
  dynamic $focus = invoke(get($natal, "palaces"), "find", <dynamic>[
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
  if (((((((((truth((get($basis, "status") != "ready")) || !truth($focus)) || !truth($annual)) ||
                          !truth(invoke(numberFn, "isInteger", <dynamic>[$lunarYear]))) ||
                      truth(relation($lunarYear, "<", 1))) ||
                  truth(relation($lunarYear, ">", 9998))) ||
              truth(relation(get($basis, "birthYear"), "<", 1))) ||
          truth(relation(get($basis, "birthYear"), ">", 9998))) ||
      !truth(invoke(<dynamic>["decadal", "minor", "yearly"], "includes", <dynamic>[$scope])))) {
    return <String, dynamic>{"ready": false, "reason": "unavailable_tiger_layer_basis"};
  }
  dynamic $birthYearBranch = get(
    v56_ziwei_tiger_layers_branches,
    keyOf(callFn(v56_ziwei_tiger_layers_mod, <dynamic>[(get($basis, "birthYear") - 4)])),
  );
  dynamic $annualBranch = get(
    v56_ziwei_tiger_layers_branches,
    keyOf(callFn(v56_ziwei_tiger_layers_mod, <dynamic>[($lunarYear - 4)])),
  );
  if (((((((truth((get(get(get(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1)) != $birthYearBranch)) ||
                          truth((get($annual, "earthlyBranch") != $annualBranch))) ||
                      (truth(($decadalIndex != absent)) && !truth($decadal))) ||
                  (truth(($minorIndex != absent)) && !truth($minor))) ||
              (truth(($scope == "yearly")) && truth(($palaceIndex != $annualIndex)))) ||
          (truth(($scope == "decadal")) && truth(($palaceIndex != $decadalIndex)))) ||
      (truth(($scope == "minor")) && truth(($palaceIndex != $minorIndex))))) {
    return <String, dynamic>{"ready": false, "reason": "inconsistent_tiger_layer_geometry"};
  }
  dynamic $all = (dynamic self, List argv) {
    dynamic $p = arg(argv, 0);
    return <dynamic>[
      ...valuesOf(get($p, "majorStars")),
      ...valuesOf(get($p, "minorStars")),
      ...valuesOf(get($p, "adjectiveStars")),
    ];
  };
  dynamic $locations = (dynamic self, List argv) {
    dynamic $name = arg(argv, 0);
    return invoke(get($natal, "palaces"), "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $p = arg(argv, 0);
        return invoke(
          invoke(callFn($all, <dynamic>[$p]), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $s = arg(argv, 0);
              return (get($s, "name") == $name);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              return get($p, "earthlyBranch");
            },
          ],
        );
      },
    ]);
  };
  dynamic $uniqueMajor = (dynamic self, List argv) {
    dynamic $name = arg(argv, 0);
    dynamic $found = callFn($locations, <dynamic>[$name]);
    return ((truth((get($found, "length") == 1)) &&
            truth(
              maybeInvoke(
                maybeGet(
                  invoke(get($natal, "palaces"), "find", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $p = arg(argv, 0);
                      return (get($p, "earthlyBranch") == get($found, keyOf(0)));
                    },
                  ]),
                  "majorStars",
                ),
                "some",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "name") == $name);
                  },
                ],
              ),
            ))
        ? get($found, keyOf(0))
        : absent);
    return absent;
  };
  dynamic $parentRows = invoke(get($natal, "palaces"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "name") == "父母");
    },
  ]);
  dynamic $parent =
      ((truth((get($parentRows, "length") == 1)) &&
          truth(
            (get(get($parentRows, keyOf(0)), "index") ==
                callFn(v56_ziwei_tiger_layers_mod, <dynamic>[plus(get($basis, "lifeIndex"), 1)])),
          ))
      ? get($parentRows, keyOf(0))
      : absent);
  dynamic $moonBranch = callFn($uniqueMajor, <dynamic>["太阴"]);
  dynamic $lianzhenBranch = callFn($uniqueMajor, <dynamic>["廉贞"]);
  dynamic $sevenKillBranch = callFn($uniqueMajor, <dynamic>["七杀"]);
  dynamic $ziweiBranch = callFn($uniqueMajor, <dynamic>["紫微"]);
  dynamic $tianfuBranch = callFn($uniqueMajor, <dynamic>["天府"]);
  dynamic $principalAnchorsAgree = ((truth(($ziweiBranch != absent)) && truth(($tianfuBranch != absent)))
      ? ($tianfuBranch ==
            get(
              v56_ziwei_tiger_layers_branches,
              keyOf(
                callFn(v56_ziwei_tiger_layers_mod, <dynamic>[
                  (4 - invoke(v56_ziwei_tiger_layers_branches, "indexOf", <dynamic>[$ziweiBranch])),
                ]),
              ),
            ))
      : absent);
  dynamic $seatProof = (dynamic self, List argv) {
    dynamic $archiveBranch = arg(argv, 0);
    dynamic $anchor = arg(argv, 1);
    dynamic $anchorBranch = arg(argv, 2);
    dynamic $steps = arg(argv, 3);
    dynamic $expectedBranch = ((truth(($anchorBranch == absent)) || truth(($principalAnchorsAgree != true)))
        ? absent
        : get(
            v56_ziwei_tiger_layers_branches,
            keyOf(
              callFn(v56_ziwei_tiger_layers_mod, <dynamic>[
                plus(invoke(v56_ziwei_tiger_layers_branches, "indexOf", <dynamic>[$anchorBranch]), $steps),
              ]),
            ),
          ));
    return <String, dynamic>{
      "anchor": $anchor,
      "anchorBranch": $anchorBranch,
      "archiveBranch": $archiveBranch,
      "expectedBranch": $expectedBranch,
      "verified": (truth(($principalAnchorsAgree == false))
          ? false
          : ((truth(($archiveBranch == absent)) || truth(($expectedBranch == absent)))
                ? absent
                : ($archiveBranch == $expectedBranch))),
    };
    return absent;
  };
  dynamic $principalSeatProof = <String, dynamic>{
    "moon": callFn($seatProof, <dynamic>[$moonBranch, "天府", $tianfuBranch, 1]),
    "lianzhen": callFn($seatProof, <dynamic>[$lianzhenBranch, "紫微", $ziweiBranch, (-8)]),
    "qisha": callFn($seatProof, <dynamic>[$sevenKillBranch, "天府", $tianfuBranch, 6]),
  };
  dynamic $relations = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    return <String, dynamic>{
      "focusRelation": callFn(v56_ziwei_tiger_layers_relation, <dynamic>[get($focus, "earthlyBranch"), $branch]),
      "lifeRelation": callFn(v56_ziwei_tiger_layers_relation, <dynamic>[get($basis, "lifeBranch"), $branch]),
      "parentRelation": callFn(v56_ziwei_tiger_layers_relation, <dynamic>[maybeGet($parent, "earthlyBranch"), $branch]),
      "lianzhenRelation": callFn(v56_ziwei_tiger_layers_relation, <dynamic>[$lianzhenBranch, $branch]),
      "sevenKillRelation": callFn(v56_ziwei_tiger_layers_relation, <dynamic>[$sevenKillBranch, $branch]),
    };
  };
  dynamic $moonSeat = (truth(($moonBranch == absent))
      ? absent
      : callFn(v56_ziwei_tiger_layers_quanshuMoonAnswerSeat, <dynamic>[$moonBranch]));
  dynamic $parentMoonFallen =
      (((!truth($parent) || !truth($moonSeat)) || truth((get(get($principalSeatProof, "moon"), "verified") != true)))
      ? absent
      : both(($moonBranch == get($parent, "earthlyBranch")), () => (get($moonSeat, "answerGrade") == "陷地")));
  dynamic $parentMoonCalendar = ((truth(($scope == "yearly")) && truth(($parentMoonFallen == true)))
      ? callFn(v56_ziwei_tiger_layers_birthMoonCalendar, <dynamic>[get(get($natal, "rawDates"), "lunarDate")])
      : absent);
  dynamic $annualStem = get(
    v56_ziwei_tiger_layers_stems,
    keyOf(remainder(plus(remainder(($lunarYear - 4), 10), 10), 10)),
  );
  dynamic $fourFlying = callFn(v34_ziwei_kongjie_quanshuFourFlying, <dynamic>[$lunarYear]);
  dynamic $whiteTigerBranch = get(
    invoke(get($fourFlying, "placements"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $s = arg(argv, 0);
        return (get($s, "name") == "白虎");
      },
    ]),
    "branch",
  );
  dynamic $sourceMinor = callFn(v30_ziwei_quanshu_quanshuMinorLimit, <dynamic>[
    $birthYearBranch,
    get($natal, "gender"),
    plus(($lunarYear - get($basis, "birthYear")), 1),
  ]);
  dynamic $sourceMinorVerified = ((truth($sourceMinor) && truth($minor))
      ? (get($sourceMinor, "branch") == get($minor, "earthlyBranch"))
      : absent);
  dynamic $annualMinorAtLianzhen =
      ((truth((get(get($principalSeatProof, "lianzhen"), "verified") != true)) || !truth($minor))
      ? absent
      : both(($annualBranch == $lianzhenBranch), () => (get($minor, "earthlyBranch") == $lianzhenBranch)));
  dynamic $annualAtLianzhen = (truth((get(get($principalSeatProof, "lianzhen"), "verified") == true))
      ? ($annualBranch == $lianzhenBranch)
      : absent);
  dynamic $lianzhenAnnualTigerTrineCandidate = (truth(($annualAtLianzhen == false))
      ? false
      : ((truth(($sourceMinorVerified == true)) && truth(($annualMinorAtLianzhen != absent)))
            ? both(
                $annualMinorAtLianzhen,
                () => (callFn(v56_ziwei_tiger_layers_relation, <dynamic>[$lianzhenBranch, $whiteTigerBranch]) == "三合"),
              )
            : absent));
  dynamic $natalTigerBranches = invoke(
    invoke(get($natal, "palaces"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $p = arg(argv, 0);
        return (get($p, "suiqian12") == "白虎");
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $p = arg(argv, 0);
        return get($p, "earthlyBranch");
      },
    ],
  );
  dynamic $natalTigerExpected = get(
    invoke(
      get(callFn(v34_ziwei_kongjie_quanshuFourFlying, <dynamic>[get($basis, "birthYear")]), "placements"),
      "find",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $s = arg(argv, 0);
          return (get($s, "name") == "白虎");
        },
      ],
    ),
    "branch",
  );
  dynamic $natalTigerProductVerified = both(
    (get($natalTigerBranches, "length") == 1),
    () => (get($natalTigerBranches, keyOf(0)) == $natalTigerExpected),
  );
  dynamic $bellAnchor = get(
    invoke(
      get(
        callFn(v31_ziwei_firebell_positions_quanshuFireBellAnchors, <dynamic>[$birthYearBranch]),
        "engineNamedAnchors",
      ),
      "find",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $s = arg(argv, 0);
          return (get($s, "star") == "铃星");
        },
      ],
    ),
    "branch",
  );
  dynamic $productBellExpected = get(
    v56_ziwei_tiger_layers_branches,
    keyOf(
      callFn(v56_ziwei_tiger_layers_mod, <dynamic>[
        plus(
          invoke(v56_ziwei_tiger_layers_branches, "indexOf", <dynamic>[$bellAnchor]),
          invoke(v56_ziwei_tiger_layers_branches, "indexOf", <dynamic>[
            get(get(get(get($natal, "rawDates"), "chineseDate"), "hourly"), keyOf(1)),
          ]),
        ),
      ]),
    ),
  );
  dynamic $bellArchiveBranches = callFn($locations, <dynamic>["铃星"]);
  dynamic $bellProductVerified = both(
    (get($bellArchiveBranches, "length") == 1),
    () => (get($bellArchiveBranches, keyOf(0)) == $productBellExpected),
  );
  dynamic $scopeRelations = invoke(
    <dynamic>[
      <String, dynamic>{"scope": "yearly", "palace": $annual},
      <String, dynamic>{"scope": "decadal", "palace": $decadal},
      <String, dynamic>{"scope": "minor", "palace": $minor},
    ],
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (truth(get($row, "palace"))
            ? <dynamic>[
                <String, dynamic>{
                  "scope": get($row, "scope"),
                  "branch": get(get($row, "palace"), "earthlyBranch"),
                  "natalName": get(get($row, "palace"), "name"),
                  ...fields(callFn($relations, <dynamic>[get(get($row, "palace"), "earthlyBranch")])),
                  "tigerRelation": callFn(v56_ziwei_tiger_layers_relation, <dynamic>[
                    get(get($row, "palace"), "earthlyBranch"),
                    $whiteTigerBranch,
                  ]),
                },
              ]
            : <dynamic>[]);
      },
    ],
  );
  return <String, dynamic>{
    "ready": true,
    "profile": get(v56_ziwei_tiger_layers_quanshuTigerPolicy, "profile"),
    "scope": $scope,
    "lunarYear": $lunarYear,
    "branch": get($focus, "earthlyBranch"),
    "natalName": get($focus, "name"),
    "birthYearBranch": $birthYearBranch,
    "annualBranch": $annualBranch,
    "annualStem": $annualStem,
    "natalLifeBranch": get($basis, "lifeBranch"),
    "parentBranch": maybeGet($parent, "earthlyBranch"),
    "moon": $moonSeat,
    "parentMoonFallen": $parentMoonFallen,
    "parentMoonCalendar": $parentMoonCalendar,
    "principalSeatProof": $principalSeatProof,
    "principalAnchorsAgree": $principalAnchorsAgree,
    "mainStars": invoke(
      <dynamic>[
        <String, dynamic>{"star": "太阴", "branch": $moonBranch},
        <String, dynamic>{"star": "廉贞", "branch": $lianzhenBranch},
        <String, dynamic>{"star": "七杀", "branch": $sevenKillBranch},
      ],
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return <String, dynamic>{
            ...fields($row),
            "known": (get($row, "branch") != absent),
            ...fields(callFn($relations, <dynamic>[get($row, "branch")])),
          };
        },
      ],
    ),
    "sevenKillKnown": (truth(($sevenKillBranch == absent)) ? absent : true),
    "annualMinorAtLianzhen": $annualMinorAtLianzhen,
    "lianzhenAnnualTigerTrineCandidate": $lianzhenAnnualTigerTrineCandidate,
    "sourceMinor": both(
      $sourceMinor,
      () => <String, dynamic>{...fields($sourceMinor), "verified": $sourceMinorVerified},
    ),
    "scopeRelations": $scopeRelations,
    "annualTigerAtYear": ($whiteTigerBranch == $annualBranch),
    "annualTigerYearRelation": callFn(v56_ziwei_tiger_layers_relation, <dynamic>[$annualBranch, $whiteTigerBranch]),
    "fourFlying": invoke(get($fourFlying, "placements"), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          ...fields(callFn($relations, <dynamic>[get($row, "branch")])),
        };
      },
    ]),
    "natalTigerBranches": $natalTigerBranches,
    "natalTigerExpected": $natalTigerExpected,
    "natalTigerProductVerified": $natalTigerProductVerified,
    "natalTigerSourceLayerVerified": false,
    "natalTigerRelations": (truth($natalTigerProductVerified)
        ? callFn($relations, <dynamic>[$natalTigerExpected])
        : absent),
    "yang": invoke(
      <dynamic>[
        <String, dynamic>{"layer": "natal", "branch": get($basis, "qingyangBranch")},
        <String, dynamic>{
          "layer": "yearly",
          "branch": get(callFn(v30_ziwei_quanshu_quanshuLuYangTuo, <dynamic>[$annualStem]), "qingyangBranch"),
        },
      ],
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return <String, dynamic>{
            ...fields($row),
            ...fields(callFn($relations, <dynamic>[get($row, "branch")])),
          };
        },
      ],
    ),
    "bellArchiveBranches": $bellArchiveBranches,
    "bellProductVerified": $bellProductVerified,
    "bellSourceHourVerified": false,
    "bellRelations": (truth($bellProductVerified) ? callFn($relations, <dynamic>[$productBellExpected]) : absent),
    "encounterRangeVerified": false,
    "geometryOnly": true,
  };
  return absent;
}
