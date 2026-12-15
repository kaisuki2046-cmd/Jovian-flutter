// GENERATED from src/features/fortune/control/ziwei-solar-wu-po-limits.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v54_ziwei_solar_wu_po_limits_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v54_ziwei_solar_wu_po_limits_area = <dynamic>["守", "冲", "三合"];
dynamic v54_ziwei_solar_wu_po_limits_all = (dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  return (truth(invoke($values, "includes", <dynamic>[false]))
      ? false
      : (truth(invoke($values, "includes", <dynamic>[absent])) ? absent : true));
};
dynamic v54_ziwei_solar_wu_po_limits_any = (dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  return (truth(invoke($values, "includes", <dynamic>[true]))
      ? true
      : (truth(invoke($values, "includes", <dynamic>[absent])) ? absent : false));
};
dynamic v54_ziwei_solar_wu_po_limits_invert = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return (truth(($value == absent)) ? absent : (!truth($value)));
};
dynamic v54_ziwei_solar_wu_po_limits_at = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  dynamic $positions = arg(argv, 1);
  return (truth(($value == absent)) ? absent : invoke($positions, "includes", <dynamic>[$value]));
};
dynamic v54_ziwei_solar_wu_po_limits_flanked(dynamic self, List argv) {
  dynamic $focus = arg(argv, 0);
  dynamic $first = arg(argv, 1);
  dynamic $second = arg(argv, 2);
  if (((!truth($focus) || !truth($first)) || !truth($second))) {
    return absent;
  }
  if ((truth((callFn(v54_ziwei_solar_wu_po_limits_contact, <dynamic>[$focus, $first]) != "邻宫")) ||
      truth((callFn(v54_ziwei_solar_wu_po_limits_contact, <dynamic>[$focus, $second]) != "邻宫")))) {
    return false;
  }
  return ($first != $second);
  return absent;
}

dynamic v54_ziwei_solar_wu_po_limits_contact(dynamic self, List argv) {
  dynamic $focus = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  if ((!truth($focus) || !truth($target))) {
    return absent;
  }
  dynamic $distance = invoke(mathClass, "abs", <dynamic>[
    (invoke(v54_ziwei_solar_wu_po_limits_branches, "indexOf", <dynamic>[$focus]) -
        invoke(v54_ziwei_solar_wu_po_limits_branches, "indexOf", <dynamic>[$target])),
  ]);
  return ((truth(($distance == 1)) || truth(($distance == 11)))
      ? "邻宫"
      : callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[$focus, $target]));
  return absent;
}

dynamic v54_ziwei_solar_wu_po_limits_quanshuSolarWuPoPolicy = <String, dynamic>{
  "profile": "quanshu-solar-wu-po-limit-branches-v1",
  "starPlacementProof": v50_ziwei_limit_branches_quanshuMajorPlacementProof,
  "sun": "explicit-verse-fall-sha-and-separate-source-taboo-emitter-witnesses",
  "sunTwoLimitAspect": "two-distinct-actual-limits-aspect-the-same-sun-with-separate-sha-and-taboo-screening",
  "dark": "yuchan-weishen-phase-with-ju-men-and-separate-yang-tuo-fire-bell",
  "wuqu": "temple-with-separate-chang-contact-and-assistant-geometry",
  "wuquChangAssistants": "temple-limit-with-wenchang-in-sight-and-both-assistants-in-sight-of-wenchang",
  "wuquQuan": "same-limit-seat-and-same-frame-quan-recipient-with-separate-emitting-stems",
  "pojun": "temple-verified-chang-noble-and-named-sha-check",
  "pojunChangNoble": "wenchang-and-one-source-noble-share-a-palace-in-sight-of-temple-pojun",
  "pojunPlain": "temple-guard-with-verified-absence-of-named-sha-and-a-known-incomplete-companion-group",
};
dynamic v54_ziwei_solar_wu_po_limits_quanshuSolarWuPoLimits(dynamic self, List argv) {
  dynamic $limits = arg(argv, 0);
  dynamic $transformations = arg(argv, 1);
  if (!truth(get($limits, "ready"))) {
    return <String, dynamic>{"ready": false};
  }
  final temp1 = $limits;
  dynamic $lunarYear = get(temp1, "lunarYear");
  dynamic $annualBranch = get(temp1, "annualBranch");
  dynamic $decadalBranch = get(temp1, "decadalBranch");
  dynamic $minorBranch = get(temp1, "minorBranch");
  dynamic $principalPositions = get(temp1, "principalPositions");
  dynamic $adverse = get(temp1, "adverse");
  dynamic $verifiedDecadal = (truth((maybeGet(get($limits, "sourceDecadal"), "verified") == true))
      ? get(get($limits, "sourceDecadal"), "branch")
      : absent);
  dynamic $verifiedMinor = (truth((maybeGet(get($limits, "sourceMinor"), "verified") == true))
      ? get(get($limits, "sourceMinor"), "branch")
      : absent);
  dynamic $locate = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    return <String, dynamic>{
      "star": $star,
      "branch": maybeGet(
        invoke($principalPositions, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "star") == $star);
          },
        ]),
        "branch",
      ),
    };
  };
  dynamic $sha = (dynamic self, List argv) {
    dynamic $name = arg(argv, 0);
    dynamic $stars = arg(argv, 1);
    dynamic $rows = maybeGet(
      invoke($adverse, "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $group = arg(argv, 0);
          return (get($group, "name") == $name);
        },
      ]),
      "stars",
    );
    return invoke($stars, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return <String, dynamic>{
          "star": (truth(($name == "归档火铃")) ? plus("归档", $star) : $star),
          "branch": maybeGet(
            maybeInvoke($rows, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "star") == $star);
              },
            ]),
            "branch",
          ),
        };
      },
    ]);
    return absent;
  };
  dynamic $sheep = callFn($sha, <dynamic>[
    "羊陀",
    <dynamic>["擎羊", "陀罗"],
  ]);
  dynamic $fireBell = callFn($sha, <dynamic>[
    "归档火铃",
    <dynamic>["火星", "铃星"],
  ]);
  dynamic $subject = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    dynamic $branch = arg(argv, 1);
    dynamic $minorSeat = arg(argv, 2);
    dynamic $decadalSeat = arg(argv, 3);
    dynamic $annualRelation = callFn(v54_ziwei_solar_wu_po_limits_contact, <dynamic>[$branch, $annualBranch]);
    dynamic $decadalRelation = callFn(v54_ziwei_solar_wu_po_limits_contact, <dynamic>[$branch, $decadalSeat]);
    dynamic $minorRelation = callFn(v54_ziwei_solar_wu_po_limits_contact, <dynamic>[$branch, $minorSeat]);
    return <String, dynamic>{
      ...fields((truth($branch) ? callFn(v42_ziwei_verse_seats_quanshuVerseSeat, <dynamic>[$star, $branch]) : absent)),
      "star": $star,
      "branch": $branch,
      "annualRelation": $annualRelation,
      "decadalRelation": $decadalRelation,
      "minorRelation": $minorRelation,
      "guarded": callFn(v54_ziwei_solar_wu_po_limits_any, <dynamic>[
        <dynamic>[
          callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
            $decadalRelation,
            <dynamic>["守"],
          ]),
          callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
            $minorRelation,
            <dynamic>["守"],
          ]),
        ],
      ]),
    };
    return absent;
  };
  dynamic $positions = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    dynamic $rows = arg(argv, 1);
    return invoke($rows, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          "relation": callFn(v54_ziwei_solar_wu_po_limits_contact, <dynamic>[$branch, get($row, "branch")]),
        };
      },
    ]);
  };
  dynamic $present = (dynamic self, List argv) {
    dynamic $rows = arg(argv, 0);
    return callFn(v54_ziwei_solar_wu_po_limits_any, <dynamic>[
      invoke($rows, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
            get($row, "relation"),
            v54_ziwei_solar_wu_po_limits_area,
          ]);
        },
      ]),
    ]);
  };
  dynamic $sun = callFn($subject, <dynamic>[
    "太阳",
    get(get($limits, "birthAnchoredMajorBranches"), "太阳"),
    $verifiedMinor,
    $verifiedDecadal,
  ]);
  dynamic $sunAspectedByBothLimits = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[
      ((truth($verifiedDecadal) && truth($verifiedMinor)) ? ($verifiedDecadal != $verifiedMinor) : absent),
      callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
        get($sun, "decadalRelation"),
        <dynamic>["冲", "三合"],
      ]),
      callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
        get($sun, "minorRelation"),
        <dynamic>["冲", "三合"],
      ]),
    ],
  ]);
  dynamic $matchingTransformations = both(
    both(
      both(
        both(get($transformations, "ready"), () => (get($transformations, "lunarYear") == $lunarYear)),
        () => (get($transformations, "annualBranch") == $annualBranch),
      ),
      () => (get($transformations, "decadalBranch") == $decadalBranch),
    ),
    () => (get($transformations, "minorBranch") == $minorBranch),
  );
  dynamic $solarGroups =
      ((truth($matchingTransformations) && (truth(get($sun, "guarded")) || truth($sunAspectedByBothLimits)))
      ? maybeGet(get(get($transformations, "seats"), keyOf(0)), "groups")
      : absent);
  dynamic $sunTaboos = fallback(
    maybeInvoke($solarGroups, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $group = arg(argv, 0);
        dynamic $ji = invoke(get($group, "stars"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "kind") == "忌");
          },
        ]);
        return <String, dynamic>{
          "layer": get($group, "layer"),
          "stem": get($group, "stem"),
          "star": maybeGet($ji, "star"),
          "branch": maybeGet($ji, "branch"),
          "relation": callFn(v54_ziwei_solar_wu_po_limits_contact, <dynamic>[
            get($sun, "branch"),
            maybeGet($ji, "branch"),
          ]),
        };
        return absent;
      },
    ]),
    () => <dynamic>[],
  );
  dynamic $sunHazards = callFn($positions, <dynamic>[
    get($sun, "branch"),
    <dynamic>[...valuesOf($sheep), ...valuesOf($fireBell)],
  ]);
  dynamic $sunMingFixedHazards = callFn($positions, <dynamic>[
    get($sun, "branch"),
    <dynamic>[...valuesOf($sheep), ...valuesOf(get($limits, "quanshuFixedFireBell"))],
  ]);
  dynamic $sunHasHazard = callFn($present, <dynamic>[$sunHazards]);
  dynamic $sunFallenWithSha = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[(truth((get($sun, "verseGrade") == absent)) ? absent : (get($sun, "verseGrade") == "陷")), $sunHasHazard],
  ]);
  dynamic $sunTaboo = callFn(v54_ziwei_solar_wu_po_limits_any, <dynamic>[
    invoke(
      <dynamic>["natal", "yearly", "decadal", "minor"],
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $layer = arg(argv, 0);
          return callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
            maybeGet(
              invoke($sunTaboos, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "layer") == $layer);
                },
              ]),
              "relation",
            ),
            v54_ziwei_solar_wu_po_limits_area,
          ]);
        },
      ],
    ),
  ]);
  dynamic $sunTabooWithSha = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[$sunTaboo, $sunHasHazard],
  ]);
  dynamic $sunEncounter = callFn(v54_ziwei_solar_wu_po_limits_any, <dynamic>[
    <dynamic>[get($sun, "guarded"), $sunAspectedByBothLimits],
  ]);
  dynamic $sunMingFixedHasHazard = callFn($present, <dynamic>[$sunMingFixedHazards]);
  dynamic $sunMingFixedFallenSha = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[
      (truth((get($sun, "verseGrade") == absent)) ? absent : (get($sun, "verseGrade") == "陷")),
      $sunMingFixedHasHazard,
    ],
  ]);
  dynamic $sunMingFixedTabooSha = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[$sunTaboo, $sunMingFixedHasHazard],
  ]);
  dynamic $sunMingFixedClear = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[
      callFn(v54_ziwei_solar_wu_po_limits_invert, <dynamic>[$sunMingFixedFallenSha]),
      callFn(v54_ziwei_solar_wu_po_limits_invert, <dynamic>[$sunMingFixedTabooSha]),
    ],
  ]);
  dynamic $sunMingNamedHazards = callFn($positions, <dynamic>[
    get($sun, "branch"),
    <dynamic>[
      ...valuesOf(get($limits, "verifiedNatalYangTuo")),
      ...valuesOf(get($limits, "quanshuFixedFireBell")),
      ...valuesOf(
        callFn($sha, <dynamic>[
          "古空劫",
          <dynamic>["古天空", "地劫"],
        ]),
      ),
      ...valuesOf(
        invoke(
          <dynamic>["天伤", "天使"],
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $star = arg(argv, 0);
              return <String, dynamic>{
                "star": $star,
                "branch": maybeGet(
                  invoke(get($limits, "verifiedShangShi"), "find", <dynamic>[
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
    ],
  ]);
  dynamic $sunMingBrightDoubleGuardCandidate = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[
      callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
        get($sun, "decadalRelation"),
        <dynamic>["守"],
      ]),
      callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
        get($sun, "minorRelation"),
        <dynamic>["守"],
      ]),
      (truth((get($sun, "verseGrade") == absent))
          ? absent
          : invoke(<dynamic>["庙", "旺"], "includes", <dynamic>[get($sun, "verseGrade")])),
      callFn(v54_ziwei_solar_wu_po_limits_invert, <dynamic>[
        callFn($present, <dynamic>[$sunMingNamedHazards]),
      ]),
      callFn(v54_ziwei_solar_wu_po_limits_invert, <dynamic>[$sunTaboo]),
    ],
  ]);
  dynamic $sunMingBrightDoubleGuardWitness = (truth(($sunMingBrightDoubleGuardCandidate == true))
      ? <String, dynamic>{
          "branch": get($sun, "branch"),
          "grade": get($sun, "verseGrade"),
          "hazards": $sunMingNamedHazards,
          "taboos": $sunTaboos,
        }
      : absent);
  dynamic $sunTabooShaSharedPalaces = (truth(($sunEncounter == true))
      ? invoke($sunTaboos, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $taboo = arg(argv, 0);
            return (truth(
                  invoke(v54_ziwei_solar_wu_po_limits_area, "includes", <dynamic>[
                    fallback(get($taboo, "relation"), () => ""),
                  ]),
                )
                ? invoke(
                    invoke($sunHazards, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $sha = arg(argv, 0);
                        return (get($sha, "branch") == get($taboo, "branch"));
                      },
                    ]),
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $sha = arg(argv, 0);
                        return <String, dynamic>{...fields($taboo), "sha": get($sha, "star")};
                      },
                    ],
                  )
                : <dynamic>[]);
          },
        ])
      : <dynamic>[]);
  dynamic $sunConditionsClear = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[
      callFn(v54_ziwei_solar_wu_po_limits_invert, <dynamic>[$sunFallenWithSha]),
      callFn(v54_ziwei_solar_wu_po_limits_invert, <dynamic>[$sunTabooWithSha]),
    ],
  ]);
  dynamic $sunDarkWitness = get(
    callFn($positions, <dynamic>[
      get($sun, "branch"),
      <dynamic>[
        <String, dynamic>{"star": "巨门", "branch": get(get($limits, "birthAnchoredMajorBranches"), "巨门")},
      ],
    ]),
    keyOf(0),
  );
  dynamic $sunMingDimPairDoubleGuard = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[
      (truth((get($sun, "solarPhase") == absent)) ? absent : (get($sun, "solarPhase") == "偏垣")),
      callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
        get($sunDarkWitness, "relation"),
        <dynamic>["守"],
      ]),
      callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
        get($sun, "decadalRelation"),
        <dynamic>["守"],
      ]),
      callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
        get($sun, "minorRelation"),
        <dynamic>["守"],
      ]),
    ],
  ]);
  dynamic $sunDarkVerifiedYangTuo = callFn($positions, <dynamic>[
    get($sun, "branch"),
    get($limits, "verifiedNatalYangTuo"),
  ]);
  dynamic $sunDarkBase = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[
      get($sun, "guarded"),
      (truth((get($sun, "solarPhase") == absent)) ? absent : (get($sun, "solarPhase") == "偏垣")),
      callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
        get($sunDarkWitness, "relation"),
        v54_ziwei_solar_wu_po_limits_area,
      ]),
      callFn($present, <dynamic>[$sunDarkVerifiedYangTuo]),
    ],
  ]);
  dynamic $sunDarkCandidate = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[
      $sunDarkBase,
      callFn($present, <dynamic>[
        callFn($positions, <dynamic>[get($sun, "branch"), $fireBell]),
      ]),
    ],
  ]);
  dynamic $sunDarkQuanshuFixedFireBell = callFn($positions, <dynamic>[
    get($sun, "branch"),
    get($limits, "quanshuFixedFireBell"),
  ]);
  dynamic $sunDarkQuanshuFixedCandidate = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[
      $sunDarkBase,
      callFn($present, <dynamic>[$sunDarkQuanshuFixedFireBell]),
    ],
  ]);
  final temp2 = valuesOf($sunDarkQuanshuFixedFireBell).toList();
  dynamic $darkFire = arg(temp2, 0);
  dynamic $darkBell = arg(temp2, 1);
  dynamic $sunDarkMingDoubleGuardCandidate = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[
      $sunMingDimPairDoubleGuard,
      callFn($present, <dynamic>[$sunDarkVerifiedYangTuo]),
      callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
        get($darkFire, "relation"),
        <dynamic>["冲"],
      ]),
      callFn(v54_ziwei_solar_wu_po_limits_invert, <dynamic>[
        callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
          get($darkBell, "relation"),
          v54_ziwei_solar_wu_po_limits_area,
        ]),
      ]),
    ],
  ]);
  dynamic $sunDarkMingDoubleGuardWitness = (truth(($sunDarkMingDoubleGuardCandidate == true))
      ? <String, dynamic>{
          "branch": get($sun, "branch"),
          "jumen": $sunDarkWitness,
          "fire": $darkFire,
          "bell": $darkBell,
          "yangTuo": invoke($sunDarkVerifiedYangTuo, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
                get($row, "relation"),
                v54_ziwei_solar_wu_po_limits_area,
              ]);
            },
          ]),
        }
      : absent);
  dynamic $wu = callFn($subject, <dynamic>["武曲", get($limits, "verifiedWuquBranch"), $verifiedMinor, $verifiedDecadal]);
  dynamic $chang = callFn($locate, <dynamic>["文昌"]);
  dynamic $wuChang = get(
    callFn($positions, <dynamic>[
      get($wu, "branch"),
      <dynamic>[$chang],
    ]),
    keyOf(0),
  );
  dynamic $wuLiteraryPair = <dynamic>[
    $wuChang,
    get(
      callFn($positions, <dynamic>[
        get($wu, "branch"),
        <dynamic>[
          callFn($locate, <dynamic>["文曲"]),
        ],
      ]),
      keyOf(0),
    ),
  ];
  dynamic $wuAssistants = invoke(
    callFn($positions, <dynamic>[
      get($wu, "branch"),
      invoke(<dynamic>["左辅", "右弼"], "map", <dynamic>[$locate]),
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          "changRelation": callFn(v54_ziwei_solar_wu_po_limits_contact, <dynamic>[
            get($chang, "branch"),
            get($row, "branch"),
          ]),
        };
      },
    ],
  );
  dynamic $wuTemple = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[
      get($wu, "guarded"),
      (truth((get($wu, "verseGrade") == absent)) ? absent : (get($wu, "verseGrade") == "庙")),
    ],
  ]);
  dynamic $wuMingTempleChangQuCandidate = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[
      $wuTemple,
      ...valuesOf(
        invoke($wuLiteraryPair, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
              get($row, "relation"),
              <dynamic>["守"],
            ]);
          },
        ]),
      ),
    ],
  ]);
  dynamic $wuChangContact = callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
    get($wuChang, "relation"),
    v54_ziwei_solar_wu_po_limits_area,
  ]);
  dynamic $wuChangNeighbor = callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
    get($wuChang, "relation"),
    <dynamic>["邻宫"],
  ]);
  dynamic $wuChangAssistants = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[
      $wuChangContact,
      ...valuesOf(
        invoke($wuAssistants, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
              get($row, "changRelation"),
              v54_ziwei_solar_wu_po_limits_area,
            ]);
          },
        ]),
      ),
    ],
  ]);
  dynamic $wuTempleMingCoSeatedCompanionsAtDoubleGuard = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[
      $wuTemple,
      callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
        get($wu, "decadalRelation"),
        <dynamic>["守"],
      ]),
      callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
        get($wu, "minorRelation"),
        <dynamic>["守"],
      ]),
      ...valuesOf(
        invoke($wuAssistants, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
              get($row, "changRelation"),
              <dynamic>["守"],
            ]);
          },
        ]),
      ),
    ],
  ]);
  dynamic $wuTempleMingChangFuBiDoubleGuardCandidate = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[
      $wuTempleMingCoSeatedCompanionsAtDoubleGuard,
      callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
        get($wuChang, "relation"),
        <dynamic>["守"],
      ]),
    ],
  ]);
  dynamic $wuTempleMingChangFuBiOpposedDoubleGuardCandidate = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[
      $wuTempleMingCoSeatedCompanionsAtDoubleGuard,
      callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
        get($wuChang, "relation"),
        <dynamic>["冲"],
      ]),
    ],
  ]);
  dynamic $wuTempleMingChangFuBiOpposedDoubleGuardWitness =
      (truth(($wuTempleMingChangFuBiOpposedDoubleGuardCandidate == true))
      ? <String, dynamic>{"wuBranch": get($wu, "branch"), "chang": $wuChang, "assistants": $wuAssistants}
      : absent);
  dynamic $wuTempleChangFlankedCandidate = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[
      $wuTemple,
      $wuChangContact,
      callFn(v54_ziwei_solar_wu_po_limits_flanked, <dynamic>[
        get($chang, "branch"),
        get(get($wuAssistants, keyOf(0)), "branch"),
        get(get($wuAssistants, keyOf(1)), "branch"),
      ]),
    ],
  ]);
  dynamic $wuQuanChecks = (truth($matchingTransformations)
      ? invoke(
          invoke(get($transformations, "seats"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $seat = arg(argv, 0);
              return both(
                (get($seat, "branch") == get($wu, "branch")),
                () =>
                    ((truth((get($seat, "layer") == "minor")) ? $verifiedMinor : $verifiedDecadal) ==
                    get($seat, "branch")),
              );
            },
          ]),
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $seat = arg(argv, 0);
              return invoke(get($seat, "groups"), "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $group = arg(argv, 0);
                  dynamic $quan = invoke(get($group, "stars"), "find", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get($row, "kind") == "权");
                    },
                  ]);
                  dynamic $candidate =
                      ((truth((get($group, "layer") == "decadal")) && truth(($verifiedDecadal == absent)))
                      ? absent
                      : both(
                          $quan,
                          () => callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
                            <dynamic>[
                              (get($quan, "star") == "武曲"),
                              callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
                                callFn(v54_ziwei_solar_wu_po_limits_contact, <dynamic>[
                                  get($seat, "branch"),
                                  get($quan, "branch"),
                                ]),
                                <dynamic>["守"],
                              ]),
                            ],
                          ]),
                        ));
                  return <String, dynamic>{
                    "scope": get($seat, "layer"),
                    "layer": get($group, "layer"),
                    "stem": get($group, "stem"),
                    "branch": maybeGet($quan, "branch"),
                    "candidate": $candidate,
                  };
                  return absent;
                },
              ]);
            },
          ],
        )
      : <dynamic>[]);
  dynamic $wuQuanAtLimitCandidate = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[
      get($wu, "guarded"),
      (truth(get($wuQuanChecks, "length"))
          ? callFn(v54_ziwei_solar_wu_po_limits_any, <dynamic>[
              invoke($wuQuanChecks, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return get($row, "candidate");
                },
              ]),
            ])
          : absent),
    ],
  ]);
  dynamic $wuQuanWitnesses = invoke(
    invoke($wuQuanChecks, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "candidate") == true);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp3 = arg(argv, 0);
        dynamic $scope = get(temp3, "scope");
        dynamic $layer = get(temp3, "layer");
        dynamic $stem = get(temp3, "stem");
        dynamic $branch = get(temp3, "branch");
        return <String, dynamic>{"scope": $scope, "layer": $layer, "stem": $stem, "branch": $branch};
      },
    ],
  );
  dynamic $wuQuanScopeCandidates = invoke(
    <dynamic>["decadal", "minor"],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $scope = arg(argv, 0);
        dynamic $checks = invoke($wuQuanChecks, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "scope") == $scope);
          },
        ]);
        dynamic $natal = invoke($checks, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "layer") == "natal");
          },
        ]);
        dynamic $natalQuan = (truth((maybeGet($natal, "stem") == absent))
            ? absent
            : both((get($natal, "stem") == "庚"), () => get($natal, "candidate")));
        return <String, dynamic>{
          "scope": $scope,
          "candidate": (truth(get($checks, "length"))
              ? callFn(v54_ziwei_solar_wu_po_limits_any, <dynamic>[
                  invoke($checks, "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return get($row, "candidate");
                    },
                  ]),
                ])
              : absent),
          "natalQuan": $natalQuan,
        };
        return absent;
      },
    ],
  );
  dynamic $wuQuanAssistedCandidate = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[
      $wuQuanAtLimitCandidate,
      ...valuesOf(
        invoke($wuAssistants, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
              get($row, "relation"),
              v54_ziwei_solar_wu_po_limits_area,
            ]);
          },
        ]),
      ),
    ],
  ]);
  dynamic $po = callFn($subject, <dynamic>[
    "破军",
    get($limits, "verifiedPojunBranch"),
    $verifiedMinor,
    $verifiedDecadal,
  ]);
  dynamic $poChang = get(
    callFn($positions, <dynamic>[
      get($po, "branch"),
      <dynamic>[$chang],
    ]),
    keyOf(0),
  );
  dynamic $poNobles = invoke(
    callFn($positions, <dynamic>[
      get($po, "branch"),
      invoke(get($limits, "verifiedBellNatalAid"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "star") == "魁钺组");
        },
      ]),
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          "changRelation": callFn(v54_ziwei_solar_wu_po_limits_contact, <dynamic>[
            get($chang, "branch"),
            get($row, "branch"),
          ]),
        };
      },
    ],
  );
  dynamic $poBlades = callFn($positions, <dynamic>[get($po, "branch"), get($limits, "verifiedNatalYangTuo")]);
  dynamic $poHazards = <dynamic>[
    ...valuesOf($poBlades),
    ...valuesOf(callFn($positions, <dynamic>[get($po, "branch"), $fireBell])),
  ];
  dynamic $poTemple = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[
      get($po, "guarded"),
      (truth((get($po, "verseGrade") == absent)) ? absent : (get($po, "verseGrade") == "庙")),
    ],
  ]);
  dynamic $poCompanions = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[
      callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[get($poChang, "relation"), v54_ziwei_solar_wu_po_limits_area]),
      callFn($present, <dynamic>[$poNobles]),
    ],
  ]);
  dynamic $poJoinedNoble = callFn(v54_ziwei_solar_wu_po_limits_any, <dynamic>[
    invoke($poNobles, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
          <dynamic>[
            callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
              get($row, "relation"),
              v54_ziwei_solar_wu_po_limits_area,
            ]),
            callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
              get($row, "changRelation"),
              <dynamic>["守"],
            ]),
          ],
        ]);
      },
    ]),
  ]);
  dynamic $poBothNobles = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[
      callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[get($poChang, "relation"), v54_ziwei_solar_wu_po_limits_area]),
      ...valuesOf(
        invoke($poNobles, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
              get($row, "relation"),
              v54_ziwei_solar_wu_po_limits_area,
            ]);
          },
        ]),
      ),
    ],
  ]);
  dynamic $poHasHazard = callFn($present, <dynamic>[$poHazards]);
  dynamic $poLianzhen = get(
    callFn($positions, <dynamic>[
      get($po, "branch"),
      <dynamic>[
        <String, dynamic>{"star": "廉贞", "branch": get($limits, "verifiedLianzhenBranch")},
      ],
    ]),
    keyOf(0),
  );
  dynamic $poMingFireBell = callFn($positions, <dynamic>[get($po, "branch"), get($limits, "quanshuFixedFireBell")]);
  dynamic $poTempleMingHazards = <dynamic>[...valuesOf($poBlades), ...valuesOf($poMingFireBell)];
  dynamic $poTempleMingNamedShaClearCandidate = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[
      $poTemple,
      callFn(v54_ziwei_solar_wu_po_limits_invert, <dynamic>[
        callFn($present, <dynamic>[$poTempleMingHazards]),
      ]),
    ],
  ]);
  dynamic $poMingJoinedNoblePlacementProof = (truth(($poJoinedNoble == true))
      ? "quanshu-ming-chang-noble-auxiliary-layer-v1"
      : absent);
  dynamic $poTempleMingJoinedSupportCandidate = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[$poTempleMingNamedShaClearCandidate, $poJoinedNoble],
  ]);
  dynamic $poTempleMingJoinedBothNoblesCandidate = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[
      $poTempleMingJoinedSupportCandidate,
      ...valuesOf(
        invoke($poNobles, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
              get($row, "relation"),
              v54_ziwei_solar_wu_po_limits_area,
            ]);
          },
        ]),
      ),
    ],
  ]);
  dynamic $poTempleMingChangTwoNoblesDistinctTrineDoubleGuardCandidate = callFn(
    v54_ziwei_solar_wu_po_limits_all,
    <dynamic>[
      <dynamic>[
        $poTempleMingNamedShaClearCandidate,
        callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
          get($po, "decadalRelation"),
          <dynamic>["守"],
        ]),
        callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
          get($po, "minorRelation"),
          <dynamic>["守"],
        ]),
        callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
          get($poChang, "relation"),
          <dynamic>["三合"],
        ]),
        ...valuesOf(
          invoke($poNobles, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
                <dynamic>[
                  callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
                    get($row, "relation"),
                    <dynamic>["守", "三合"],
                  ]),
                  callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
                    get($row, "changRelation"),
                    <dynamic>["三合"],
                  ]),
                ],
              ]);
            },
          ]),
        ),
      ],
    ],
  );
  dynamic $poTempleMingChangTwoNoblesDistinctTrineDoubleGuardWitness =
      (truth(($poTempleMingChangTwoNoblesDistinctTrineDoubleGuardCandidate == true))
      ? <String, dynamic>{"poBranch": get($po, "branch"), "chang": $poChang, "nobles": $poNobles}
      : absent);
  dynamic $poFallenMingBladeFireBellCandidate = callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
    <dynamic>[
      get($po, "guarded"),
      (truth((get($po, "verseGrade") == absent)) ? absent : (get($po, "verseGrade") == "陷")),
      callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
        get($poLianzhen, "relation"),
        <dynamic>["守"],
      ]),
      callFn(v54_ziwei_solar_wu_po_limits_any, <dynamic>[
        invoke($poBlades, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
              get($row, "relation"),
              <dynamic>["守"],
            ]);
          },
        ]),
      ]),
      callFn(v54_ziwei_solar_wu_po_limits_any, <dynamic>[
        invoke($poMingFireBell, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v54_ziwei_solar_wu_po_limits_at, <dynamic>[
              get($row, "relation"),
              <dynamic>["守"],
            ]);
          },
        ]),
      ]),
    ],
  ]);
  dynamic $poFallenMingBladeFireBellWitness = (truth(($poFallenMingBladeFireBellCandidate == true))
      ? <String, dynamic>{
          "branch": get($po, "branch"),
          "grade": "陷",
          "coGuards": invoke(
            invoke(
              <dynamic>[$poLianzhen, ...valuesOf($poBlades), ...valuesOf($poMingFireBell)],
              "filter",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "relation") == "守");
                },
              ],
            ),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                final temp4 = arg(argv, 0);
                dynamic $star = get(temp4, "star");
                dynamic $branch = get(temp4, "branch");
                return <String, dynamic>{"star": $star, "branch": $branch};
              },
            ],
          ),
        }
      : absent);
  return <String, dynamic>{
    "ready": true,
    "profile": get(v54_ziwei_solar_wu_po_limits_quanshuSolarWuPoPolicy, "profile"),
    "lunarYear": $lunarYear,
    "annualBranch": $annualBranch,
    "decadalBranch": $decadalBranch,
    "minorBranch": $minorBranch,
    "starPlacementProof": get($limits, "starPlacementProof"),
    "limitPlacementProof": get($limits, "limitPlacementProof"),
    "ziweiBirthAnchorVerified": get($limits, "ziweiBirthAnchorVerified"),
    "sourceDecadal": get($limits, "sourceDecadal"),
    "sourceMinor": get($limits, "sourceMinor"),
    "sun": $sun,
    "sunTaboos": $sunTaboos,
    "sunHazards": $sunHazards,
    "sunDarkWitness": $sunDarkWitness,
    "sunDarkCandidate": $sunDarkCandidate,
    "sunTabooShaSharedPalaces": $sunTabooShaSharedPalaces,
    "quanshuFixedFireBellProfile": v31_ziwei_firebell_positions_quanshuFixedFireBellProfile,
    "sunDarkQuanshuFixedFireBell": $sunDarkQuanshuFixedFireBell,
    "sunDarkQuanshuFixedCandidate": $sunDarkQuanshuFixedCandidate,
    "sunMingDimPairDoubleGuard": $sunMingDimPairDoubleGuard,
    "sunDarkMingDoubleGuardCandidate": $sunDarkMingDoubleGuardCandidate,
    "sunDarkMingDoubleGuardWitness": $sunDarkMingDoubleGuardWitness,
    "sunHarmoniousCandidate": callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
      <dynamic>[get($sun, "guarded"), $sunConditionsClear],
    ]),
    "sunTwoLimitAspectCandidate": callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
      <dynamic>[$sunAspectedByBothLimits, $sunConditionsClear],
    ]),
    "sunFallenShaCandidate": callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
      <dynamic>[$sunEncounter, $sunFallenWithSha],
    ]),
    "sunTabooShaCandidate": callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
      <dynamic>[$sunEncounter, $sunTabooWithSha],
    ]),
    "sunMingFixedHazards": $sunMingFixedHazards,
    "sunMingBrightDoubleGuardCandidate": $sunMingBrightDoubleGuardCandidate,
    "sunMingBrightDoubleGuardWitness": $sunMingBrightDoubleGuardWitness,
    "sunMingFixedHarmoniousCandidate": callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
      <dynamic>[get($sun, "guarded"), $sunMingFixedClear],
    ]),
    "sunMingFixedTwoLimitAspectCandidate": callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
      <dynamic>[$sunAspectedByBothLimits, $sunMingFixedClear],
    ]),
    "sunMingFixedFallenShaCandidate": callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
      <dynamic>[$sunEncounter, $sunMingFixedFallenSha],
    ]),
    "sunMingFixedTabooShaCandidate": callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
      <dynamic>[$sunEncounter, $sunMingFixedTabooSha],
    ]),
    "wu": $wu,
    "wuChang": $wuChang,
    "wuAssistants": $wuAssistants,
    "wuTempleAtVerifiedLimitCandidate": $wuTemple,
    "wuTempleChangCandidate": callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
      <dynamic>[$wuTemple, $wuChangContact],
    ]),
    "wuTempleChangNeighborCandidate": callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
      <dynamic>[$wuTemple, $wuChangNeighbor],
    ]),
    "wuTemplePlainCandidate": callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
      <dynamic>[
        $wuTemple,
        callFn(v54_ziwei_solar_wu_po_limits_invert, <dynamic>[
          callFn(v54_ziwei_solar_wu_po_limits_any, <dynamic>[
            <dynamic>[$wuChangContact, $wuChangNeighbor],
          ]),
        ]),
      ],
    ]),
    "wuTempleChangAssistantsCandidate": callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
      <dynamic>[$wuTemple, $wuChangAssistants],
    ]),
    "wuTempleChangFlankedCandidate": $wuTempleChangFlankedCandidate,
    "wuTempleMingChangFuBiDoubleGuardCandidate": $wuTempleMingChangFuBiDoubleGuardCandidate,
    "wuTempleMingChangFuBiOpposedDoubleGuardCandidate": $wuTempleMingChangFuBiOpposedDoubleGuardCandidate,
    "wuTempleMingChangFuBiOpposedDoubleGuardWitness": $wuTempleMingChangFuBiOpposedDoubleGuardWitness,
    "wuMingTempleChangQuCandidate": $wuMingTempleChangQuCandidate,
    "wuLiteraryPair": $wuLiteraryPair,
    "wuQuanAtLimitCandidate": $wuQuanAtLimitCandidate,
    "wuQuanWitnesses": $wuQuanWitnesses,
    "wuQuanScopeCandidates": $wuQuanScopeCandidates,
    "wuQuanAssistedCandidate": $wuQuanAssistedCandidate,
    "po": $po,
    "poChang": $poChang,
    "poNobles": $poNobles,
    "poHazards": $poHazards,
    "poTempleAtVerifiedLimitCandidate": $poTemple,
    "poTemplePlainCandidate": callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
      <dynamic>[
        $poTemple,
        callFn(v54_ziwei_solar_wu_po_limits_invert, <dynamic>[$poCompanions]),
        callFn(v54_ziwei_solar_wu_po_limits_invert, <dynamic>[$poHasHazard]),
      ],
    ]),
    "poTempleSupportCandidate": callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
      <dynamic>[
        $poTemple,
        $poCompanions,
        callFn(v54_ziwei_solar_wu_po_limits_invert, <dynamic>[$poHasHazard]),
      ],
    ]),
    "poTempleJoinedSupportCandidate": callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
      <dynamic>[
        $poTemple,
        $poJoinedNoble,
        callFn(v54_ziwei_solar_wu_po_limits_invert, <dynamic>[$poHasHazard]),
      ],
    ]),
    "poTempleBothNoblesCandidate": callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
      <dynamic>[
        $poTemple,
        $poBothNobles,
        callFn(v54_ziwei_solar_wu_po_limits_invert, <dynamic>[$poHasHazard]),
      ],
    ]),
    "poTempleAdverseCandidate": callFn(v54_ziwei_solar_wu_po_limits_all, <dynamic>[
      <dynamic>[$poTemple, $poHasHazard],
    ]),
    "poTempleMingNamedShaClearCandidate": $poTempleMingNamedShaClearCandidate,
    "poTempleMingJoinedSupportCandidate": $poTempleMingJoinedSupportCandidate,
    "poTempleMingJoinedBothNoblesCandidate": $poTempleMingJoinedBothNoblesCandidate,
    "poTempleMingChangTwoNoblesDistinctTrineDoubleGuardCandidate":
        $poTempleMingChangTwoNoblesDistinctTrineDoubleGuardCandidate,
    "poTempleMingChangTwoNoblesDistinctTrineDoubleGuardWitness":
        $poTempleMingChangTwoNoblesDistinctTrineDoubleGuardWitness,
    "poMingJoinedNoblePlacementProof": $poMingJoinedNoblePlacementProof,
    "poTempleMingHazards": $poTempleMingHazards,
    "poFallenMingBladeFireBellCandidate": $poFallenMingBladeFireBellCandidate,
    "poFallenMingBladeFireBellWitness": $poFallenMingBladeFireBellWitness,
  };
  return absent;
}
