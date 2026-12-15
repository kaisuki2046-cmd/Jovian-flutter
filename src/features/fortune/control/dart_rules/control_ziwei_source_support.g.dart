// GENERATED from src/features/fortune/control/ziwei-source-support.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v35_ziwei_source_support_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v35_ziwei_source_support_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v35_ziwei_source_support_mod = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return remainder(plus(remainder($value, 12), 12), 12);
};
dynamic v35_ziwei_source_support_major = <dynamic>[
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
dynamic v35_ziwei_source_support_all = (dynamic self, List argv) {
  dynamic $palace = arg(argv, 0);
  return <dynamic>[
    ...valuesOf(get($palace, "majorStars")),
    ...valuesOf(get($palace, "minorStars")),
    ...valuesOf(get($palace, "adjectiveStars")),
  ];
};
dynamic v35_ziwei_source_support_quanshuSupportPolicy = <String, dynamic>{
  "profile": "quanshu-auxiliary-limits-atomic-v1",
  "auxiliary": "hour-xu-reverse-chang-chen-forward-qu;month-chen-forward-fu-xu-reverse-bi",
  "nobles": "source-unordered-pair-bing-ding-hai-xu-not-default-hai-you",
  "rabbitGlyph": "source-mian-read-as-zodiac-rabbit-mao-explicit-reading",
  "relationships": "same-opposite-trine-adjacent-separate-no-rescue-score",
  "namedLimitSupport": "property-sun-ziwei-tianliang-wenqu-with-source-specific-companions",
  "propertySunSplitLimits": "two-limits-aspect-the-property-sun-from-separate-seats-guarded-by-fu-and-bi",
  "propertySunPlacement": "quanshu-nanyangtang-property-sun-two-source-limits-v1",
  "twoLimitGuard": "quanshu-two-source-recomputed-limit-guards-v2",
  "ziweiTrinePairs": "named-fu-xiang-fu-bi-or-chang-qu-both-trine-the-same-actual-ziwei-guarded-limit",
  "wenquPairedLimits": "one-limit-guards-verified-wenqu-and-the-other-guards-an-aspecting-tong-with-both-assistants",
  "namedAuxiliaryLayer": "quanshu-named-auxiliary-layer-v1",
  "calendar": "native-lunar-new-year-and-civil-midnight",
};
dynamic v35_ziwei_source_support_quanshuAuxiliaryPositions(dynamic self, List argv) {
  dynamic $birthMonth = arg(argv, 0);
  dynamic $birthHour = arg(argv, 1);
  dynamic $birthStem = arg(argv, 2);
  if (((((((!truth(invoke(numberFn, "isInteger", <dynamic>[$birthMonth])) || truth(relation($birthMonth, "<", 1))) ||
                      truth(relation($birthMonth, ">", 12))) ||
                  truth((get($birthHour, "length") != 1))) ||
              !truth(invoke(v35_ziwei_source_support_branches, "includes", <dynamic>[$birthHour]))) ||
          truth((get($birthStem, "length") != 1))) ||
      !truth(invoke(v35_ziwei_source_support_stems, "includes", <dynamic>[$birthStem])))) {
    throw construct(errorFn, <dynamic>["Invalid source auxiliary basis"]);
  }
  dynamic $hour = invoke(v35_ziwei_source_support_branches, "indexOf", <dynamic>[$birthHour]);
  dynamic $month = ($birthMonth - 1);
  dynamic $named = <dynamic>[
    <String, dynamic>{
      "star": "文昌",
      "branch": get(
        v35_ziwei_source_support_branches,
        keyOf(callFn(v35_ziwei_source_support_mod, <dynamic>[(10 - $hour)])),
      ),
    },
    <String, dynamic>{
      "star": "文曲",
      "branch": get(
        v35_ziwei_source_support_branches,
        keyOf(callFn(v35_ziwei_source_support_mod, <dynamic>[plus(4, $hour)])),
      ),
    },
    <String, dynamic>{
      "star": "左辅",
      "branch": get(
        v35_ziwei_source_support_branches,
        keyOf(callFn(v35_ziwei_source_support_mod, <dynamic>[plus(4, $month)])),
      ),
    },
    <String, dynamic>{
      "star": "右弼",
      "branch": get(
        v35_ziwei_source_support_branches,
        keyOf(callFn(v35_ziwei_source_support_mod, <dynamic>[(10 - $month)])),
      ),
    },
  ];
  dynamic $noblePair = <dynamic>[
    ...valuesOf(
      get(<dynamic>[
        "丑未",
        "子申",
        "亥戌",
        "亥戌",
        "丑未",
        "子申",
        "丑未",
        "寅午",
        "卯巳",
        "卯巳",
      ], keyOf(invoke(v35_ziwei_source_support_stems, "indexOf", <dynamic>[$birthStem]))),
    ),
  ];
  return <String, dynamic>{"named": $named, "noblePair": $noblePair};
  return absent;
}

dynamic v35_ziwei_source_support_readQuanshuSupportNatal(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $basis = callFn(v30_ziwei_quanshu_readQuanshuNatal, <dynamic>[$natal]);
  if (truth((get($basis, "status") != "ready"))) {
    return <String, dynamic>{"ready": false, "reason": get($basis, "status")};
  }
  final temp1 = $basis;
  dynamic $birthMonth = get(temp1, "birthMonth");
  dynamic $birthHour = get(temp1, "birthHour");
  dynamic $calculated = callFn(v35_ziwei_source_support_quanshuAuxiliaryPositions, <dynamic>[
    $birthMonth,
    $birthHour,
    get($basis, "birthStem"),
  ]);
  dynamic $placements = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    return invoke(get($natal, "palaces"), "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $p = arg(argv, 0);
        return invoke(
          invoke(callFn(v35_ziwei_source_support_all, <dynamic>[$p]), "filter", <dynamic>[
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
  };
  for (final loop2 in valuesOf(get($calculated, "named"))) {
    dynamic $row = loop2;
    {
      dynamic $actual = callFn($placements, <dynamic>[get($row, "star")]);
      if ((truth((get($actual, "length") != 1)) || truth((get($actual, keyOf(0)) != get($row, "branch"))))) {
        return <String, dynamic>{"ready": false, "reason": "inconsistent_source_auxiliary", "star": get($row, "star")};
      }
    }
  }
  dynamic $majors = invoke(v35_ziwei_source_support_major, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $star = arg(argv, 0);
      return invoke(callFn($placements, <dynamic>[$star]), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $branch = arg(argv, 0);
          return <String, dynamic>{"star": $star, "branch": $branch};
        },
      ]);
    },
  ]);
  if (truth(
    invoke(v35_ziwei_source_support_major, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return (get(
              invoke($majors, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "star") == $star);
                },
              ]),
              "length",
            ) !=
            1);
      },
    ]),
  )) {
    return <String, dynamic>{"ready": false, "reason": "incomplete_major_positions"};
  }
  dynamic $archivedNobles = invoke(
    <dynamic>["天魁", "天钺"],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return <String, dynamic>{
          "star": $star,
          "branches": callFn($placements, <dynamic>[$star]),
        };
      },
    ],
  );
  dynamic $archiveKnown = invoke($archivedNobles, "every", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get(get($row, "branches"), "length") == 1);
    },
  ]);
  dynamic $nobleArchiveBranches = (truth($archiveKnown)
      ? invoke($archivedNobles, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get(get($row, "branches"), keyOf(0));
          },
        ])
      : absent);
  dynamic $nobleArchiveState = (!truth($nobleArchiveBranches)
      ? "unavailable"
      : (truth(
              (invoke(
                    invoke(<dynamic>[...valuesOf($nobleArchiveBranches)], "sort", <dynamic>[]),
                    "join",
                    <dynamic>[],
                  ) ==
                  invoke(
                    invoke(<dynamic>[...valuesOf(get($calculated, "noblePair"))], "sort", <dynamic>[]),
                    "join",
                    <dynamic>[],
                  )),
            )
            ? "same_pair"
            : "different_pair"));
  dynamic $sourcePositions = <dynamic>[
    ...valuesOf($majors),
    ...valuesOf(get($calculated, "named")),
    ...valuesOf(
      invoke(get($calculated, "noblePair"), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $branch = arg(argv, 0);
          return <String, dynamic>{"star": "魁钺组", "branch": $branch};
        },
      ]),
    ),
    <String, dynamic>{"star": "禄存", "branch": get($basis, "lucunBranch")},
    <String, dynamic>{"star": "擎羊", "branch": get($basis, "qingyangBranch")},
    <String, dynamic>{"star": "陀罗", "branch": get($basis, "tuoluoBranch")},
  ];
  return <String, dynamic>{
    "ready": true,
    "natalBasis": $basis,
    "birthStem": get($basis, "birthStem"),
    "birthMonth": $birthMonth,
    "birthHour": $birthHour,
    "sourcePositions": $sourcePositions,
    "noblePair": get($calculated, "noblePair"),
    "nobleArchiveBranches": $nobleArchiveBranches,
    "nobleArchiveState": $nobleArchiveState,
    "sourceAuxiliaryQualities": invoke(get($calculated, "named"), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          "grade": callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>[get($row, "star"), get($row, "branch")]),
        };
      },
    ]),
  };
  return absent;
}

dynamic v35_ziwei_source_support_relation = (dynamic self, List argv) {
  dynamic $focus = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  dynamic $distance = callFn(v35_ziwei_source_support_mod, <dynamic>[
    (invoke(v35_ziwei_source_support_branches, "indexOf", <dynamic>[$target]) -
        invoke(v35_ziwei_source_support_branches, "indexOf", <dynamic>[$focus])),
  ]);
  return (truth(($distance == 0))
      ? "守"
      : (truth(($distance == 6))
            ? "冲"
            : ((truth(($distance == 4)) || truth(($distance == 8)))
                  ? "三合"
                  : ((truth(($distance == 1)) || truth(($distance == 11))) ? "邻宫" : "其他"))));
  return absent;
};
dynamic v35_ziwei_source_support_visible = <dynamic>["守", "冲", "三合"];
dynamic v35_ziwei_source_support_assistants = <dynamic>["左辅", "右弼"];
dynamic v35_ziwei_source_support_literaryAssistants = <dynamic>[
  ...valuesOf(v35_ziwei_source_support_assistants),
  "文昌",
  "文曲",
];
dynamic v35_ziwei_source_support_allKnown = (dynamic self, List argv) {
  dynamic $checks = arg(argv, 0);
  return (truth(invoke($checks, "includes", <dynamic>[false]))
      ? false
      : (truth(invoke($checks, "includes", <dynamic>[absent])) ? absent : true));
};
dynamic v35_ziwei_source_support_exactRelation = (dynamic self, List argv) {
  dynamic $rows = arg(argv, 0);
  dynamic $expected = arg(argv, 1);
  return invoke($rows, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (truth((get($row, "relation") == absent)) ? absent : (get($row, "relation") == $expected));
    },
  ]);
};
dynamic v35_ziwei_source_support_tianliangChapterGrade = (dynamic self, List argv) {
  dynamic $branch = arg(argv, 0);
  return (truth(($branch == absent))
      ? absent
      : (truth(invoke("子午卯辰戌丑未寅", "includes", <dynamic>[$branch]))
            ? "庙"
            : (truth(($branch == "酉")) ? "地" : (truth(($branch == "申")) ? "陷" : absent))));
};
dynamic v35_ziwei_source_support_mingTianliangGroups(dynamic self, List argv) {
  dynamic $branch = arg(argv, 0);
  dynamic $helpers = arg(argv, 1);
  dynamic $namedSha = arg(argv, 2);
  dynamic $grade = callFn(v35_ziwei_source_support_tianliangChapterGrade, <dynamic>[$branch]);
  dynamic $clearNamedSha = (truth((maybeGet($namedSha, "length") == 4))
      ? callFn(v35_ziwei_source_support_allKnown, <dynamic>[
          invoke($namedSha, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (truth((get($row, "relation") == absent))
                  ? absent
                  : (!truth(invoke(v35_ziwei_source_support_visible, "includes", <dynamic>[get($row, "relation")]))));
            },
          ]),
        ])
      : absent);
  dynamic $anchor = <dynamic>[(truth(($grade == absent)) ? absent : ($grade == "庙")), $clearNamedSha];
  dynamic $assistantBranch = get(get($helpers, keyOf(0)), "branch");
  dynamic $trines = callFn(v35_ziwei_source_support_allKnown, <dynamic>[
    callFn(v35_ziwei_source_support_exactRelation, <dynamic>[$helpers, "三合"]),
  ]);
  dynamic $trine = callFn(v35_ziwei_source_support_allKnown, <dynamic>[
    <dynamic>[
      ...valuesOf($anchor),
      (truth(($trines == true))
          ? invoke($helpers, "every", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "branch") == $assistantBranch);
              },
            ])
          : $trines),
    ],
  ]);
  dynamic $guardOrTrine = callFn(v35_ziwei_source_support_allKnown, <dynamic>[
    invoke($helpers, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (truth((get($row, "relation") == absent))
            ? absent
            : invoke(<dynamic>["守", "三合"], "includes", <dynamic>[get($row, "relation")]));
      },
    ]),
  ]);
  dynamic $distributed = callFn(v35_ziwei_source_support_allKnown, <dynamic>[
    <dynamic>[
      ...valuesOf($anchor),
      (truth(($guardOrTrine == true))
          ? relation(
              get(
                construct(setFn, <dynamic>[
                  invoke($helpers, "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return get($row, "branch");
                    },
                  ]),
                ]),
                "size",
              ),
              ">",
              1,
            )
          : $guardOrTrine),
    ],
  ]);
  return <String, dynamic>{
    "clearNamedSha": $clearNamedSha,
    "clearTemple": callFn(v35_ziwei_source_support_allKnown, <dynamic>[$anchor]),
    "atSeat": callFn(v35_ziwei_source_support_allKnown, <dynamic>[
      <dynamic>[
        ...valuesOf($anchor),
        ...valuesOf(callFn(v35_ziwei_source_support_exactRelation, <dynamic>[$helpers, "守"])),
      ],
    ]),
    "trine": $trine,
    "distributed": $distributed,
    "trineWitness": (truth(($trine == true))
        ? <String, dynamic>{
            "tianliangBranch": $branch,
            "assistantBranch": $assistantBranch,
            "assistants": $helpers,
            "namedSha": $namedSha,
          }
        : absent),
    "distributedWitness": (truth(($distributed == true))
        ? <String, dynamic>{"tianliangBranch": $branch, "assistants": $helpers, "namedSha": $namedSha}
        : absent),
  };
  return absent;
}

dynamic v35_ziwei_source_support_mingWenquGroups(dynamic self, List argv) {
  dynamic $branch = arg(argv, 0);
  dynamic $tongBranch = arg(argv, 1);
  dynamic $atWenqu = arg(argv, 2);
  dynamic $atTong = arg(argv, 3);
  dynamic $tongRelation = ((truth(($branch == absent)) || truth(($tongBranch == absent)))
      ? absent
      : callFn(v35_ziwei_source_support_relation, <dynamic>[$branch, $tongBranch]));
  dynamic $tongAt = (dynamic self, List argv) {
    dynamic $expected = arg(argv, 0);
    return (truth(($tongRelation == absent)) ? absent : ($tongRelation == $expected));
  };
  dynamic $trine = callFn(v35_ziwei_source_support_allKnown, <dynamic>[
    <dynamic>[
      callFn($tongAt, <dynamic>["三合"]),
      ...valuesOf(callFn(v35_ziwei_source_support_exactRelation, <dynamic>[$atTong, "守"])),
    ],
  ]);
  dynamic $seatedTongTrineAssistants = callFn(v35_ziwei_source_support_allKnown, <dynamic>[
    <dynamic>[
      callFn($tongAt, <dynamic>["守"]),
      ...valuesOf(callFn(v35_ziwei_source_support_exactRelation, <dynamic>[$atTong, "三合"])),
    ],
  ]);
  dynamic $atSeat = callFn(v35_ziwei_source_support_allKnown, <dynamic>[
    <dynamic>[
      callFn($tongAt, <dynamic>["守"]),
      ...valuesOf(callFn(v35_ziwei_source_support_exactRelation, <dynamic>[$atWenqu, "守"])),
    ],
  ]);
  dynamic $togetherInTrine = callFn(v35_ziwei_source_support_allKnown, <dynamic>[
    <dynamic>[
      (truth(($tongRelation == absent)) ? absent : invoke(<dynamic>["守", "三合"], "includes", <dynamic>[$tongRelation])),
      ...valuesOf(
        invoke($atTong, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (truth((get($row, "relation") == absent))
                ? absent
                : invoke(<dynamic>["守", "三合"], "includes", <dynamic>[get($row, "relation")]));
          },
        ]),
      ),
    ],
  ]);
  dynamic $distributed = (truth(($togetherInTrine != true))
      ? $togetherInTrine
      : (!truth(invoke(<dynamic>[$atSeat, $trine, $seatedTongTrineAssistants], "includes", <dynamic>[true]))));
  return <String, dynamic>{
    "atSeat": $atSeat,
    "trine": $trine,
    "seatedTongTrineAssistants": $seatedTongTrineAssistants,
    "distributed": $distributed,
    "distributedWitness": (truth(($distributed == true))
        ? <String, dynamic>{"wenquBranch": $branch, "tongBranch": $tongBranch, "assistants": $atTong}
        : absent),
    "trineWitness": (truth(($trine == true))
        ? <String, dynamic>{"wenquBranch": $branch, "tongBranch": $tongBranch, "assistants": $atTong}
        : absent),
    "seatedTongTrineAssistantsWitness": (truth(($seatedTongTrineAssistants == true))
        ? <String, dynamic>{"wenquBranch": $branch, "tongBranch": $tongBranch, "assistants": $atTong}
        : absent),
  };
  return absent;
}

dynamic v35_ziwei_source_support_quanshuMingGroupsFromVerifiedLimits(dynamic self, List argv) {
  dynamic $limits = arg(argv, 0);
  dynamic $liangBranch = get($limits, "verifiedTianliangBranch");
  dynamic $tongBranch = get(get($limits, "verifiedMajorBranches"), keyOf("天同"));
  dynamic $auxiliary = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    return maybeGet(
      invoke(get($limits, "principalPositions"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "star") == $star);
        },
      ]),
      "branch",
    );
  };
  dynamic $wenquBranch = callFn($auxiliary, <dynamic>["文曲"]);
  dynamic $contacts = (dynamic self, List argv) {
    dynamic $focus = arg(argv, 0);
    dynamic $positions = arg(argv, 1);
    return invoke($positions, "map", <dynamic>[
      (dynamic self, List argv) {
        final temp3 = arg(argv, 0);
        dynamic $star = get(temp3, "star");
        dynamic $branch = get(temp3, "branch");
        return <String, dynamic>{
          "star": $star,
          "branch": $branch,
          "relation": ((truth(($focus == absent)) || truth(($branch == absent)))
              ? absent
              : callFn(v35_ziwei_source_support_relation, <dynamic>[$focus, $branch])),
        };
      },
    ]);
  };
  dynamic $at = (dynamic self, List argv) {
    dynamic $focus = arg(argv, 0);
    dynamic $names = arg(argv, 1);
    return callFn($contacts, <dynamic>[
      $focus,
      invoke($names, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $star = arg(argv, 0);
          return <String, dynamic>{
            "star": $star,
            "branch": callFn($auxiliary, <dynamic>[$star]),
          };
        },
      ]),
    ]);
  };
  return <String, dynamic>{
    "tianliang": callFn(v35_ziwei_source_support_mingTianliangGroups, <dynamic>[
      $liangBranch,
      callFn($at, <dynamic>[$liangBranch, v35_ziwei_source_support_literaryAssistants]),
      callFn($contacts, <dynamic>[
        $liangBranch,
        <dynamic>[...valuesOf(get($limits, "verifiedNatalYangTuo")), ...valuesOf(get($limits, "quanshuFixedFireBell"))],
      ]),
    ]),
    "wenqu": callFn(v35_ziwei_source_support_mingWenquGroups, <dynamic>[
      $wenquBranch,
      $tongBranch,
      callFn($at, <dynamic>[$wenquBranch, v35_ziwei_source_support_assistants]),
      callFn($at, <dynamic>[$tongBranch, v35_ziwei_source_support_assistants]),
    ]),
  };
  return absent;
}

dynamic v35_ziwei_source_support_namedLimitSupport(dynamic self, List argv) {
  dynamic $basis = arg(argv, 0);
  dynamic $natal = arg(argv, 1);
  dynamic $focus = arg(argv, 2);
  dynamic $scope = arg(argv, 3);
  dynamic $lunarYear = arg(argv, 4);
  dynamic $other = arg(argv, 5);
  dynamic $at = (dynamic self, List argv) {
    dynamic $name = arg(argv, 0);
    return get(
      invoke(get($basis, "sourcePositions"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "star") == $name);
        },
      ]),
      "branch",
    );
  };
  dynamic $atAuxiliary = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    dynamic $branch = callFn($at, <dynamic>[$star]);
    return (truth(
          maybeInvoke(
            maybeGet(
              invoke(get($natal, "palaces"), "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $palace = arg(argv, 0);
                  return (get($palace, "earthlyBranch") == $branch);
                },
              ]),
              "minorStars",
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
  };
  dynamic $auxiliaryContacts = (dynamic self, List argv) {
    dynamic $focus = arg(argv, 0);
    dynamic $stars = arg(argv, 1);
    return invoke($stars, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        dynamic $branch = callFn($atAuxiliary, <dynamic>[$star]);
        return <String, dynamic>{
          "star": $star,
          "branch": $branch,
          "relation": ((truth(($focus == absent)) || truth(($branch == absent)))
              ? absent
              : callFn(v35_ziwei_source_support_relation, <dynamic>[$focus, $branch])),
        };
        return absent;
      },
    ]);
  };
  dynamic $confirmedVisible = (dynamic self, List argv) {
    dynamic $rows = arg(argv, 0);
    return callFn(v35_ziwei_source_support_allKnown, <dynamic>[
      invoke($rows, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (truth((get($row, "relation") == absent))
              ? absent
              : invoke(v35_ziwei_source_support_visible, "includes", <dynamic>[get($row, "relation")]));
        },
      ]),
    ]);
  };
  dynamic $someGuard = (dynamic self, List argv) {
    dynamic $rows = arg(argv, 0);
    return (truth(
          invoke($rows, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "relation") == "守");
            },
          ]),
        )
        ? true
        : (truth(
                invoke($rows, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "relation") == absent);
                  },
                ]),
              )
              ? absent
              : false));
  };
  dynamic $birthYear = get(get(get($natal, "rawDates"), "lunarDate"), "lunarYear");
  dynamic $birthYearBranch = get(
    v35_ziwei_source_support_branches,
    keyOf(callFn(v35_ziwei_source_support_mod, <dynamic>[($birthYear - 4)])),
  );
  dynamic $sourceMinor =
      (truth((get(get(get(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1)) == $birthYearBranch))
      ? callFn(v30_ziwei_quanshu_quanshuMinorLimit, <dynamic>[
          $birthYearBranch,
          get($natal, "gender"),
          plus(($lunarYear - $birthYear), 1),
        ])
      : absent);
  dynamic $archiveMinor = (truth(($scope == "minor")) ? $focus : $other);
  dynamic $archiveDecadal = (truth(($scope == "decadal")) ? $focus : $other);
  dynamic $sourceMinorVerified = ((truth($archiveMinor) && truth($sourceMinor))
      ? (get($archiveMinor, "earthlyBranch") == get($sourceMinor, "branch"))
      : absent);
  final temp4 = callFn(v32_ziwei_growth_stages_quanshuLifeBureau, <dynamic>[$natal, get($basis, "natalBasis")]);
  dynamic $verifiedLifeBureau = get(temp4, "verifiedLifeBureau");
  dynamic $sourceDecadal = callFn(v32_ziwei_growth_stages_quanshuDecadalVerification, <dynamic>[
    $natal,
    get($basis, "natalBasis"),
    $archiveDecadal,
    $lunarYear,
    $verifiedLifeBureau,
  ]);
  dynamic $verifiedFocus = ((truth(($scope == "minor")) && truth(($sourceMinorVerified != true))) ? absent : $focus);
  dynamic $verifiedOther = ((truth(($scope == "decadal")) && truth(($sourceMinorVerified != true))) ? absent : $other);
  dynamic $atLimit = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    return both($verifiedFocus, () => (get($verifiedFocus, "earthlyBranch") == $branch));
  };
  dynamic $doubleGuard = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    return callFn(v35_ziwei_source_support_allKnown, <dynamic>[
      <dynamic>[
        (truth((maybeGet($sourceDecadal, "verified") == true)) ? (get($sourceDecadal, "branch") == $branch) : absent),
        (truth(($sourceMinorVerified == true)) ? (maybeGet($sourceMinor, "branch") == $branch) : absent),
      ],
    ]);
  };
  final temp5 = callFn(v29_ziwei_birth_major_anchor_quanshuBirthAnchoredMajorPositions, <dynamic>[
    $natal,
    $verifiedLifeBureau,
    (dynamic self, List argv) {
      dynamic $star = arg(argv, 0);
      dynamic $branch = callFn($at, <dynamic>[$star]);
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
  dynamic $verifiedMajors = get(temp5, "positions");
  dynamic $ziweiBirthAnchorVerified = get(temp5, "ziweiBirthAnchorVerified");
  dynamic $majorContacts = (dynamic self, List argv) {
    dynamic $focus = arg(argv, 0);
    dynamic $stars = arg(argv, 1);
    return invoke($stars, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        dynamic $branch = invoke($verifiedMajors, "get", <dynamic>[$star]);
        return <String, dynamic>{
          "star": $star,
          "branch": $branch,
          "relation": (truth(($branch == absent))
              ? absent
              : callFn(v35_ziwei_source_support_relation, <dynamic>[$focus, $branch])),
        };
        return absent;
      },
    ]);
  };
  dynamic $bothAuxiliaryGuard = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    return callFn(v35_ziwei_source_support_allKnown, <dynamic>[
      invoke(callFn($auxiliaryContacts, <dynamic>[$branch, v35_ziwei_source_support_assistants]), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (truth((get($row, "relation") == absent)) ? absent : (get($row, "relation") == "守"));
        },
      ]),
    ]);
  };
  dynamic $sunBranch = callFn($at, <dynamic>["太阳"]);
  dynamic $sunPalace = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "earthlyBranch") == $sunBranch);
    },
  ]);
  dynamic $propertySeat =
      (truth((get($sunPalace, "index") != remainder(plus(get(get($basis, "natalBasis"), "lifeIndex"), 3), 12)))
      ? false
      : (truth((get($sunPalace, "name") == "田宅")) ? true : absent));
  dynamic $verifiedSun = invoke($verifiedMajors, "get", <dynamic>["太阳"]);
  dynamic $sunAssistants = callFn($auxiliaryContacts, <dynamic>[$verifiedSun, v35_ziwei_source_support_assistants]);
  dynamic $verifiedDecadalBranch = (truth((maybeGet($sourceDecadal, "verified") == true))
      ? get($sourceDecadal, "branch")
      : absent);
  dynamic $verifiedMinorBranch = (truth(($sourceMinorVerified == true)) ? maybeGet($sourceMinor, "branch") : absent);
  dynamic $ownSunLimit = (truth(($scope == "decadal")) ? $verifiedDecadalBranch : $verifiedMinorBranch);
  dynamic $otherSunLimit = (truth(($scope == "decadal")) ? $verifiedMinorBranch : $verifiedDecadalBranch);
  dynamic $ownSunRelation = ((truth($verifiedSun) && truth($ownSunLimit))
      ? callFn(v35_ziwei_source_support_relation, <dynamic>[$verifiedSun, $ownSunLimit])
      : absent);
  dynamic $otherSunRelation = ((truth($verifiedSun) && truth($otherSunLimit))
      ? callFn(v35_ziwei_source_support_relation, <dynamic>[$verifiedSun, $otherSunLimit])
      : absent);
  dynamic $sunBothLimitsMeet = callFn(v35_ziwei_source_support_allKnown, <dynamic>[
    <dynamic>[
      $propertySeat,
      callFn($confirmedVisible, <dynamic>[
        <dynamic>[
          ...valuesOf($sunAssistants),
          <String, dynamic>{"relation": $ownSunRelation},
          <String, dynamic>{"relation": $otherSunRelation},
        ],
      ]),
    ],
  ]);
  dynamic $ownAssistant = (truth($ownSunLimit)
      ? invoke($sunAssistants, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "branch") == $ownSunLimit);
          },
        ])
      : absent);
  dynamic $otherAssistant = (truth($otherSunLimit)
      ? invoke($sunAssistants, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "branch") == $otherSunLimit);
          },
        ])
      : absent);
  dynamic $splitAssistants =
      (((truth($ownAssistant) && truth($otherAssistant)) &&
          truth((get($ownAssistant, "star") != get($otherAssistant, "star"))))
      ? <dynamic>[
          <String, dynamic>{
            "scope": $scope,
            "star": get($ownAssistant, "star"),
            "branch": get($ownAssistant, "branch"),
          },
          <String, dynamic>{
            "scope": (truth(($scope == "decadal")) ? "minor" : "decadal"),
            "star": get($otherAssistant, "star"),
            "branch": get($otherAssistant, "branch"),
          },
        ]
      : absent);
  dynamic $sunGuarded = invoke(<dynamic>[$ownSunRelation, $otherSunRelation], "includes", <dynamic>["守"]);
  dynamic $splitAssistedCandidate = both(
    both($sunBothLimitsMeet, () => (!truth($sunGuarded))),
    () => ($splitAssistants != absent),
  );
  final temp6 = valuesOf(
    callFn($auxiliaryContacts, <dynamic>[
      $verifiedSun,
      <dynamic>["禄存"],
    ]),
  ).toList();
  dynamic $sunLucun = arg(temp6, 0);
  final temp7 = valuesOf(
    callFn($majorContacts, <dynamic>[
      $sunBranch,
      <dynamic>["太阴"],
    ]),
  ).toList();
  dynamic $sunMoon = arg(temp7, 0);
  dynamic $moonGrade = both(
    get($sunMoon, "branch"),
    () => callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>["太阴", get($sunMoon, "branch")]),
  );
  dynamic $sunGrade = callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>["太阳", $sunBranch]);
  dynamic $bright = (dynamic self, List argv) {
    dynamic $grade = arg(argv, 0);
    return (truth(($grade == absent)) ? absent : either(($grade == "庙"), () => ($grade == "旺")));
  };
  dynamic $mingNamedSupport = callFn(v35_ziwei_source_support_allKnown, <dynamic>[
    <dynamic>[
      $sunBothLimitsMeet,
      callFn($bright, <dynamic>[$sunGrade]),
      callFn($bright, <dynamic>[$moonGrade]),
      callFn($confirmedVisible, <dynamic>[
        <dynamic>[$sunLucun, $sunMoon],
      ]),
    ],
  ]);
  dynamic $mingNamedSupportCandidate = callFn(v35_ziwei_source_support_allKnown, <dynamic>[
    <dynamic>[
      $mingNamedSupport,
      callFn($doubleGuard, <dynamic>[$sunBranch]),
    ],
  ]);
  dynamic $partnerTrine = ((truth(($ownSunRelation == absent)) || truth(($otherSunRelation == absent)))
      ? absent
      : either(
          both(($ownSunRelation == "守"), () => ($otherSunRelation == "三合")),
          () => both(($ownSunRelation == "三合"), () => ($otherSunRelation == "守")),
        ));
  dynamic $differentAssistantsAtLimits =
      (truth(
        invoke($sunAssistants, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "branch") == absent);
          },
        ]),
      )
      ? absent
      : ($splitAssistants != absent));
  dynamic $mingNamedPartnerGuardCandidate = callFn(v35_ziwei_source_support_allKnown, <dynamic>[
    <dynamic>[$mingNamedSupport, $partnerTrine, $differentAssistantsAtLimits],
  ]);
  dynamic $propertySun = <String, dynamic>{
    "branch": $sunBranch,
    "natalName": get($sunPalace, "name"),
    "grade": $sunGrade,
    "decadalRelation": (truth(($scope == "decadal")) ? $ownSunRelation : $otherSunRelation),
    "minorRelation": (truth(($scope == "minor")) ? $ownSunRelation : $otherSunRelation),
    "assistants": $sunAssistants,
    "candidate": both($sunBothLimitsMeet, () => $sunGuarded),
    "splitAssistedCandidate": $splitAssistedCandidate,
    "doubleFuBiGuard": callFn(v35_ziwei_source_support_allKnown, <dynamic>[
      <dynamic>[
        $propertySeat,
        (truth(($verifiedSun == absent)) ? absent : true),
        callFn($bothAuxiliaryGuard, <dynamic>[$sunBranch]),
        callFn($doubleGuard, <dynamic>[$sunBranch]),
      ],
    ]),
    "mingNamedSupportCandidate": $mingNamedSupportCandidate,
    "mingNamedPartnerGuardCandidate": $mingNamedPartnerGuardCandidate,
    "mingNamedSupportWitness":
        ((truth(($mingNamedSupportCandidate == true)) || truth(($mingNamedPartnerGuardCandidate == true)))
        ? <String, dynamic>{
            "branch": $sunBranch,
            "sunGrade": $sunGrade,
            "decadalBranch": $verifiedDecadalBranch,
            "minorBranch": $verifiedMinorBranch,
            "assistants": $sunAssistants,
            "lucun": $sunLucun,
            "moon": <String, dynamic>{...fields($sunMoon), "grade": $moonGrade},
          }
        : absent),
    "splitAssistants": (truth(($splitAssistedCandidate == true)) ? $splitAssistants : absent),
  };
  dynamic $ziweiBranch = callFn($at, <dynamic>["紫微"]);
  dynamic $verifiedZiwei = invoke($verifiedMajors, "get", <dynamic>["紫微"]);
  dynamic $ziweiLimitBranch = (truth(($scope == "decadal")) ? $verifiedDecadalBranch : $verifiedMinorBranch);
  dynamic $ziweiAtLimit = ((truth($verifiedZiwei) && truth($ziweiLimitBranch))
      ? ($verifiedZiwei == $ziweiLimitBranch)
      : absent);
  dynamic $ziweiAssistants = callFn($auxiliaryContacts, <dynamic>[$verifiedZiwei, v35_ziwei_source_support_assistants]);
  dynamic $mingFuXiang = callFn($majorContacts, <dynamic>[
    $ziweiBranch,
    <dynamic>["天府", "天相"],
  ]);
  dynamic $ziweiCounter = callFn($majorContacts, <dynamic>[
    $ziweiBranch,
    <dynamic>["七杀", "破军", "贪狼"],
  ]);
  dynamic $candidateTrinePairs = invoke(
    <dynamic>[
      $mingFuXiang,
      $ziweiAssistants,
      callFn($auxiliaryContacts, <dynamic>[
        $verifiedZiwei,
        <dynamic>["文昌", "文曲"],
      ]),
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return <String, dynamic>{
          "pair": $pair,
          "trines": callFn(v35_ziwei_source_support_allKnown, <dynamic>[
            callFn(v35_ziwei_source_support_exactRelation, <dynamic>[$pair, "三合"]),
          ]),
        };
      },
    ],
  );
  dynamic $verifiedTrinePairs = invoke(
    invoke($candidateTrinePairs, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "trines") == true);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "pair");
      },
    ],
  );
  dynamic $trinePairCandidate = both(
    $ziweiAtLimit,
    () => (truth(relation(get($verifiedTrinePairs, "length"), ">", 0))
        ? true
        : (truth(
                invoke($candidateTrinePairs, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "trines") == absent);
                  },
                ]),
              )
              ? absent
              : false)),
  );
  dynamic $knownZiwei = (truth(($verifiedZiwei == $ziweiBranch)) ? true : absent);
  dynamic $ziweiTwoLimitsWithoutThreeSha = callFn(v35_ziwei_source_support_allKnown, <dynamic>[
    <dynamic>[
      $knownZiwei,
      callFn($doubleGuard, <dynamic>[$ziweiBranch]),
      ...valuesOf(
        invoke($ziweiCounter, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (truth((get($row, "relation") == absent))
                ? absent
                : (!truth(invoke(<dynamic>["守", "三合"], "includes", <dynamic>[get($row, "relation")]))));
          },
        ]),
      ),
    ],
  ]);
  dynamic $mingFuXiangDoubleGuard = callFn(v35_ziwei_source_support_allKnown, <dynamic>[
    <dynamic>[
      $ziweiTwoLimitsWithoutThreeSha,
      ...valuesOf(callFn(v35_ziwei_source_support_exactRelation, <dynamic>[$mingFuXiang, "三合"])),
    ],
  ]);
  final temp8 = valuesOf($mingFuXiang).toList();
  dynamic $tianfu = arg(temp8, 0);
  dynamic $tianxiang = arg(temp8, 1);
  dynamic $ziFuSeat = invoke("寅申", "includes", <dynamic>[$ziweiBranch]);
  dynamic $ziXiangSeat = invoke("辰戌", "includes", <dynamic>[$ziweiBranch]);
  dynamic $mingFuXiangSeatAndTrineDoubleGuard = callFn(v35_ziwei_source_support_allKnown, <dynamic>[
    <dynamic>[
      $ziweiTwoLimitsWithoutThreeSha,
      either($ziFuSeat, () => $ziXiangSeat),
      invoke((truth($ziFuSeat) ? "甲庚丁" : "乙甲庚癸"), "includes", <dynamic>[get($basis, "birthStem")]),
      ...valuesOf(
        callFn(v35_ziwei_source_support_exactRelation, <dynamic>[
          <dynamic>[(truth($ziFuSeat) ? $tianfu : $tianxiang)],
          "守",
        ]),
      ),
      ...valuesOf(
        callFn(v35_ziwei_source_support_exactRelation, <dynamic>[
          <dynamic>[(truth($ziFuSeat) ? $tianxiang : $tianfu)],
          "三合",
        ]),
      ),
    ],
  ]);
  dynamic $ziwei = <String, dynamic>{
    "branch": $ziweiBranch,
    "assistants": $ziweiAssistants,
    "counter": $ziweiCounter,
    "trinePairs": (truth(($ziweiAtLimit == true)) ? $verifiedTrinePairs : <dynamic>[]),
    "grade": callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>["紫微", $ziweiBranch]),
    "atLimit": $ziweiAtLimit,
    "candidate": both(
      $ziweiAtLimit,
      () => callFn(v35_ziwei_source_support_allKnown, <dynamic>[
        <dynamic>[
          callFn($confirmedVisible, <dynamic>[$ziweiAssistants]),
          callFn($someGuard, <dynamic>[$ziweiAssistants]),
        ],
      ]),
    ),
    "trinePairCandidate": $trinePairCandidate,
    "doubleFuBiGuard": callFn(v35_ziwei_source_support_allKnown, <dynamic>[
      <dynamic>[
        $knownZiwei,
        callFn($bothAuxiliaryGuard, <dynamic>[$ziweiBranch]),
        callFn($doubleGuard, <dynamic>[$ziweiBranch]),
      ],
    ]),
    "mingFuXiangDoubleGuard": $mingFuXiangDoubleGuard,
    "mingFuXiangWitness": (truth(($mingFuXiangDoubleGuard == true))
        ? <String, dynamic>{"branch": $ziweiBranch, "trines": $mingFuXiang, "counter": $ziweiCounter}
        : absent),
    "mingFuXiangSeatAndTrineDoubleGuard": $mingFuXiangSeatAndTrineDoubleGuard,
    "mingFuXiangSeatAndTrineWitness": (truth(($mingFuXiangSeatAndTrineDoubleGuard == true))
        ? <String, dynamic>{
            "branch": $ziweiBranch,
            "birthStem": get($basis, "birthStem"),
            "atSeat": (truth($ziFuSeat) ? $tianfu : $tianxiang),
            "illuminating": (truth($ziFuSeat) ? $tianxiang : $tianfu),
            "counter": $ziweiCounter,
          }
        : absent),
    "threeShaAtLimit": both(
      $ziweiAtLimit,
      () => callFn(v35_ziwei_source_support_allKnown, <dynamic>[
        invoke($ziweiCounter, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (truth((get($row, "relation") == absent))
                ? absent
                : invoke(<dynamic>["守", "三合"], "includes", <dynamic>[get($row, "relation")]));
          },
        ]),
      ]),
    ),
  };
  dynamic $liangBranch = callFn($at, <dynamic>["天梁"]);
  dynamic $liangAtLimit = callFn($atLimit, <dynamic>[$liangBranch]);
  dynamic $liangAssistants = callFn($auxiliaryContacts, <dynamic>[
    $liangBranch,
    v35_ziwei_source_support_literaryAssistants,
  ]);
  dynamic $chapterGrade = callFn(v35_ziwei_source_support_tianliangChapterGrade, <dynamic>[$liangBranch]);
  dynamic $verseTemple = (truth(invoke("子午寅申", "includes", <dynamic>[$liangBranch])) ? true : absent);
  dynamic $liangYangTuo = callFn($auxiliaryContacts, <dynamic>[
    $liangBranch,
    <dynamic>["擎羊", "陀罗"],
  ]);
  dynamic $fireBell = both(
    $liangAtLimit,
    () => callFn(v31_ziwei_firebell_positions_readQuanshuArchivedFireBell, <dynamic>[
      $natal,
      get(get(get(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1)),
      get($basis, "birthHour"),
    ]),
  );
  dynamic $liangCounter = (truth($fireBell)
      ? <dynamic>[
          ...valuesOf($liangYangTuo),
          ...valuesOf(
            invoke(get($fireBell, "verifiedArchivedFireBell"), "flatMap", <dynamic>[
              (dynamic self, List argv) {
                final temp9 = arg(argv, 0);
                dynamic $star = get(temp9, "star");
                dynamic $branch = get(temp9, "branch");
                return (truth(($branch == absent))
                    ? <dynamic>[]
                    : <dynamic>[
                        <String, dynamic>{
                          "star": plus("归档", $star),
                          "branch": $branch,
                          "relation": callFn(v35_ziwei_source_support_relation, <dynamic>[$liangBranch, $branch]),
                        },
                      ]);
              },
            ]),
          ),
        ]
      : absent);
  dynamic $quanshuFixedCounter =
      ((truth($fireBell) &&
          truth((get(get(get(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1)) == $birthYearBranch)))
      ? <dynamic>[
          ...valuesOf($liangYangTuo),
          ...valuesOf(
            invoke(get($fireBell, "quanshuFixedFireBell"), "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return <String, dynamic>{
                  ...fields($row),
                  "relation": callFn(v35_ziwei_source_support_relation, <dynamic>[$liangBranch, get($row, "branch")]),
                };
              },
            ]),
          ),
        ]
      : absent);
  dynamic $jielanLiangCounter =
      ((truth($fireBell) &&
          truth((get(get(get(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1)) == $birthYearBranch)))
      ? invoke(get($fireBell, "jielanFireBell"), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return <String, dynamic>{
              ...fields($row),
              "relation": callFn(v35_ziwei_source_support_relation, <dynamic>[$liangBranch, get($row, "branch")]),
            };
          },
        ])
      : absent);
  dynamic $jielanFireBellOpposedTrine = (truth(($liangAtLimit != true))
      ? $liangAtLimit
      : both(
          both(
            $jielanLiangCounter,
            () => invoke($jielanLiangCounter, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "relation") == "冲");
              },
            ]),
          ),
          () => invoke($jielanLiangCounter, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "relation") == "三合");
            },
          ]),
        ));
  dynamic $liangGroups = callFn(v35_ziwei_source_support_mingTianliangGroups, <dynamic>[
    $liangBranch,
    $liangAssistants,
    either($quanshuFixedCounter, () => absent),
  ]);
  dynamic $liangTempleTrineGroupAtSeat = callFn(v35_ziwei_source_support_allKnown, <dynamic>[
    <dynamic>[$liangAtLimit, get($liangGroups, "trine")],
  ]);
  dynamic $liangTempleDistributedGroupAtSeat = callFn(v35_ziwei_source_support_allKnown, <dynamic>[
    <dynamic>[$liangAtLimit, get($liangGroups, "distributed")],
  ]);
  dynamic $tianliang = <String, dynamic>{
    "branch": $liangBranch,
    "assistants": $liangAssistants,
    "atLimit": $liangAtLimit,
    "chapterGrade": $chapterGrade,
    "verseTemple": $verseTemple,
    "gradeConflict": both(($verseTemple == true), () => ($chapterGrade == "陷")),
    "summaryGrade": callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>["天梁", $liangBranch]),
    "candidate": callFn(v35_ziwei_source_support_allKnown, <dynamic>[
      <dynamic>[
        $liangAtLimit,
        callFn($confirmedVisible, <dynamic>[$liangAssistants]),
      ],
    ]),
    "mingClearNamedSha": get($liangGroups, "clearNamedSha"),
    "mingClearTemple": get($liangGroups, "clearTemple"),
    "templeSupportAtLimit": callFn(v35_ziwei_source_support_allKnown, <dynamic>[
      <dynamic>[
        $liangAtLimit,
        ($chapterGrade == "庙"),
        callFn($someGuard, <dynamic>[$liangAssistants]),
      ],
    ]),
    "mingTempleGroupAtSeatCandidate": callFn(v35_ziwei_source_support_allKnown, <dynamic>[
      <dynamic>[$liangAtLimit, ($chapterGrade == "庙"), get($liangGroups, "atSeat")],
    ]),
    "mingTempleTrineGroupAtSeatCandidate": $liangTempleTrineGroupAtSeat,
    "mingTempleTrineGroupWitness": (truth(($liangTempleTrineGroupAtSeat == true))
        ? get($liangGroups, "trineWitness")
        : absent),
    "mingTempleDistributedGroupAtSeatCandidate": $liangTempleDistributedGroupAtSeat,
    "mingTempleDistributedGroupWitness": (truth(($liangTempleDistributedGroupAtSeat == true))
        ? get($liangGroups, "distributedWitness")
        : absent),
    "counter": $liangCounter,
    "quanshuFixedCounter": $quanshuFixedCounter,
    "jielanFireBellOpposedTrine": $jielanFireBellOpposedTrine,
    "jielanFireBellWitness": (truth(($jielanFireBellOpposedTrine == true)) ? $jielanLiangCounter : absent),
    "combinedShaAtLimit": callFn(v35_ziwei_source_support_allKnown, <dynamic>[
      <dynamic>[
        $liangAtLimit,
        callFn($confirmedVisible, <dynamic>[$liangYangTuo]),
        (truth((maybeGet($liangCounter, "length") == 4))
            ? callFn(v35_ziwei_source_support_allKnown, <dynamic>[
                <dynamic>[
                  callFn($confirmedVisible, <dynamic>[$liangCounter]),
                  callFn($someGuard, <dynamic>[$liangCounter]),
                ],
              ])
            : absent),
      ],
    ]),
    "quanshuFixedCombinedShaAtLimit": callFn(v35_ziwei_source_support_allKnown, <dynamic>[
      <dynamic>[
        $liangAtLimit,
        callFn($confirmedVisible, <dynamic>[$liangYangTuo]),
        (truth($quanshuFixedCounter)
            ? callFn(v35_ziwei_source_support_allKnown, <dynamic>[
                <dynamic>[
                  callFn($confirmedVisible, <dynamic>[$quanshuFixedCounter]),
                  callFn($someGuard, <dynamic>[$quanshuFixedCounter]),
                ],
              ])
            : absent),
      ],
    ]),
  };
  dynamic $quBranch = callFn($at, <dynamic>["文曲"]);
  dynamic $tongBranch = invoke($verifiedMajors, "get", <dynamic>["天同"]);
  dynamic $tongRelation = (truth(($tongBranch == absent))
      ? absent
      : callFn(v35_ziwei_source_support_relation, <dynamic>[$quBranch, $tongBranch]));
  dynamic $quAssistants = callFn($auxiliaryContacts, <dynamic>[$quBranch, v35_ziwei_source_support_assistants]);
  dynamic $quCompanions = <dynamic>[
    ...valuesOf($quAssistants),
    <String, dynamic>{"star": "天同", "branch": $tongBranch, "relation": $tongRelation},
  ];
  dynamic $tongAssistants = callFn($auxiliaryContacts, <dynamic>[$tongBranch, v35_ziwei_source_support_assistants]);
  dynamic $quGrade = callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>["文曲", $quBranch]);
  dynamic $quChapterGrade = (truth(invoke("午戌", "includes", <dynamic>[$quBranch]))
      ? "陷"
      : (truth(($quBranch == "寅"))
            ? "平"
            : (truth(invoke("巳酉丑", "includes", <dynamic>[$quBranch]))
                  ? "庙"
                  : (truth(invoke("亥卯未", "includes", <dynamic>[$quBranch])) ? "旺" : "地"))));
  dynamic $lianzhen = invoke($verifiedMajors, "get", <dynamic>["廉贞"]);
  dynamic $quCounter = <dynamic>[
    <String, dynamic>{
      "star": "廉贞",
      "branch": $lianzhen,
      "relation": (truth(($lianzhen == absent))
          ? absent
          : callFn(v35_ziwei_source_support_relation, <dynamic>[$quBranch, $lianzhen])),
    },
    ...valuesOf(
      callFn($auxiliaryContacts, <dynamic>[
        $quBranch,
        <dynamic>["陀罗", "擎羊"],
      ]),
    ),
  ];
  dynamic $quAtLimit = callFn($atLimit, <dynamic>[$quBranch]);
  dynamic $atQuLimit = (dynamic self, List argv) {
    dynamic $checks = argv.skip(0).toList();
    return (truth(($quAtLimit == absent))
        ? absent
        : callFn(v35_ziwei_source_support_allKnown, <dynamic>[
            <dynamic>[$quAtLimit, ...valuesOf($checks)],
          ]));
  };
  dynamic $tongSupport = callFn($confirmedVisible, <dynamic>[$tongAssistants]);
  dynamic $counterSeen = callFn($confirmedVisible, <dynamic>[$quCounter]);
  dynamic $quGroups = callFn(v35_ziwei_source_support_mingWenquGroups, <dynamic>[
    $quBranch,
    $tongBranch,
    $quAssistants,
    $tongAssistants,
  ]);
  dynamic $wenquMingGroupAtSeatCandidate = callFn($atQuLimit, <dynamic>[get($quGroups, "atSeat")]);
  dynamic $wenquMingTongTrineAtSeatCandidate = callFn($atQuLimit, <dynamic>[get($quGroups, "trine")]);
  dynamic $wenquMingTongTrineWitness = (truth(($wenquMingTongTrineAtSeatCandidate == true))
      ? get($quGroups, "trineWitness")
      : absent);
  dynamic $wenquMingSeatedTongTrineAssistantsAtSeatCandidate = callFn($atQuLimit, <dynamic>[
    get($quGroups, "seatedTongTrineAssistants"),
  ]);
  dynamic $wenquMingDistributedAtSeatCandidate = callFn($atQuLimit, <dynamic>[get($quGroups, "distributed")]);
  dynamic $changBranch = callFn($at, <dynamic>["文昌"]);
  dynamic $companionsOnAuxiliaryLayer = invoke(
    <dynamic>["文昌", "文曲"],
    "every",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return (callFn($atAuxiliary, <dynamic>[$star]) != absent);
      },
    ],
  );
  dynamic $distinctChangLimit = ($changBranch != $quBranch);
  dynamic $jielanChangQuGuard = callFn($atQuLimit, <dynamic>[
    (truth($companionsOnAuxiliaryLayer) ? true : absent),
    $distinctChangLimit,
    both($verifiedOther, () => (get($verifiedOther, "earthlyBranch") == $changBranch)),
    (truth(($tongRelation == absent))
        ? absent
        : invoke(v35_ziwei_source_support_visible, "includes", <dynamic>[$tongRelation])),
    $tongSupport,
  ]);
  dynamic $jielanChangQuWitness = (truth(($jielanChangQuGuard == true))
      ? <String, dynamic>{
          "wenquBranch": $quBranch,
          "wenchangBranch": $changBranch,
          "wenchangScope": (truth(($scope == "minor")) ? "decadal" : "minor"),
          "tongBranch": $tongBranch,
          "tongRelation": $tongRelation,
          "assistants": $tongAssistants,
        }
      : absent);
  dynamic $chapterFallenCounterAtLimit = callFn($atQuLimit, <dynamic>[($quChapterGrade == "陷"), $counterSeen]);
  final temp10 = get($basis, "natalBasis");
  dynamic $lifeBranch = get(temp10, "lifeBranch");
  dynamic $lifeStars = invoke(
    invoke(
      <dynamic>[...valuesOf($verifiedMajors)],
      "filter",
      <dynamic>[
        (dynamic self, List argv) {
          final temp12 = valuesOf(arg(argv, 0)).toList();
          dynamic $branch = arg(temp12, 1);
          return ($branch == $lifeBranch);
        },
      ],
    ),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp11 = valuesOf(arg(argv, 0)).toList();
        dynamic $star = arg(temp11, 0);
        return <String, dynamic>{
          "star": $star,
          "branch": $lifeBranch,
          "grade": callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>[$star, $lifeBranch]),
        };
      },
    ],
  );
  dynamic $lifeWeak =
      (truth(
        invoke($lifeStars, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "grade") != absent), () => (get($row, "grade") != "陷"));
          },
        ]),
      )
      ? false
      : (((!truth(get($lifeStars, "length")) ||
                    truth(
                      invoke(v35_ziwei_source_support_major, "some", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $star = arg(argv, 0);
                          return (invoke($verifiedMajors, "get", <dynamic>[$star]) == absent);
                        },
                      ]),
                    )) ||
                truth(
                  invoke($lifeStars, "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get($row, "grade") == absent);
                    },
                  ]),
                ))
            ? absent
            : true));
  dynamic $chapterFallenWeakLife = callFn(v35_ziwei_source_support_allKnown, <dynamic>[
    <dynamic>[
      $chapterFallenCounterAtLimit,
      (truth((callFn($atAuxiliary, <dynamic>["文曲"]) == absent)) ? absent : true),
      $lifeWeak,
    ],
  ]);
  dynamic $wenqu = <String, dynamic>{
    "branch": $quBranch,
    "tongBranch": $tongBranch,
    "tongRelation": $tongRelation,
    "grade": $quGrade,
    "chapterGrade": $quChapterGrade,
    "companions": $quCompanions,
    "tongAssistants": $tongAssistants,
    "counter": $quCounter,
    "atLimit": $quAtLimit,
    "mingGroupAtSeatCandidate": $wenquMingGroupAtSeatCandidate,
    "mingTongTrineAtSeatCandidate": $wenquMingTongTrineAtSeatCandidate,
    "mingTongTrineWitness": $wenquMingTongTrineWitness,
    "mingSeatedTongTrineAssistantsAtSeatCandidate": $wenquMingSeatedTongTrineAssistantsAtSeatCandidate,
    "mingSeatedTongTrineAssistantsWitness": (truth(($wenquMingSeatedTongTrineAssistantsAtSeatCandidate == true))
        ? get($quGroups, "seatedTongTrineAssistantsWitness")
        : absent),
    "mingDistributedAtSeatCandidate": $wenquMingDistributedAtSeatCandidate,
    "mingDistributedWitness": (truth(($wenquMingDistributedAtSeatCandidate == true))
        ? get($quGroups, "distributedWitness")
        : absent),
    "candidate": callFn($atQuLimit, <dynamic>[
      callFn($confirmedVisible, <dynamic>[$quCompanions]),
      $tongSupport,
    ]),
    "pairedLimitsCandidate": callFn($atQuLimit, <dynamic>[
      $tongSupport,
      (truth(($tongRelation == absent)) ? absent : invoke(<dynamic>["冲", "三合"], "includes", <dynamic>[$tongRelation])),
      ((truth($verifiedOther) && truth(($tongBranch != absent)))
          ? (get($verifiedOther, "earthlyBranch") == $tongBranch)
          : absent),
    ]),
    "jielanChangQuGuard": $jielanChangQuGuard,
    "jielanChangQuWitness": $jielanChangQuWitness,
    "chapterFallenCounterAtLimit": $chapterFallenCounterAtLimit,
    "chapterFallenWeakLife": $chapterFallenWeakLife,
    "chapterFallenWeakLifeWitness": (truth(($chapterFallenWeakLife == true))
        ? <String, dynamic>{"lifeBranch": $lifeBranch, "lifeStars": $lifeStars, "counter": $quCounter}
        : absent),
    "jielanYinFallenCounterAtLimit": callFn($atQuLimit, <dynamic>[
      ($quBranch == "寅"),
      callFn(v30_ziwei_quanshu_jielanFallenAt, <dynamic>["文曲", $quBranch]),
      $counterSeen,
    ]),
    "fallenCounterAtLimit": callFn($atQuLimit, <dynamic>[($quGrade == "陷"), $counterSeen]),
  };
  return <String, dynamic>{
    "propertySun": $propertySun,
    "ziwei": $ziwei,
    "tianliang": $tianliang,
    "wenqu": $wenqu,
    "sourceDecadal": $sourceDecadal,
    "sourceMinorVerified": $sourceMinorVerified,
    "ziweiBirthAnchorVerified": $ziweiBirthAnchorVerified,
  };
  return absent;
}

dynamic v35_ziwei_source_support_quanshuSupportCondition(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $palaceIndex = arg(argv, 1);
  dynamic $annualIndex = arg(argv, 2);
  dynamic $lunarYear = arg(argv, 3);
  dynamic $scope = arg(argv, 4);
  dynamic $otherIndex = arg(argv, 5);
  dynamic $basis = callFn(v35_ziwei_source_support_readQuanshuSupportNatal, <dynamic>[$natal]);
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
  dynamic $other = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "index") == $otherIndex);
    },
  ]);
  if (!truth(get($basis, "ready"))) {
    return <String, dynamic>{"ready": false, "reason": get($basis, "reason")};
  }
  if ((((((!truth($palace) || !truth($annual)) || !truth(invoke(numberFn, "isInteger", <dynamic>[$lunarYear]))) ||
              !truth(invoke(<dynamic>["decadal", "minor", "yearly"], "includes", <dynamic>[$scope]))) ||
          truth(
            (get($annual, "earthlyBranch") !=
                get(
                  v35_ziwei_source_support_branches,
                  keyOf(callFn(v35_ziwei_source_support_mod, <dynamic>[($lunarYear - 4)])),
                )),
          )) ||
      (truth(($otherIndex != absent)) && !truth($other)))) {
    return <String, dynamic>{"ready": false, "reason": "inconsistent_limit_year_geometry"};
  }
  dynamic $around = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    return <dynamic>[
      ...valuesOf(
        construct(setFn, <dynamic>[
          invoke(
            invoke(get($basis, "sourcePositions"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return invoke(v35_ziwei_source_support_visible, "includes", <dynamic>[
                  callFn(v35_ziwei_source_support_relation, <dynamic>[$branch, get($row, "branch")]),
                ]);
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
        ]),
      ),
    ];
  };
  dynamic $related = invoke(get($basis, "sourcePositions"), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return <String, dynamic>{
        ...fields($row),
        "relation": callFn(v35_ziwei_source_support_relation, <dynamic>[
          get($palace, "earthlyBranch"),
          get($row, "branch"),
        ]),
      };
    },
  ]);
  dynamic $annualStem = get(
    v35_ziwei_source_support_stems,
    keyOf(remainder(plus(remainder(($lunarYear - 4), 10), 10), 10)),
  );
  dynamic $lucun = get(callFn(v30_ziwei_quanshu_quanshuLuYangTuo, <dynamic>[$annualStem]), "lucunBranch");
  dynamic $decadal = (truth(($scope == "decadal")) ? $palace : $other);
  dynamic $namedSupport = (truth(($scope == "yearly"))
      ? absent
      : callFn(v35_ziwei_source_support_namedLimitSupport, <dynamic>[
          $basis,
          $natal,
          $palace,
          $scope,
          $lunarYear,
          $other,
        ]));
  return <String, dynamic>{
    "ready": true,
    "profile": get(v35_ziwei_source_support_quanshuSupportPolicy, "profile"),
    "birthStem": get($basis, "birthStem"),
    "birthMonth": get($basis, "birthMonth"),
    "birthHour": get($basis, "birthHour"),
    "scope": $scope,
    "branch": get($palace, "earthlyBranch"),
    "natalName": get($palace, "name"),
    "palaceIndex": $palaceIndex,
    "lunarYear": $lunarYear,
    "annualStem": $annualStem,
    "annualBranch": get($annual, "earthlyBranch"),
    "annualRelation": callFn(v35_ziwei_source_support_relation, <dynamic>[
      get($palace, "earthlyBranch"),
      get($annual, "earthlyBranch"),
    ]),
    "annualLucunBranch": $lucun,
    "annualLucunRelation": callFn(v35_ziwei_source_support_relation, <dynamic>[get($palace, "earthlyBranch"), $lucun]),
    "otherScope": (truth(($scope == "decadal")) ? "minor" : "decadal"),
    "otherBranch": maybeGet($other, "earthlyBranch"),
    "otherSamePalace": (truth($other) ? (get($other, "index") == get($palace, "index")) : absent),
    "otherAtChenXu": (truth($other) ? invoke("辰戌", "includes", <dynamic>[get($other, "earthlyBranch")]) : absent),
    "sourceLocalStars": invoke(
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
    "sourceOppositeStars": invoke(
      invoke($related, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "relation") == "冲");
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
    "sourceTrineStars": invoke(
      invoke($related, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "relation") == "三合");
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
    "sourceAdjacentStars": invoke(
      invoke($related, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "relation") == "邻宫");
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
    "sourceAreaStars": callFn($around, <dynamic>[get($palace, "earthlyBranch")]),
    "decadalAreaStars": (truth($decadal) ? callFn($around, <dynamic>[get($decadal, "earthlyBranch")]) : absent),
    "sourceAuxiliaryQualities": get($basis, "sourceAuxiliaryQualities"),
    "noblePair": get($basis, "noblePair"),
    "nobleArchiveBranches": get($basis, "nobleArchiveBranches"),
    "nobleArchiveState": get($basis, "nobleArchiveState"),
    "sourceRelations": $related,
    "namedSupport": $namedSupport,
    "ziweiBirthAnchorVerified": maybeGet($namedSupport, "ziweiBirthAnchorVerified"),
    "propertySunPlacementProof": get(v35_ziwei_source_support_quanshuSupportPolicy, "propertySunPlacement"),
    "propertySunCandidate": maybeGet(maybeGet($namedSupport, "propertySun"), "candidate"),
    "propertySunSplitAssistedCandidate": maybeGet(maybeGet($namedSupport, "propertySun"), "splitAssistedCandidate"),
    "propertySunMingNamedSupportCandidate": maybeGet(
      maybeGet($namedSupport, "propertySun"),
      "mingNamedSupportCandidate",
    ),
    "propertySunMingNamedPartnerGuardCandidate": maybeGet(
      maybeGet($namedSupport, "propertySun"),
      "mingNamedPartnerGuardCandidate",
    ),
    "twoLimitGuardProfile": get(v35_ziwei_source_support_quanshuSupportPolicy, "twoLimitGuard"),
    "propertySunDoubleFuBiGuard": maybeGet(maybeGet($namedSupport, "propertySun"), "doubleFuBiGuard"),
    "ziweiDoubleFuBiGuard": maybeGet(maybeGet($namedSupport, "ziwei"), "doubleFuBiGuard"),
    "ziweiMingFuXiangDoubleGuardCandidate": maybeGet(maybeGet($namedSupport, "ziwei"), "mingFuXiangDoubleGuard"),
    "ziweiMingFuXiangSeatAndTrineDoubleGuardCandidate": maybeGet(
      maybeGet($namedSupport, "ziwei"),
      "mingFuXiangSeatAndTrineDoubleGuard",
    ),
    "ziweiSupportCandidate": maybeGet(maybeGet($namedSupport, "ziwei"), "candidate"),
    "ziweiTrinePairCandidate": maybeGet(maybeGet($namedSupport, "ziwei"), "trinePairCandidate"),
    "tianliangSupportCandidate": maybeGet(maybeGet($namedSupport, "tianliang"), "candidate"),
    "wenquSupportCandidate": maybeGet(maybeGet($namedSupport, "wenqu"), "candidate"),
    "tianliangPlainGuardCandidate": maybeGet(maybeGet($namedSupport, "tianliang"), "atLimit"),
    "tianliangTempleSupportCandidate": maybeGet(maybeGet($namedSupport, "tianliang"), "templeSupportAtLimit"),
    "tianliangMingTempleGroupAtSeatCandidate": maybeGet(
      maybeGet($namedSupport, "tianliang"),
      "mingTempleGroupAtSeatCandidate",
    ),
    "tianliangMingTempleTrineGroupAtSeatCandidate": maybeGet(
      maybeGet($namedSupport, "tianliang"),
      "mingTempleTrineGroupAtSeatCandidate",
    ),
    "tianliangMingTempleTrineGroupWitness": maybeGet(
      maybeGet($namedSupport, "tianliang"),
      "mingTempleTrineGroupWitness",
    ),
    "tianliangMingTempleDistributedGroupAtSeatCandidate": maybeGet(
      maybeGet($namedSupport, "tianliang"),
      "mingTempleDistributedGroupAtSeatCandidate",
    ),
    "tianliangMingTempleDistributedGroupWitness": maybeGet(
      maybeGet($namedSupport, "tianliang"),
      "mingTempleDistributedGroupWitness",
    ),
    "tianliangCombinedShaCandidate": maybeGet(maybeGet($namedSupport, "tianliang"), "combinedShaAtLimit"),
    "quanshuFixedFireBellProfile": v31_ziwei_firebell_positions_quanshuFixedFireBellProfile,
    "jielanFireBellProfile": v31_ziwei_firebell_positions_jielanFireBellProfile,
    "jielanDignityProfile": v30_ziwei_quanshu_jielanDignityProfile,
    "tianliangJielanFireBellOpposedTrineCandidate": maybeGet(
      maybeGet($namedSupport, "tianliang"),
      "jielanFireBellOpposedTrine",
    ),
    "tianliangJielanFireBellWitness": maybeGet(maybeGet($namedSupport, "tianliang"), "jielanFireBellWitness"),
    "tianliangQuanshuFixedCombinedShaCandidate": maybeGet(
      maybeGet($namedSupport, "tianliang"),
      "quanshuFixedCombinedShaAtLimit",
    ),
    "wenquPairedLimitsCandidate": maybeGet(maybeGet($namedSupport, "wenqu"), "pairedLimitsCandidate"),
    "wenquMingGroupAtSeatCandidate": maybeGet(maybeGet($namedSupport, "wenqu"), "mingGroupAtSeatCandidate"),
    "wenquMingTongTrineAtSeatCandidate": maybeGet(maybeGet($namedSupport, "wenqu"), "mingTongTrineAtSeatCandidate"),
    "wenquMingTongTrineWitness": maybeGet(maybeGet($namedSupport, "wenqu"), "mingTongTrineWitness"),
    "wenquMingSeatedTongTrineAssistantsAtSeatCandidate": maybeGet(
      maybeGet($namedSupport, "wenqu"),
      "mingSeatedTongTrineAssistantsAtSeatCandidate",
    ),
    "wenquMingSeatedTongTrineAssistantsWitness": maybeGet(
      maybeGet($namedSupport, "wenqu"),
      "mingSeatedTongTrineAssistantsWitness",
    ),
    "wenquMingDistributedAtSeatCandidate": maybeGet(maybeGet($namedSupport, "wenqu"), "mingDistributedAtSeatCandidate"),
    "wenquMingDistributedWitness": maybeGet(maybeGet($namedSupport, "wenqu"), "mingDistributedWitness"),
    "wenquJielanChangQuGuardCandidate": maybeGet(maybeGet($namedSupport, "wenqu"), "jielanChangQuGuard"),
    "wenquJielanChangQuGuardWitness": maybeGet(maybeGet($namedSupport, "wenqu"), "jielanChangQuWitness"),
    "ziweiThreeShaCandidate": maybeGet(maybeGet($namedSupport, "ziwei"), "threeShaAtLimit"),
    "wenquFallenCandidate": maybeGet(maybeGet($namedSupport, "wenqu"), "fallenCounterAtLimit"),
    "wenquChapterFallenCandidate": maybeGet(maybeGet($namedSupport, "wenqu"), "chapterFallenCounterAtLimit"),
    "wenquChapterFallenWeakLifeCandidate": maybeGet(maybeGet($namedSupport, "wenqu"), "chapterFallenWeakLife"),
    "wenquChapterFallenWeakLifeWitness": maybeGet(maybeGet($namedSupport, "wenqu"), "chapterFallenWeakLifeWitness"),
    "wenquJielanYinFallenCandidate": maybeGet(maybeGet($namedSupport, "wenqu"), "jielanYinFallenCounterAtLimit"),
    "wenquJielanYinFallenWitness":
        (truth((maybeGet(maybeGet($namedSupport, "wenqu"), "jielanYinFallenCounterAtLimit") == true))
        ? get(get($namedSupport, "wenqu"), "counter")
        : absent),
    "calendarPolicy": get(v35_ziwei_source_support_quanshuSupportPolicy, "calendar"),
    "geometryOnly": true,
  };
  return absent;
}

dynamic v35_ziwei_source_support_bindQuanshuSupportScopes(dynamic self, List argv) {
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
                      (get($item, "scope") == (truth((get($focus, "scope") == "decadal")) ? "minor" : "decadal")),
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
                    "other": invoke($partners, "find", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $item = arg(argv, 0);
                        return both(
                          relation(get($item, "start"), "<=", $from),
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
