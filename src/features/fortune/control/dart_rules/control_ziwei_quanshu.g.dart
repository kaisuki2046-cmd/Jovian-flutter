// GENERATED from src/features/fortune/control/ziwei-quanshu.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v30_ziwei_quanshu_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v30_ziwei_quanshu_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v30_ziwei_quanshu_mod = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return remainder(plus(remainder($value, 12), 12), 12);
};
dynamic v30_ziwei_quanshu_quanshuMajorStarNames = <dynamic>[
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
dynamic v30_ziwei_quanshu_nanyangMajorOffsets = <dynamic>[
  <String, dynamic>{
    "anchor": "紫微",
    "offsets": <String, dynamic>{"紫微": 0, "天机": (-1), "太阳": (-3), "武曲": (-4), "天同": (-5), "廉贞": (-8)},
  },
  <String, dynamic>{
    "anchor": "天府",
    "offsets": <String, dynamic>{"天府": 0, "太阴": 1, "贪狼": 2, "巨门": 3, "天相": 4, "天梁": 5, "七杀": 6, "破军": 10},
  },
];
dynamic v30_ziwei_quanshu_allStars = (dynamic self, List argv) {
  dynamic $palace = arg(argv, 0);
  return <dynamic>[
    ...valuesOf(get($palace, "majorStars")),
    ...valuesOf(get($palace, "minorStars")),
    ...valuesOf(get($palace, "adjectiveStars")),
  ];
};
dynamic v30_ziwei_quanshu_quanshuZiweiPolicy = <String, dynamic>{
  "profile": "quanshu-limits-source-v1",
  "table": "quanshu-recorded-ren-tianfu-ke-v1",
  "brightness": "quanshu-volume3-explicit-cells-v2-firebell",
  "tianxing": "quanshu-tianxing-month-four-seats-v1",
  "natalBasis": "compatible-archive-with-recomputed-life-lu-yang-tuo",
  "leapPolicy": "volume-two-leap-as-next-month-when-archive-agrees",
  "calendar": "native-lunar-new-year-and-civil-midnight",
};
dynamic v30_ziwei_quanshu_table = <dynamic>[
  <dynamic>["廉贞", "破军", "武曲", "太阳"],
  <dynamic>["天机", "天梁", "紫微", "太阴"],
  <dynamic>["天同", "天机", "文昌", "廉贞"],
  <dynamic>["太阴", "天同", "天机", "巨门"],
  <dynamic>["贪狼", "太阴", "右弼", "天机"],
  <dynamic>["武曲", "贪狼", "天梁", "文曲"],
  <dynamic>["太阳", "武曲", "太阴", "天同"],
  <dynamic>["巨门", "太阳", "文曲", "文昌"],
  <dynamic>["天梁", "紫微", "天府", "武曲"],
  <dynamic>["破军", "巨门", "太阴", "贪狼"],
];
dynamic v30_ziwei_quanshu_qualities = <String, dynamic>{
  "紫微": <String, dynamic>{"庙": "丑未午", "旺": "寅申卯酉巳亥", "平": "子"},
  "天府": <String, dynamic>{"庙": "子丑未寅辰戌", "旺": "午酉", "地": "卯巳申亥"},
  "天相": <String, dynamic>{"庙": "子午丑寅申", "地": "辰戌巳亥未", "陷": "卯酉"},
  "天梁": <String, dynamic>{"庙": "子午寅卯辰戌", "旺": "丑未", "地": "酉", "陷": "申巳亥"},
  "天同": <String, dynamic>{"庙": "巳亥", "旺": "子申", "陷": "午"},
  "天机": <String, dynamic>{"庙": "子午", "旺": "辰酉", "陷": "丑未"},
  "太阳": <String, dynamic>{"庙": "卯", "旺": "寅辰巳午", "陷": "子"},
  "太阴": <String, dynamic>{"庙": "亥子丑", "旺": "寅酉戌", "陷": "卯辰巳"},
  "文昌": <String, dynamic>{"庙": "巳酉丑", "地": "申子辰", "陷": "寅午戌"},
  "文曲": <String, dynamic>{"庙": "巳酉丑", "地": "申子辰", "陷": "寅午戌"},
  "武曲": <String, dynamic>{"庙": "辰戌丑未", "旺": "子午", "平": "巳亥"},
  "贪狼": <String, dynamic>{"庙": "辰戌丑未", "旺": "子午", "陷": "巳亥"},
  "廉贞": <String, dynamic>{"庙": "寅申", "利": "辰戌丑未", "陷": "巳亥"},
  "巨门": <String, dynamic>{"庙": "寅申卯酉", "旺": "子午巳亥", "陷": "辰戌"},
  "七杀": <String, dynamic>{"庙": "辰戌丑未寅申", "旺": "子午卯酉", "平": "巳亥"},
  "破军": <String, dynamic>{"庙": "子午", "旺": "辰戌丑未", "陷": "卯酉"},
  "擎羊": <String, dynamic>{"庙": "辰戌丑未", "陷": "子午卯酉"},
  "陀罗": <String, dynamic>{"庙": "辰戌丑未", "陷": "寅申巳亥"},
  "火星": <String, dynamic>{"庙": "寅午戌", "地": "巳酉丑", "陷": "申子辰"},
  "铃星": <String, dynamic>{"庙": "寅午戌", "地": "巳酉丑", "陷": "申子辰"},
};
dynamic v30_ziwei_quanshu_quanshuBrightness(dynamic self, List argv) {
  dynamic $star = arg(argv, 0);
  dynamic $branch = arg(argv, 1);
  if ((truth((get($branch, "length") != 1)) ||
      !truth(invoke(v30_ziwei_quanshu_branches, "includes", <dynamic>[$branch])))) {
    throw construct(errorFn, <dynamic>["Invalid source branch"]);
  }
  return maybeGet(
    invoke(
      invoke(objectClass, "entries", <dynamic>[
        fallback(get(v30_ziwei_quanshu_qualities, keyOf($star)), () => <String, dynamic>{}),
      ]),
      "find",
      <dynamic>[
        (dynamic self, List argv) {
          final temp1 = valuesOf(arg(argv, 0)).toList();
          dynamic $positions = arg(temp1, 1);
          return invoke($positions, "includes", <dynamic>[$branch]);
        },
      ],
    ),
    keyOf(0),
  );
  return absent;
}

dynamic v30_ziwei_quanshu_quanshuVerifiedMajorPositions(dynamic self, List argv) {
  dynamic $archiveMajor = arg(argv, 0);
  dynamic $ziwei = callFn($archiveMajor, <dynamic>["紫微"]);
  dynamic $tianfu = callFn($archiveMajor, <dynamic>["天府"]);
  dynamic $anchorAgreement = both(
    ($ziwei != absent),
    () =>
        ($tianfu ==
        get(
          v30_ziwei_quanshu_branches,
          keyOf(
            callFn(v30_ziwei_quanshu_mod, <dynamic>[
              (4 - invoke(v30_ziwei_quanshu_branches, "indexOf", <dynamic>[$ziwei])),
            ]),
          ),
        )),
  );
  dynamic $positions = construct(mapFn, <dynamic>[]);
  for (final loop2 in valuesOf(v30_ziwei_quanshu_nanyangMajorOffsets)) {
    final temp3 = loop2;
    dynamic $anchor = get(temp3, "anchor");
    dynamic $offsets = get(temp3, "offsets");
    {
      dynamic $origin = (truth($anchorAgreement) ? callFn($archiveMajor, <dynamic>[$anchor]) : absent);
      for (final loop4 in valuesOf(invoke(objectClass, "entries", <dynamic>[$offsets]))) {
        final temp5 = valuesOf(loop4).toList();
        dynamic $star = arg(temp5, 0);
        dynamic $offset = arg(temp5, 1);
        {
          dynamic $expected = (truth(($origin == absent))
              ? absent
              : get(
                  v30_ziwei_quanshu_branches,
                  keyOf(
                    callFn(v30_ziwei_quanshu_mod, <dynamic>[
                      plus(invoke(v30_ziwei_quanshu_branches, "indexOf", <dynamic>[$origin]), $offset),
                    ]),
                  ),
                ));
          invoke($positions, "set", <dynamic>[
            $star,
            (truth((callFn($archiveMajor, <dynamic>[$star]) == $expected)) ? $expected : absent),
          ]);
        }
      }
    }
  }
  return $positions;
  return absent;
}

dynamic v30_ziwei_quanshu_sharedIdlePalaces = <String, dynamic>{
  "紫微": "子辰亥",
  "天相": "辰戌",
  "七杀": "辰亥",
  "天梁": "酉",
  "天机": "巳",
  "破军": "巳申",
  "武曲": "申",
};
dynamic v30_ziwei_quanshu_quanshuIdlePalace(dynamic self, List argv) {
  dynamic $star = arg(argv, 0);
  dynamic $branch = arg(argv, 1);
  if ((truth((get($branch, "length") != 1)) ||
      !truth(invoke(v30_ziwei_quanshu_branches, "includes", <dynamic>[$branch])))) {
    throw construct(errorFn, <dynamic>["Invalid source branch"]);
  }
  if (truth(($star == "贪狼"))) {
    return <String, dynamic>{
      "volumeTwo": invoke("寅辰", "includes", <dynamic>[$branch]),
      "mingEdition": invoke("寅申", "includes", <dynamic>[$branch]),
    };
  }
  if ((truth(($star == "天梁")) && truth(($branch == "巳")))) {
    return <String, dynamic>{"volumeTwo": true, "mingEdition": absent};
  }
  dynamic $listed =
      (maybeInvoke(get(v30_ziwei_quanshu_sharedIdlePalaces, keyOf($star)), "includes", <dynamic>[$branch]) == true);
  return <String, dynamic>{"volumeTwo": $listed, "mingEdition": $listed};
  return absent;
}

dynamic v30_ziwei_quanshu_quanshuTransformations(dynamic self, List argv) {
  dynamic $stem = arg(argv, 0);
  dynamic $row = (truth((get($stem, "length") == 1))
      ? get(v30_ziwei_quanshu_table, keyOf(invoke(v30_ziwei_quanshu_stems, "indexOf", <dynamic>[$stem])))
      : absent);
  if (!truth($row)) {
    throw construct(errorFn, <dynamic>["Unknown Quanshu transformation stem"]);
  }
  return invoke($row, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $star = arg(argv, 0);
      dynamic $index = arg(argv, 1);
      return <String, dynamic>{
        "star": $star,
        "kind": get(<dynamic>["禄", "权", "科", "忌"], keyOf($index)),
      };
    },
  ]);
  return absent;
}

dynamic v30_ziwei_quanshu_quanshuMingTabooStar(dynamic self, List argv) {
  dynamic $stem = arg(argv, 0);
  return (truth(($stem == "庚"))
      ? "天相"
      : get(
          invoke(callFn(v30_ziwei_quanshu_quanshuTransformations, <dynamic>[$stem]), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "kind") == "忌");
            },
          ]),
          "star",
        ));
  return absent;
}

dynamic v30_ziwei_quanshu_quanshuLuYangTuo(dynamic self, List argv) {
  dynamic $stem = arg(argv, 0);
  if ((truth((get($stem, "length") != 1)) || !truth(invoke(v30_ziwei_quanshu_stems, "includes", <dynamic>[$stem])))) {
    throw construct(errorFn, <dynamic>["Unknown source stem"]);
  }
  dynamic $index = invoke(v30_ziwei_quanshu_branches, "indexOf", <dynamic>[
    get("寅卯巳午巳午申酉亥子", keyOf(invoke(v30_ziwei_quanshu_stems, "indexOf", <dynamic>[$stem]))),
  ]);
  return <String, dynamic>{
    "lucunBranch": get(v30_ziwei_quanshu_branches, keyOf($index)),
    "qingyangBranch": get(v30_ziwei_quanshu_branches, keyOf(callFn(v30_ziwei_quanshu_mod, <dynamic>[plus($index, 1)]))),
    "tuoluoBranch": get(v30_ziwei_quanshu_branches, keyOf(callFn(v30_ziwei_quanshu_mod, <dynamic>[($index - 1)]))),
  };
  return absent;
}

dynamic v30_ziwei_quanshu_quanshuMinorLimit(dynamic self, List argv) {
  dynamic $birthYearBranch = arg(argv, 0);
  dynamic $gender = arg(argv, 1);
  dynamic $ordinal = arg(argv, 2);
  if ((((truth((get($birthYearBranch, "length") != 1)) ||
              !truth(invoke(v30_ziwei_quanshu_branches, "includes", <dynamic>[$birthYearBranch]))) ||
          !truth(invoke(numberFn, "isInteger", <dynamic>[$ordinal]))) ||
      truth(relation($ordinal, "<", 1)))) {
    return absent;
  }
  dynamic $direction = (truth(($gender == "男")) ? 1 : (truth(($gender == "女")) ? (-1) : absent));
  if (truth(($direction == absent))) {
    return absent;
  }
  dynamic $startBranch = get(
    "戌未辰丑",
    keyOf(remainder(invoke(v30_ziwei_quanshu_branches, "indexOf", <dynamic>[$birthYearBranch]), 4)),
  );
  dynamic $branch = get(
    v30_ziwei_quanshu_branches,
    keyOf(
      callFn(v30_ziwei_quanshu_mod, <dynamic>[
        plus(invoke(v30_ziwei_quanshu_branches, "indexOf", <dynamic>[$startBranch]), ($direction * ($ordinal - 1))),
      ]),
    ),
  );
  return <String, dynamic>{
    "startBranch": $startBranch,
    "branch": $branch,
    "ordinal": $ordinal,
    "direction": (truth(($direction == 1)) ? "顺行" : "逆行"),
  };
  return absent;
}

dynamic v30_ziwei_quanshu_lunar = lunarLibrary;
dynamic v30_ziwei_quanshu_quanshuLunarMonthDays(dynamic self, List argv) {
  dynamic $year = arg(argv, 0);
  dynamic $signedMonth = arg(argv, 1);
  return maybeInvoke(
    invoke(get(v30_ziwei_quanshu_lunar, "LunarMonth"), "fromYm", <dynamic>[$year, $signedMonth]),
    "getDayCount",
    <dynamic>[],
  );
  return absent;
}

dynamic v30_ziwei_quanshu_verifyLeapBirthDate(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  final temp6 = get(get($natal, "rawDates"), "lunarDate");
  dynamic $lunarYear = get(temp6, "lunarYear");
  dynamic $lunarMonth = get(temp6, "lunarMonth");
  dynamic $lunarDay = get(temp6, "lunarDay");
  if (((((((truth(relation($lunarYear, "<", 1)) || truth(relation($lunarYear, ">", 9998))) ||
                      truth(($lunarMonth == 12))) ||
                  !truth(invoke(numberFn, "isInteger", <dynamic>[$lunarDay]))) ||
              truth(relation($lunarDay, "<", 1))) ||
          truth((kindOf(get($natal, "solarDate")) != "string"))) ||
      !truth(
        invoke(RegExp("^\\d{4}-\\d{1,2}-\\d{1,2}\$", caseSensitive: true, unicode: true), "test", <dynamic>[
          get($natal, "solarDate"),
        ]),
      ))) {
    return false;
  }
  try {
    dynamic $monthDays = callFn(v30_ziwei_quanshu_quanshuLunarMonthDays, <dynamic>[$lunarYear, (-$lunarMonth)]);
    if ((truth(($monthDays == absent)) || truth(relation($lunarDay, ">", $monthDays)))) {
      return false;
    }
    dynamic $solarDate = invoke(
      invoke(
        invoke(get(v30_ziwei_quanshu_lunar, "Lunar"), "fromYmd", <dynamic>[$lunarYear, (-$lunarMonth), $lunarDay]),
        "getSolar",
        <dynamic>[],
      ),
      "toYmd",
      <dynamic>[],
    );
    return (invoke(invoke(invoke($solarDate, "split", <dynamic>["-"]), "map", <dynamic>[numberFn]), "join", <dynamic>[
          "-",
        ]) ==
        invoke(
          invoke(invoke(get($natal, "solarDate"), "split", <dynamic>["-"]), "map", <dynamic>[numberFn]),
          "join",
          <dynamic>["-"],
        ));
  } catch (caughtError, caughtStack) {
    traceFailure(caughtError, caughtStack);
    {
      return false;
    }
  }
  return absent;
}

dynamic v30_ziwei_quanshu_readQuanshuNatal(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $date = maybeGet(get($natal, "rawDates"), "lunarDate");
  dynamic $chinese = maybeGet(get($natal, "rawDates"), "chineseDate");
  if (((((((((((!truth($date) || !truth(invoke(numberFn, "isInteger", <dynamic>[get($date, "lunarYear")]))) ||
                                      !truth(invoke(numberFn, "isInteger", <dynamic>[get($date, "lunarMonth")]))) ||
                                  truth(relation(get($date, "lunarMonth"), "<", 1))) ||
                              truth(relation(get($date, "lunarMonth"), ">", 12))) ||
                          truth((kindOf(get($date, "isLeap")) != "boolean"))) ||
                      !truth(invoke(arrayFn, "isArray", <dynamic>[get($natal, "palaces")]))) ||
                  truth((get(get($natal, "palaces"), "length") != 12))) ||
              truth(
                (get(
                      construct(setFn, <dynamic>[
                        invoke(get($natal, "palaces"), "map", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $p = arg(argv, 0);
                            return get($p, "index");
                          },
                        ]),
                      ]),
                      "size",
                    ) !=
                    12),
              )) ||
          truth(
            (get(
                  construct(setFn, <dynamic>[
                    invoke(get($natal, "palaces"), "map", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $p = arg(argv, 0);
                        return get($p, "earthlyBranch");
                      },
                    ]),
                  ]),
                  "size",
                ) !=
                12),
          )) ||
      truth(
        invoke(get($natal, "palaces"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $p = arg(argv, 0);
            return either(
              either(
                either(
                  either(
                    either(
                      (!truth(invoke(numberFn, "isInteger", <dynamic>[get($p, "index")]))),
                      () => relation(get($p, "index"), "<", 0),
                    ),
                    () => relation(get($p, "index"), ">", 11),
                  ),
                  () => (get(get($p, "earthlyBranch"), "length") != 1),
                ),
                () =>
                    (get(
                      v30_ziwei_quanshu_branches,
                      keyOf(callFn(v30_ziwei_quanshu_mod, <dynamic>[plus(get($p, "index"), 2)])),
                    ) !=
                    get($p, "earthlyBranch")),
              ),
              () => (!truth(
                invoke(
                  <dynamic>[get($p, "majorStars"), get($p, "minorStars"), get($p, "adjectiveStars")],
                  "every",
                  <dynamic>[get(arrayFn, "isArray")],
                ),
              )),
            );
          },
        ]),
      ))) {
    return <String, dynamic>{"status": "unavailable"};
  }
  if ((truth(get($date, "isLeap")) && !truth(callFn(v30_ziwei_quanshu_verifyLeapBirthDate, <dynamic>[$natal])))) {
    return <String, dynamic>{"status": "unsupported_leap"};
  }
  dynamic $birthStem = maybeGet(maybeGet($chinese, "yearly"), keyOf(0));
  dynamic $birthHour = maybeGet(maybeGet($chinese, "hourly"), keyOf(1));
  if (((((((!truth($birthStem) || !truth($birthHour)) || truth((get($birthStem, "length") != 1))) ||
                  truth((get($birthHour, "length") != 1))) ||
              !truth(invoke(v30_ziwei_quanshu_stems, "includes", <dynamic>[$birthStem]))) ||
          !truth(invoke(v30_ziwei_quanshu_branches, "includes", <dynamic>[$birthHour]))) ||
      truth(
        (get(v30_ziwei_quanshu_stems, keyOf(remainder(plus(remainder((get($date, "lunarYear") - 4), 10), 10), 10))) !=
            $birthStem),
      ))) {
    return <String, dynamic>{"status": "unavailable"};
  }
  dynamic $birthMonth = plus(get($date, "lunarMonth"), callFn(numberFn, <dynamic>[get($date, "isLeap")]));
  dynamic $monthIndex = (plus(2, $birthMonth) - 1);
  dynamic $hourIndex = invoke(v30_ziwei_quanshu_branches, "indexOf", <dynamic>[$birthHour]);
  dynamic $lifeBranch = get(
    v30_ziwei_quanshu_branches,
    keyOf(callFn(v30_ziwei_quanshu_mod, <dynamic>[($monthIndex - $hourIndex)])),
  );
  dynamic $life = invoke(get($natal, "palaces"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "name") == "命宫");
    },
  ]);
  dynamic $migration = invoke(get($natal, "palaces"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "name") == "迁移");
    },
  ]);
  if ((((truth((get($life, "length") != 1)) || truth((get($migration, "length") != 1))) ||
          truth((get(get($life, keyOf(0)), "earthlyBranch") != $lifeBranch))) ||
      truth(
        (get(get($migration, keyOf(0)), "earthlyBranch") !=
            get(
              v30_ziwei_quanshu_branches,
              keyOf(
                callFn(v30_ziwei_quanshu_mod, <dynamic>[
                  plus(invoke(v30_ziwei_quanshu_branches, "indexOf", <dynamic>[$lifeBranch]), 6),
                ]),
              ),
            )),
      ))) {
    return <String, dynamic>{"status": (truth(get($date, "isLeap")) ? "unsupported_leap" : "inconsistent_life")};
  }
  if (truth(get($date, "isLeap"))) {
    dynamic $bodyBranch = get(
      v30_ziwei_quanshu_branches,
      keyOf(callFn(v30_ziwei_quanshu_mod, <dynamic>[plus($monthIndex, $hourIndex)])),
    );
    dynamic $body = invoke(get($natal, "palaces"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $p = arg(argv, 0);
        return (get($p, "isBodyPalace") == true);
      },
    ]);
    if ((((((truth(
                          invoke(get($natal, "palaces"), "some", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $p = arg(argv, 0);
                              return (kindOf(get($p, "isBodyPalace")) != "boolean");
                            },
                          ]),
                        ) ||
                        truth((get($body, "length") != 1))) ||
                    truth((get(get($body, keyOf(0)), "earthlyBranch") != $bodyBranch))) ||
                truth((get($natal, "earthlyBranchOfBodyPalace") != $bodyBranch))) ||
            truth((get($natal, "earthlyBranchOfSoulPalace") != $lifeBranch))) ||
        truth(
          (maybeGet(maybeGet($chinese, "yearly"), keyOf(1)) !=
              get(
                v30_ziwei_quanshu_branches,
                keyOf(callFn(v30_ziwei_quanshu_mod, <dynamic>[(get($date, "lunarYear") - 4)])),
              )),
        ))) {
      return <String, dynamic>{"status": "unsupported_leap"};
    }
  }
  dynamic $sourceStars = callFn(v30_ziwei_quanshu_quanshuLuYangTuo, <dynamic>[$birthStem]);
  for (final loop7 in valuesOf(<dynamic>[
    <dynamic>["禄存", get($sourceStars, "lucunBranch")],
    <dynamic>["擎羊", get($sourceStars, "qingyangBranch")],
    <dynamic>["陀罗", get($sourceStars, "tuoluoBranch")],
  ])) {
    final temp8 = valuesOf(loop7).toList();
    dynamic $star = arg(temp8, 0);
    dynamic $branch = arg(temp8, 1);
    {
      dynamic $placements = invoke(get($natal, "palaces"), "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $p = arg(argv, 0);
          return invoke(
            invoke(callFn(v30_ziwei_quanshu_allStars, <dynamic>[$p]), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $s = arg(argv, 0);
                return (get($s, "name") == $star);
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
      if ((truth((get($placements, "length") != 1)) || truth((get($placements, keyOf(0)) != $branch)))) {
        return <String, dynamic>{"status": "inconsistent_lu_yang_tuo"};
      }
    }
  }
  return <String, dynamic>{
    "status": "ready",
    "birthStem": $birthStem,
    "birthMonth": $birthMonth,
    "birthHour": $birthHour,
    "birthLeapMonth": (truth(get($date, "isLeap")) ? get($date, "lunarMonth") : absent),
    "birthMonthBasis": (truth(get($date, "isLeap")) ? "quanshu-leap-next-month" : "regular-month"),
    "lifeBranch": $lifeBranch,
    "migrationBranch": get(get($migration, keyOf(0)), "earthlyBranch"),
    "birthYear": get($date, "lunarYear"),
    "lifeIndex": get(get($life, keyOf(0)), "index"),
    ...fields($sourceStars),
  };
  return absent;
}

dynamic v30_ziwei_quanshu_quanshuPalaceRelation = (dynamic self, List argv) {
  dynamic $from = arg(argv, 0);
  dynamic $to = arg(argv, 1);
  dynamic $distance = callFn(v30_ziwei_quanshu_mod, <dynamic>[
    (invoke(v30_ziwei_quanshu_branches, "indexOf", <dynamic>[$to]) -
        invoke(v30_ziwei_quanshu_branches, "indexOf", <dynamic>[$from])),
  ]);
  return (truth(($distance == 0))
      ? "守"
      : (truth(($distance == 6)) ? "冲" : ((truth(($distance == 4)) || truth(($distance == 8))) ? "三合" : "其他")));
  return absent;
};
dynamic v30_ziwei_quanshu_jielanDignityProfile = "jielan-volume-two-individual-star-dignity-v1";
dynamic v30_ziwei_quanshu_jielanFallenPalaces = <String, dynamic>{"破军": "卯酉辰戌", "文曲": "寅午戌"};
dynamic v30_ziwei_quanshu_jielanFallenAt(dynamic self, List argv) {
  dynamic $star = arg(argv, 0);
  dynamic $branch = arg(argv, 1);
  return (truth(($branch == absent))
      ? absent
      : both(
          (get($branch, "length") == 1),
          () => invoke(get(v30_ziwei_quanshu_jielanFallenPalaces, keyOf($star)), "includes", <dynamic>[$branch]),
        ));
  return absent;
}

dynamic v30_ziwei_quanshu_quanshuAnnualContext(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $lunarYear = arg(argv, 1);
  dynamic $annualStem = arg(argv, 2);
  dynamic $basis = callFn(v30_ziwei_quanshu_readQuanshuNatal, <dynamic>[$natal]);
  if (truth((get($basis, "status") != "ready"))) {
    return <String, dynamic>{"ready": false, "reason": get($basis, "status")};
  }
  if ((!truth(invoke(numberFn, "isInteger", <dynamic>[$lunarYear])) ||
      truth(
        (get(v30_ziwei_quanshu_stems, keyOf(remainder(plus(remainder(($lunarYear - 4), 10), 10), 10))) != $annualStem),
      ))) {
    return <String, dynamic>{"ready": false, "reason": "inconsistent_annual_stem"};
  }
  dynamic $annual = callFn(v30_ziwei_quanshu_quanshuLuYangTuo, <dynamic>[$annualStem]);
  return <String, dynamic>{
    ...fields($basis),
    "profile": get(v30_ziwei_quanshu_quanshuZiweiPolicy, "profile"),
    "ready": true,
    "lunarYear": $lunarYear,
    "annualStem": $annualStem,
    "annualLucunBranch": get($annual, "lucunBranch"),
    "annualQingyangBranch": get($annual, "qingyangBranch"),
    "annualTuoluoBranch": get($annual, "tuoluoBranch"),
    "annualQingyangLifeRelation": callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[
      get($basis, "lifeBranch"),
      get($annual, "qingyangBranch"),
    ]),
    "annualTuoluoLifeRelation": callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[
      get($basis, "lifeBranch"),
      get($annual, "tuoluoBranch"),
    ]),
    "natalTriadMajorStars": invoke(
      invoke(get($natal, "palaces"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $p = arg(argv, 0);
          return invoke(
            <dynamic>[
              get($basis, "lifeIndex"),
              callFn(v30_ziwei_quanshu_mod, <dynamic>[plus(get($basis, "lifeIndex"), 4)]),
              callFn(v30_ziwei_quanshu_mod, <dynamic>[plus(get($basis, "lifeIndex"), 8)]),
            ],
            "includes",
            <dynamic>[get($p, "index")],
          );
        },
      ]),
      "flatMap",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $p = arg(argv, 0);
          return invoke(get($p, "majorStars"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $s = arg(argv, 0);
              return get($s, "name");
            },
          ]);
        },
      ],
    ),
  };
  return absent;
}

dynamic v30_ziwei_quanshu_quanshuPalaceCondition(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $palaceIndex = arg(argv, 1);
  dynamic $flowName = arg(argv, 2);
  dynamic $basis = callFn(v30_ziwei_quanshu_readQuanshuNatal, <dynamic>[$natal]);
  dynamic $palace = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "index") == $palaceIndex);
    },
  ]);
  if ((truth((get($basis, "status") != "ready")) || !truth($palace))) {
    return <String, dynamic>{"ready": false, "reason": get($basis, "status")};
  }
  dynamic $placements = invoke(
    callFn(v30_ziwei_quanshu_quanshuTransformations, <dynamic>[get($basis, "birthStem")]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $t = arg(argv, 0);
        return <String, dynamic>{
          ...fields($t),
          "indices": invoke(
            invoke(get($natal, "palaces"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $p = arg(argv, 0);
                return invoke(
                  <dynamic>[...valuesOf(get($p, "majorStars")), ...valuesOf(get($p, "minorStars"))],
                  "some",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $s = arg(argv, 0);
                      return (get($s, "name") == get($t, "star"));
                    },
                  ],
                );
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $p = arg(argv, 0);
                return get($p, "index");
              },
            ],
          ),
        };
      },
    ],
  );
  dynamic $area = <dynamic>[
    get($palace, "index"),
    callFn(v30_ziwei_quanshu_mod, <dynamic>[plus(get($palace, "index"), 4)]),
    callFn(v30_ziwei_quanshu_mod, <dynamic>[plus(get($palace, "index"), 6)]),
    callFn(v30_ziwei_quanshu_mod, <dynamic>[plus(get($palace, "index"), 8)]),
  ];
  dynamic $names = invoke(callFn(v30_ziwei_quanshu_allStars, <dynamic>[$palace]), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $s = arg(argv, 0);
      return get($s, "name");
    },
  ]);
  dynamic $graded = invoke(
    invoke($names, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $name = arg(argv, 0);
        return get(v30_ziwei_quanshu_qualities, keyOf($name));
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return <String, dynamic>{
          "star": $star,
          "grade": callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>[$star, get($palace, "earthlyBranch")]),
        };
      },
    ],
  );
  return <String, dynamic>{
    "profile": get(v30_ziwei_quanshu_quanshuZiweiPolicy, "profile"),
    "tableVersion": get(v30_ziwei_quanshu_quanshuZiweiPolicy, "table"),
    "ready": true,
    "branch": get($palace, "earthlyBranch"),
    "palaceIndex": $palaceIndex,
    "flowName": $flowName,
    "natalName": get($palace, "name"),
    "localStarNames": $names,
    "surroundingStarNames": <dynamic>[
      ...valuesOf(
        construct(setFn, <dynamic>[
          invoke(
            invoke(get($natal, "palaces"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $p = arg(argv, 0);
                return invoke($area, "includes", <dynamic>[get($p, "index")]);
              },
            ]),
            "flatMap",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $p = arg(argv, 0);
                return invoke(callFn(v30_ziwei_quanshu_allStars, <dynamic>[$p]), "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $s = arg(argv, 0);
                    return get($s, "name");
                  },
                ]);
              },
            ],
          ),
        ]),
      ),
    ],
    "sourceQualities": $graded,
    "sourceTempleStars": invoke(
      invoke($graded, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $s = arg(argv, 0);
          return (get($s, "grade") == "庙");
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $s = arg(argv, 0);
          return get($s, "star");
        },
      ],
    ),
    "sourceFallenStars": invoke(
      invoke($graded, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $s = arg(argv, 0);
          return (get($s, "grade") == "陷");
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $s = arg(argv, 0);
          return get($s, "star");
        },
      ],
    ),
    "sourceFallenCount": get(
      invoke($graded, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $s = arg(argv, 0);
          return (get($s, "grade") == "陷");
        },
      ]),
      "length",
    ),
    "unknownQualityStars": invoke(
      invoke($graded, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $s = arg(argv, 0);
          return (!truth(get($s, "grade")));
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $s = arg(argv, 0);
          return get($s, "star");
        },
      ],
    ),
    "nativeMaleficNames": invoke($names, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $name = arg(argv, 0);
        return invoke(<dynamic>["擎羊", "陀罗", "火星", "铃星", "地空", "地劫"], "includes", <dynamic>[$name]);
      },
    ]),
    "localNatalTransformationKinds": invoke(
      invoke($placements, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $t = arg(argv, 0);
          return both(
            (get(get($t, "indices"), "length") == 1),
            () => (get(get($t, "indices"), keyOf(0)) == $palaceIndex),
          );
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $t = arg(argv, 0);
          return get($t, "kind");
        },
      ],
    ),
    "localNatalTransformations": invoke(
      invoke($placements, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $t = arg(argv, 0);
          return both(
            (get(get($t, "indices"), "length") == 1),
            () => (get(get($t, "indices"), keyOf(0)) == $palaceIndex),
          );
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $t = arg(argv, 0);
          return plus(plus(get($t, "kind"), ":"), get($t, "star"));
        },
      ],
    ),
    "surroundingNatalTransformations": invoke(
      invoke($placements, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $t = arg(argv, 0);
          return both(
            (get(get($t, "indices"), "length") == 1),
            () => invoke($area, "includes", <dynamic>[get(get($t, "indices"), keyOf(0))]),
          );
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $t = arg(argv, 0);
          return plus(plus(get($t, "kind"), ":"), get($t, "star"));
        },
      ],
    ),
    "unlocatedTransformationStars": invoke(
      invoke($placements, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $t = arg(argv, 0);
          return (get(get($t, "indices"), "length") != 1);
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $t = arg(argv, 0);
          return get($t, "star");
        },
      ],
    ),
    "majorStarNames": invoke($names, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $name = arg(argv, 0);
        return invoke(v30_ziwei_quanshu_quanshuMajorStarNames, "includes", <dynamic>[$name]);
      },
    ]),
    "calendarPolicy": get(v30_ziwei_quanshu_quanshuZiweiPolicy, "calendar"),
  };
  return absent;
}

dynamic v30_ziwei_quanshu_quanshuTianxingCondition(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $palaceIndex = arg(argv, 1);
  dynamic $basis = callFn(v30_ziwei_quanshu_readQuanshuNatal, <dynamic>[$natal]);
  dynamic $palace = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "index") == $palaceIndex);
    },
  ]);
  if ((truth((get($basis, "status") != "ready")) || !truth($palace))) {
    return <String, dynamic>{
      "ready": false,
      "reason": (truth((get($basis, "status") == "ready")) ? "missing_limit_palace" : get($basis, "status")),
    };
  }
  final temp9 = $basis;
  dynamic $birthMonth = get(temp9, "birthMonth");
  dynamic $tianxingBranch = get(
    v30_ziwei_quanshu_branches,
    keyOf(callFn(v30_ziwei_quanshu_mod, <dynamic>[(plus(9, $birthMonth) - 1)])),
  );
  dynamic $placements = invoke(get($natal, "palaces"), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(
        invoke(callFn(v30_ziwei_quanshu_allStars, <dynamic>[$row]), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $star = arg(argv, 0);
            return (get($star, "name") == "天刑");
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            return $row;
          },
        ],
      );
    },
  ]);
  if (((truth((get($placements, "length") != 1)) ||
          truth((get(get($placements, keyOf(0)), "earthlyBranch") != $tianxingBranch))) ||
      !truth(
        invoke(get(get($placements, keyOf(0)), "adjectiveStars"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $star = arg(argv, 0);
            return (get($star, "name") == "天刑");
          },
        ]),
      ))) {
    return <String, dynamic>{"ready": false, "reason": "inconsistent_tianxing"};
  }
  return <String, dynamic>{
    "ready": true,
    "profile": get(v30_ziwei_quanshu_quanshuZiweiPolicy, "tianxing"),
    "tianxingPlacementProof": "quanshu-tianxing-birth-month-adjective-layer-v1",
    "birthMonth": $birthMonth,
    "branch": get($palace, "earthlyBranch"),
    "palaceIndex": $palaceIndex,
    "natalName": get($palace, "name"),
    "tianxingBranch": $tianxingBranch,
    "inLimit": (get($palace, "earthlyBranch") == $tianxingBranch),
    "templeListed": invoke("寅卯酉戌", "includes", <dynamic>[$tianxingBranch]),
    "calendarPolicy": get(v30_ziwei_quanshu_quanshuZiweiPolicy, "calendar"),
  };
  return absent;
}

dynamic v30_ziwei_quanshu_quanshuLunarMidnight(dynamic self, List argv) {
  dynamic $year = arg(argv, 0);
  dynamic $month = arg(argv, 1);
  return invoke(dateFn, "parse", <dynamic>[
    plus(
      invoke(
        invoke(
          invoke(get(v30_ziwei_quanshu_lunar, "Lunar"), "fromYmd", <dynamic>[$year, $month, 1]),
          "getSolar",
          <dynamic>[],
        ),
        "toYmd",
        <dynamic>[],
      ),
      "T00:00:00+08:00",
    ),
  ]);
  return absent;
}

dynamic v30_ziwei_quanshu_quanshuLimitPhase(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $palaceIndex = arg(argv, 1);
  dynamic $nominalAge = arg(argv, 2);
  dynamic $at = arg(argv, 3);
  dynamic $basis = callFn(v30_ziwei_quanshu_readQuanshuNatal, <dynamic>[$natal]);
  dynamic $palace = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "index") == $palaceIndex);
    },
  ]);
  dynamic $range = maybeGet(maybeGet($palace, "decadal"), "range");
  if ((((((truth((get($basis, "status") != "ready")) || !truth($range)) || truth((get($range, "length") != 2))) ||
              !truth(invoke($range, "every", <dynamic>[get(numberFn, "isInteger")]))) ||
          truth(((get($range, keyOf(1)) - get($range, keyOf(0))) != 9))) ||
      !(truth(relation(get($range, keyOf(0)), "<=", $nominalAge)) &&
          truth(relation($nominalAge, "<=", get($range, keyOf(1))))))) {
    return <String, dynamic>{"ready": false};
  }
  dynamic $startYear = (plus(get($basis, "birthYear"), get($range, keyOf(0))) - 1);
  dynamic $start = callFn(v30_ziwei_quanshu_quanshuLunarMidnight, <dynamic>[$startYear, 1]);
  dynamic $end = callFn(v30_ziwei_quanshu_quanshuLunarMidnight, <dynamic>[plus($startYear, 10), 1]);
  if (!(truth(relation($start, "<=", $at)) && truth(relation($at, "<", $end)))) {
    return <String, dynamic>{"ready": false};
  }
  return <String, dynamic>{
    "ready": true,
    "profile": get(v30_ziwei_quanshu_quanshuZiweiPolicy, "profile"),
    "branch": get($palace, "earthlyBranch"),
    "palaceIndex": $palaceIndex,
    "nominalAge": $nominalAge,
    "startAge": get($range, keyOf(0)),
    "endAge": get($range, keyOf(1)),
    "stageStart": invoke(construct(dateFn, <dynamic>[$start]), "toISOString", <dynamic>[]),
    "stageEnd": invoke(construct(dateFn, <dynamic>[$end]), "toISOString", <dynamic>[]),
    "midpoint": invoke(
      construct(dateFn, <dynamic>[
        callFn(v30_ziwei_quanshu_quanshuLunarMidnight, <dynamic>[plus($startYear, 5), 1]),
      ]),
      "toISOString",
      <dynamic>[],
    ),
    "calendarPolicy": get(v30_ziwei_quanshu_quanshuZiweiPolicy, "calendar"),
  };
  return absent;
}
