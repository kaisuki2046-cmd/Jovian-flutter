// GENERATED from src/features/fortune/control/ziwei-doujun-months.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v58_ziwei_doujun_months_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v58_ziwei_doujun_months_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v58_ziwei_doujun_months_day = 86400000;
dynamic v58_ziwei_doujun_months_lunar = lunarLibrary;
dynamic v58_ziwei_doujun_months_templeSupportSeats = <String, dynamic>{
  "财帛": <String, dynamic>{"太阳": "卯", "太阴": "子丑寅酉戌亥"},
  "官禄": <String, dynamic>{"天机": "子午", "太阳": "卯", "太阴": "子丑寅酉戌亥"},
};
dynamic v58_ziwei_doujun_months_tiantongTianliang = <String, dynamic>{
  "seats": "寅申",
  "stars": <dynamic>["天同", "天梁"],
};
dynamic v58_ziwei_doujun_months_lianzhenTianxiang = <String, dynamic>{
  "seats": "子午",
  "stars": <dynamic>["廉贞", "天相"],
};
dynamic v58_ziwei_doujun_months_namedPairGuards = <String, dynamic>{
  "财帛": <dynamic>[v58_ziwei_doujun_months_tiantongTianliang],
  "官禄": <dynamic>[
    v58_ziwei_doujun_months_tiantongTianliang,
    <String, dynamic>{
      "seats": "辰戌",
      "stars": <dynamic>["天机", "天梁"],
    },
  ],
};
dynamic v58_ziwei_doujun_months_mod = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return remainder(plus(remainder($value, 12), 12), 12);
};
dynamic v58_ziwei_doujun_months_quanshuDoujunMonthPolicy = <String, dynamic>{
  "profile": "quanshu-doujun-month-from-first-month-v1",
  "progression": "quanshu-first-month-jielan-forward-one-palace-per-month",
  "calendar": "beijing-civil-midnight-at-lunar-month-start",
  "leap": "source-next-month-for-compatible-leap-birth; flow-leap-continuation-unresolved",
  "branches": "named-support-sha-hao-and-ji-contacts-checked-separately",
  "templeSupport": "named-volume-two-temple-major-uniquely-guarding-its-actual-monthly-theme-palace",
  "favorableTransforms":
      "wuqu-guarding-wealth-and-receiving-lu-quan-ke-or-temple-wuqu-guarding-career-and-meeting-one-stem-group",
  "jumenTianji": "nanyang-ziwei-tianfu-relative-seats-checked-against-the-archive-and-the-month-doujun",
  "adversityProof": "quanshu-doujun-natal-adversity-placements-v1",
};
dynamic v58_ziwei_doujun_months_contacts(dynamic self, List argv) {
  dynamic $focus = arg(argv, 0);
  dynamic $positions = arg(argv, 1);
  return invoke($positions, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      dynamic $relation = callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[$focus, get($row, "branch")]);
      return (truth(($relation == "其他"))
          ? <dynamic>[]
          : <dynamic>[
              <String, dynamic>{...fields($row), "relation": $relation},
            ]);
      return absent;
    },
  ]);
  return absent;
}

dynamic v58_ziwei_doujun_months_hasContacts(dynamic self, List argv) {
  dynamic $groups = arg(argv, 0);
  return (truth(
        invoke($groups, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $rows = arg(argv, 0);
            return maybeGet($rows, "length");
          },
        ]),
      )
      ? true
      : (truth(invoke($groups, "includes", <dynamic>[absent])) ? absent : false));
  return absent;
}

dynamic v58_ziwei_doujun_months_sourcePalaces(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $lifeIndex = arg(argv, 1);
  dynamic $themes = <dynamic>[
    <String, dynamic>{
      "natalName": "财帛",
      "index": callFn(v58_ziwei_doujun_months_mod, <dynamic>[plus($lifeIndex, 8)]),
    },
    <String, dynamic>{
      "natalName": "官禄",
      "index": callFn(v58_ziwei_doujun_months_mod, <dynamic>[plus($lifeIndex, 4)]),
    },
  ];
  return invoke($themes, "every", <dynamic>[
    (dynamic self, List argv) {
      final temp1 = arg(argv, 0);
      dynamic $natalName = get(temp1, "natalName");
      dynamic $index = get(temp1, "index");
      dynamic $named = invoke(get($natal, "palaces"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $p = arg(argv, 0);
          return (get($p, "name") == $natalName);
        },
      ]);
      return both((get($named, "length") == 1), () => (get(get($named, keyOf(0)), "index") == $index));
      return absent;
    },
  ]);
  return absent;
}

dynamic v58_ziwei_doujun_months_readPositions(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $basis = arg(argv, 1);
  dynamic $voids = callFn(v34_ziwei_kongjie_quanshuKongJiePositions, <dynamic>[$natal]);
  dynamic $positions = construct(mapFn, <dynamic>[]);
  for (final loop2 in valuesOf(get($natal, "palaces"))) {
    dynamic $palace = loop2;
    {
      for (final loop3 in valuesOf(<dynamic>["majorStars", "minorStars", "adjectiveStars"])) {
        dynamic $group = loop3;
        {
          for (final loop4 in valuesOf(get($palace, keyOf($group)))) {
            dynamic $star = loop4;
            {
              invoke($positions, "set", <dynamic>[
                get($star, "name"),
                (truth(invoke($positions, "has", <dynamic>[get($star, "name")]))
                    ? absent
                    : <String, dynamic>{"branch": get($palace, "earthlyBranch"), "group": $group}),
              ]);
            }
          }
        }
      }
    }
  }
  dynamic $archiveMajor = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    dynamic $position = invoke($positions, "get", <dynamic>[$star]);
    return (truth((maybeGet($position, "group") == "majorStars")) ? get($position, "branch") : absent);
    return absent;
  };
  dynamic $verifiedMajors = callFn(v30_ziwei_quanshu_quanshuVerifiedMajorPositions, <dynamic>[$archiveMajor]);
  dynamic $expectedZiwei = callFn(v29_ziwei_birth_major_anchor_quanshuZiweiBirthAnchor, <dynamic>[
    $natal,
    get(callFn(v32_ziwei_growth_stages_quanshuLifeBureau, <dynamic>[$natal, $basis]), "verifiedLifeBureau"),
  ]);
  dynamic $archivedZiwei = invoke($verifiedMajors, "get", <dynamic>["紫微"]);
  dynamic $ziweiBirthAnchorVerified = ((truth(($expectedZiwei == absent)) || truth(($archivedZiwei == absent)))
      ? absent
      : ($expectedZiwei == $archivedZiwei));
  dynamic $major = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    return (truth(($ziweiBirthAnchorVerified == true)) ? invoke($verifiedMajors, "get", <dynamic>[$star]) : absent);
  };
  dynamic $knownMinor = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    dynamic $branch = arg(argv, 1);
    dynamic $archive = invoke($positions, "get", <dynamic>[$star]);
    return ((truth((maybeGet($archive, "group") == "minorStars")) && truth((get($archive, "branch") == $branch)))
        ? $branch
        : absent);
    return absent;
  };
  final temp5 = callFn(v35_ziwei_source_support_quanshuAuxiliaryPositions, <dynamic>[
    get($basis, "birthMonth"),
    get($basis, "birthHour"),
    get($basis, "birthStem"),
  ]);
  dynamic $named = get(temp5, "named");
  dynamic $noblePair = get(temp5, "noblePair");
  dynamic $verifiedAuxiliary = construct(mapFn, <dynamic>[
    invoke($named, "map", <dynamic>[
      (dynamic self, List argv) {
        final temp6 = arg(argv, 0);
        dynamic $star = get(temp6, "star");
        dynamic $branch = get(temp6, "branch");
        return <dynamic>[
          $star,
          callFn($knownMinor, <dynamic>[$star, $branch]),
        ];
      },
    ]),
  ]);
  dynamic $verifiedNobles = invoke($noblePair, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $branch = arg(argv, 0);
      return <String, dynamic>{
        "star": "魁钺组",
        "branch":
            (truth(
              (get(
                    invoke(
                      <dynamic>["天魁", "天钺"],
                      "filter",
                      <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $star = arg(argv, 0);
                          return (callFn($knownMinor, <dynamic>[$star, $branch]) != absent);
                        },
                      ],
                    ),
                    "length",
                  ) ==
                  1),
            )
            ? $branch
            : absent),
      };
    },
  ]);
  dynamic $ziwei = callFn($major, <dynamic>["紫微"]);
  dynamic $tianfu = callFn($major, <dynamic>["天府"]);
  dynamic $jumen = callFn($major, <dynamic>["巨门"]);
  dynamic $tianji = callFn($major, <dynamic>["天机"]);
  dynamic $jumenTianji = ((((truth($ziwei) && truth($tianfu)) && truth($jumen)) && truth($tianji))
      ? <dynamic>[
          <String, dynamic>{"star": "巨门", "branch": $jumen, "anchor": "天府", "anchorBranch": $tianfu},
          <String, dynamic>{"star": "天机", "branch": $tianji, "anchor": "紫微", "anchorBranch": $ziwei},
        ]
      : absent);
  final temp7 = callFn(v31_ziwei_firebell_positions_readQuanshuArchivedFireBell, <dynamic>[
    $natal,
    get(get(get(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1)),
    get(get(get(get($natal, "rawDates"), "chineseDate"), "hourly"), keyOf(1)),
  ]);
  dynamic $archivedFireBell = get(temp7, "archivedFireBell");
  dynamic $inconsistentStar = get(temp7, "inconsistentStar");
  dynamic $quanshuFixedFireBell = get(temp7, "quanshuFixedFireBell");
  dynamic $namedSupport = <dynamic>[
    <String, dynamic>{"star": "紫微", "branch": $ziwei},
    <String, dynamic>{"star": "天府", "branch": $tianfu},
    ...valuesOf(
      invoke(arrayFn, "from", <dynamic>[
        $verifiedAuxiliary,
        (dynamic self, List argv) {
          final temp8 = valuesOf(arg(argv, 0)).toList();
          dynamic $star = arg(temp8, 0);
          dynamic $branch = arg(temp8, 1);
          return <String, dynamic>{"star": $star, "branch": $branch};
        },
      ]),
    ),
    ...valuesOf($verifiedNobles),
    <String, dynamic>{
      "star": "禄存",
      "branch": callFn($knownMinor, <dynamic>["禄存", get($basis, "lucunBranch")]),
    },
  ];
  dynamic $verifiedSupport = invoke($namedSupport, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "branch") != absent);
    },
  ]);
  dynamic $natalSha = invoke(
    <dynamic>[
      <String, dynamic>{"star": "擎羊", "branch": get($basis, "qingyangBranch")},
      <String, dynamic>{"star": "陀罗", "branch": get($basis, "tuoluoBranch")},
    ],
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        final temp9 = arg(argv, 0);
        dynamic $star = get(temp9, "star");
        dynamic $branch = get(temp9, "branch");
        return callFn($knownMinor, <dynamic>[$star, $branch]);
      },
    ],
  );
  dynamic $sky = (truth(get($voids, "ready"))
      ? get($voids, "skyBranch")
      : (truth(hasKey($voids, "verifiedSkyBranch")) ? get($voids, "verifiedSkyBranch") : absent));
  dynamic $robbery = (truth(get($voids, "ready"))
      ? get($voids, "robberyBranch")
      : (truth(hasKey($voids, "verifiedRobberyBranch")) ? get($voids, "verifiedRobberyBranch") : absent));
  dynamic $verifiedVoids = <dynamic>[
    ...valuesOf(
      (truth($sky)
          ? <dynamic>[
              <String, dynamic>{"star": "天空", "branch": $sky},
            ]
          : <dynamic>[]),
    ),
    ...valuesOf(
      (truth($robbery)
          ? <dynamic>[
              <String, dynamic>{"star": "地劫", "branch": $robbery},
            ]
          : <dynamic>[]),
    ),
  ];
  dynamic $suiqianHao = invoke(get($natal, "palaces"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "suiqian12") == "大耗");
    },
  ]);
  dynamic $suiqianHaoBranch = get(
    v58_ziwei_doujun_months_branches,
    keyOf(callFn(v58_ziwei_doujun_months_mod, <dynamic>[plus((get($basis, "birthYear") - 4), 6)])),
  );
  return <String, dynamic>{
    "support": $verifiedSupport,
    "supportIncomplete": (get($namedSupport, "length") != get($verifiedSupport, "length")),
    "wenqu": invoke($verifiedAuxiliary, "get", <dynamic>["文曲"]),
    "voids": $verifiedVoids,
    "voidsIncomplete": (!truth(get($voids, "ready"))),
    "natalSha": $natalSha,
    "natalShaIncomplete": (get($natalSha, "length") != 2),
    "fireBell": (truth($inconsistentStar) ? absent : $archivedFireBell),
    "quanshuFixedFireBell": $quanshuFixedFireBell,
    "major": $major,
    "ziweiBirthAnchorVerified": $ziweiBirthAnchorVerified,
    "jumenTianji": $jumenTianji,
    "boshiHao": callFn(v44_ziwei_kongjie_limits_quanshuVerifiedBoshiPosition, <dynamic>[
      $natal,
      get($basis, "birthStem"),
      "大耗",
    ]),
    "suiqianHao":
        ((truth((get($suiqianHao, "length") == 1)) &&
            truth((get(get($suiqianHao, keyOf(0)), "earthlyBranch") == $suiqianHaoBranch)))
        ? $suiqianHaoBranch
        : absent),
    "transformations": (dynamic self, List argv) {
      dynamic $stem = arg(argv, 0);
      return invoke(callFn(v30_ziwei_quanshu_quanshuTransformations, <dynamic>[$stem]), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          dynamic $branch = fallback(
            callFn($major, <dynamic>[get($row, "star")]),
            () => invoke($verifiedAuxiliary, "get", <dynamic>[get($row, "star")]),
          );
          return <String, dynamic>{...fields($row), "branch": $branch};
          return absent;
        },
      ]);
      return absent;
    },
  };
  return absent;
}

dynamic v58_ziwei_doujun_months_buildQuanshuDoujunMonths(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $natal = arg(argv, 1);
  dynamic $basis = callFn(v30_ziwei_quanshu_readQuanshuNatal, <dynamic>[$natal]);
  dynamic $natalReady = both(
    both(
      (get($basis, "status") == "ready"),
      () => callFn(v58_ziwei_doujun_months_sourcePalaces, <dynamic>[$natal, get($basis, "lifeIndex")]),
    ),
    () =>
        (get(get(get(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1)) ==
        get(
          v58_ziwei_doujun_months_branches,
          keyOf(callFn(v58_ziwei_doujun_months_mod, <dynamic>[(get($basis, "birthYear") - 4)])),
        )),
  );
  dynamic $positions = (truth($natalReady)
      ? callFn(v58_ziwei_doujun_months_readPositions, <dynamic>[$natal, $basis])
      : absent);
  dynamic $rows = <dynamic>[];
  dynamic $start = get($window, "start");
  while (truth(relation($start, "<", get($window, "end")))) {
    dynamic $date = callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[$start]);
    dynamic $lunarYear = invoke($date, "getYear", <dynamic>[]);
    dynamic $signedMonth = invoke($date, "getMonth", <dynamic>[]);
    dynamic $lunarMonth = invoke(mathClass, "abs", <dynamic>[$signedMonth]);
    dynamic $leapMonth = invoke(
      invoke(get(v58_ziwei_doujun_months_lunar, "LunarYear"), "fromYear", <dynamic>[$lunarYear]),
      "getLeapMonth",
      <dynamic>[],
    );
    dynamic $nativeStart = invoke(dateFn, "parse", <dynamic>[
      plus(
        invoke(
          invoke(
            invoke(get(v58_ziwei_doujun_months_lunar, "Lunar"), "fromYmd", <dynamic>[$lunarYear, $signedMonth, 1]),
            "getSolar",
            <dynamic>[],
          ),
          "toYmd",
          <dynamic>[],
        ),
        "T00:00:00+08:00",
      ),
    ]);
    dynamic $nativeEnd = plus(
      $nativeStart,
      (invoke(
            invoke(get(v58_ziwei_doujun_months_lunar, "LunarMonth"), "fromYm", <dynamic>[$lunarYear, $signedMonth]),
            "getDayCount",
            <dynamic>[],
          ) *
          v58_ziwei_doujun_months_day),
    );
    if (((!truth(invoke(numberFn, "isFinite", <dynamic>[$nativeEnd])) || truth(relation($nativeStart, ">", $start))) ||
        truth(relation($nativeEnd, "<=", $start)))) {
      throw construct(errorFn, <dynamic>["Invalid Doujun lunar month"]);
    }
    dynamic $end = invoke(mathClass, "min", <dynamic>[get($window, "end"), $nativeEnd]);
    dynamic $common = <String, dynamic>{
      "profile": get(v58_ziwei_doujun_months_quanshuDoujunMonthPolicy, "profile"),
      "lunarYear": $lunarYear,
      "lunarMonth": $lunarMonth,
      "leap": relation($signedMonth, "<", 0),
      "nativeStart": invoke(construct(dateFn, <dynamic>[$nativeStart]), "toISOString", <dynamic>[]),
      "nativeEnd": invoke(construct(dateFn, <dynamic>[$nativeEnd]), "toISOString", <dynamic>[]),
    };
    if (((!truth($positions) || !truth($natalReady)) ||
        (truth(relation($leapMonth, ">", 0)) &&
            (truth(relation($signedMonth, "<", 0)) || truth(relation($lunarMonth, ">", $leapMonth)))))) {
      dynamic $reason = (!truth($natalReady)
          ? (truth((get($basis, "status") == "unsupported_leap")) ? "birth_leap" : "natal_basis")
          : "flow_leap");
      invoke($rows, "push", <dynamic>[
        <String, dynamic>{
          "start": $start,
          "end": $end,
          "data": <String, dynamic>{...fields($common), "ready": false, "reason": $reason},
        },
      ]);
    } else {
      final temp10 = $basis;
      dynamic $birthMonth = get(temp10, "birthMonth");
      dynamic $birthMonthBasis = get(temp10, "birthMonthBasis");
      dynamic $birthLeapMonth = get(temp10, "birthLeapMonth");
      final temp11 = callFn(v45_ziwei_source_year_quanshuDoujunPosition, <dynamic>[
        $lunarYear,
        $birthMonth,
        get($basis, "birthHour"),
      ]);
      dynamic $annualBranch = get(temp11, "annualBranch");
      dynamic $doujunBranch = get(temp11, "doujunBranch");
      dynamic $branch = get(
        v58_ziwei_doujun_months_branches,
        keyOf(
          callFn(v58_ziwei_doujun_months_mod, <dynamic>[
            (plus(invoke(v58_ziwei_doujun_months_branches, "indexOf", <dynamic>[$doujunBranch]), $lunarMonth) - 1),
          ]),
        ),
      );
      dynamic $palace = invoke(get($natal, "palaces"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $p = arg(argv, 0);
          return (get($p, "earthlyBranch") == $branch);
        },
      ]);
      dynamic $annualStem = get(
        v58_ziwei_doujun_months_stems,
        keyOf(remainder(plus(remainder(($lunarYear - 4), 10), 10), 10)),
      );
      dynamic $annual = callFn(v30_ziwei_quanshu_quanshuLuYangTuo, <dynamic>[$annualStem]);
      dynamic $supportContacts = callFn(v58_ziwei_doujun_months_contacts, <dynamic>[
        $branch,
        get($positions, "support"),
      ]);
      dynamic $jumenTianjiSameSeatCandidate = both(
        both(
          invoke(<dynamic>["财帛", "官禄"], "includes", <dynamic>[get($palace, "name")]),
          () => invoke("卯酉", "includes", <dynamic>[$branch]),
        ),
        () => maybeInvoke(get($positions, "jumenTianji"), "every", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "branch") == $branch);
          },
        ]),
      );
      dynamic $namedPair = maybeInvoke(
        get(v58_ziwei_doujun_months_namedPairGuards, keyOf(get($palace, "name"))),
        "find",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return invoke(get($row, "seats"), "includes", <dynamic>[$branch]);
          },
        ],
      );
      dynamic $verifyPairGuard = (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        if (!truth($pair)) {
          return false;
        }
        dynamic $seats = invoke(get($pair, "stars"), "map", <dynamic>[get($positions, "major")]);
        return (truth(
              invoke($seats, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $seat = arg(argv, 0);
                  return both(($seat != absent), () => ($seat != $branch));
                },
              ]),
            )
            ? false
            : (truth(invoke($seats, "includes", <dynamic>[absent])) ? absent : true));
        return absent;
      };
      dynamic $namedPairGuardCandidate = callFn($verifyPairGuard, <dynamic>[$namedPair]);
      dynamic $templeGuardChecks = invoke(
        invoke(
          invoke(objectClass, "entries", <dynamic>[
            fallback(
              get(v58_ziwei_doujun_months_templeSupportSeats, keyOf(get($palace, "name"))),
              () => <String, dynamic>{},
            ),
          ]),
          "filter",
          <dynamic>[
            (dynamic self, List argv) {
              final temp13 = valuesOf(arg(argv, 0)).toList();
              dynamic $seats = arg(temp13, 1);
              return invoke($seats, "includes", <dynamic>[$branch]);
            },
          ],
        ),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            final temp12 = valuesOf(arg(argv, 0)).toList();
            dynamic $star = arg(temp12, 0);
            return <String, dynamic>{
              "star": $star,
              "branch": invoke($positions, "major", <dynamic>[$star]),
            };
          },
        ],
      );
      dynamic $templeSupportContacts = invoke(
        invoke($templeGuardChecks, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "branch") == $branch);
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return <String, dynamic>{"star": get($row, "star"), "branch": $branch, "grade": "庙", "relation": "守"};
          },
        ],
      );
      dynamic $templeTianji = invoke($templeGuardChecks, "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "star") == "天机");
        },
      ]);
      dynamic $careerTianjiWenqu =
          ((truth((maybeGet($templeTianji, "branch") == $branch)) && truth(get($positions, "wenqu")))
          ? get(
              callFn(v58_ziwei_doujun_months_contacts, <dynamic>[
                $branch,
                <dynamic>[
                  <String, dynamic>{"star": "文曲", "branch": get($positions, "wenqu")},
                ],
              ]),
              keyOf(0),
            )
          : absent);
      dynamic $careerTianjiWenquCandidate =
          ((!truth($templeTianji) ||
              (truth((get($templeTianji, "branch") != absent)) && truth((get($templeTianji, "branch") != $branch))))
          ? false
          : ((truth((get($templeTianji, "branch") == absent)) || truth((get($positions, "wenqu") == absent)))
                ? absent
                : callFn(booleanFn, <dynamic>[$careerTianjiWenqu])));
      dynamic $wealthNamedChecks = (truth((get($palace, "name") == "财帛"))
          ? invoke(
              <dynamic>[
                ...valuesOf(
                  (truth(invoke("寅申", "includes", <dynamic>[$branch]))
                      ? <dynamic>[
                          <String, dynamic>{"star": "廉贞", "chapterSeats": "寅申"},
                        ]
                      : <dynamic>[]),
                ),
                ...valuesOf(
                  (truth(invoke("子午辰戌", "includes", <dynamic>[$branch]))
                      ? <dynamic>[
                          <String, dynamic>{
                            "star": "破军",
                            "chapterSeats": (truth(invoke("子午", "includes", <dynamic>[$branch])) ? "子午" : "辰戌"),
                          },
                        ]
                      : <dynamic>[]),
                ),
              ],
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $check = arg(argv, 0);
                  return <String, dynamic>{
                    ...fields($check),
                    "actual": invoke($positions, "major", <dynamic>[get($check, "star")]),
                  };
                },
              ],
            )
          : <dynamic>[]);
      dynamic $wealthNamedGuards = invoke(
        invoke($wealthNamedChecks, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $check = arg(argv, 0);
            return (get($check, "actual") == $branch);
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            final temp14 = arg(argv, 0);
            dynamic $star = get(temp14, "star");
            dynamic $chapterSeats = get(temp14, "chapterSeats");
            return <String, dynamic>{"star": $star, "branch": $branch, "chapterSeats": $chapterSeats};
          },
        ],
      );
      dynamic $annualLucunContacts = callFn(v58_ziwei_doujun_months_contacts, <dynamic>[
        $branch,
        <dynamic>[
          <String, dynamic>{"star": "禄存", "branch": get($annual, "lucunBranch")},
        ],
      ]);
      dynamic $changes = <dynamic>[
        <String, dynamic>{
          "layer": "natal",
          "stem": get($basis, "birthStem"),
          "stars": invoke($positions, "transformations", <dynamic>[get($basis, "birthStem")]),
        },
        <String, dynamic>{
          "layer": "yearly",
          "stem": $annualStem,
          "stars": invoke($positions, "transformations", <dynamic>[$annualStem]),
        },
      ];
      dynamic $jiContact = (dynamic self, List argv) {
        final temp15 = arg(argv, 0);
        dynamic $star = get(temp15, "star");
        dynamic $seat = get(temp15, "branch");
        return (truth(($seat == absent))
            ? absent
            : callFn(v58_ziwei_doujun_months_contacts, <dynamic>[
                $branch,
                <dynamic>[
                  <String, dynamic>{"star": $star, "branch": $seat},
                ],
              ]));
      };
      dynamic $jiContacts = (dynamic self, List argv) {
        dynamic $stars = arg(argv, 0);
        return callFn($jiContact, <dynamic>[
          invoke($stars, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "kind") == "忌");
            },
          ]),
        ]);
      };
      dynamic $wuqu = invoke($positions, "major", <dynamic>["武曲"]);
      dynamic $wuquGuard = (truth(($wuqu == absent)) ? absent : ($wuqu == $branch));
      dynamic $wealthWuquChanges = (truth((get($palace, "name") == "财帛"))
          ? invoke($changes, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                final temp16 = arg(argv, 0);
                dynamic $layer = get(temp16, "layer");
                dynamic $stem = get(temp16, "stem");
                dynamic $stars = get(temp16, "stars");
                return invoke(
                  invoke($stars, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return both((get($row, "star") == "武曲"), () => (get($row, "kind") != "忌"));
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      final temp17 = arg(argv, 0);
                      dynamic $kind = get(temp17, "kind");
                      return <String, dynamic>{"layer": $layer, "stem": $stem, "kind": $kind};
                    },
                  ],
                );
              },
            ])
          : <dynamic>[]);
      dynamic $wealthWuquFavorableCandidate = (truth(get($wealthWuquChanges, "length")) ? $wuquGuard : false);
      dynamic $wealthWuquJi = ((truth((get($palace, "name") == "财帛")) && truth(($wuquGuard == true)))
          ? invoke($changes, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                final temp18 = arg(argv, 0);
                dynamic $layer = get(temp18, "layer");
                dynamic $stem = get(temp18, "stem");
                dynamic $stars = get(temp18, "stars");
                return invoke(
                  invoke($stars, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return both((get($row, "star") == "武曲"), () => (get($row, "kind") == "忌"));
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      final temp19 = arg(argv, 0);
                      dynamic $kind = get(temp19, "kind");
                      return <String, dynamic>{"layer": $layer, "stem": $stem, "kind": $kind};
                    },
                  ],
                );
              },
            ])
          : <dynamic>[]);
      dynamic $careerWuquTemple =
          ((truth((get($palace, "name") == "官禄")) &&
              truth((callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>["武曲", $branch]) == "庙")))
          ? $wuquGuard
          : false);
      dynamic $careerCheck = (truth(($careerWuquTemple == false))
          ? <dynamic>[]
          : invoke($changes, "map", <dynamic>[
              (dynamic self, List argv) {
                final temp20 = arg(argv, 0);
                dynamic $layer = get(temp20, "layer");
                dynamic $stem = get(temp20, "stem");
                dynamic $stars = get(temp20, "stars");
                dynamic $favorable = invoke(
                  invoke($stars, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get($row, "kind") != "忌");
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return <String, dynamic>{
                        ...fields($row),
                        "relation": (truth((get($row, "branch") == absent))
                            ? absent
                            : callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[$branch, get($row, "branch")])),
                      };
                    },
                  ],
                );
                dynamic $candidate =
                    (truth(
                      invoke($favorable, "some", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return (get($row, "relation") == "其他");
                        },
                      ]),
                    )
                    ? false
                    : ((truth(($careerWuquTemple == absent)) ||
                              truth(
                                invoke($favorable, "some", <dynamic>[
                                  (dynamic self, List argv) {
                                    dynamic $row = arg(argv, 0);
                                    return (get($row, "relation") == absent);
                                  },
                                ]),
                              ))
                          ? absent
                          : true));
                return <String, dynamic>{"layer": $layer, "stem": $stem, "candidate": $candidate, "stars": $favorable};
                return absent;
              },
            ]));
      dynamic $knownVoids = callFn(v58_ziwei_doujun_months_contacts, <dynamic>[$branch, get($positions, "voids")]);
      dynamic $voidContacts = ((truth(get($knownVoids, "length")) || !truth(get($positions, "voidsIncomplete")))
          ? $knownVoids
          : absent);
      dynamic $knownNatalSha = callFn(v58_ziwei_doujun_months_contacts, <dynamic>[
        $branch,
        get($positions, "natalSha"),
      ]);
      dynamic $natalShaContacts =
          ((truth(get($knownNatalSha, "length")) || !truth(get($positions, "natalShaIncomplete")))
          ? $knownNatalSha
          : absent);
      dynamic $annualShaContacts = callFn(v58_ziwei_doujun_months_contacts, <dynamic>[
        $branch,
        <dynamic>[
          <String, dynamic>{"star": "擎羊", "branch": get($annual, "qingyangBranch")},
          <String, dynamic>{"star": "陀罗", "branch": get($annual, "tuoluoBranch")},
        ],
      ]);
      dynamic $careerTempleYang = both(
        both(
          (get($palace, "name") == "官禄"),
          () => invoke(get($positions, "natalSha"), "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both((get($row, "star") == "擎羊"), () => (get($row, "branch") == $branch));
            },
          ]),
        ),
        () => (callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>["擎羊", $branch]) == "庙"),
      );
      dynamic $careerTempleYangSupport = (truth($careerTempleYang)
          ? invoke($supportContacts, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $contact = arg(argv, 0);
                return (get($contact, "relation") == "守");
              },
            ])
          : absent);
      dynamic $archivedFireBellContacts = both(
        get($positions, "fireBell"),
        () => callFn(v58_ziwei_doujun_months_contacts, <dynamic>[$branch, get($positions, "fireBell")]),
      );
      dynamic $mingFixedFireBellContacts = callFn(v58_ziwei_doujun_months_contacts, <dynamic>[
        $branch,
        get($positions, "quanshuFixedFireBell"),
      ]);
      dynamic $careerTianjiClear = (dynamic self, List argv) {
        dynamic $fireBell = arg(argv, 0);
        return (truth(($careerTianjiWenquCandidate != true))
            ? $careerTianjiWenquCandidate
            : ((truth(get($knownNatalSha, "length")) || truth(maybeGet($fireBell, "length")))
                  ? false
                  : ((truth(get($positions, "natalShaIncomplete")) || truth(($fireBell == absent))) ? absent : true)));
      };
      dynamic $careerTianjiArchiveClearCandidate = callFn($careerTianjiClear, <dynamic>[$archivedFireBellContacts]);
      dynamic $careerTianjiMingClearCandidate = callFn($careerTianjiClear, <dynamic>[$mingFixedFireBellContacts]);
      dynamic $careerTiantong = both(
        (get($palace, "name") == "官禄"),
        () => (callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>["天同", $branch]) == "庙"),
      );
      dynamic $careerTiantongBranch = (truth($careerTiantong) ? invoke($positions, "major", <dynamic>["天同"]) : absent);
      dynamic $careerTiantongMingShaContacts = (truth(($careerTiantongBranch == $branch))
          ? <dynamic>[...valuesOf($knownNatalSha), ...valuesOf($mingFixedFireBellContacts)]
          : absent);
      dynamic $careerTiantongMingClearCandidate = (!truth($careerTiantong)
          ? false
          : (truth(($careerTiantongBranch == absent))
                ? absent
                : ((truth(($careerTiantongBranch != $branch)) ||
                          truth(maybeGet($careerTiantongMingShaContacts, "length")))
                      ? false
                      : (truth(get($positions, "natalShaIncomplete")) ? absent : true))));
      dynamic $boshiHaoContacts = (truth(get($positions, "boshiHao"))
          ? callFn(v58_ziwei_doujun_months_contacts, <dynamic>[
              $branch,
              <dynamic>[
                <String, dynamic>{"star": "大耗", "branch": get($positions, "boshiHao")},
              ],
            ])
          : absent);
      dynamic $suiqianHaoContacts = (truth(get($positions, "suiqianHao"))
          ? callFn(v58_ziwei_doujun_months_contacts, <dynamic>[
              $branch,
              <dynamic>[
                <String, dynamic>{"star": "大耗", "branch": get($positions, "suiqianHao")},
              ],
            ])
          : absent);
      dynamic $natalJiContacts = callFn($jiContacts, <dynamic>[get(get($changes, keyOf(0)), "stars")]);
      dynamic $annualJiContacts = callFn($jiContacts, <dynamic>[get(get($changes, keyOf(1)), "stars")]);
      dynamic $mingGengTaboo = callFn(v30_ziwei_quanshu_quanshuMingTabooStar, <dynamic>["庚"]);
      dynamic $mingGengJiContacts = ((truth((get($basis, "birthStem") == "庚")) || truth(($annualStem == "庚")))
          ? callFn($jiContact, <dynamic>[
              <String, dynamic>{
                "star": $mingGengTaboo,
                "branch": invoke($positions, "major", <dynamic>[$mingGengTaboo]),
              },
            ])
          : absent);
      dynamic $mingNatalGengJiContacts = (truth((get($basis, "birthStem") == "庚")) ? $mingGengJiContacts : absent);
      dynamic $mingAnnualGengJiContacts = (truth(($annualStem == "庚")) ? $mingGengJiContacts : absent);
      dynamic $hao = <dynamic>[
        <String, dynamic>{"label": "本命博士十二神大耗", "rows": $boshiHaoContacts},
        <String, dynamic>{"label": "本命岁前大耗", "rows": $suiqianHaoContacts},
      ];
      dynamic $ji = <dynamic>[
        <String, dynamic>{"label": "生年干化忌", "rows": $natalJiContacts},
        <String, dynamic>{"label": "流年干化忌", "rows": $annualJiContacts},
      ];
      dynamic $mingAdversityGroups = <dynamic>[
        $natalShaContacts,
        $mingFixedFireBellContacts,
        $voidContacts,
        $annualShaContacts,
        (truth((get($basis, "birthStem") == "庚")) ? $mingNatalGengJiContacts : $natalJiContacts),
        (truth(($annualStem == "庚")) ? $mingAnnualGengJiContacts : $annualJiContacts),
      ];
      dynamic $mingDoujunAdversityCandidate = callFn(v58_ziwei_doujun_months_hasContacts, <dynamic>[
        $mingAdversityGroups,
      ]);
      dynamic $mingAdversityIncludingHao = callFn(v58_ziwei_doujun_months_hasContacts, <dynamic>[
        <dynamic>[...valuesOf($mingAdversityGroups), $boshiHaoContacts, $suiqianHaoContacts],
      ]);
      dynamic $mingLuminaryAdversity = (truth((get($palace, "name") == "财帛"))
          ? $mingAdversityIncludingHao
          : $mingDoujunAdversityCandidate);
      dynamic $clearTempleLuminary(dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        dynamic $guard = invoke($templeGuardChecks, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "star") == $star);
          },
        ]);
        if (((!truth($guard) ||
                (truth((get($guard, "branch") != absent)) && truth((get($guard, "branch") != $branch)))) ||
            truth(($mingLuminaryAdversity == true)))) {
          return false;
        }
        return ((truth((get($guard, "branch") == absent)) || truth(($mingLuminaryAdversity == absent)))
            ? absent
            : true);
        return absent;
      }

      dynamic $wealthTiantongTianliangMingClearCandidate =
          (((truth((get($palace, "name") != "财帛")) || truth(($namedPairGuardCandidate == false))) ||
              truth(($mingAdversityIncludingHao == true)))
          ? false
          : ((truth(($namedPairGuardCandidate == absent)) || truth(($mingAdversityIncludingHao == absent)))
                ? absent
                : true));
      dynamic $tianfu = invoke($positions, "major", <dynamic>["天府"]);
      dynamic $tianfuGrade = callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>["天府", $branch]);
      dynamic $tianfuNamedSeat = either(
        (get($palace, "name") == "财帛"),
        () => both((get($palace, "name") == "官禄"), () => ($tianfuGrade == "庙")),
      );
      dynamic $mingTianfuClearCandidate =
          (((!truth($tianfuNamedSeat) || truth(($mingAdversityIncludingHao == true))) ||
              (truth(($tianfu != absent)) && truth(($tianfu != $branch))))
          ? false
          : ((truth(($tianfu == absent)) || truth(($mingAdversityIncludingHao == absent))) ? absent : true));
      dynamic $lianzhenTianxiangGuard = callFn($verifyPairGuard, <dynamic>[
        ((truth(invoke(<dynamic>["财帛", "官禄"], "includes", <dynamic>[get($palace, "name")])) &&
                truth(invoke(get(v58_ziwei_doujun_months_lianzhenTianxiang, "seats"), "includes", <dynamic>[$branch])))
            ? v58_ziwei_doujun_months_lianzhenTianxiang
            : absent),
      ]);
      dynamic $mingLianzhenTianxiangClearCandidate =
          ((truth(($lianzhenTianxiangGuard == false)) || truth(($mingAdversityIncludingHao == true)))
          ? false
          : ((truth(($lianzhenTianxiangGuard == absent)) || truth(($mingAdversityIncludingHao == absent)))
                ? absent
                : true));
      dynamic $voidHaoJiTogether = (truth((get($palace, "name") == "财帛"))
          ? invoke($knownVoids, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $voidStar = arg(argv, 0);
                dynamic $haoLabels = invoke(
                  invoke($hao, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $group = arg(argv, 0);
                      return maybeInvoke(get($group, "rows"), "some", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return (get($row, "branch") == get($voidStar, "branch"));
                        },
                      ]);
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $group = arg(argv, 0);
                      return get($group, "label");
                    },
                  ],
                );
                dynamic $jiStars = invoke($ji, "flatMap", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $group = arg(argv, 0);
                    return invoke(
                      invoke(fallback(get($group, "rows"), () => <dynamic>[]), "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return (get($row, "branch") == get($voidStar, "branch"));
                        },
                      ]),
                      "map",
                      <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return <String, dynamic>{"label": get($group, "label"), "star": get($row, "star")};
                        },
                      ],
                    );
                  },
                ]);
                return ((truth(get($haoLabels, "length")) && truth(get($jiStars, "length")))
                    ? <dynamic>[
                        <String, dynamic>{...fields($voidStar), "haoLabels": $haoLabels, "jiStars": $jiStars},
                      ]
                    : <dynamic>[]);
                return absent;
              },
            ])
          : <dynamic>[]);
      invoke($rows, "push", <dynamic>[
        <String, dynamic>{
          "start": $start,
          "end": $end,
          "data": <String, dynamic>{
            ...fields($common),
            "ready": true,
            "birthMonth": $birthMonth,
            "birthMonthBasis": $birthMonthBasis,
            "birthLeapMonth": $birthLeapMonth,
            "natalAdversityProof": get(v58_ziwei_doujun_months_quanshuDoujunMonthPolicy, "adversityProof"),
            "annualBranch": $annualBranch,
            "doujunBranch": $doujunBranch,
            "branch": $branch,
            "natalName": get($palace, "name"),
            "ziweiBirthAnchorVerified": get($positions, "ziweiBirthAnchorVerified"),
            "palaceIndex": get($palace, "index"),
            "supportContacts": $supportContacts,
            "voidContacts": $voidContacts,
            "voidContactsComplete": (!truth(get($positions, "voidsIncomplete"))),
            "natalShaContacts": $natalShaContacts,
            "natalShaContactsComplete": (!truth(get($positions, "natalShaIncomplete"))),
            "annualShaContacts": $annualShaContacts,
            "archivedFireBellContacts": $archivedFireBellContacts,
            "mingDoujunAdversityCandidate": $mingDoujunAdversityCandidate,
            "mingSolarTempleClearCandidate": callFn($clearTempleLuminary, <dynamic>["太阳"]),
            "mingLunarTempleClearCandidate": callFn($clearTempleLuminary, <dynamic>["太阴"]),
            "boshiHaoContacts": $boshiHaoContacts,
            "suiqianHaoContacts": $suiqianHaoContacts,
            "natalJiContacts": $natalJiContacts,
            "annualJiContacts": $annualJiContacts,
            "mingNatalGengJiContacts": $mingNatalGengJiContacts,
            "mingAnnualGengJiContacts": $mingAnnualGengJiContacts,
            "supportCandidate": callFn(v58_ziwei_doujun_months_hasContacts, <dynamic>[
              <dynamic>[$supportContacts, (truth(get($positions, "supportIncomplete")) ? absent : <dynamic>[])],
            ]),
            "annualLucunContacts": $annualLucunContacts,
            "annualLucunCandidate": relation(get($annualLucunContacts, "length"), ">", 0),
            "jumenTianjiSameSeatCandidate": $jumenTianjiSameSeatCandidate,
            "jumenTianjiSameSeatWitness": (truth(($jumenTianjiSameSeatCandidate == true))
                ? <String, dynamic>{"branch": $branch, "stars": get($positions, "jumenTianji")}
                : absent),
            "namedPairGuardCandidate": $namedPairGuardCandidate,
            "namedPairGuardWitness": ((truth(($namedPairGuardCandidate == true)) && truth($namedPair))
                ? <String, dynamic>{"branch": $branch, "stars": get($namedPair, "stars")}
                : absent),
            "wealthTiantongTianliangMingClearCandidate": $wealthTiantongTianliangMingClearCandidate,
            "mingTianfuClearCandidate": $mingTianfuClearCandidate,
            "mingTianfuClearWitness": (truth(($mingTianfuClearCandidate == true))
                ? <String, dynamic>{"star": "天府", "branch": $branch, "grade": $tianfuGrade}
                : absent),
            "mingLianzhenTianxiangClearCandidate": $mingLianzhenTianxiangClearCandidate,
            "mingLianzhenTianxiangClearWitness": (truth(($mingLianzhenTianxiangClearCandidate == true))
                ? <String, dynamic>{"branch": $branch, "stars": get(v58_ziwei_doujun_months_lianzhenTianxiang, "stars")}
                : absent),
            "wealthNamedGuardCandidate": (truth(relation(get($wealthNamedGuards, "length"), ">", 0))
                ? true
                : (truth(
                        invoke($wealthNamedChecks, "some", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $check = arg(argv, 0);
                            return (get($check, "actual") == absent);
                          },
                        ]),
                      )
                      ? absent
                      : false)),
            "wealthNamedGuards": $wealthNamedGuards,
            "wealthWuquFavorableCandidate": $wealthWuquFavorableCandidate,
            "wealthWuquChanges": (truth(($wealthWuquFavorableCandidate == true)) ? $wealthWuquChanges : <dynamic>[]),
            "wealthWuquJi": $wealthWuquJi,
            "careerWuquLuQuanKeCandidate":
                (truth(
                  invoke($careerCheck, "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get($row, "candidate") == true);
                    },
                  ]),
                )
                ? true
                : (truth(
                        invoke($careerCheck, "some", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $row = arg(argv, 0);
                            return (get($row, "candidate") == absent);
                          },
                        ]),
                      )
                      ? absent
                      : false)),
            "careerWuquGroups": invoke(
              invoke($careerCheck, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "candidate") == true);
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  final temp21 = arg(argv, 0);
                  dynamic $layer = get(temp21, "layer");
                  dynamic $stem = get(temp21, "stem");
                  dynamic $stars = get(temp21, "stars");
                  return <String, dynamic>{"layer": $layer, "stem": $stem, "stars": $stars};
                },
              ],
            ),
            "careerTianjiWenquCandidate": $careerTianjiWenquCandidate,
            "careerTianjiWenqu": $careerTianjiWenqu,
            "quanshuFixedFireBellProfile": v31_ziwei_firebell_positions_quanshuFixedFireBellProfile,
            "careerTianjiArchiveClearCandidate": $careerTianjiArchiveClearCandidate,
            "careerTianjiMingClearCandidate": $careerTianjiMingClearCandidate,
            "careerTianjiCounter": (truth($careerTianjiWenqu)
                ? <String, dynamic>{
                    "natalYangTuo": $natalShaContacts,
                    "annualYangTuo": $annualShaContacts,
                    "archivedFireBell": $archivedFireBellContacts,
                    "mingFixedFireBell": $mingFixedFireBellContacts,
                  }
                : absent),
            "careerTiantongMingClearCandidate": $careerTiantongMingClearCandidate,
            "careerTiantongMingShaContacts": $careerTiantongMingShaContacts,
            "careerTiantongMingClearWitness": (truth(($careerTiantongMingClearCandidate == true))
                ? <String, dynamic>{"star": "天同", "branch": $branch, "grade": "庙"}
                : absent),
            "careerTempleYangSupport": $careerTempleYangSupport,
            "templeSupportContacts": $templeSupportContacts,
            "templeSupportCandidate": (truth(relation(get($templeSupportContacts, "length"), ">", 0))
                ? true
                : (truth(
                        invoke($templeGuardChecks, "some", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $row = arg(argv, 0);
                            return (get($row, "branch") == absent);
                          },
                        ]),
                      )
                      ? absent
                      : false)),
            "shaCandidate": callFn(v58_ziwei_doujun_months_hasContacts, <dynamic>[
              <dynamic>[$voidContacts, $natalShaContacts, $annualShaContacts, $archivedFireBellContacts],
            ]),
            "haoCandidate": callFn(v58_ziwei_doujun_months_hasContacts, <dynamic>[
              invoke($hao, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $group = arg(argv, 0);
                  return get($group, "rows");
                },
              ]),
            ]),
            "jiCandidate": callFn(v58_ziwei_doujun_months_hasContacts, <dynamic>[
              invoke($ji, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $group = arg(argv, 0);
                  return get($group, "rows");
                },
              ]),
            ]),
            "voidHaoJiTogether": $voidHaoJiTogether,
          },
        },
      ]);
    }
    ($start = $end);
  }
  return $rows;
  return absent;
}
