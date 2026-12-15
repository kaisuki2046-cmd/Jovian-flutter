// GENERATED from src/features/fortune/control/ziwei-limit-verse-contacts.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v53_ziwei_limit_verse_contacts_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v53_ziwei_limit_verse_contacts_visible = <dynamic>["守", "冲", "三合"];
dynamic v53_ziwei_limit_verse_contacts_all = (dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  return (truth(invoke($values, "includes", <dynamic>[false]))
      ? false
      : (truth(invoke($values, "includes", <dynamic>[absent])) ? absent : true));
};
dynamic v53_ziwei_limit_verse_contacts_any = (dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  return (truth(invoke($values, "includes", <dynamic>[true]))
      ? true
      : (truth(invoke($values, "includes", <dynamic>[absent])) ? absent : false));
};
dynamic v53_ziwei_limit_verse_contacts_invert = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return (truth(($value == absent)) ? absent : (!truth($value)));
};
dynamic v53_ziwei_limit_verse_contacts_contact = (dynamic self, List argv) {
  dynamic $focus = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  return ((truth($focus) && truth($target))
      ? callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[$focus, $target])
      : absent);
};
dynamic v53_ziwei_limit_verse_contacts_is = (dynamic self, List argv) {
  dynamic $actual = arg(argv, 0);
  dynamic $expected = arg(argv, 1);
  return (truth(($actual == absent)) ? absent : ($actual == $expected));
};
dynamic v53_ziwei_limit_verse_contacts_inArea = (dynamic self, List argv) {
  dynamic $actual = arg(argv, 0);
  return (truth(($actual == absent))
      ? absent
      : invoke(v53_ziwei_limit_verse_contacts_visible, "includes", <dynamic>[$actual]));
};
dynamic v53_ziwei_limit_verse_contacts_inAspect = (dynamic self, List argv) {
  dynamic $actual = arg(argv, 0);
  return (truth(($actual == absent)) ? absent : either(($actual == "冲"), () => ($actual == "三合")));
};
dynamic v53_ziwei_limit_verse_contacts_tongGrades = <String, dynamic>{
  "庙": "巳亥",
  "旺": "子申",
  "陷": "午",
  "利": "寅",
  "和平": "卯辰酉戌",
  "不得地": "丑未",
};
dynamic v53_ziwei_limit_verse_contacts_nanyangReversePairs = <dynamic>["酉巳", "亥卯"];
dynamic v53_ziwei_limit_verse_contacts_quanshuLimitVerseContactPolicy = <String, dynamic>{
  "profile": "quanshu-tong-yin-bell-verse-contacts-v1",
  "period": "same-native-year-and-actual-limit-segments",
  "tong": "volume-two-wu-fall-and-separate-natal-and-year-stem-opposition",
  "tongVoidJi":
      "verified-source-voids-and-independently-located-birth-and-year-stem-ji-recipients-opposing-the-guarded-palace",
  "yin": "volume-three-xu-chen-and-separate-nanyang-commentary-pairs-reachable-in-the-archive",
  "yinFlowYangTuo": "year-stem-yang-tuo-trinal-to-the-same-guarded-reversed-moon",
  "yinFixedSplitLimits": "verified-reverse-moon-at-one-actual-limit-with-separate-nanyang-fire-and-bell-limit-guards",
  "bell": "verified-archive-seat-and-known-named-support",
  "bellTanlang": "actual-bell-limit-with-separate-tanlang-conjunction-and-aspect",
  "bellComparison": v31_ziwei_firebell_positions_jielanFireBellProfile,
  "bellTemple": "volume-three-temple-at-actual-limit-with-tanlang-and-wuqu-or-a-full-named-helper-pair",
  "bellNamedGroups": "volume-two-six-named-companions-with-dual-guard-and-separate-temple-helper-groups",
  "bellAdditionalAid": "volume-three-documented-natal-lucun-horse-literary-stars-and-unordered-noble-pair",
  "principalSeats": "nanyang-ziwei-tianfu-axis-and-four-limit-subjects-plus-the-named-bell-and-tianxiang-companions",
  "jiXiang": "volume-one-named-groups-with-volume-three-grades-and-explicit-opposition",
  "jiLimitEncounters": "actual-tianji-guard-or-distinct-aspecting-limits-with-separate-volume-one-support-groups",
  "xiangIdleLimits": "verified-idle-palace-with-an-actual-guard-or-two-distinct-aspecting-limits",
};
dynamic v53_ziwei_limit_verse_contacts_quanshuLimitVerseContacts(dynamic self, List argv) {
  dynamic $limits = arg(argv, 0);
  if (!truth(get($limits, "ready"))) {
    return <String, dynamic>{"ready": false};
  }
  final temp1 = $limits;
  dynamic $lunarYear = get(temp1, "lunarYear");
  dynamic $annualBranch = get(temp1, "annualBranch");
  dynamic $decadalBranch = get(temp1, "decadalBranch");
  dynamic $minorBranch = get(temp1, "minorBranch");
  dynamic $birthStem = get(temp1, "birthStem");
  dynamic $principalPositions = get(temp1, "principalPositions");
  dynamic $adverse = get(temp1, "adverse");
  dynamic $verifiedDecadal = (truth((maybeGet(get($limits, "sourceDecadal"), "verified") == true))
      ? get(get($limits, "sourceDecadal"), "branch")
      : absent);
  dynamic $verifiedMinor = (truth((maybeGet(get($limits, "sourceMinor"), "verified") == true))
      ? get(get($limits, "sourceMinor"), "branch")
      : absent);
  dynamic $principal = (dynamic self, List argv) {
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
  dynamic $archiveMajor = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    dynamic $position = invoke($principalPositions, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "star") == $star);
      },
    ]);
    return (((truth($position) && truth(hasKey($position, "majorLayerVerified"))) &&
            truth((get($position, "majorLayerVerified") == true)))
        ? get($position, "branch")
        : absent);
    return absent;
  };
  dynamic $ziwei = callFn($archiveMajor, <dynamic>["紫微"]);
  dynamic $tianfu = callFn($archiveMajor, <dynamic>["天府"]);
  dynamic $anchorAgreement = ((truth(($ziwei == absent)) || truth(($tianfu == absent)))
      ? absent
      : ($tianfu ==
            get(
              v53_ziwei_limit_verse_contacts_branches,
              keyOf(
                remainder(
                  plus((4 - invoke(v53_ziwei_limit_verse_contacts_branches, "indexOf", <dynamic>[$ziwei])), 12),
                  12,
                ),
              ),
            )));
  dynamic $seatProof = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    dynamic $anchor = arg(argv, 1);
    dynamic $steps = arg(argv, 2);
    dynamic $archiveBranch = callFn($archiveMajor, <dynamic>[$star]);
    dynamic $anchorBranch = callFn($archiveMajor, <dynamic>[$anchor]);
    dynamic $expectedBranch = ((truth(($anchorBranch == absent)) || truth(($anchorAgreement != true)))
        ? absent
        : get(
            v53_ziwei_limit_verse_contacts_branches,
            keyOf(
              remainder(
                plus(
                  plus(invoke(v53_ziwei_limit_verse_contacts_branches, "indexOf", <dynamic>[$anchorBranch]), $steps),
                  12,
                ),
                12,
              ),
            ),
          ));
    return <String, dynamic>{
      "anchor": $anchor,
      "anchorBranch": $anchorBranch,
      "archiveBranch": $archiveBranch,
      "expectedBranch": $expectedBranch,
      "verified": ((truth(($archiveBranch == absent)) || truth(($expectedBranch == absent)))
          ? absent
          : ($archiveBranch == $expectedBranch)),
    };
    return absent;
  };
  dynamic $luminarySeatProof = (dynamic self, List argv) {
    dynamic $proof = arg(argv, 0);
    dynamic $branch = arg(argv, 1);
    return <String, dynamic>{
      ...fields($proof),
      "verified": ((truth((get($proof, "verified") == true)) && truth(($branch == absent)))
          ? absent
          : get($proof, "verified")),
    };
  };
  dynamic $principalSeatProof = <String, dynamic>{
    "xiang": callFn($seatProof, <dynamic>["天相", "天府", 4]),
    "tong": callFn($seatProof, <dynamic>["天同", "紫微", (-5)]),
    "sun": callFn($luminarySeatProof, <dynamic>[
      callFn($seatProof, <dynamic>["太阳", "紫微", (-3)]),
      get($limits, "verifiedSunBranch"),
    ]),
    "yin": callFn($luminarySeatProof, <dynamic>[
      callFn($seatProof, <dynamic>["太阴", "天府", 1]),
      get($limits, "verifiedTaiyinBranch"),
    ]),
    "lianzhen": callFn($seatProof, <dynamic>["廉贞", "紫微", (-8)]),
    "pojun": callFn($seatProof, <dynamic>["破军", "天府", 10]),
    "wuqu": callFn($seatProof, <dynamic>["武曲", "紫微", (-4)]),
    "tanlang": callFn($seatProof, <dynamic>["贪狼", "天府", 2]),
  };
  dynamic $verifiedBranch = (dynamic self, List argv) {
    final temp2 = arg(argv, 0);
    dynamic $verified = get(temp2, "verified");
    dynamic $archiveBranch = get(temp2, "archiveBranch");
    return ((truth(($verified == true)) && truth((get($limits, "ziweiBirthAnchorVerified") == true)))
        ? $archiveBranch
        : absent);
  };
  dynamic $checkedPrincipal = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    return (truth(invoke(objectClass, "hasOwn", <dynamic>[get($limits, "birthAnchoredMajorBranches"), $star]))
        ? get(get($limits, "birthAnchoredMajorBranches"), keyOf($star))
        : callFn($principal, <dynamic>[$star]));
  };
  dynamic $shaPosition = (dynamic self, List argv) {
    dynamic $group = arg(argv, 0);
    dynamic $star = arg(argv, 1);
    return maybeGet(
      maybeInvoke(
        maybeGet(
          invoke($adverse, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "name") == $group);
            },
          ]),
          "stars",
        ),
        "find",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "star") == $star);
          },
        ],
      ),
      "branch",
    );
  };
  dynamic $sheep = invoke(
    <dynamic>["擎羊", "陀罗"],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return <String, dynamic>{
          "star": $star,
          "branch": callFn($shaPosition, <dynamic>["羊陀", $star]),
        };
      },
    ],
  );
  dynamic $annualStem = get("甲乙丙丁戊己庚辛壬癸", keyOf(remainder(plus(remainder(($lunarYear - 4), 10), 10), 10)));
  dynamic $annual = callFn(v30_ziwei_quanshu_quanshuLuYangTuo, <dynamic>[$annualStem]);
  dynamic $annualSheep = <dynamic>[
    <String, dynamic>{"star": "流年擎羊", "branch": get($annual, "qingyangBranch")},
    <String, dynamic>{"star": "流年陀罗", "branch": get($annual, "tuoluoBranch")},
  ];
  dynamic $fireBell = invoke(
    <dynamic>["火星", "铃星"],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return <String, dynamic>{
          "star": plus("归档", $star),
          "branch": callFn($shaPosition, <dynamic>["归档火铃", $star]),
        };
      },
    ],
  );
  dynamic $fixedFireBell = get($limits, "quanshuFixedFireBell");
  dynamic $toTarget = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    return <String, dynamic>{
      "branch": $branch,
      "annualRelation": callFn(v53_ziwei_limit_verse_contacts_contact, <dynamic>[$branch, $annualBranch]),
      "decadalRelation": callFn(v53_ziwei_limit_verse_contacts_contact, <dynamic>[$branch, $verifiedDecadal]),
      "minorRelation": callFn(v53_ziwei_limit_verse_contacts_contact, <dynamic>[$branch, $verifiedMinor]),
    };
  };
  dynamic $guarded = (dynamic self, List argv) {
    dynamic $row = arg(argv, 0);
    return callFn(v53_ziwei_limit_verse_contacts_any, <dynamic>[
      <dynamic>[
        callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[get($row, "decadalRelation"), "守"]),
        callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[get($row, "minorRelation"), "守"]),
      ],
    ]);
  };
  dynamic $distinctLimitsAspect = (dynamic self, List argv) {
    dynamic $row = arg(argv, 0);
    return callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        callFn(v53_ziwei_limit_verse_contacts_inAspect, <dynamic>[get($row, "decadalRelation")]),
        callFn(v53_ziwei_limit_verse_contacts_inAspect, <dynamic>[get($row, "minorRelation")]),
        ((truth(($verifiedDecadal == absent)) || truth(($verifiedMinor == absent)))
            ? absent
            : ($verifiedDecadal != $verifiedMinor)),
      ],
    ]);
  };
  dynamic $inFocus = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    dynamic $rows = arg(argv, 1);
    return invoke($rows, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          "relation": callFn(v53_ziwei_limit_verse_contacts_contact, <dynamic>[$branch, get($row, "branch")]),
        };
      },
    ]);
  };
  dynamic $namedAt = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    dynamic $names = arg(argv, 1);
    return callFn($inFocus, <dynamic>[
      $branch,
      invoke($names, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $star = arg(argv, 0);
          return <String, dynamic>{
            "star": $star,
            "branch": callFn($checkedPrincipal, <dynamic>[$star]),
          };
        },
      ]),
    ]);
  };
  dynamic $gradeOf = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    dynamic $branch = arg(argv, 1);
    return (truth(($branch == absent))
        ? absent
        : callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>[$star, $branch]));
  };
  dynamic $ji = callFn($toTarget, <dynamic>[
    callFn($principal, <dynamic>["天机"]),
  ]);
  dynamic $jiGrade = callFn($gradeOf, <dynamic>["天机", get($ji, "branch")]);
  dynamic $jiQuestionSongTemple = (truth((get($ji, "branch") == absent))
      ? absent
      : invoke("辰戌子午", "includes", <dynamic>[get($ji, "branch")]));
  dynamic $jiSupport = callFn($namedAt, <dynamic>[
    get($ji, "branch"),
    <dynamic>["天梁", "左辅", "右弼", "文昌", "文曲"],
  ]);
  final temp3 = valuesOf($jiSupport).toList();
  dynamic $jiLiang = arg(temp3, 0);
  dynamic $jiTongChangQu = callFn($namedAt, <dynamic>[
    get($ji, "branch"),
    <dynamic>["天同", "文昌", "文曲"],
  ]);
  dynamic $jiBothLimitsAspect = callFn($distinctLimitsAspect, <dynamic>[$ji]);
  dynamic $jiEncounter = callFn(v53_ziwei_limit_verse_contacts_any, <dynamic>[
    <dynamic>[
      callFn($guarded, <dynamic>[$ji]),
      $jiBothLimitsAspect,
    ],
  ]);
  dynamic $jiSha = callFn($inFocus, <dynamic>[
    get($ji, "branch"),
    <dynamic>[...valuesOf($sheep), ...valuesOf($fireBell)],
  ]);
  dynamic $jiMingFixedSha = callFn($inFocus, <dynamic>[
    get($ji, "branch"),
    <dynamic>[...valuesOf($sheep), ...valuesOf($fixedFireBell)],
  ]);
  dynamic $jiWithFourSha = (dynamic self, List argv) {
    dynamic $contacts = arg(argv, 0);
    return callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        (truth(($jiGrade == absent)) ? absent : ($jiGrade == "陷")),
        ...valuesOf(
          invoke($contacts, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v53_ziwei_limit_verse_contacts_inArea, <dynamic>[get($row, "relation")]);
            },
          ]),
        ),
        callFn(v53_ziwei_limit_verse_contacts_any, <dynamic>[
          invoke($contacts, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[get($row, "relation"), "冲"]);
            },
          ]),
        ]),
      ],
    ]);
  };
  dynamic $jiFourSha = callFn($jiWithFourSha, <dynamic>[$jiSha]);
  dynamic $xiang = callFn($toTarget, <dynamic>[
    callFn($verifiedBranch, <dynamic>[get($principalSeatProof, "xiang")]),
  ]);
  dynamic $xiangGrade = callFn($gradeOf, <dynamic>["天相", get($xiang, "branch")]);
  dynamic $xiangSupport = callFn($namedAt, <dynamic>[
    get($xiang, "branch"),
    <dynamic>["左辅", "右弼"],
  ]);
  dynamic $xiangGrowth = (truth((get($xiang, "branch") == absent)) ? absent : get($limits, "xiangGrowth"));
  dynamic $xiangIdle = (truth((get($xiang, "branch") == absent))
      ? absent
      : get(callFn(v30_ziwei_quanshu_quanshuIdlePalace, <dynamic>["天相", get($xiang, "branch")]), "volumeTwo"));
  dynamic $xiangIdleBothLimitsAspectCandidate = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
    <dynamic>[
      $xiangIdle,
      callFn($distinctLimitsAspect, <dynamic>[$xiang]),
    ],
  ]);
  dynamic $xiangGrowthStage = (truth(($xiangGrowth == absent))
      ? absent
      : invoke(<dynamic>["长生", "帝旺"], "includes", <dynamic>[get($xiangGrowth, "phase")]));
  dynamic $xiangLianPo = callFn($namedAt, <dynamic>[
    get($xiang, "branch"),
    <dynamic>["廉贞", "破军"],
  ]);
  dynamic $xiangWuTan = callFn($namedAt, <dynamic>[
    get($xiang, "branch"),
    <dynamic>["武曲", "贪狼"],
  ]);
  dynamic $xiangYangTuo = callFn($inFocus, <dynamic>[get($xiang, "branch"), get($limits, "verifiedNatalYangTuo")]);
  dynamic $xiangFireBell = callFn($inFocus, <dynamic>[get($xiang, "branch"), $fireBell]);
  dynamic $xiangQuanshuFixedFireBell = callFn($inFocus, <dynamic>[get($xiang, "branch"), $fixedFireBell]);
  dynamic $xiangIsFallen = (truth(($xiangGrade == absent)) ? absent : ($xiangGrade == "陷"));
  dynamic $xiangLianPoYangTuo = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
    <dynamic>[
      $xiangIsFallen,
      ...valuesOf(
        invoke($xiangLianPo, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[get($row, "relation"), "冲"]);
          },
        ]),
      ),
      ...valuesOf(
        invoke($xiangYangTuo, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v53_ziwei_limit_verse_contacts_inArea, <dynamic>[get($row, "relation")]);
          },
        ]),
      ),
    ],
  ]);
  dynamic $xiangOpposed = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
    <dynamic>[
      $xiangIsFallen,
      callFn(v53_ziwei_limit_verse_contacts_any, <dynamic>[
        invoke($xiangFireBell, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[get($row, "relation"), "冲"]);
          },
        ]),
      ]),
    ],
  ]);
  dynamic $xiangQuanshuFixedOpposed = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
    <dynamic>[
      $xiangIsFallen,
      callFn(v53_ziwei_limit_verse_contacts_any, <dynamic>[
        invoke($xiangQuanshuFixedFireBell, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[get($row, "relation"), "冲"]);
          },
        ]),
      ]),
    ],
  ]);
  dynamic $xiangMingYang = invoke($xiangYangTuo, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "star") == "擎羊");
    },
  ]);
  dynamic $xiangMingYangAtVerifiedLimitCandidate = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
    <dynamic>[
      callFn($guarded, <dynamic>[$xiang]),
      callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[maybeGet($xiangMingYang, "relation"), "守"]),
    ],
  ]);
  dynamic $xiangMingYangFireBellCandidate = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
    <dynamic>[
      $xiangMingYangAtVerifiedLimitCandidate,
      ...valuesOf(
        invoke($xiangQuanshuFixedFireBell, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v53_ziwei_limit_verse_contacts_inArea, <dynamic>[get($row, "relation")]);
          },
        ]),
      ),
    ],
  ]);
  dynamic $xiangDoubleGuardCandidate = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
    <dynamic>[
      callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[get($xiang, "decadalRelation"), "守"]),
      callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[get($xiang, "minorRelation"), "守"]),
    ],
  ]);
  dynamic $xiangIdleMingClearDoubleGuardCandidate = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
    <dynamic>[
      $xiangDoubleGuardCandidate,
      $xiangIdle,
      ...valuesOf(
        invoke($xiangYangTuo, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v53_ziwei_limit_verse_contacts_invert, <dynamic>[
              callFn(v53_ziwei_limit_verse_contacts_inArea, <dynamic>[get($row, "relation")]),
            ]);
          },
        ]),
      ),
      ...valuesOf(
        invoke($xiangQuanshuFixedFireBell, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v53_ziwei_limit_verse_contacts_invert, <dynamic>[
              callFn(v53_ziwei_limit_verse_contacts_inArea, <dynamic>[get($row, "relation")]),
            ]);
          },
        ]),
      ),
    ],
  ]);
  dynamic $tong = callFn($toTarget, <dynamic>[
    callFn($verifiedBranch, <dynamic>[get($principalSeatProof, "tong")]),
  ]);
  dynamic $tongBranch = get($tong, "branch");
  dynamic $tongSourceGrade = (truth(($tongBranch == absent))
      ? absent
      : maybeGet(
          invoke(
            invoke(objectClass, "entries", <dynamic>[v53_ziwei_limit_verse_contacts_tongGrades]),
            "find",
            <dynamic>[
              (dynamic self, List argv) {
                final temp4 = valuesOf(arg(argv, 0)).toList();
                dynamic $branches = arg(temp4, 1);
                return invoke($branches, "includes", <dynamic>[$tongBranch]);
              },
            ],
          ),
          keyOf(0),
        ));
  dynamic $tongFallen = (truth(($tongSourceGrade == absent)) ? absent : ($tongSourceGrade == "陷"));
  dynamic $tongSha = callFn($inFocus, <dynamic>[
    get($tong, "branch"),
    <dynamic>[...valuesOf(get($limits, "verifiedNatalYangTuo")), ...valuesOf($fireBell)],
  ]);
  dynamic $tongAnnualYangTuo = callFn($inFocus, <dynamic>[get($tong, "branch"), $annualSheep]);
  dynamic $tongOpposed = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
    <dynamic>[
      $tongFallen,
      callFn(v53_ziwei_limit_verse_contacts_any, <dynamic>[
        invoke($tongSha, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[get($row, "relation"), "冲"]);
          },
        ]),
      ]),
    ],
  ]);
  dynamic $tongAnnualOpposed = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
    <dynamic>[
      $tongFallen,
      callFn(v53_ziwei_limit_verse_contacts_any, <dynamic>[
        invoke($tongAnnualYangTuo, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[get($row, "relation"), "冲"]);
          },
        ]),
      ]),
    ],
  ]);
  dynamic $tongVoids = callFn($inFocus, <dynamic>[
    get($tong, "branch"),
    invoke(
      <dynamic>["古天空", "地劫"],
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $star = arg(argv, 0);
          return <String, dynamic>{
            "star": $star,
            "branch": callFn($shaPosition, <dynamic>["古空劫", $star]),
          };
        },
      ],
    ),
  ]);
  dynamic $tongVoidsOpposed = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
    <dynamic>[
      $tongFallen,
      callFn(v53_ziwei_limit_verse_contacts_any, <dynamic>[
        invoke($tongVoids, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[get($row, "relation"), "冲"]);
          },
        ]),
      ]),
    ],
  ]);
  dynamic $tongTaiSuiDoubleGuard = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
    invoke(
      <dynamic>[get($tong, "annualRelation"), get($tong, "decadalRelation"), get($tong, "minorRelation")],
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $value = arg(argv, 0);
          return callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[$value, "守"]);
        },
      ],
    ),
  ]);
  dynamic $tongFallenVoidsOpposedAtTaiSuiDoubleGuardCandidate = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
    <dynamic>[$tongVoidsOpposed, $tongTaiSuiDoubleGuard],
  ]);
  dynamic $tongFallenVoidsOpposedAtTaiSuiDoubleGuardWitness =
      (truth(($tongFallenVoidsOpposedAtTaiSuiDoubleGuardCandidate == true))
      ? <String, dynamic>{
          "branch": get($tong, "branch"),
          "voids": invoke($tongVoids, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[get($row, "relation"), "冲"]);
            },
          ]),
        }
      : absent);
  dynamic $tongJi = invoke(
    <dynamic>[
      <dynamic>["natal", $birthStem],
      <dynamic>["yearly", $annualStem],
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp5 = valuesOf(arg(argv, 0)).toList();
        dynamic $layer = arg(temp5, 0);
        dynamic $stem = arg(temp5, 1);
        final temp6 = get(callFn(v30_ziwei_quanshu_quanshuTransformations, <dynamic>[$stem]), keyOf(3));
        dynamic $star = get(temp6, "star");
        dynamic $branch = callFn($checkedPrincipal, <dynamic>[$star]);
        return <String, dynamic>{
          "layer": $layer,
          "stem": $stem,
          "star": $star,
          "branch": $branch,
          "relation": callFn(v53_ziwei_limit_verse_contacts_contact, <dynamic>[get($tong, "branch"), $branch]),
        };
        return absent;
      },
    ],
  );
  dynamic $tongJiOpposed = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
    <dynamic>[
      $tongFallen,
      callFn(v53_ziwei_limit_verse_contacts_any, <dynamic>[
        invoke($tongJi, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[get($row, "relation"), "冲"]);
          },
        ]),
      ]),
    ],
  ]);
  final temp7 = valuesOf($tongJi).toList();
  dynamic $tongNatalJi = arg(temp7, 0);
  dynamic $tongFallenNatalJiOpposedAtTaiSuiDoubleGuardCandidate = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
    <dynamic>[
      $tongFallen,
      $tongTaiSuiDoubleGuard,
      invoke(<dynamic>["文昌", "文曲"], "includes", <dynamic>[get($tongNatalJi, "star")]),
      callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[get($tongNatalJi, "relation"), "冲"]),
    ],
  ]);
  dynamic $tongFallenNatalJiOpposedAtTaiSuiDoubleGuardWitness =
      (truth(($tongFallenNatalJiOpposedAtTaiSuiDoubleGuardCandidate == true)) ? $tongNatalJi : absent);
  dynamic $yin = callFn($toTarget, <dynamic>[
    callFn($verifiedBranch, <dynamic>[get($principalSeatProof, "yin")]),
  ]);
  dynamic $sunBranch = callFn($verifiedBranch, <dynamic>[get($principalSeatProof, "sun")]);
  dynamic $yinPair = ((truth(($sunBranch == absent)) || truth((get($yin, "branch") == absent)))
      ? absent
      : plus($sunBranch, get($yin, "branch")));
  dynamic $yinReverseSource = (truth(($yinPair == "戌辰"))
      ? "volume-three"
      : ((truth($yinPair) &&
                truth(invoke(v53_ziwei_limit_verse_contacts_nanyangReversePairs, "includes", <dynamic>[$yinPair])))
            ? "nanyang-commentary"
            : absent));
  dynamic $yinReverse = (truth(($yinPair == absent)) ? absent : ($yinReverseSource != absent));
  dynamic $yinFireBell = invoke(callFn($inFocus, <dynamic>[get($yin, "branch"), $fireBell]), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return <String, dynamic>{
        ...fields($row),
        ...fields(callFn($toTarget, <dynamic>[get($row, "branch")])),
      };
    },
  ]);
  dynamic $yinFireBellContacts = invoke($yinFireBell, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return callFn(v53_ziwei_limit_verse_contacts_inArea, <dynamic>[get($row, "relation")]);
    },
  ]);
  dynamic $yinQuanshuFixedFireBell = invoke(
    callFn($inFocus, <dynamic>[get($yin, "branch"), $fixedFireBell]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          ...fields(callFn($toTarget, <dynamic>[get($row, "branch")])),
        };
      },
    ],
  );
  dynamic $yinQuanshuFixedFireBellContacts = invoke($yinQuanshuFixedFireBell, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return callFn(v53_ziwei_limit_verse_contacts_inArea, <dynamic>[get($row, "relation")]);
    },
  ]);
  dynamic $yinDecadalGuard = callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[get($yin, "decadalRelation"), "守"]);
  dynamic $yinMinorGuard = callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[get($yin, "minorRelation"), "守"]);
  dynamic $yinDoubleGuard = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
    <dynamic>[$yinDecadalGuard, $yinMinorGuard],
  ]);
  dynamic $yinSingleGuard = callFn(v53_ziwei_limit_verse_contacts_any, <dynamic>[
    <dynamic>[
      callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
        <dynamic>[
          $yinDecadalGuard,
          callFn(v53_ziwei_limit_verse_contacts_invert, <dynamic>[$yinMinorGuard]),
        ],
      ]),
      callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
        <dynamic>[
          $yinMinorGuard,
          callFn(v53_ziwei_limit_verse_contacts_invert, <dynamic>[$yinDecadalGuard]),
        ],
      ]),
    ],
  ]);
  dynamic $yinMingClearGuard = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
    <dynamic>[
      callFn(v53_ziwei_limit_verse_contacts_invert, <dynamic>[$yinReverse]),
      ...valuesOf(invoke($yinQuanshuFixedFireBellContacts, "map", <dynamic>[v53_ziwei_limit_verse_contacts_invert])),
    ],
  ]);
  dynamic $yinMingSingleGuardWithoutFireBellCandidate = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
    <dynamic>[$yinSingleGuard, $yinMingClearGuard],
  ]);
  dynamic $yinMingSingleGuardWithoutFireBellWitness = (truth(($yinMingSingleGuardWithoutFireBellCandidate == true))
      ? <String, dynamic>{
          "branch": get($yin, "branch"),
          "scope": (truth($yinDecadalGuard) ? "decadal" : "minor"),
          "sunBranch": $sunBranch,
          "fireBell": invoke($yinQuanshuFixedFireBell, "map", <dynamic>[
            (dynamic self, List argv) {
              final temp8 = arg(argv, 0);
              dynamic $star = get(temp8, "star");
              dynamic $branch = get(temp8, "branch");
              dynamic $relation = get(temp8, "relation");
              return <String, dynamic>{"star": $star, "branch": $branch, "relation": $relation};
            },
          ]),
        }
      : absent);
  dynamic $yinMingDoubleGuardWithFireBellCandidate = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
    <dynamic>[
      $yinDoubleGuard,
      ...valuesOf($yinQuanshuFixedFireBellContacts),
      callFn(v53_ziwei_limit_verse_contacts_any, <dynamic>[
        invoke($yinQuanshuFixedFireBell, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[get($row, "relation"), "守"]);
          },
        ]),
      ]),
    ],
  ]);
  dynamic $yinMingDoubleGuardBothFireBellAspectsCandidate = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
    <dynamic>[
      $yinDoubleGuard,
      ...valuesOf(
        invoke($yinQuanshuFixedFireBell, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v53_ziwei_limit_verse_contacts_inAspect, <dynamic>[get($row, "relation")]);
          },
        ]),
      ),
    ],
  ]);
  dynamic $yinMingDoubleGuardBothFireBellAspectsWitness =
      (truth(($yinMingDoubleGuardBothFireBellAspectsCandidate == true))
      ? <String, dynamic>{
          "branch": get($yin, "branch"),
          "fireBell": invoke($yinQuanshuFixedFireBell, "map", <dynamic>[
            (dynamic self, List argv) {
              final temp9 = arg(argv, 0);
              dynamic $star = get(temp9, "star");
              dynamic $branch = get(temp9, "branch");
              dynamic $relation = get(temp9, "relation");
              return <String, dynamic>{"star": $star, "branch": $branch, "relation": $relation};
            },
          ]),
        }
      : absent);
  dynamic $yinYangTuo = callFn($inFocus, <dynamic>[get($yin, "branch"), get($limits, "verifiedNatalYangTuo")]);
  dynamic $yinAnnualYangTuo = callFn($inFocus, <dynamic>[get($yin, "branch"), $annualSheep]);
  dynamic $yinReversedAtLimit = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
    <dynamic>[
      callFn($guarded, <dynamic>[$yin]),
      $yinReverse,
    ],
  ]);
  dynamic $yinNativeTrine = callFn(v53_ziwei_limit_verse_contacts_any, <dynamic>[
    invoke($yinYangTuo, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[get($row, "relation"), "三合"]);
      },
    ]),
  ]);
  dynamic $yinVolumeThreeNativeTrineDoubleGuardCandidate = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
    <dynamic>[
      (truth(($yinPair == absent)) ? absent : ($yinReverseSource == "volume-three")),
      $yinDoubleGuard,
      $yinNativeTrine,
    ],
  ]);
  dynamic $yinVolumeThreeNativeTrineDoubleGuardWitness =
      (truth(($yinVolumeThreeNativeTrineDoubleGuardCandidate == true))
      ? invoke($yinYangTuo, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "relation") == "三合");
          },
        ])
      : absent);
  final temp10 = valuesOf($yinQuanshuFixedFireBell).toList();
  dynamic $mingFire = arg(temp10, 0);
  dynamic $mingBell = arg(temp10, 1);
  dynamic $fixedSplitLimits = invoke(
    <dynamic>[
      <dynamic>["decadal", "minor"],
      <dynamic>["minor", "decadal"],
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp11 = valuesOf(arg(argv, 0)).toList();
        dynamic $fireScope = arg(temp11, 0);
        dynamic $bellScope = arg(temp11, 1);
        return <String, dynamic>{
          "candidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
            <dynamic>[
              $yinReversedAtLimit,
              callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[
                get($mingFire, keyOf(["", textOf($fireScope), "Relation"].join())),
                "守",
              ]),
              callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[
                get($mingBell, keyOf(["", textOf($bellScope), "Relation"].join())),
                "守",
              ]),
            ],
          ]),
          "witness": <String, dynamic>{
            "moonBranch": get($yin, "branch"),
            "fire": <String, dynamic>{"branch": get($mingFire, "branch"), "scope": $fireScope},
            "bell": <String, dynamic>{"branch": get($mingBell, "branch"), "scope": $bellScope},
          },
        };
      },
    ],
  );
  dynamic $yinReverseQuanshuFixedSplitLimitsCandidate = callFn(v53_ziwei_limit_verse_contacts_any, <dynamic>[
    invoke($fixedSplitLimits, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "candidate");
      },
    ]),
  ]);
  dynamic $yinReverseQuanshuFixedSplitLimitsWitness = maybeGet(
    invoke($fixedSplitLimits, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "candidate") == true);
      },
    ]),
    "witness",
  );
  dynamic $bellConditions = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    dynamic $bell = callFn($toTarget, <dynamic>[$branch]);
    final temp12 = valuesOf(
      callFn($namedAt, <dynamic>[
        $branch,
        <dynamic>["贪狼", "武曲"],
      ]),
    ).toList();
    dynamic $bellTanlang = arg(temp12, 0);
    dynamic $bellWuqu = arg(temp12, 1);
    dynamic $bellPairs = invoke(
      <dynamic>[
        <dynamic>["紫微", "天府"],
        <dynamic>["左辅", "右弼"],
      ],
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $stars = arg(argv, 0);
          dynamic $members = callFn($namedAt, <dynamic>[$branch, $stars]);
          return <String, dynamic>{
            "members": $members,
            "present": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
              invoke($members, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return callFn(v53_ziwei_limit_verse_contacts_inArea, <dynamic>[get($row, "relation")]);
                },
              ]),
            ]),
          };
          return absent;
        },
      ],
    );
    dynamic $bellSupport = invoke($bellPairs, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "members");
      },
    ]);
    dynamic $bellMeetsTanlang = callFn(v53_ziwei_limit_verse_contacts_inArea, <dynamic>[get($bellTanlang, "relation")]);
    dynamic $bellMeetsWuqu = callFn(v53_ziwei_limit_verse_contacts_inArea, <dynamic>[get($bellWuqu, "relation")]);
    dynamic $bellNamedSupport = callFn(v53_ziwei_limit_verse_contacts_any, <dynamic>[
      <dynamic>[
        $bellMeetsTanlang,
        $bellMeetsWuqu,
        ...valuesOf(
          invoke($bellSupport, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v53_ziwei_limit_verse_contacts_inArea, <dynamic>[get($row, "relation")]);
            },
          ]),
        ),
      ],
    ]);
    dynamic $bellSourceGrade = callFn($gradeOf, <dynamic>["铃星", $branch]);
    dynamic $atLimit = callFn($guarded, <dynamic>[$bell]);
    dynamic $bellAdditionalAid = <dynamic>[
      ...valuesOf(callFn($inFocus, <dynamic>[$branch, get($limits, "verifiedBellNatalAid")])),
      ...valuesOf(
        callFn($namedAt, <dynamic>[
          $branch,
          <dynamic>["文昌", "文曲"],
        ]),
      ),
    ];
    dynamic $hasAdditionalAid = callFn(v53_ziwei_limit_verse_contacts_any, <dynamic>[
      invoke($bellAdditionalAid, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return callFn(v53_ziwei_limit_verse_contacts_inArea, <dynamic>[get($row, "relation")]);
        },
      ]),
    ]);
    dynamic $withoutNamedSupport = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        $atLimit,
        callFn(v53_ziwei_limit_verse_contacts_invert, <dynamic>[$bellNamedSupport]),
        callFn(v53_ziwei_limit_verse_contacts_invert, <dynamic>[$hasAdditionalAid]),
      ],
    ]);
    dynamic $bellTemple = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[$atLimit, (truth(($bellSourceGrade == absent)) ? absent : ($bellSourceGrade == "庙"))],
    ]);
    dynamic $bellTempleWithTanlang = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[$bellTemple, $bellMeetsTanlang],
    ]);
    dynamic $bellTempleHelperGroupsCandidate = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        $bellTemple,
        ...valuesOf(
          invoke($bellPairs, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "present");
            },
          ]),
        ),
      ],
    ]);
    dynamic $bellTempleWuTanCandidate = callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[$bellTempleWithTanlang, $bellMeetsWuqu],
    ]);
    return <String, dynamic>{
      "bell": $bell,
      "bellTanlang": $bellTanlang,
      "bellWuqu": $bellWuqu,
      "bellSupport": $bellSupport,
      "bellSourceGrade": $bellSourceGrade,
      "bellAdditionalAid": $bellAdditionalAid,
      "bellWithoutNamedSupportCandidate": $withoutNamedSupport,
      "bellDoubleLimitWithoutNamedSupportCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
        <dynamic>[
          $withoutNamedSupport,
          callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[get($bell, "decadalRelation"), "守"]),
          callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[get($bell, "minorRelation"), "守"]),
        ],
      ]),
      "bellWithAdditionalAidCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
        <dynamic>[$atLimit, $hasAdditionalAid],
      ]),
      "bellWithNamedSupportCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
        <dynamic>[$atLimit, $bellNamedSupport],
      ]),
      "bellTanlangAtLimitCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
        <dynamic>[
          $atLimit,
          callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[get($bellTanlang, "relation"), "守"]),
        ],
      ]),
      "bellTanlangAspectCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
        <dynamic>[
          $atLimit,
          callFn(v53_ziwei_limit_verse_contacts_inAspect, <dynamic>[get($bellTanlang, "relation")]),
        ],
      ]),
      "bellTempleWuTanCandidate": $bellTempleWuTanCandidate,
      "bellTempleSupportPairCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
        <dynamic>[
          $bellTempleWithTanlang,
          callFn(v53_ziwei_limit_verse_contacts_any, <dynamic>[
            invoke($bellPairs, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "present");
              },
            ]),
          ]),
        ],
      ]),
      "bellTempleHelperGroupsCandidate": $bellTempleHelperGroupsCandidate,
      "bellTempleFullSupportCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
        <dynamic>[$bellTempleWuTanCandidate, $bellTempleHelperGroupsCandidate],
      ]),
      "bellTempleSupportPairs": (truth(($bellTempleWithTanlang == true))
          ? invoke(
              invoke($bellPairs, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "present") == true);
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return get($row, "members");
                },
              ],
            )
          : <dynamic>[]),
    };
    return absent;
  };
  dynamic $archiveBell = callFn($bellConditions, <dynamic>[
    maybeGet(
      invoke($fireBell, "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "star") == "归档铃星");
        },
      ]),
      "branch",
    ),
  ]);
  dynamic $jielanBell = callFn($bellConditions, <dynamic>[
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
  dynamic $quanshuFixedBell = callFn($bellConditions, <dynamic>[
    get(get(get($limits, "quanshuFixedFireBell"), keyOf(1)), "branch"),
  ]);
  dynamic $bellCandidate = (dynamic self, List argv) {
    dynamic $row = arg(argv, 0);
    return callFn(v53_ziwei_limit_verse_contacts_any, <dynamic>[
      <dynamic>[
        get($row, "bellWithoutNamedSupportCandidate"),
        get($row, "bellTanlangAtLimitCandidate"),
        get($row, "bellTanlangAspectCandidate"),
        get($row, "bellTempleWuTanCandidate"),
        get($row, "bellTempleSupportPairCandidate"),
        get($row, "bellTempleHelperGroupsCandidate"),
        get($row, "bellWithAdditionalAidCandidate"),
      ],
    ]);
  };
  dynamic $jielanBellCandidate = callFn($bellCandidate, <dynamic>[$jielanBell]);
  dynamic $quanshuFixedBellCandidate = callFn($bellCandidate, <dynamic>[$quanshuFixedBell]);
  return <String, dynamic>{
    "ready": true,
    "profile": get(v53_ziwei_limit_verse_contacts_quanshuLimitVerseContactPolicy, "profile"),
    "lunarYear": $lunarYear,
    "annualBranch": $annualBranch,
    "decadalBranch": $decadalBranch,
    "minorBranch": $minorBranch,
    "sourceDecadal": get($limits, "sourceDecadal"),
    "principalSeatProof": $principalSeatProof,
    "anchorAgreement": $anchorAgreement,
    "starPlacementProof": get($limits, "starPlacementProof"),
    "limitPlacementProof": get($limits, "limitPlacementProof"),
    "ziweiBirthAnchorVerified": get($limits, "ziweiBirthAnchorVerified"),
    "ji": $ji,
    "jiGrade": $jiGrade,
    "jiQuestionSongTemple": $jiQuestionSongTemple,
    "jiSupport": $jiSupport,
    "jiTongChangQu": $jiTongChangQu,
    "jiSha": $jiSha,
    "jiBothLimitsAspect": $jiBothLimitsAspect,
    "jiBaseCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        callFn($guarded, <dynamic>[$ji]),
        callFn(v53_ziwei_limit_verse_contacts_invert, <dynamic>[$jiFourSha]),
      ],
    ]),
    "jiBothLimitsAspectCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        $jiBothLimitsAspect,
        callFn(v53_ziwei_limit_verse_contacts_invert, <dynamic>[$jiFourSha]),
      ],
    ]),
    "jiSupportCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        $jiEncounter,
        ...valuesOf(
          invoke($jiSupport, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v53_ziwei_limit_verse_contacts_inArea, <dynamic>[get($row, "relation")]);
            },
          ]),
        ),
      ],
    ]),
    "jiLiangTogetherCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        $jiEncounter,
        callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[get($jiLiang, "relation"), "守"]),
      ],
    ]),
    "jiTongChangQuCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        $jiEncounter,
        ...valuesOf(
          invoke($jiTongChangQu, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v53_ziwei_limit_verse_contacts_inArea, <dynamic>[get($row, "relation")]);
            },
          ]),
        ),
      ],
    ]),
    "jiFallenShaCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[$jiEncounter, $jiFourSha],
    ]),
    "jiMingFixedSha": $jiMingFixedSha,
    "jiMingFixedFourShaCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        $jiEncounter,
        callFn($jiWithFourSha, <dynamic>[$jiMingFixedSha]),
      ],
    ]),
    "xiang": $xiang,
    "xiangGrade": $xiangGrade,
    "xiangGrowth": $xiangGrowth,
    "xiangSupport": $xiangSupport,
    "xiangLianPo": $xiangLianPo,
    "xiangWuTan": $xiangWuTan,
    "xiangYangTuo": $xiangYangTuo,
    "xiangFireBell": $xiangFireBell,
    "xiangQuanshuFixedFireBell": $xiangQuanshuFixedFireBell,
    "xiangDoubleGuardCandidate": $xiangDoubleGuardCandidate,
    "xiangIdleMingClearDoubleGuardCandidate": $xiangIdleMingClearDoubleGuardCandidate,
    "xiangIdleSeatCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        callFn($guarded, <dynamic>[$xiang]),
        $xiangIdle,
      ],
    ]),
    "xiangIdleBothLimitsAspectCandidate": $xiangIdleBothLimitsAspectCandidate,
    "xiangGrowthAidCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        callFn($guarded, <dynamic>[$xiang]),
        $xiangGrowthStage,
        ...valuesOf(
          invoke($xiangSupport, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v53_ziwei_limit_verse_contacts_inArea, <dynamic>[get($row, "relation")]);
            },
          ]),
        ),
      ],
    ]),
    "xiangTempleAidCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        callFn($guarded, <dynamic>[$xiang]),
        (truth(($xiangGrade == absent)) ? absent : ($xiangGrade == "庙")),
        ...valuesOf(
          invoke($xiangSupport, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v53_ziwei_limit_verse_contacts_inArea, <dynamic>[get($row, "relation")]);
            },
          ]),
        ),
      ],
    ]),
    "xiangFallenLianPoYangTuoCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        callFn($guarded, <dynamic>[$xiang]),
        $xiangLianPoYangTuo,
      ],
    ]),
    "xiangFallenOpposedCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        callFn($guarded, <dynamic>[$xiang]),
        $xiangOpposed,
      ],
    ]),
    "xiangFallenQuanshuFixedOpposedCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        callFn($guarded, <dynamic>[$xiang]),
        $xiangQuanshuFixedOpposed,
      ],
    ]),
    "xiangMingYangAtVerifiedLimitCandidate": $xiangMingYangAtVerifiedLimitCandidate,
    "xiangMingYangAtVerifiedLimitWitness": (truth(($xiangMingYangAtVerifiedLimitCandidate == true))
        ? $xiangMingYang
        : absent),
    "xiangMingYangFireBellCandidate": $xiangMingYangFireBellCandidate,
    "xiangMingYangFireBellWitnesses": ((truth(($xiangMingYangFireBellCandidate == true)) && truth($xiangMingYang))
        ? <dynamic>[$xiangMingYang, ...valuesOf($xiangQuanshuFixedFireBell)]
        : <dynamic>[]),
    "tong": $tong,
    "tongSourceGrade": $tongSourceGrade,
    "tongSha": $tongSha,
    "tongAnnualYangTuo": $tongAnnualYangTuo,
    "tongVoids": $tongVoids,
    "tongJi": $tongJi,
    "tongSupportCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        callFn($guarded, <dynamic>[$tong]),
        callFn(v53_ziwei_limit_verse_contacts_invert, <dynamic>[
          callFn(v53_ziwei_limit_verse_contacts_any, <dynamic>[
            <dynamic>[$tongOpposed, $tongAnnualOpposed, $tongVoidsOpposed, $tongJiOpposed],
          ]),
        ]),
      ],
    ]),
    "tongFallenOpposedCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        callFn($guarded, <dynamic>[$tong]),
        $tongOpposed,
      ],
    ]),
    "tongFallenAnnualOpposedCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        callFn($guarded, <dynamic>[$tong]),
        $tongAnnualOpposed,
      ],
    ]),
    "tongFallenAnnualOpposedAtTaiSuiCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        callFn($guarded, <dynamic>[$tong]),
        callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[get($tong, "annualRelation"), "守"]),
        $tongAnnualOpposed,
      ],
    ]),
    "tongFallenVoidsOpposedCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        callFn($guarded, <dynamic>[$tong]),
        $tongVoidsOpposed,
      ],
    ]),
    "tongFallenVoidsOpposedAtTaiSuiDoubleGuardCandidate": $tongFallenVoidsOpposedAtTaiSuiDoubleGuardCandidate,
    "tongFallenVoidsOpposedAtTaiSuiDoubleGuardWitness": $tongFallenVoidsOpposedAtTaiSuiDoubleGuardWitness,
    "tongFallenNatalJiOpposedAtTaiSuiDoubleGuardCandidate": $tongFallenNatalJiOpposedAtTaiSuiDoubleGuardCandidate,
    "tongFallenNatalJiOpposedAtTaiSuiDoubleGuardWitness": $tongFallenNatalJiOpposedAtTaiSuiDoubleGuardWitness,
    "tongFallenJiOpposedCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        callFn($guarded, <dynamic>[$tong]),
        $tongJiOpposed,
      ],
    ]),
    "yin": $yin,
    "sunBranch": $sunBranch,
    "yinReverse": $yinReverse,
    "yinReverseSource": $yinReverseSource,
    "yinYangTuo": $yinYangTuo,
    "yinAnnualYangTuo": $yinAnnualYangTuo,
    "yinFireBell": $yinFireBell,
    "yinQuanshuFixedFireBell": $yinQuanshuFixedFireBell,
    "yinAtVerifiedLimitCandidate": callFn($guarded, <dynamic>[$yin]),
    "yinClearFireBellCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        callFn($guarded, <dynamic>[$yin]),
        callFn(v53_ziwei_limit_verse_contacts_invert, <dynamic>[
          callFn(v53_ziwei_limit_verse_contacts_any, <dynamic>[$yinFireBellContacts]),
        ]),
      ],
    ]),
    "yinPairedFireBellCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        callFn($guarded, <dynamic>[$yin]),
        ...valuesOf($yinFireBellContacts),
      ],
    ]),
    "yinSingleFireBellCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        callFn($guarded, <dynamic>[$yin]),
        callFn(v53_ziwei_limit_verse_contacts_any, <dynamic>[$yinFireBellContacts]),
        callFn(v53_ziwei_limit_verse_contacts_invert, <dynamic>[
          callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[$yinFireBellContacts]),
        ]),
      ],
    ]),
    "yinQuanshuFixedClearFireBellCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        callFn($guarded, <dynamic>[$yin]),
        callFn(v53_ziwei_limit_verse_contacts_invert, <dynamic>[
          callFn(v53_ziwei_limit_verse_contacts_any, <dynamic>[$yinQuanshuFixedFireBellContacts]),
        ]),
      ],
    ]),
    "yinQuanshuFixedPairedFireBellCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        callFn($guarded, <dynamic>[$yin]),
        ...valuesOf($yinQuanshuFixedFireBellContacts),
      ],
    ]),
    "yinMingDoubleGuardWithoutFireBellCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[$yinDoubleGuard, $yinMingClearGuard],
    ]),
    "yinMingSingleGuardWithoutFireBellCandidate": $yinMingSingleGuardWithoutFireBellCandidate,
    "yinMingSingleGuardWithoutFireBellWitness": $yinMingSingleGuardWithoutFireBellWitness,
    "yinMingDoubleGuardWithFireBellCandidate": $yinMingDoubleGuardWithFireBellCandidate,
    "yinMingDoubleGuardBothFireBellAspectsCandidate": $yinMingDoubleGuardBothFireBellAspectsCandidate,
    "yinMingDoubleGuardBothFireBellAspectsWitness": $yinMingDoubleGuardBothFireBellAspectsWitness,
    "yinReverseYangTuoCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[$yinReversedAtLimit, $yinNativeTrine],
    ]),
    "yinVolumeThreeNativeTrineDoubleGuardCandidate": $yinVolumeThreeNativeTrineDoubleGuardCandidate,
    "yinVolumeThreeNativeTrineDoubleGuardWitness": $yinVolumeThreeNativeTrineDoubleGuardWitness,
    "yinReverseAnnualYangTuoCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        $yinReversedAtLimit,
        callFn(v53_ziwei_limit_verse_contacts_any, <dynamic>[
          invoke($yinAnnualYangTuo, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v53_ziwei_limit_verse_contacts_is, <dynamic>[get($row, "relation"), "三合"]);
            },
          ]),
        ]),
      ],
    ]),
    "yinReverseFireBellCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        $yinReversedAtLimit,
        callFn(v53_ziwei_limit_verse_contacts_any, <dynamic>[
          invoke($yinFireBell, "map", <dynamic>[$guarded]),
        ]),
      ],
    ]),
    "yinReverseQuanshuFixedFireBellCandidate": callFn(v53_ziwei_limit_verse_contacts_all, <dynamic>[
      <dynamic>[
        $yinReversedAtLimit,
        callFn(v53_ziwei_limit_verse_contacts_any, <dynamic>[
          invoke($yinQuanshuFixedFireBell, "map", <dynamic>[$guarded]),
        ]),
      ],
    ]),
    "yinReverseQuanshuFixedSplitLimitsCandidate": $yinReverseQuanshuFixedSplitLimitsCandidate,
    "yinReverseQuanshuFixedSplitLimitsWitness": $yinReverseQuanshuFixedSplitLimitsWitness,
    ...fields($archiveBell),
    "jielanFireBellProfile": v31_ziwei_firebell_positions_jielanFireBellProfile,
    "jielanBell": $jielanBell,
    "jielanBellCandidate": $jielanBellCandidate,
    "jielanBellWithoutNamedSupportCandidate": get($jielanBell, "bellWithoutNamedSupportCandidate"),
    "quanshuFixedFireBellProfile": v31_ziwei_firebell_positions_quanshuFixedFireBellProfile,
    "quanshuFixedBell": $quanshuFixedBell,
    "quanshuFixedBellCandidate": $quanshuFixedBellCandidate,
    "quanshuFixedBellWithoutNamedSupportCandidate": get($quanshuFixedBell, "bellWithoutNamedSupportCandidate"),
  };
  return absent;
}
