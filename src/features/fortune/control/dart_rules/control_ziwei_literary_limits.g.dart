// GENERATED from src/features/fortune/control/ziwei-literary-limits.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v49_ziwei_literary_limits_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v49_ziwei_literary_limits_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v49_ziwei_literary_limits_visible = <dynamic>["守", "冲", "三合"];
dynamic v49_ziwei_literary_limits_verifiedMingKeChangStems = construct(setFn, <dynamic>[
  <dynamic>["甲", "乙", "丁", "戊", "己", "辛", "壬", "癸"],
]);
dynamic v49_ziwei_literary_limits_jielanAnnualChangBranches = "巳午申酉申酉亥子寅卯";
dynamic v49_ziwei_literary_limits_any = (dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  return (truth(invoke($values, "includes", <dynamic>[true]))
      ? true
      : (truth(invoke($values, "includes", <dynamic>[absent])) ? absent : false));
};
dynamic v49_ziwei_literary_limits_all = (dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  return (truth(invoke($values, "includes", <dynamic>[false]))
      ? false
      : (truth(invoke($values, "includes", <dynamic>[absent])) ? absent : true));
};
dynamic v49_ziwei_literary_limits_relation = (dynamic self, List argv) {
  dynamic $focus = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  return ((truth($focus) && truth($target))
      ? callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[$focus, $target])
      : absent);
};
dynamic v49_ziwei_literary_limits_inArea = (dynamic self, List argv) {
  dynamic $contact = arg(argv, 0);
  return (truth(($contact == absent))
      ? absent
      : invoke(v49_ziwei_literary_limits_visible, "includes", <dynamic>[$contact]));
};
dynamic v49_ziwei_literary_limits_atSeat = (dynamic self, List argv) {
  dynamic $contact = arg(argv, 0);
  return (truth(($contact == absent)) ? absent : ($contact == "守"));
};
dynamic v49_ziwei_literary_limits_atTrine = (dynamic self, List argv) {
  dynamic $contact = arg(argv, 0);
  return (truth(($contact == absent)) ? absent : ($contact == "三合"));
};
dynamic v49_ziwei_literary_limits_atAspect = (dynamic self, List argv) {
  dynamic $contact = arg(argv, 0);
  return (truth(($contact == absent)) ? absent : invoke(<dynamic>["冲", "三合"], "includes", <dynamic>[$contact]));
};
dynamic v49_ziwei_literary_limits_twoTrines = (dynamic self, List argv) {
  dynamic $contacts = arg(argv, 0);
  dynamic $matched = get(
    invoke($contacts, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $contact = arg(argv, 0);
        return (callFn(v49_ziwei_literary_limits_atTrine, <dynamic>[$contact]) == true);
      },
    ]),
    "length",
  );
  if (truth(relation($matched, ">=", 2))) {
    return true;
  }
  return (truth(
        relation(
          plus(
            $matched,
            get(
              invoke($contacts, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $contact = arg(argv, 0);
                  return ($contact == absent);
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
      : false);
  return absent;
};
dynamic v49_ziwei_literary_limits_quanshuLiteraryLimitsPolicy = <String, dynamic>{
  "profile": "quanshu-literary-limits-v1",
  "limitEncounterProof": "quanshu-literary-verified-limit-witnesses-v1",
  "scope": "one-natal-candidate-and-native-lunar-year-decadal-minor-intersection",
  "chang": "independently-verified-natal-chang-in-three-scope-areas",
  "changLimits": "verified-native-lunar-year-decadal-range-and-source-minor-palace",
  "changExclusion": "listed-fallen-natal-chang-guarding-an-active-limit-with-named-sha-and-a-located-taboo-recipient",
  "changNanyangGrades": "nanyang-volume-three-wenchang-full-four-groups",
  "changTrineExclusion": "fallen-chang-guards-while-a-named-sha-and-a-taboo-recipient-share-one-trinal-palace",
  "ke": "ke-guards-and-chang-visible-or-chang-guards-and-ke-aspects-with-a-distinct-recipient",
  "keMajorBirthAnchor": v29_ziwei_birth_major_anchor_quanshuZiweiBirthAnchorProof,
  "keSharedAspect": "distinct-ke-recipient-and-verified-chang-share-one-opposed-or-trinal-palace-to-the-actual-limit",
  "keSplitAspect": "distinct-ke-recipient-and-verified-chang-aspect-the-same-actual-limit-from-different-palaces",
  "keSiblingLimits": "quanshu-nanyangtang-natal-ke-chang-sibling-limit-v1",
  "keMingNatalDoubleGuard": "quanshu-nanyangtang-natal-ke-chang-double-guard-v1",
  "keMingGeng": "quanshu-nanyangtang-geng-tiantong-ke-at-chang-v1",
  "keMingGengSharedLimitAspect":
      "verified-common-limits-guard-chang-or-ming-geng-tiantong-while-the-other-opposes-or-trines",
  "movingChangQu": "iztro-2.6.5-yearly-names-checked-against-ten-stem-coordinate-table",
  "jielanAnnualChang": "jielan-annual-chang-by-year-stem-v1",
  "movingAssistants":
      "both-moving-stars-visible-to-natal-life-and-one-guarding-a-limit-with-zuofu-and-youbi-in-its-trines",
  "movingNamedTrines": "two-distinct-named-natal-stars-or-two-verified-birth-stem-recipients-trine-the-same-limit",
  "movingMixedNamedTrines":
      "one-named-natal-ally-and-one-distinct-natal-ke-quan-lu-recipient-trine-the-same-verified-limit",
  "movingTaiZuo": "birth-day-forward-from-zuofu-backward-from-youbi-with-unique-archive-cross-check",
  "movingSourceSeats": "volume-one-si-you-on-the-verified-moving-pair-at-life-and-limit",
  "movingBothLimitsTrine": "both-verified-limits-share-a-seat-trined-by-the-moving-pair-sun-and-distinct-annual-hualu",
  "lu": "annual-lucun-and-annual-stem-hualu-kept-distinct",
  "horse":
      "verified-natal-horse-seated-with-companions-in-one-limit-or-lu-chang-at-horse-limit-with-zi-fu-visible-to-other-limit",
  "horseDoubleGuardAgreement":
      "both-verified-limits-and-all-five-named-stars-co-seated-with-two-independent-moving-chang-tables-agreeing",
  "lumingChang": "zhongyiming-suibi-luming-annual-chang-v1",
};
dynamic v49_ziwei_literary_limits_quanshuLumingChangBranch(dynamic self, List argv) {
  dynamic $annualStem = arg(argv, 0);
  dynamic $index = (truth((get($annualStem, "length") == 1))
      ? invoke(v49_ziwei_literary_limits_stems, "indexOf", <dynamic>[$annualStem])
      : (-1));
  return (truth(relation($index, "<", 0)) ? absent : get("巳午申酉申酉戌亥子丑", keyOf($index)));
  return absent;
}

dynamic v49_ziwei_literary_limits_movingChangQu(dynamic self, List argv) {
  dynamic $stem = arg(argv, 0);
  dynamic $palaces = arg(argv, 1);
  dynamic $index = (truth((get($stem, "length") == 1))
      ? invoke(v49_ziwei_literary_limits_stems, "indexOf", <dynamic>[$stem])
      : (-1));
  return invoke(
    <dynamic>[
      <String, dynamic>{
        "star": "流昌",
        "expected": get(v49_ziwei_literary_limits_jielanAnnualChangBranches, keyOf($index)),
      },
      <String, dynamic>{"star": "流曲", "expected": get("酉申午巳午巳卯寅子亥", keyOf($index))},
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        dynamic $positions = invoke($palaces, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $palace = arg(argv, 0);
            return fallback(
              maybeInvoke(
                maybeInvoke(get($palace, "movingStarIds"), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $star = arg(argv, 0);
                    return ($star == get($row, "star"));
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    return get($palace, "branch");
                  },
                ],
              ),
              () => <dynamic>[],
            );
          },
        ]);
        return <String, dynamic>{
          "star": get($row, "star"),
          "branch":
              ((truth((get($positions, "length") == 1)) && truth((get($positions, keyOf(0)) == get($row, "expected"))))
              ? get($row, "expected")
              : absent),
        };
        return absent;
      },
    ],
  );
  return absent;
}

dynamic v49_ziwei_literary_limits_quanshuLiteraryLimits(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $transformed = arg(argv, 1);
  dynamic $yearlyPalaces = arg(argv, 2);
  if (!truth(get($transformed, "ready"))) {
    return <String, dynamic>{"ready": false};
  }
  final temp1 = $transformed;
  dynamic $lunarYear = get(temp1, "lunarYear");
  dynamic $annualStem = get(temp1, "annualStem");
  dynamic $annualBranch = get(temp1, "annualBranch");
  dynamic $decadalBranch = get(temp1, "decadalBranch");
  dynamic $minorBranch = get(temp1, "minorBranch");
  final temp2 = valuesOf(get($transformed, "seats")).toList();
  dynamic $firstLimit = arg(temp2, 0);
  dynamic $chang = maybeGet(
    maybeInvoke(maybeGet($firstLimit, "helpers"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "star") == "文昌");
      },
    ]),
    "branch",
  );
  dynamic $changGrade = (truth($chang) ? callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>["文昌", $chang]) : absent);
  dynamic $changNanyangGrade = (truth(($chang == absent))
      ? absent
      : (truth(invoke("寅午戌", "includes", <dynamic>[$chang]))
            ? "陷"
            : (truth(invoke("申子辰", "includes", <dynamic>[$chang]))
                  ? "地"
                  : (truth(invoke("巳酉丑", "includes", <dynamic>[$chang])) ? "庙" : "利"))));
  dynamic $verifiedMinor = (truth((maybeGet(get($transformed, "sourceMinor"), "verified") == true)) ? true : absent);
  dynamic $decadalPalace = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $palace = arg(argv, 0);
      return (get($palace, "earthlyBranch") == $decadalBranch);
    },
  ]);
  dynamic $basis = callFn(v30_ziwei_quanshu_readQuanshuNatal, <dynamic>[$natal]);
  dynamic $verifiedLifeBureau = (truth((get($basis, "status") == "ready"))
      ? get(callFn(v32_ziwei_growth_stages_quanshuLifeBureau, <dynamic>[$natal, $basis]), "verifiedLifeBureau")
      : absent);
  dynamic $sourceDecadal = (truth((get($basis, "status") == "ready"))
      ? callFn(v32_ziwei_growth_stages_quanshuDecadalVerification, <dynamic>[
          $natal,
          $basis,
          $decadalPalace,
          $lunarYear,
          $verifiedLifeBureau,
        ])
      : absent);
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
  dynamic $archivedAtLayer = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    dynamic $layer = arg(argv, 1);
    dynamic $placement = invoke($archive, "get", <dynamic>[$star]);
    return (truth((maybeGet($placement, "layer") == $layer)) ? get($placement, "branch") : absent);
    return absent;
  };
  dynamic $sourceMajors = callFn(v30_ziwei_quanshu_quanshuVerifiedMajorPositions, <dynamic>[
    (dynamic self, List argv) {
      dynamic $star = arg(argv, 0);
      return callFn($archivedAtLayer, <dynamic>[$star, "majorStars"]);
    },
  ]);
  dynamic $expectedZiwei = callFn(v29_ziwei_birth_major_anchor_quanshuZiweiBirthAnchor, <dynamic>[
    $natal,
    $verifiedLifeBureau,
  ]);
  dynamic $locatedZiwei = invoke($sourceMajors, "get", <dynamic>["紫微"]);
  dynamic $keMajorBirthAnchorVerified = ((truth($expectedZiwei) && truth($locatedZiwei))
      ? ($expectedZiwei == $locatedZiwei)
      : absent);
  dynamic $verifiedKeRecipient = (dynamic self, List argv) {
    dynamic $recipient = arg(argv, 0);
    if (((truth($recipient) &&
            truth(invoke(v30_ziwei_quanshu_quanshuMajorStarNames, "includes", <dynamic>[get($recipient, "star")]))) &&
        truth(($keMajorBirthAnchorVerified != true)))) {
      return <String, dynamic>{...fields($recipient), "branch": absent, "relation": absent};
    }
    return $recipient;
    return absent;
  };
  dynamic $verifiedDecadal = (truth((maybeGet($sourceDecadal, "verified") == true)) ? true : absent);
  dynamic $verifiedLayer = (dynamic self, List argv) {
    dynamic $layer = arg(argv, 0);
    return both(
      either(($layer != "decadal"), () => ($verifiedDecadal == true)),
      () => either(($layer != "minor"), () => ($verifiedMinor == true)),
    );
  };
  dynamic $changContacts = <String, dynamic>{
    "yearly": callFn(v49_ziwei_literary_limits_relation, <dynamic>[$annualBranch, $chang]),
    "decadal": callFn(v49_ziwei_literary_limits_relation, <dynamic>[
      (truth(($verifiedDecadal == true)) ? $decadalBranch : absent),
      $chang,
    ]),
    "minor": callFn(v49_ziwei_literary_limits_relation, <dynamic>[
      (truth(($verifiedMinor == true)) ? $minorBranch : absent),
      $chang,
    ]),
  };
  dynamic $verifiedDoubleChangGuard = callFn(v49_ziwei_literary_limits_all, <dynamic>[
    <dynamic>[
      $verifiedMinor,
      callFn(v49_ziwei_literary_limits_atSeat, <dynamic>[get($changContacts, "decadal")]),
      callFn(v49_ziwei_literary_limits_atSeat, <dynamic>[get($changContacts, "minor")]),
    ],
  ]);
  dynamic $natalTransform = maybeInvoke(maybeGet($firstLimit, "groups"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $group = arg(argv, 0);
      return (get($group, "layer") == "natal");
    },
  ]);
  dynamic $natalKe = callFn($verifiedKeRecipient, <dynamic>[
    maybeInvoke(maybeGet($natalTransform, "stars"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "kind") == "科");
      },
    ]),
  ]);
  dynamic $keChangVerifiedDoubleGuard = callFn(v49_ziwei_literary_limits_all, <dynamic>[
    <dynamic>[
      $verifiedDoubleChangGuard,
      (truth(($natalKe == absent)) ? absent : (get($natalKe, "star") != "文昌")),
      callFn(v49_ziwei_literary_limits_atSeat, <dynamic>[
        callFn(v49_ziwei_literary_limits_relation, <dynamic>[$chang, maybeGet($natalKe, "branch")]),
      ]),
    ],
  ]);
  dynamic $sourceKeAtChang = callFn(v49_ziwei_literary_limits_all, <dynamic>[
    <dynamic>[
      (truth((maybeGet($natalTransform, "stem") == absent))
          ? absent
          : invoke(v49_ziwei_literary_limits_verifiedMingKeChangStems, "has", <dynamic>[get($natalTransform, "stem")])),
      (truth(($natalKe == absent)) ? absent : (get($natalKe, "star") != "文昌")),
      callFn(v49_ziwei_literary_limits_atSeat, <dynamic>[
        callFn(v49_ziwei_literary_limits_relation, <dynamic>[$chang, maybeGet($natalKe, "branch")]),
      ]),
    ],
  ]);
  dynamic $limitContacts = <dynamic>[get($changContacts, "decadal"), get($changContacts, "minor")];
  dynamic $siblingLimit = (dynamic self, List argv) {
    dynamic $keAtChang = arg(argv, 0);
    dynamic $aspect = arg(argv, 1);
    return callFn(v49_ziwei_literary_limits_all, <dynamic>[
      <dynamic>[
        $keAtChang,
        $verifiedMinor,
        callFn(v49_ziwei_literary_limits_any, <dynamic>[
          invoke($limitContacts, "map", <dynamic>[v49_ziwei_literary_limits_atSeat]),
        ]),
        callFn(v49_ziwei_literary_limits_any, <dynamic>[
          invoke($limitContacts, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              return (truth(($contact == absent)) ? absent : ($contact == $aspect));
            },
          ]),
        ]),
      ],
    ]);
  };
  dynamic $keChangVerifiedOpposedLimit = callFn($siblingLimit, <dynamic>[$sourceKeAtChang, "冲"]);
  dynamic $keChangVerifiedTrineLimit = callFn($siblingLimit, <dynamic>[$sourceKeAtChang, "三合"]);
  dynamic $keChangVerifiedSiblingWitness = ((truth($keChangVerifiedOpposedLimit) || truth($keChangVerifiedTrineLimit))
      ? <String, dynamic>{
          "stem": maybeGet($natalTransform, "stem"),
          "star": maybeGet($natalKe, "star"),
          "branch": $chang,
          "decadal": <String, dynamic>{"branch": $decadalBranch, "relation": get($changContacts, "decadal")},
          "minor": <String, dynamic>{"branch": $minorBranch, "relation": get($changContacts, "minor")},
        }
      : absent);
  dynamic $gengStem = (truth((maybeGet($natalTransform, "stem") == absent))
      ? absent
      : (get($natalTransform, "stem") == "庚"));
  dynamic $mingGengKeBranch = ((truth(($gengStem == true)) && truth(($keMajorBirthAnchorVerified == true)))
      ? invoke($sourceMajors, "get", <dynamic>["天同"])
      : absent);
  dynamic $mingGengKeAtChang = callFn(v49_ziwei_literary_limits_all, <dynamic>[
    <dynamic>[
      $gengStem,
      callFn(v49_ziwei_literary_limits_atSeat, <dynamic>[
        callFn(v49_ziwei_literary_limits_relation, <dynamic>[$chang, $mingGengKeBranch]),
      ]),
    ],
  ]);
  dynamic $keChangMingNatalDoubleGuard = callFn(v49_ziwei_literary_limits_all, <dynamic>[
    <dynamic>[
      $verifiedDoubleChangGuard,
      callFn(v49_ziwei_literary_limits_any, <dynamic>[
        <dynamic>[$sourceKeAtChang, $mingGengKeAtChang],
      ]),
    ],
  ]);
  dynamic $mingNatalKeBranch = (truth(($gengStem == true)) ? $mingGengKeBranch : maybeGet($natalKe, "branch"));
  dynamic $mingNatalKeAspect = callFn(v49_ziwei_literary_limits_relation, <dynamic>[$chang, $mingNatalKeBranch]);
  dynamic $hasDistinctMingNatalKe = (truth((maybeGet($natalTransform, "stem") == absent))
      ? absent
      : either(
          ($gengStem == true),
          () => invoke(v49_ziwei_literary_limits_verifiedMingKeChangStems, "has", <dynamic>[
            get($natalTransform, "stem"),
          ]),
        ));
  dynamic $keChangMingNatalDoubleGuardWithKeAspect = callFn(v49_ziwei_literary_limits_all, <dynamic>[
    <dynamic>[
      $verifiedDoubleChangGuard,
      $hasDistinctMingNatalKe,
      callFn(v49_ziwei_literary_limits_atAspect, <dynamic>[$mingNatalKeAspect]),
    ],
  ]);
  dynamic $keChangMingNatalDoubleGuardWithKeAspectWitness = (truth(($keChangMingNatalDoubleGuardWithKeAspect == true))
      ? <String, dynamic>{
          "stem": maybeGet($natalTransform, "stem"),
          "star": (truth($gengStem) ? "天同" : maybeGet($natalKe, "star")),
          "branch": $mingNatalKeBranch,
          "relation": $mingNatalKeAspect,
        }
      : absent);
  dynamic $keChangMingGengDoubleGuard = callFn(v49_ziwei_literary_limits_all, <dynamic>[
    <dynamic>[$verifiedDoubleChangGuard, $mingGengKeAtChang],
  ]);
  dynamic $keChangMingGengOpposedLimit = callFn($siblingLimit, <dynamic>[$mingGengKeAtChang, "冲"]);
  dynamic $keChangMingGengTrineLimit = callFn($siblingLimit, <dynamic>[$mingGengKeAtChang, "三合"]);
  dynamic $keChangMingGengWitness =
      (truth(
        (callFn(v49_ziwei_literary_limits_any, <dynamic>[
              <dynamic>[$keChangMingGengDoubleGuard, $keChangMingGengOpposedLimit, $keChangMingGengTrineLimit],
            ]) ==
            true),
      )
      ? <String, dynamic>{
          "stem": "庚",
          "star": "天同",
          "branch": $mingGengKeBranch,
          "decadal": <String, dynamic>{"branch": $decadalBranch, "relation": get($changContacts, "decadal")},
          "minor": <String, dynamic>{"branch": $minorBranch, "relation": get($changContacts, "minor")},
        }
      : absent);
  dynamic $verifiedCommonLimit = ((truth($verifiedDecadal) && truth($verifiedMinor))
      ? callFn(v49_ziwei_literary_limits_atSeat, <dynamic>[
          callFn(v49_ziwei_literary_limits_relation, <dynamic>[$decadalBranch, $minorBranch]),
        ])
      : absent);
  dynamic $mingNatalKeLimitRelation = callFn(v49_ziwei_literary_limits_relation, <dynamic>[
    (truth($verifiedDecadal) ? $decadalBranch : absent),
    $mingNatalKeBranch,
  ]);
  dynamic $keChangMingNatalKeAtDoubleGuardWithChangAspect = callFn(v49_ziwei_literary_limits_all, <dynamic>[
    <dynamic>[
      $verifiedCommonLimit,
      $hasDistinctMingNatalKe,
      callFn(v49_ziwei_literary_limits_atSeat, <dynamic>[$mingNatalKeLimitRelation]),
      callFn(v49_ziwei_literary_limits_atAspect, <dynamic>[get($changContacts, "decadal")]),
    ],
  ]);
  dynamic $keChangMingNatalKeAtDoubleGuardWithChangAspectWitness =
      (truth(($keChangMingNatalKeAtDoubleGuardWithChangAspect == true))
      ? <String, dynamic>{
          "stem": maybeGet($natalTransform, "stem"),
          "star": (truth($gengStem) ? "天同" : maybeGet($natalKe, "star")),
          "branch": $mingNatalKeBranch,
          "changBranch": $chang,
          "changRelation": get($changContacts, "decadal"),
        }
      : absent);
  dynamic $mingGengKeLimitRelation = callFn(v49_ziwei_literary_limits_relation, <dynamic>[
    (truth($verifiedDecadal) ? $decadalBranch : absent),
    $mingGengKeBranch,
  ]);
  dynamic $keChangMingGengSharedLimitAspect = callFn(v49_ziwei_literary_limits_all, <dynamic>[
    <dynamic>[
      $gengStem,
      $verifiedCommonLimit,
      callFn(v49_ziwei_literary_limits_any, <dynamic>[
        <dynamic>[
          callFn(v49_ziwei_literary_limits_all, <dynamic>[
            <dynamic>[
              callFn(v49_ziwei_literary_limits_atSeat, <dynamic>[get($changContacts, "decadal")]),
              callFn(v49_ziwei_literary_limits_atAspect, <dynamic>[$mingGengKeLimitRelation]),
            ],
          ]),
          callFn(v49_ziwei_literary_limits_all, <dynamic>[
            <dynamic>[
              callFn(v49_ziwei_literary_limits_atSeat, <dynamic>[$mingGengKeLimitRelation]),
              callFn(v49_ziwei_literary_limits_atAspect, <dynamic>[get($changContacts, "decadal")]),
            ],
          ]),
        ],
      ]),
    ],
  ]);
  dynamic $keChangMingGengSharedLimitAspectWitness = (truth(($keChangMingGengSharedLimitAspect == true))
      ? <String, dynamic>{
          "branch": $decadalBranch,
          "chang": <String, dynamic>{"branch": $chang, "relation": get($changContacts, "decadal")},
          "ke": <String, dynamic>{
            "stem": "庚",
            "star": "天同",
            "branch": $mingGengKeBranch,
            "relation": $mingGengKeLimitRelation,
          },
        }
      : absent);
  dynamic $sun = invoke($sourceMajors, "get", <dynamic>["太阳"]);
  dynamic $moon = invoke($sourceMajors, "get", <dynamic>["太阴"]);
  dynamic $archivedHorse = callFn($archivedAtLayer, <dynamic>["天马", "minorStars"]);
  dynamic $horse =
      (truth(
        ($archivedHorse ==
            callFn(v41_ziwei_firebell_quanshuHorseBranch, <dynamic>[
              get(get(get(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1)),
            ])),
      )
      ? $archivedHorse
      : absent);
  dynamic $natalStem = maybeGet(
    maybeInvoke(maybeGet($firstLimit, "groups"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $group = arg(argv, 0);
        return (get($group, "layer") == "natal");
      },
    ]),
    "stem",
  );
  dynamic $sourceLu = (truth($natalStem)
      ? get(callFn(v30_ziwei_quanshu_quanshuLuYangTuo, <dynamic>[$natalStem]), "lucunBranch")
      : absent);
  dynamic $nativeLu = (truth(($sourceLu == callFn($archivedAtLayer, <dynamic>["禄存", "minorStars"])))
      ? $sourceLu
      : absent);
  dynamic $horseMajors = invoke(
    <dynamic>["紫微", "天府"],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return <String, dynamic>{
          "star": $star,
          "branch": (truth(($keMajorBirthAnchorVerified == true))
              ? invoke($sourceMajors, "get", <dynamic>[$star])
              : absent),
        };
      },
    ],
  );
  dynamic $dynamic = callFn(v49_ziwei_literary_limits_movingChangQu, <dynamic>[$annualStem, $yearlyPalaces]);
  final temp7 = valuesOf($dynamic).toList();
  dynamic $annualChang = arg(temp7, 0);
  dynamic $annualQu = arg(temp7, 1);
  dynamic $lumingChang = callFn(v49_ziwei_literary_limits_quanshuLumingChangBranch, <dynamic>[$annualStem]);
  dynamic $movingAtSourceSeats =
      (truth(
        invoke($dynamic, "every", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "branch") != absent);
          },
        ]),
      )
      ? invoke(
          <dynamic>["巳酉", "酉巳"],
          "includes",
          <dynamic>[
            invoke(
              invoke($dynamic, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return get($row, "branch");
                },
              ]),
              "join",
              <dynamic>[""],
            ),
          ],
        )
      : absent);
  dynamic $lifeBranch = (truth((get($basis, "status") == "ready")) ? get($basis, "lifeBranch") : absent);
  dynamic $movingAtLife = callFn(v49_ziwei_literary_limits_all, <dynamic>[
    invoke($dynamic, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return callFn(v49_ziwei_literary_limits_inArea, <dynamic>[
          callFn(v49_ziwei_literary_limits_relation, <dynamic>[$lifeBranch, get($row, "branch")]),
        ]);
      },
    ]),
  ]);
  dynamic $changAtLifeWithQu = callFn(v49_ziwei_literary_limits_all, <dynamic>[
    <dynamic>[
      callFn(v49_ziwei_literary_limits_atSeat, <dynamic>[
        callFn(v49_ziwei_literary_limits_relation, <dynamic>[$lifeBranch, get($annualChang, "branch")]),
      ]),
      $movingAtLife,
    ],
  ]);
  dynamic $annualLuRecipient = maybeInvoke(
    maybeGet(
      maybeInvoke(maybeGet($firstLimit, "groups"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $group = arg(argv, 0);
          return (get($group, "layer") == "yearly");
        },
      ]),
      "stars",
    ),
    "find",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "kind") == "禄");
      },
    ],
  );
  dynamic $lu = <dynamic>[
    <String, dynamic>{
      "kind": "禄存",
      "star": "禄存",
      "branch": get(callFn(v30_ziwei_quanshu_quanshuLuYangTuo, <dynamic>[$annualStem]), "lucunBranch"),
    },
    <String, dynamic>{
      "kind": "化禄",
      "star": maybeGet($annualLuRecipient, "star"),
      "branch": maybeGet($annualLuRecipient, "branch"),
    },
  ];
  dynamic $birthDay = get(get(get($natal, "rawDates"), "lunarDate"), "lunarDay");
  dynamic $sourceTaiZuo = invoke(
    <dynamic>[
      <dynamic>["三台", "左辅", 1],
      <dynamic>["八座", "右弼", (-1)],
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp8 = valuesOf(arg(argv, 0)).toList();
        dynamic $star = arg(temp8, 0);
        dynamic $start = arg(temp8, 1);
        dynamic $direction = arg(temp8, 2);
        dynamic $anchor = maybeGet(
          maybeInvoke(maybeGet($firstLimit, "helpers"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "star") == $start);
            },
          ]),
          "branch",
        );
        dynamic $expected =
            ((((truth($anchor) && truth(invoke(numberFn, "isInteger", <dynamic>[$birthDay]))) &&
                    truth(relation($birthDay, ">=", 1))) &&
                truth(relation($birthDay, "<=", 30)))
            ? get(
                v49_ziwei_literary_limits_branches,
                keyOf(
                  remainder(
                    plus(
                      plus(
                        invoke(v49_ziwei_literary_limits_branches, "indexOf", <dynamic>[$anchor]),
                        ($direction * ($birthDay - 1)),
                      ),
                      36,
                    ),
                    12,
                  ),
                ),
              )
            : absent);
        return <String, dynamic>{
          "star": $star,
          "branch": (truth(($expected == callFn($archivedAtLayer, <dynamic>[$star, "adjectiveStars"])))
              ? $expected
              : absent),
        };
        return absent;
      },
    ],
  );
  dynamic $limits = invoke(
    invoke(get($transformed, "seats"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $seat = arg(argv, 0);
        return callFn($verifiedLayer, <dynamic>[get($seat, "layer")]);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $seat = arg(argv, 0);
        dynamic $changRelation = callFn(v49_ziwei_literary_limits_relation, <dynamic>[get($seat, "branch"), $chang]);
        dynamic $ke = invoke(get($seat, "groups"), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $group = arg(argv, 0);
            dynamic $recipient = (truth(callFn($verifiedLayer, <dynamic>[get($group, "layer")]))
                ? callFn($verifiedKeRecipient, <dynamic>[
                    invoke(get($group, "stars"), "find", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return (get($row, "kind") == "科");
                      },
                    ]),
                  ])
                : absent);
            dynamic $sameStar = (truth($recipient) ? (get($recipient, "star") == "文昌") : absent);
            dynamic $distinct = (truth(($sameStar == absent)) ? absent : (!truth($sameStar)));
            dynamic $contact = maybeGet($recipient, "relation");
            dynamic $samePalace = ((truth(maybeGet($recipient, "branch")) && truth($chang))
                ? (get($recipient, "branch") == $chang)
                : absent);
            return <String, dynamic>{
              "layer": get($group, "layer"),
              "stem": get($group, "stem"),
              "recipient": maybeGet($recipient, "star"),
              "branch": maybeGet($recipient, "branch"),
              "relation": $contact,
              "sameStar": $sameStar,
              "candidate": callFn(v49_ziwei_literary_limits_all, <dynamic>[
                <dynamic>[
                  $distinct,
                  callFn(v49_ziwei_literary_limits_atSeat, <dynamic>[$contact]),
                  callFn(v49_ziwei_literary_limits_inArea, <dynamic>[$changRelation]),
                ],
              ]),
              "aspectCandidate": callFn(v49_ziwei_literary_limits_all, <dynamic>[
                <dynamic>[
                  $distinct,
                  callFn(v49_ziwei_literary_limits_atSeat, <dynamic>[$changRelation]),
                  callFn(v49_ziwei_literary_limits_atAspect, <dynamic>[$contact]),
                ],
              ]),
              "sharedAspectCandidate": callFn(v49_ziwei_literary_limits_all, <dynamic>[
                <dynamic>[
                  $distinct,
                  $samePalace,
                  callFn(v49_ziwei_literary_limits_atAspect, <dynamic>[$changRelation]),
                ],
              ]),
              "splitAspectCandidate": callFn(v49_ziwei_literary_limits_all, <dynamic>[
                <dynamic>[
                  $distinct,
                  (truth(($samePalace == absent)) ? absent : (!truth($samePalace))),
                  callFn(v49_ziwei_literary_limits_atAspect, <dynamic>[$changRelation]),
                  callFn(v49_ziwei_literary_limits_atAspect, <dynamic>[$contact]),
                ],
              ]),
            };
            return absent;
          },
        ]);
        dynamic $changSha = invoke(get($seat, "hazards"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return invoke(<dynamic>["擎羊", "陀罗", "归档火星", "归档铃星"], "includes", <dynamic>[get($row, "star")]);
          },
        ]);
        dynamic $fixedChangSha = invoke(get($transformed, "quanshuFixedFireBell"), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return <String, dynamic>{
              ...fields($row),
              "relation": callFn(v49_ziwei_literary_limits_relation, <dynamic>[
                get($seat, "branch"),
                get($row, "branch"),
              ]),
            };
          },
        ]);
        dynamic $changJi = invoke(get($seat, "groups"), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $group = arg(argv, 0);
            dynamic $recipient = (truth(callFn($verifiedLayer, <dynamic>[get($group, "layer")]))
                ? invoke(get($group, "stars"), "find", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get($row, "kind") == "忌");
                    },
                  ])
                : absent);
            return <String, dynamic>{
              "layer": get($group, "layer"),
              "stem": get($group, "stem"),
              "star": maybeGet($recipient, "star"),
              "branch": maybeGet($recipient, "branch"),
              "relation": maybeGet($recipient, "relation"),
            };
            return absent;
          },
        ]);
        dynamic $directSha = (dynamic self, List argv) {
          dynamic $contact = arg(argv, 0);
          return (truth(($contact == absent)) ? absent : invoke(<dynamic>["守", "冲"], "includes", <dynamic>[$contact]));
        };
        dynamic $fallenChangGuards = callFn(v49_ziwei_literary_limits_all, <dynamic>[
          <dynamic>[
            (truth(($changGrade == absent)) ? absent : ($changGrade == "陷")),
            callFn(v49_ziwei_literary_limits_atSeat, <dynamic>[$changRelation]),
          ],
        ]);
        dynamic $changAdverse = callFn(v49_ziwei_literary_limits_all, <dynamic>[
          <dynamic>[
            $fallenChangGuards,
            callFn(v49_ziwei_literary_limits_any, <dynamic>[
              invoke($changSha, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return callFn($directSha, <dynamic>[get($row, "relation")]);
                },
              ]),
            ]),
            callFn(v49_ziwei_literary_limits_any, <dynamic>[
              invoke($changJi, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return callFn(v49_ziwei_literary_limits_inArea, <dynamic>[get($row, "relation")]);
                },
              ]),
            ]),
          ],
        ]);
        dynamic $trineShaJi = invoke($changJi, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $ji = arg(argv, 0);
            dynamic $shared = invoke($changSha, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $sha = arg(argv, 0);
                return ((truth((get($sha, "branch") == absent)) || truth((get($ji, "branch") == absent)))
                    ? absent
                    : (get($sha, "branch") == get($ji, "branch")));
              },
            ]);
            return <String, dynamic>{
              ...fields($ji),
              "sha": invoke(
                invoke($changSha, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $_ = arg(argv, 0);
                    dynamic $i = arg(argv, 1);
                    return (get($shared, keyOf($i)) == true);
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $sha = arg(argv, 0);
                    return get($sha, "star");
                  },
                ],
              ),
              "candidate": callFn(v49_ziwei_literary_limits_all, <dynamic>[
                <dynamic>[
                  callFn(v49_ziwei_literary_limits_atTrine, <dynamic>[get($ji, "relation")]),
                  callFn(v49_ziwei_literary_limits_any, <dynamic>[$shared]),
                ],
              ]),
            };
            return absent;
          },
        ]);
        dynamic $changTrineShaJi = callFn(v49_ziwei_literary_limits_all, <dynamic>[
          <dynamic>[
            $fallenChangGuards,
            callFn(v49_ziwei_literary_limits_any, <dynamic>[
              invoke($trineShaJi, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return get($row, "candidate");
                },
              ]),
            ]),
          ],
        ]);
        dynamic $sourceFallenChangGuards = callFn(v49_ziwei_literary_limits_all, <dynamic>[
          <dynamic>[
            (truth(($changNanyangGrade == absent)) ? absent : ($changNanyangGrade == "陷")),
            callFn(v49_ziwei_literary_limits_atSeat, <dynamic>[$changRelation]),
          ],
        ]);
        dynamic $changQuanshuFixedAdverse = callFn(v49_ziwei_literary_limits_all, <dynamic>[
          <dynamic>[
            $sourceFallenChangGuards,
            callFn(v49_ziwei_literary_limits_any, <dynamic>[
              invoke($fixedChangSha, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return callFn($directSha, <dynamic>[get($row, "relation")]);
                },
              ]),
            ]),
            callFn(v49_ziwei_literary_limits_any, <dynamic>[
              invoke($changJi, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return callFn(v49_ziwei_literary_limits_inArea, <dynamic>[get($row, "relation")]);
                },
              ]),
            ]),
          ],
        ]);
        dynamic $fixedTrineShaJi = invoke($changJi, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $ji = arg(argv, 0);
            dynamic $sha = (truth(get($ji, "branch"))
                ? invoke($fixedChangSha, "find", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get($row, "branch") == get($ji, "branch"));
                    },
                  ])
                : absent);
            return <String, dynamic>{
              ...fields($ji),
              "sha": maybeGet($sha, "star"),
              "candidate": callFn(v49_ziwei_literary_limits_all, <dynamic>[
                <dynamic>[
                  callFn(v49_ziwei_literary_limits_atTrine, <dynamic>[get($ji, "relation")]),
                  (truth((get($ji, "branch") == absent)) ? absent : ($sha != absent)),
                ],
              ]),
            };
            return absent;
          },
        ]);
        dynamic $changQuanshuFixedTrineShaJi = callFn(v49_ziwei_literary_limits_all, <dynamic>[
          <dynamic>[
            $sourceFallenChangGuards,
            callFn(v49_ziwei_literary_limits_any, <dynamic>[
              invoke($fixedTrineShaJi, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return get($row, "candidate");
                },
              ]),
            ]),
          ],
        ]);
        dynamic $moving = invoke($dynamic, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return <String, dynamic>{
              ...fields($row),
              "relation": callFn(v49_ziwei_literary_limits_relation, <dynamic>[
                get($seat, "branch"),
                get($row, "branch"),
              ]),
            };
          },
        ]);
        dynamic $movingAtLimit = callFn(v49_ziwei_literary_limits_all, <dynamic>[
          <dynamic>[
            ...valuesOf(
              invoke($moving, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return callFn(v49_ziwei_literary_limits_inArea, <dynamic>[get($row, "relation")]);
                },
              ]),
            ),
            callFn(v49_ziwei_literary_limits_any, <dynamic>[
              invoke($moving, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return callFn(v49_ziwei_literary_limits_atSeat, <dynamic>[get($row, "relation")]);
                },
              ]),
            ]),
          ],
        ]);
        dynamic $assistants = get(
          invoke(get($seat, "supportPairs"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return (get($pair, "label") == "左辅右弼");
            },
          ]),
          "stars",
        );
        dynamic $assistantTrine = callFn(v49_ziwei_literary_limits_all, <dynamic>[
          invoke($assistants, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $star = arg(argv, 0);
              return callFn(v49_ziwei_literary_limits_atTrine, <dynamic>[get($star, "relation")]);
            },
          ]),
        ]);
        dynamic $nobles = get(
          invoke(get($seat, "supportPairs"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return (get($pair, "label") == "魁钺组");
            },
          ]),
          "stars",
        );
        dynamic $namedSupport = <dynamic>[
          ...valuesOf($assistants),
          ...valuesOf($nobles),
          ...valuesOf(
            invoke(
              <dynamic>[
                ...valuesOf($sourceTaiZuo),
                <String, dynamic>{"star": "太阳", "branch": $sun},
                <String, dynamic>{"star": "太阴", "branch": $moon},
                <String, dynamic>{"star": "天马", "branch": $horse},
              ],
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return <String, dynamic>{
                    ...fields($row),
                    "relation": callFn(v49_ziwei_literary_limits_relation, <dynamic>[
                      get($seat, "branch"),
                      get($row, "branch"),
                    ]),
                  };
                },
              ],
            ),
          ),
        ];
        dynamic $natalTransforms = fallback(
          maybeInvoke(
            maybeGet(
              invoke(get($seat, "groups"), "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $group = arg(argv, 0);
                  return (get($group, "layer") == "natal");
                },
              ]),
              "stars",
            ),
            "filter",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "kind") != "忌");
              },
            ],
          ),
          () => <dynamic>[],
        );
        dynamic $movingAtLifeAndLimit = callFn(v49_ziwei_literary_limits_all, <dynamic>[
          <dynamic>[$movingAtLife, $movingAtLimit],
        ]);
        dynamic $namedTrines = callFn(v49_ziwei_literary_limits_twoTrines, <dynamic>[
          invoke($namedSupport, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "relation");
            },
          ]),
        ]);
        dynamic $movingNamedTrinesCandidate = callFn(v49_ziwei_literary_limits_all, <dynamic>[
          <dynamic>[$movingAtLifeAndLimit, $namedTrines],
        ]);
        dynamic $movingLifeAndCommonMinorTrines = callFn(v49_ziwei_literary_limits_all, <dynamic>[
          <dynamic>[
            (get($seat, "layer") == "minor"),
            callFn(v49_ziwei_literary_limits_atSeat, <dynamic>[
              callFn(v49_ziwei_literary_limits_relation, <dynamic>[$annualBranch, get($seat, "branch")]),
            ]),
            $changAtLifeWithQu,
            $namedTrines,
          ],
        ]);
        dynamic $movingNatalTransformCandidate = callFn(v49_ziwei_literary_limits_all, <dynamic>[
          <dynamic>[
            $movingAtLifeAndLimit,
            (truth((get($natalTransforms, "length") == 3))
                ? callFn(v49_ziwei_literary_limits_twoTrines, <dynamic>[
                    invoke($natalTransforms, "map", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return get($row, "relation");
                      },
                    ]),
                  ])
                : absent),
          ],
        ]);
        dynamic $mixedNamedTrines = invoke($namedSupport, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $support = arg(argv, 0);
            return invoke(
              invoke($natalTransforms, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $recipient = arg(argv, 0);
                  return (get($recipient, "star") != get($support, "star"));
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $recipient = arg(argv, 0);
                  return <String, dynamic>{
                    "support": $support,
                    "recipient": $recipient,
                    "candidate": callFn(v49_ziwei_literary_limits_all, <dynamic>[
                      <dynamic>[
                        callFn(v49_ziwei_literary_limits_atTrine, <dynamic>[get($support, "relation")]),
                        callFn(v49_ziwei_literary_limits_atTrine, <dynamic>[get($recipient, "relation")]),
                      ],
                    ]),
                  };
                },
              ],
            );
          },
        ]);
        dynamic $movingMixedNamedTrines = callFn(v49_ziwei_literary_limits_all, <dynamic>[
          <dynamic>[
            $movingAtLifeAndLimit,
            (truth((get($natalTransforms, "length") == 3))
                ? callFn(v49_ziwei_literary_limits_any, <dynamic>[
                    invoke($mixedNamedTrines, "map", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return get($row, "candidate");
                      },
                    ]),
                  ])
                : absent),
          ],
        ]);
        dynamic $sunRelation = callFn(v49_ziwei_literary_limits_relation, <dynamic>[get($seat, "branch"), $sun]);
        dynamic $annualLu = invoke($lu, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return <String, dynamic>{
              ...fields($row),
              "relation": callFn(v49_ziwei_literary_limits_relation, <dynamic>[
                get($seat, "branch"),
                get($row, "branch"),
              ]),
            };
          },
        ]);
        dynamic $horseSupport = invoke(
          <dynamic>[
            <String, dynamic>{"star": "本命禄存", "branch": $nativeLu},
            ...valuesOf($horseMajors),
          ],
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return <String, dynamic>{
                ...fields($row),
                "relation": callFn(v49_ziwei_literary_limits_relation, <dynamic>[
                  get($seat, "branch"),
                  get($row, "branch"),
                ]),
              };
            },
          ],
        );
        dynamic $productChangRelation = callFn(v49_ziwei_literary_limits_relation, <dynamic>[
          get($seat, "branch"),
          get($annualChang, "branch"),
        ]);
        dynamic $horseCompanions = <dynamic>[
          ...valuesOf($horseSupport),
          <String, dynamic>{...fields($annualChang), "relation": $productChangRelation},
        ];
        dynamic $horseRelation = callFn(v49_ziwei_literary_limits_relation, <dynamic>[get($seat, "branch"), $horse]);
        dynamic $horseWithSupport = callFn(v49_ziwei_literary_limits_all, <dynamic>[
          <dynamic>[
            callFn(v49_ziwei_literary_limits_atSeat, <dynamic>[$horseRelation]),
            ...valuesOf(
              invoke($horseSupport, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return callFn(v49_ziwei_literary_limits_inArea, <dynamic>[get($row, "relation")]);
                },
              ]),
            ),
          ],
        ]);
        dynamic $lumingChangRelation = callFn(v49_ziwei_literary_limits_relation, <dynamic>[
          get($seat, "branch"),
          $lumingChang,
        ]);
        return <String, dynamic>{
          "layer": get($seat, "layer"),
          "branch": get($seat, "branch"),
          "changRelation": $changRelation,
          "ke": $ke,
          "changAdverse": $changAdverse,
          "changTrineShaJi": $changTrineShaJi,
          "changQuanshuFixedAdverse": $changQuanshuFixedAdverse,
          "changQuanshuFixedTrineShaJi": $changQuanshuFixedTrineShaJi,
          "changQuanshuFixedSha": (truth(($changQuanshuFixedAdverse == true))
              ? invoke($fixedChangSha, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return callFn($directSha, <dynamic>[get($row, "relation")]);
                  },
                ])
              : <dynamic>[]),
          "changQuanshuFixedJi": (truth(($changQuanshuFixedAdverse == true))
              ? invoke($changJi, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return callFn(v49_ziwei_literary_limits_inArea, <dynamic>[get($row, "relation")]);
                  },
                ])
              : <dynamic>[]),
          "changQuanshuFixedTrineWitnesses": (truth(($changQuanshuFixedTrineShaJi == true))
              ? invoke($fixedTrineShaJi, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "candidate") == true);
                  },
                ])
              : <dynamic>[]),
          "changTrineShaJiWitnesses": (truth(($changTrineShaJi == true))
              ? invoke($trineShaJi, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "candidate") == true);
                  },
                ])
              : <dynamic>[]),
          "changSha": (truth(($changAdverse == true))
              ? invoke($changSha, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return callFn($directSha, <dynamic>[get($row, "relation")]);
                  },
                ])
              : <dynamic>[]),
          "changJi": (truth(($changAdverse == true))
              ? invoke($changJi, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return callFn(v49_ziwei_literary_limits_inArea, <dynamic>[get($row, "relation")]);
                  },
                ])
              : <dynamic>[]),
          "moving": $moving,
          "sunRelation": $sunRelation,
          "annualLu": $annualLu,
          "horseRelation": $horseRelation,
          "horseCompanions": $horseCompanions,
          "lumingChangRelation": $lumingChangRelation,
          "horseCandidate": callFn(v49_ziwei_literary_limits_all, <dynamic>[
            <dynamic>[
              $horseWithSupport,
              callFn(v49_ziwei_literary_limits_inArea, <dynamic>[$productChangRelation]),
            ],
          ]),
          "lumingHorseCandidate": callFn(v49_ziwei_literary_limits_all, <dynamic>[
            <dynamic>[
              $horseWithSupport,
              callFn(v49_ziwei_literary_limits_inArea, <dynamic>[$lumingChangRelation]),
            ],
          ]),
          "movingCandidate": callFn(v49_ziwei_literary_limits_all, <dynamic>[
            <dynamic>[
              $movingAtLimit,
              callFn(v49_ziwei_literary_limits_atTrine, <dynamic>[$sunRelation]),
              callFn(v49_ziwei_literary_limits_any, <dynamic>[
                invoke($annualLu, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (truth((get($row, "relation") == absent))
                        ? absent
                        : invoke(<dynamic>["冲", "三合"], "includes", <dynamic>[get($row, "relation")]));
                  },
                ]),
              ]),
            ],
          ]),
          "movingAssistantCandidate": callFn(v49_ziwei_literary_limits_all, <dynamic>[
            <dynamic>[$movingAtLifeAndLimit, $assistantTrine],
          ]),
          "movingNamedTrinesCandidate": $movingNamedTrinesCandidate,
          "movingNatalTransformCandidate": $movingNatalTransformCandidate,
          "movingMixedNamedTrines": $movingMixedNamedTrines,
          "mixedNamedTrineWitness": (truth(($movingMixedNamedTrines == true))
              ? <String, dynamic>{
                  "layer": get($seat, "layer"),
                  "branch": get($seat, "branch"),
                  "lifeBranch": $lifeBranch,
                  "moving": $moving,
                  "natalStem": $natalStem,
                  "pairs": invoke(
                    invoke($mixedNamedTrines, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return (get($row, "candidate") == true);
                      },
                    ]),
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        final temp9 = arg(argv, 0);
                        dynamic $support = get(temp9, "support");
                        dynamic $recipient = get(temp9, "recipient");
                        return <String, dynamic>{"support": $support, "recipient": $recipient};
                      },
                    ],
                  ),
                }
              : absent),
          "movingLifeAndCommonMinorTrines": $movingLifeAndCommonMinorTrines,
          "commonMinorTrineWitness": (truth(($movingLifeAndCommonMinorTrines == true))
              ? <String, dynamic>{
                  "lifeBranch": $lifeBranch,
                  "commonBranch": get($seat, "branch"),
                  "moving": invoke($dynamic, "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return <String, dynamic>{
                        ...fields($row),
                        "relation": callFn(v49_ziwei_literary_limits_relation, <dynamic>[
                          $lifeBranch,
                          get($row, "branch"),
                        ]),
                      };
                    },
                  ]),
                  "trines": invoke($namedSupport, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get($row, "relation") == "三合");
                    },
                  ]),
                }
              : absent),
          "movingSourceSeatsCandidate": callFn(v49_ziwei_literary_limits_all, <dynamic>[
            <dynamic>[$movingAtLifeAndLimit, $movingAtSourceSeats],
          ]),
          "namedSupportTrines": (truth(($movingNamedTrinesCandidate == true))
              ? invoke($namedSupport, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "relation") == "三合");
                  },
                ])
              : <dynamic>[]),
          "natalTransformTrines": (truth(($movingNatalTransformCandidate == true))
              ? invoke($natalTransforms, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "relation") == "三合");
                  },
                ])
              : <dynamic>[]),
          "natalTransformStem": (truth(($movingNatalTransformCandidate == true)) ? $natalStem : absent),
          "assistants": (truth(($assistantTrine == true)) ? $assistants : <dynamic>[]),
        };
        return absent;
      },
    ],
  );
  dynamic $horseSplit = invoke($limits, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $horseLimit = arg(argv, 0);
      return invoke(
        invoke($limits, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $peer = arg(argv, 0);
            return (get($peer, "layer") != get($horseLimit, "layer"));
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $peer = arg(argv, 0);
            dynamic $luAtHorse = invoke(get($horseLimit, "horseCompanions"), "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "star") == "本命禄存");
              },
            ]);
            dynamic $productChang = invoke(get($horseLimit, "horseCompanions"), "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "star") == "流昌");
              },
            ]);
            dynamic $ziAndFu = invoke(get($peer, "horseCompanions"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return invoke(<dynamic>["紫微", "天府"], "includes", <dynamic>[get($row, "star")]);
              },
            ]);
            dynamic $shared = callFn(v49_ziwei_literary_limits_all, <dynamic>[
              <dynamic>[
                (get($horseLimit, "branch") != get($peer, "branch")),
                callFn(v49_ziwei_literary_limits_atSeat, <dynamic>[get($horseLimit, "horseRelation")]),
                callFn(v49_ziwei_literary_limits_inArea, <dynamic>[get($peer, "horseRelation")]),
                callFn(v49_ziwei_literary_limits_inArea, <dynamic>[maybeGet($luAtHorse, "relation")]),
                ...valuesOf(
                  invoke($ziAndFu, "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return callFn(v49_ziwei_literary_limits_inArea, <dynamic>[get($row, "relation")]);
                    },
                  ]),
                ),
              ],
            ]);
            return <String, dynamic>{
              "horseLayer": get($horseLimit, "layer"),
              "peerLayer": get($peer, "layer"),
              "candidate": callFn(v49_ziwei_literary_limits_all, <dynamic>[
                <dynamic>[
                  $shared,
                  callFn(v49_ziwei_literary_limits_inArea, <dynamic>[maybeGet($productChang, "relation")]),
                ],
              ]),
              "lumingCandidate": callFn(v49_ziwei_literary_limits_all, <dynamic>[
                <dynamic>[
                  $shared,
                  callFn(v49_ziwei_literary_limits_inArea, <dynamic>[get($horseLimit, "lumingChangRelation")]),
                ],
              ]),
            };
            return absent;
          },
        ],
      );
    },
  ]);
  dynamic $decadal = invoke($limits, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "layer") == "decadal");
    },
  ]);
  dynamic $commonMinor = invoke($limits, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "layer") == "minor");
    },
  ]);
  dynamic $annualHuaLu = maybeInvoke(maybeGet($decadal, "annualLu"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "kind") == "化禄");
    },
  ]);
  dynamic $sharedLimit = both(
    both($decadal, () => $commonMinor),
    () => (get($decadal, "branch") == get($commonMinor, "branch")),
  );
  dynamic $sameAnnualChang = ((truth((get($annualChang, "branch") == absent)) || truth(($lumingChang == absent)))
      ? absent
      : (get($annualChang, "branch") == $lumingChang));
  dynamic $annualChangAgreement = (truth(($sameAnnualChang == absent))
      ? absent
      : <String, dynamic>{
          "annualStem": $annualStem,
          "jielanBranch": get($annualChang, "branch"),
          "lumingBranch": $lumingChang,
          "agrees": $sameAnnualChang,
        });
  dynamic $companionsAtSharedLimit = fallback(
    maybeInvoke(maybeGet($decadal, "horseCompanions"), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return callFn(v49_ziwei_literary_limits_atSeat, <dynamic>[get($row, "relation")]);
      },
    ]),
    () => <dynamic>[],
  );
  dynamic $horseChangJielanDoubleGuardCandidate = callFn(v49_ziwei_literary_limits_all, <dynamic>[
    <dynamic>[
      $sharedLimit,
      callFn(v49_ziwei_literary_limits_atSeat, <dynamic>[maybeGet($decadal, "horseRelation")]),
      ...valuesOf($companionsAtSharedLimit),
    ],
  ]);
  dynamic $horseChangJielanDoubleGuardWitness =
      ((truth(($horseChangJielanDoubleGuardCandidate == true)) && truth($decadal))
      ? <String, dynamic>{
          "branch": get($decadal, "branch"),
          "annualStem": $annualStem,
          "stars": <dynamic>[
            <String, dynamic>{"star": "本命天马", "branch": $horse, "relation": "守"},
            ...valuesOf(get($decadal, "horseCompanions")),
          ],
        }
      : absent);
  dynamic $horseChangDoubleGuardAgreementCandidate = callFn(v49_ziwei_literary_limits_all, <dynamic>[
    <dynamic>[$horseChangJielanDoubleGuardCandidate, $sameAnnualChang],
  ]);
  dynamic $horseChangDoubleGuardAgreementWitness = (truth(($horseChangDoubleGuardAgreementCandidate == true))
      ? $horseChangJielanDoubleGuardWitness
      : absent);
  dynamic $horseLuAtSharedLimit = maybeInvoke(maybeGet($decadal, "horseCompanions"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "star") == "本命禄存");
    },
  ]);
  dynamic $ziAtHorseLimit = maybeInvoke(maybeGet($decadal, "horseCompanions"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "star") == "紫微");
    },
  ]);
  dynamic $fuAtHorseLimit = maybeInvoke(maybeGet($decadal, "horseCompanions"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "star") == "天府");
    },
  ]);
  dynamic $horseLuChangAtSharedLimit = callFn(v49_ziwei_literary_limits_all, <dynamic>[
    <dynamic>[
      $sharedLimit,
      $sameAnnualChang,
      callFn(v49_ziwei_literary_limits_atSeat, <dynamic>[maybeGet($decadal, "horseRelation")]),
      callFn(v49_ziwei_literary_limits_atSeat, <dynamic>[maybeGet($horseLuAtSharedLimit, "relation")]),
      callFn(v49_ziwei_literary_limits_atSeat, <dynamic>[
        callFn(v49_ziwei_literary_limits_relation, <dynamic>[
          maybeGet($decadal, "branch"),
          get($annualChang, "branch"),
        ]),
      ]),
    ],
  ]);
  dynamic $distinctZiFu =
      ((truth((maybeGet($ziAtHorseLimit, "branch") == absent)) ||
          truth((maybeGet($fuAtHorseLimit, "branch") == absent)))
      ? absent
      : (get($ziAtHorseLimit, "branch") != get($fuAtHorseLimit, "branch")));
  dynamic $horseChangZiFuTrineDoubleGuardCandidate = callFn(v49_ziwei_literary_limits_all, <dynamic>[
    <dynamic>[
      $horseLuChangAtSharedLimit,
      callFn(v49_ziwei_literary_limits_atTrine, <dynamic>[maybeGet($ziAtHorseLimit, "relation")]),
      callFn(v49_ziwei_literary_limits_atTrine, <dynamic>[maybeGet($fuAtHorseLimit, "relation")]),
      $distinctZiFu,
    ],
  ]);
  dynamic $horseChangZiFuTrineDoubleGuardWitness =
      ((truth(($horseChangZiFuTrineDoubleGuardCandidate == true)) && truth($decadal))
      ? <String, dynamic>{
          "branch": get($decadal, "branch"),
          "annualStem": $annualStem,
          "stars": <dynamic>[
            <String, dynamic>{"star": "本命天马", "branch": $horse, "relation": "守"},
            ...valuesOf(get($decadal, "horseCompanions")),
          ],
          "annualChangAgreement": $annualChangAgreement,
        }
      : absent);
  dynamic $ziFuOpposition = invoke(
    <dynamic>[$ziAtHorseLimit, $fuAtHorseLimit],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (truth((maybeGet($row, "relation") == absent)) ? absent : (get($row, "relation") == "冲"));
      },
    ],
  );
  dynamic $horseChangZiFuOpposedDoubleGuardCandidate = callFn(v49_ziwei_literary_limits_all, <dynamic>[
    <dynamic>[$horseLuChangAtSharedLimit, ...valuesOf($ziFuOpposition)],
  ]);
  dynamic $horseChangZiFuOpposedDoubleGuardWitness =
      ((truth(($horseChangZiFuOpposedDoubleGuardCandidate == true)) && truth($decadal))
      ? <String, dynamic>{
          "branch": get($decadal, "branch"),
          "annualStem": $annualStem,
          "stars": <dynamic>[
            <String, dynamic>{"star": "本命天马", "branch": $horse, "relation": "守"},
            ...valuesOf(get($decadal, "horseCompanions")),
          ],
          "annualChangAgreement": $annualChangAgreement,
        }
      : absent);
  dynamic $agreedHorseGuard = invoke(
    <dynamic>[
      $horseChangDoubleGuardAgreementCandidate,
      $horseChangZiFuTrineDoubleGuardCandidate,
      $horseChangZiFuOpposedDoubleGuardCandidate,
    ],
    "includes",
    <dynamic>[true],
  );
  dynamic $horseChangLumingDoubleGuardCandidate = callFn(v49_ziwei_literary_limits_all, <dynamic>[
    <dynamic>[$sharedLimit, maybeGet($decadal, "lumingHorseCandidate"), (!truth($agreedHorseGuard))],
  ]);
  dynamic $horseChangLumingDoubleGuardWitness =
      ((truth(($horseChangLumingDoubleGuardCandidate == true)) && truth($decadal))
      ? <String, dynamic>{
          "branch": get($decadal, "branch"),
          "annualStem": $annualStem,
          "stars": <dynamic>[
            <String, dynamic>{"star": "本命天马", "branch": $horse, "relation": "守"},
            ...valuesOf(
              invoke(get($decadal, "horseCompanions"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "star") != "流昌");
                },
              ]),
            ),
            <String, dynamic>{"star": "禄命流昌", "branch": $lumingChang, "relation": get($decadal, "lumingChangRelation")},
          ],
        }
      : absent);
  dynamic $distinctMovingSeats =
      ((truth((get($annualChang, "branch") == absent)) || truth((get($annualQu, "branch") == absent)))
      ? absent
      : (get($annualChang, "branch") != get($annualQu, "branch")));
  dynamic $distinctSunAndHuaLu = (truth((maybeGet($annualHuaLu, "star") == absent))
      ? absent
      : (get($annualHuaLu, "star") != "太阳"));
  dynamic $movingChangQuBothLimitsTrineCandidate = callFn(v49_ziwei_literary_limits_all, <dynamic>[
    <dynamic>[
      $sharedLimit,
      $distinctMovingSeats,
      $movingAtLife,
      callFn(v49_ziwei_literary_limits_atTrine, <dynamic>[maybeGet($decadal, "sunRelation")]),
      $distinctSunAndHuaLu,
      callFn(v49_ziwei_literary_limits_atTrine, <dynamic>[maybeGet($annualHuaLu, "relation")]),
      ...valuesOf(
        fallback(
          maybeInvoke(maybeGet($decadal, "moving"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v49_ziwei_literary_limits_atTrine, <dynamic>[get($row, "relation")]);
            },
          ]),
          () => <dynamic>[],
        ),
      ),
    ],
  ]);
  dynamic $movingChangQuSharedLimitsGuardLife = callFn(v49_ziwei_literary_limits_all, <dynamic>[
    <dynamic>[
      $sharedLimit,
      callFn(v49_ziwei_literary_limits_atSeat, <dynamic>[
        callFn(v49_ziwei_literary_limits_relation, <dynamic>[$lifeBranch, maybeGet($decadal, "branch")]),
      ]),
    ],
  ]);
  dynamic $movingChangQuAnnualHuaLuTrineConfirmed = callFn(v49_ziwei_literary_limits_all, <dynamic>[
    <dynamic>[$movingChangQuBothLimitsTrineCandidate, $sameAnnualChang, $movingChangQuSharedLimitsGuardLife],
  ]);
  dynamic $movingChangQuBothLimitsTrineWitness =
      ((truth(($movingChangQuBothLimitsTrineCandidate == true)) && truth($decadal))
      ? <String, dynamic>{
          "branch": get($decadal, "branch"),
          "lifeBranch": $lifeBranch,
          "annualStem": $annualStem,
          "moving": get($decadal, "moving"),
          "sun": <String, dynamic>{"star": "太阳", "branch": $sun, "relation": get($decadal, "sunRelation")},
          "annualLu": $annualHuaLu,
          "annualChangAgreement": $annualChangAgreement,
        }
      : absent);
  dynamic $eitherLimit = (dynamic self, List argv) {
    dynamic $select = arg(argv, 0);
    return callFn(v49_ziwei_literary_limits_any, <dynamic>[
      <dynamic>[
        both($decadal, () => callFn($select, <dynamic>[$decadal])),
        both($commonMinor, () => callFn($select, <dynamic>[$commonMinor])),
      ],
    ]);
  };
  return <String, dynamic>{
    "ready": true,
    "profile": get(v49_ziwei_literary_limits_quanshuLiteraryLimitsPolicy, "profile"),
    "lunarYear": $lunarYear,
    "annualStem": $annualStem,
    "annualBranch": $annualBranch,
    "decadalBranch": $decadalBranch,
    "minorBranch": $minorBranch,
    "sourceDecadal": $sourceDecadal,
    "limitPlacementProof": v32_ziwei_growth_stages_quanshuLimitPlacementProof,
    "limitEncounterProof": get(v49_ziwei_literary_limits_quanshuLiteraryLimitsPolicy, "limitEncounterProof"),
    "sourceMinor": get($transformed, "sourceMinor"),
    "chang": $chang,
    "changGrade": $changGrade,
    "changNanyangGrade": $changNanyangGrade,
    "changContacts": $changContacts,
    "sun": $sun,
    "horse": $horse,
    "limits": $limits,
    "lifeBranch": $lifeBranch,
    "horseSplit": invoke(
      invoke($horseSplit, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "candidate") == true);
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          final temp10 = arg(argv, 0);
          dynamic $horseLayer = get(temp10, "horseLayer");
          dynamic $peerLayer = get(temp10, "peerLayer");
          return <String, dynamic>{"horseLayer": $horseLayer, "peerLayer": $peerLayer, "candidate": true};
        },
      ],
    ),
    "lumingChangProfile": get(v49_ziwei_literary_limits_quanshuLiteraryLimitsPolicy, "lumingChang"),
    "lumingChang": $lumingChang,
    "lumingHorseSplit": invoke(
      invoke($horseSplit, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "lumingCandidate") == true);
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          final temp11 = arg(argv, 0);
          dynamic $horseLayer = get(temp11, "horseLayer");
          dynamic $peerLayer = get(temp11, "peerLayer");
          return <String, dynamic>{"horseLayer": $horseLayer, "peerLayer": $peerLayer};
        },
      ],
    ),
    "changThreeLayersCandidate": callFn(v49_ziwei_literary_limits_all, <dynamic>[
      invoke(invoke(objectClass, "values", <dynamic>[$changContacts]), "map", <dynamic>[
        v49_ziwei_literary_limits_inArea,
      ]),
    ]),
    "changVerifiedTripleGuard": callFn(v49_ziwei_literary_limits_all, <dynamic>[
      <dynamic>[
        $verifiedDoubleChangGuard,
        callFn(v49_ziwei_literary_limits_atSeat, <dynamic>[get($changContacts, "yearly")]),
      ],
    ]),
    "keMajorBirthAnchorProof": get(v49_ziwei_literary_limits_quanshuLiteraryLimitsPolicy, "keMajorBirthAnchor"),
    "keMajorBirthAnchorVerified": $keMajorBirthAnchorVerified,
    "keChangVerifiedDoubleGuard": $keChangVerifiedDoubleGuard,
    "keChangVerifiedWitness": (truth(($keChangVerifiedDoubleGuard == true)) ? $natalKe : absent),
    "keChangMingNatalDoubleGuard": $keChangMingNatalDoubleGuard,
    "keChangMingNatalDoubleGuardProfile": get(
      v49_ziwei_literary_limits_quanshuLiteraryLimitsPolicy,
      "keMingNatalDoubleGuard",
    ),
    "keChangMingNatalDoubleGuardWithKeAspect": $keChangMingNatalDoubleGuardWithKeAspect,
    "keChangMingNatalDoubleGuardWithKeAspectWitness": $keChangMingNatalDoubleGuardWithKeAspectWitness,
    "keChangMingNatalKeAtDoubleGuardWithChangAspect": $keChangMingNatalKeAtDoubleGuardWithChangAspect,
    "keChangMingNatalKeAtDoubleGuardWithChangAspectWitness": $keChangMingNatalKeAtDoubleGuardWithChangAspectWitness,
    "keChangVerifiedSiblingLimitProfile": get(v49_ziwei_literary_limits_quanshuLiteraryLimitsPolicy, "keSiblingLimits"),
    "keChangVerifiedOpposedLimit": $keChangVerifiedOpposedLimit,
    "keChangVerifiedTrineLimit": $keChangVerifiedTrineLimit,
    "keChangVerifiedSiblingWitness": $keChangVerifiedSiblingWitness,
    "keChangMingGengProfile": get(v49_ziwei_literary_limits_quanshuLiteraryLimitsPolicy, "keMingGeng"),
    "keChangMingGengDoubleGuard": $keChangMingGengDoubleGuard,
    "keChangMingGengOpposedLimit": $keChangMingGengOpposedLimit,
    "keChangMingGengTrineLimit": $keChangMingGengTrineLimit,
    "keChangMingGengWitness": $keChangMingGengWitness,
    "keChangMingGengSharedLimitAspect": $keChangMingGengSharedLimitAspect,
    "keChangMingGengSharedLimitAspectWitness": $keChangMingGengSharedLimitAspectWitness,
    "quanshuFixedFireBellProfile": get($transformed, "quanshuFixedFireBellProfile"),
    "changQuanshuFixedAdverseCandidate": callFn($eitherLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $seat = arg(argv, 0);
        return get($seat, "changQuanshuFixedAdverse");
      },
    ]),
    "changQuanshuFixedTrineShaJiCandidate": callFn($eitherLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $seat = arg(argv, 0);
        return get($seat, "changQuanshuFixedTrineShaJi");
      },
    ]),
    "changAdverseCandidate": callFn($eitherLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $seat = arg(argv, 0);
        return get($seat, "changAdverse");
      },
    ]),
    "changTrineShaJiCandidate": callFn($eitherLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $seat = arg(argv, 0);
        return get($seat, "changTrineShaJi");
      },
    ]),
    "keChangCandidate": callFn($eitherLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $limit = arg(argv, 0);
        return callFn(v49_ziwei_literary_limits_any, <dynamic>[
          invoke(get($limit, "ke"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "candidate");
            },
          ]),
        ]);
      },
    ]),
    "keChangAspectCandidate": callFn($eitherLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $limit = arg(argv, 0);
        return callFn(v49_ziwei_literary_limits_any, <dynamic>[
          invoke(get($limit, "ke"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "aspectCandidate");
            },
          ]),
        ]);
      },
    ]),
    "keChangSharedAspectCandidate": callFn($eitherLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $limit = arg(argv, 0);
        return callFn(v49_ziwei_literary_limits_any, <dynamic>[
          invoke(get($limit, "ke"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "sharedAspectCandidate");
            },
          ]),
        ]);
      },
    ]),
    "keChangSplitAspectCandidate": callFn($eitherLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $limit = arg(argv, 0);
        return callFn(v49_ziwei_literary_limits_any, <dynamic>[
          invoke(get($limit, "ke"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "splitAspectCandidate");
            },
          ]),
        ]);
      },
    ]),
    "movingChangQuCandidate": callFn($eitherLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "movingCandidate");
      },
    ]),
    "movingChangQuAssistantCandidate": callFn($eitherLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "movingAssistantCandidate");
      },
    ]),
    "movingChangQuNamedTrinesCandidate": callFn($eitherLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "movingNamedTrinesCandidate");
      },
    ]),
    "movingChangQuMixedNamedTrinesCandidate": callFn($eitherLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "movingMixedNamedTrines");
      },
    ]),
    "movingChangQuMixedNamedTrinesWitness": invoke(
      <dynamic>[$decadal, $commonMinor],
      "flatMap",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (truth(maybeGet($row, "mixedNamedTrineWitness"))
              ? <dynamic>[get($row, "mixedNamedTrineWitness")]
              : <dynamic>[]);
        },
      ],
    ),
    "jielanAnnualChangProfile": get(v49_ziwei_literary_limits_quanshuLiteraryLimitsPolicy, "jielanAnnualChang"),
    "movingChangQuLifeAndCommonMinorTrinesCandidate": maybeGet($commonMinor, "movingLifeAndCommonMinorTrines"),
    "movingChangQuCommonMinorTrineWitness": maybeGet($commonMinor, "commonMinorTrineWitness"),
    "movingChangQuBothLimitsTrineCandidate": $movingChangQuBothLimitsTrineCandidate,
    "movingChangQuBothLimitsTrineWitness": $movingChangQuBothLimitsTrineWitness,
    "movingChangQuSharedLimitsGuardLife": $movingChangQuSharedLimitsGuardLife,
    "movingChangQuAnnualHuaLuTrineConfirmed": $movingChangQuAnnualHuaLuTrineConfirmed,
    "movingChangQuNatalTransformCandidate": callFn($eitherLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "movingNatalTransformCandidate");
      },
    ]),
    "movingChangQuSourceSeatsCandidate": callFn($eitherLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "movingSourceSeatsCandidate");
      },
    ]),
    "horseChangJielanDoubleGuardCandidate": $horseChangJielanDoubleGuardCandidate,
    "horseChangJielanDoubleGuardWitness": $horseChangJielanDoubleGuardWitness,
    "horseChangDoubleGuardAgreementCandidate": $horseChangDoubleGuardAgreementCandidate,
    "horseChangDoubleGuardAgreementWitness": $horseChangDoubleGuardAgreementWitness,
    "horseChangZiFuTrineDoubleGuardCandidate": $horseChangZiFuTrineDoubleGuardCandidate,
    "horseChangZiFuTrineDoubleGuardWitness": $horseChangZiFuTrineDoubleGuardWitness,
    "horseChangZiFuOpposedDoubleGuardCandidate": $horseChangZiFuOpposedDoubleGuardCandidate,
    "horseChangZiFuOpposedDoubleGuardWitness": $horseChangZiFuOpposedDoubleGuardWitness,
    "horseChangLumingDoubleGuardCandidate": $horseChangLumingDoubleGuardCandidate,
    "horseChangLumingDoubleGuardWitness": $horseChangLumingDoubleGuardWitness,
    "horseChangCandidate": callFn($eitherLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "horseCandidate");
      },
    ]),
    "horseChangSplitCandidate": (truth(get($horseSplit, "length"))
        ? callFn(v49_ziwei_literary_limits_any, <dynamic>[
            invoke($horseSplit, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "candidate");
              },
            ]),
          ])
        : absent),
    "lumingHorseChangCandidate": callFn($eitherLimit, <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "lumingHorseCandidate");
      },
    ]),
    "lumingHorseChangSplitCandidate": (truth(get($horseSplit, "length"))
        ? callFn(v49_ziwei_literary_limits_any, <dynamic>[
            invoke($horseSplit, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "lumingCandidate");
              },
            ]),
          ])
        : absent),
  };
  return absent;
}
