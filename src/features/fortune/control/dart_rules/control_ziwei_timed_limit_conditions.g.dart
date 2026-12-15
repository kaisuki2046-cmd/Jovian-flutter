// GENERATED from src/features/fortune/control/ziwei-timed-limit-conditions.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v114_ziwei_timed_limit_conditions_quanshuTimedLimitProfile = "quanshu-north-south-limit-binding-v1";
dynamic v114_ziwei_timed_limit_conditions_quanshuTimedLimitFactType = "quanshu_timed_limit_condition";
dynamic v114_ziwei_timed_limit_conditions_verifiedLimit = (dynamic self, List argv) {
  dynamic $timing = arg(argv, 0);
  dynamic $scope = arg(argv, 1);
  return (truth(($scope == "minor"))
      ? (get($timing, "sourceMinorVerified") == true)
      : (get($timing, "sourceDecadalVerified") == true));
};
dynamic v114_ziwei_timed_limit_conditions_bindStar(dynamic self, List argv) {
  dynamic $timing = arg(argv, 0);
  dynamic $star = arg(argv, 1);
  dynamic $branch = arg(argv, 2);
  dynamic $scope = arg(argv, 3);
  dynamic $phase = invoke(get($timing, "verifiedStarTimings"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "star") == $star);
    },
  ]);
  dynamic $verified = ((truth(($branch == absent)) || truth((get($phase, "branch") == absent)))
      ? absent
      : ($branch == get($phase, "branch")));
  dynamic $active = invoke(get($timing, "halves"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $seat = arg(argv, 0);
      return both(
        both(
          invoke(get($phase, "activeScopes"), "includes", <dynamic>[get($seat, "scope")]),
          () => (get($seat, "branch") == $branch),
        ),
        () => either(($scope == absent), () => (get($seat, "scope") == $scope)),
      );
    },
  ]);
  dynamic $selectedSeat = both(
    $scope,
    () => invoke(get($timing, "halves"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $seat = arg(argv, 0);
        return (get($seat, "scope") == $scope);
      },
    ]),
  );
  dynamic $needsLimitVerification = both(
    ($scope != absent),
    () => (!truth(callFn(v114_ziwei_timed_limit_conditions_verifiedLimit, <dynamic>[$timing, $scope]))),
  );
  dynamic $scopedKnown = both(
    both($selectedSeat, () => (get($selectedSeat, "branch") != absent)),
    () => either((get($selectedSeat, "branch") != get($phase, "branch")), () => (get($selectedSeat, "half") != absent)),
  );
  dynamic $activeInSourceHalf = (truth($needsLimitVerification)
      ? absent
      : (truth(($verified != true))
            ? $verified
            : (truth(relation(get($active, "length"), ">", 0))
                  ? true
                  : (truth($scope) ? (truth($scopedKnown) ? false : absent) : get($phase, "candidate")))));
  return <String, dynamic>{
    "star": $star,
    "branch": $branch,
    "starGroup": get($phase, "group"),
    "activeInSourceHalf": $activeInSourceHalf,
    "guardScopes": invoke($active, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "scope");
      },
    ]),
  };
  return absent;
}

dynamic v114_ziwei_timed_limit_conditions_namedCondition(dynamic self, List argv) {
  dynamic $timing = arg(argv, 0);
  dynamic $binding = arg(argv, 1);
  dynamic $sourceFactType = arg(argv, 2);
  dynamic $sourceProfile = arg(argv, 3);
  dynamic $candidates = arg(argv, 4);
  return <String, dynamic>{
    "profile": v114_ziwei_timed_limit_conditions_quanshuTimedLimitProfile,
    "ready": true,
    "lunarYear": get($timing, "lunarYear"),
    "sourceFactType": $sourceFactType,
    "sourceProfile": $sourceProfile,
    "limitPlacementProof": get($timing, "limitPlacementProof"),
    "starPlacementProof": get($timing, "starPlacementProof"),
    ...fields($binding),
    ...fields($candidates),
  };
  return absent;
}

dynamic v114_ziwei_timed_limit_conditions_unverifiedCondition(dynamic self, List argv) {
  dynamic $timing = arg(argv, 0);
  dynamic $binding = arg(argv, 1);
  dynamic $sourceFactType = arg(argv, 2);
  dynamic $sourceProfile = arg(argv, 3);
  return <String, dynamic>{
    ...fields(
      callFn(v114_ziwei_timed_limit_conditions_namedCondition, <dynamic>[
        $timing,
        $binding,
        $sourceFactType,
        $sourceProfile,
        <String, dynamic>{},
      ]),
    ),
    "ready": absent,
  };
  return absent;
}

dynamic v114_ziwei_timed_limit_conditions_verifiedDoubleGuard(dynamic self, List argv) {
  dynamic $binding = arg(argv, 0);
  dynamic $candidate = arg(argv, 1);
  if (truth(($candidate != true))) {
    return $candidate;
  }
  return (truth((get($binding, "activeInSourceHalf") == absent))
      ? absent
      : (get(get($binding, "guardScopes"), "length") == 2));
  return absent;
}

dynamic v114_ziwei_timed_limit_conditions_quanshuTimedWu(dynamic self, List argv) {
  dynamic $timing = arg(argv, 0);
  dynamic $context = arg(argv, 1);
  dynamic $binding = callFn(v114_ziwei_timed_limit_conditions_bindStar, <dynamic>[
    $timing,
    "武曲",
    get(get($context, "wu"), "branch"),
  ]);
  dynamic $activeChecks = invoke(get($context, "wuQuanScopeCandidates"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(get($binding, "guardScopes"), "includes", <dynamic>[get($row, "scope")]);
    },
  ]);
  dynamic $checks = invoke($activeChecks, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return get($row, "candidate");
    },
  ]);
  dynamic $quanInActiveScope = (truth(invoke($checks, "includes", <dynamic>[true]))
      ? true
      : (truth(invoke($checks, "includes", <dynamic>[absent])) ? absent : false));
  dynamic $natalChecks = invoke($activeChecks, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return get($row, "natalQuan");
    },
  ]);
  dynamic $natalQuanInActiveScope = (truth((get($binding, "activeInSourceHalf") != true))
      ? get($binding, "activeInSourceHalf")
      : (truth(invoke($natalChecks, "includes", <dynamic>[true]))
            ? true
            : ((truth(invoke($natalChecks, "includes", <dynamic>[absent])) || truth((get($natalChecks, "length") == 0)))
                  ? absent
                  : false)));
  dynamic $natalQuanWithLiteraryAid = <dynamic>[$natalQuanInActiveScope, get($context, "wuMingTempleChangQuCandidate")];
  dynamic $wuNatalQuanMingChangQuAtActiveLimitCandidate =
      (truth(invoke($natalQuanWithLiteraryAid, "includes", <dynamic>[false]))
      ? false
      : (truth(invoke($natalQuanWithLiteraryAid, "includes", <dynamic>[absent])) ? absent : true));
  dynamic $quanIfActive = (dynamic self, List argv) {
    dynamic $prior = arg(argv, 0);
    return ((truth((get($binding, "activeInSourceHalf") != true)) || truth(($prior == false)))
        ? $prior
        : (truth(($quanInActiveScope == true)) ? $prior : $quanInActiveScope));
  };
  dynamic $opposed = callFn(v114_ziwei_timed_limit_conditions_verifiedDoubleGuard, <dynamic>[
    $binding,
    get($context, "wuTempleMingChangFuBiOpposedDoubleGuardCandidate"),
  ]);
  return <String, dynamic>{
    ...fields(
      callFn(v114_ziwei_timed_limit_conditions_namedCondition, <dynamic>[
        $timing,
        $binding,
        "quanshu_solar_wu_po_limits",
        get($context, "profile"),
        <String, dynamic>{
          "starPlacementProof": get($context, "starPlacementProof"),
          "wuTempleAtVerifiedLimitCandidate": get($context, "wuTempleAtVerifiedLimitCandidate"),
          "wuTempleChangFlankedCandidate": get($context, "wuTempleChangFlankedCandidate"),
          "wuTemplePlainCandidate": get($context, "wuTemplePlainCandidate"),
          "wuTempleChangCandidate": get($context, "wuTempleChangCandidate"),
          "wuTempleChangNeighborCandidate": get($context, "wuTempleChangNeighborCandidate"),
          "wuTempleChangAssistantsCandidate": get($context, "wuTempleChangAssistantsCandidate"),
          "wuTempleMingChangFuBiDoubleGuardCandidate": callFn(
            v114_ziwei_timed_limit_conditions_verifiedDoubleGuard,
            <dynamic>[$binding, get($context, "wuTempleMingChangFuBiDoubleGuardCandidate")],
          ),
          "wuTempleMingChangFuBiOpposedDoubleGuardCandidate": $opposed,
          "wuQuanAtLimitCandidate": callFn($quanIfActive, <dynamic>[get($context, "wuQuanAtLimitCandidate")]),
          "wuNatalQuanAtActiveLimitCandidate": $natalQuanInActiveScope,
          "namedAuxiliaryLayerProof": get(v35_ziwei_source_support_quanshuSupportPolicy, "namedAuxiliaryLayer"),
          "wuNatalQuanMingChangQuAtActiveLimitCandidate": $wuNatalQuanMingChangQuAtActiveLimitCandidate,
          "wuQuanAssistedCandidate": callFn($quanIfActive, <dynamic>[get($context, "wuQuanAssistedCandidate")]),
        },
      ]),
    ),
    "wuTempleMingChangFuBiOpposedDoubleGuardWitness": (truth(($opposed == true))
        ? get($context, "wuTempleMingChangFuBiOpposedDoubleGuardWitness")
        : absent),
    "wuNatalQuanMingChangQuWitness": (truth(($wuNatalQuanMingChangQuAtActiveLimitCandidate == true))
        ? <String, dynamic>{
            "branch": get(get($context, "wu"), "branch"),
            "stem": "庚",
            "assistants": get($context, "wuLiteraryPair"),
          }
        : absent),
  };
  return absent;
}

dynamic v114_ziwei_timed_limit_conditions_quanshuTimedPo(dynamic self, List argv) {
  dynamic $timing = arg(argv, 0);
  dynamic $context = arg(argv, 1);
  dynamic $binding = callFn(v114_ziwei_timed_limit_conditions_bindStar, <dynamic>[
    $timing,
    "破军",
    get(get($context, "po"), "branch"),
  ]);
  dynamic $distinctTrine = callFn(v114_ziwei_timed_limit_conditions_verifiedDoubleGuard, <dynamic>[
    $binding,
    get($context, "poTempleMingChangTwoNoblesDistinctTrineDoubleGuardCandidate"),
  ]);
  return <String, dynamic>{
    ...fields(
      callFn(v114_ziwei_timed_limit_conditions_namedCondition, <dynamic>[
        $timing,
        $binding,
        "quanshu_solar_wu_po_limits",
        get($context, "profile"),
        <String, dynamic>{
          "starPlacementProof": get($context, "starPlacementProof"),
          "archivedFireBellPlacementProof": v31_ziwei_firebell_positions_archivedFireBellPlacementProof,
          "poTempleAtVerifiedLimitCandidate": get($context, "poTempleAtVerifiedLimitCandidate"),
          "poTempleBothNoblesCandidate": get($context, "poTempleBothNoblesCandidate"),
          "poTempleJoinedSupportCandidate": get($context, "poTempleJoinedSupportCandidate"),
          "poTempleSupportCandidate": get($context, "poTempleSupportCandidate"),
          "poTemplePlainCandidate": get($context, "poTemplePlainCandidate"),
          "quanshuFixedFireBellProfile": get($context, "quanshuFixedFireBellProfile"),
          "poTempleMingNamedShaClearCandidate": get($context, "poTempleMingNamedShaClearCandidate"),
          "poTempleMingJoinedSupportCandidate": get($context, "poTempleMingJoinedSupportCandidate"),
          "poMingJoinedNoblePlacementProof": get($context, "poMingJoinedNoblePlacementProof"),
          "poTempleMingJoinedBothNoblesCandidate": get($context, "poTempleMingJoinedBothNoblesCandidate"),
          "poTempleMingChangTwoNoblesDistinctTrineDoubleGuardCandidate": $distinctTrine,
          "poFallenMingBladeFireBellCandidate": get($context, "poFallenMingBladeFireBellCandidate"),
        },
      ]),
    ),
    "poChang": get($context, "poChang"),
    "poNobles": get($context, "poNobles"),
    "poHazards": get($context, "poHazards"),
    "poTempleMingHazards":
        ((truth((get($binding, "activeInSourceHalf") == true)) &&
            truth((get($context, "poTempleAtVerifiedLimitCandidate") == true)))
        ? get($context, "poTempleMingHazards")
        : absent),
    "poTempleMingChangTwoNoblesDistinctTrineDoubleGuardWitness": (truth(($distinctTrine == true))
        ? get($context, "poTempleMingChangTwoNoblesDistinctTrineDoubleGuardWitness")
        : absent),
    "poFallenMingBladeFireBellWitness": (truth((get($binding, "activeInSourceHalf") == true))
        ? get($context, "poFallenMingBladeFireBellWitness")
        : absent),
  };
  return absent;
}

dynamic v114_ziwei_timed_limit_conditions_quanshuTimedTempleChangQu(dynamic self, List argv) {
  dynamic $timing = arg(argv, 0);
  dynamic $context = arg(argv, 1);
  if (!truth(invoke(<dynamic>["己", "辛", "壬"], "includes", <dynamic>[get($context, "birthStem")]))) {
    return <dynamic>[];
  }
  dynamic $sharedGuards = invoke(get($context, "changQu"), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp1 = arg(argv, 0);
      dynamic $star = get(temp1, "star");
      dynamic $branch = get(temp1, "branch");
      dynamic $templeBothLimitsMeet = get(temp1, "templeBothLimitsMeet");
      dynamic $decadalRelation = get(temp1, "decadalRelation");
      dynamic $minorRelation = get(temp1, "minorRelation");
      if (((((truth(($star != "文昌")) && truth(($star != "文曲"))) || truth(($templeBothLimitsMeet != true))) ||
              truth(($decadalRelation != "守"))) ||
          truth(($minorRelation != "守")))) {
        return <dynamic>[];
      }
      dynamic $binding = callFn(v114_ziwei_timed_limit_conditions_bindStar, <dynamic>[$timing, $star, $branch]);
      if (truth((get(get($binding, "guardScopes"), "length") != 2))) {
        return <dynamic>[];
      }
      dynamic $candidate = (truth(($star == "文昌"))
          ? "wenchangTempleDoubleGuardCandidate"
          : "wenquTempleDoubleGuardCandidate");
      return <dynamic>[
        callFn(v114_ziwei_timed_limit_conditions_namedCondition, <dynamic>[
          $timing,
          $binding,
          "quanshu_limit_branches",
          get(v50_ziwei_limit_branches_quanshuLimitBranchesPolicy, "profile"),
          <String, dynamic>{keyOf($candidate): true},
        ]),
      ];
      return absent;
    },
  ]);
  final temp2 = valuesOf(get($context, "changQu")).toList();
  dynamic $chang = arg(temp2, 0);
  dynamic $qu = arg(temp2, 1);
  if (((truth((get($chang, "grade") != "庙")) || truth((get($qu, "grade") != "庙"))) ||
      truth((get($chang, "branch") == get($qu, "branch"))))) {
    return $sharedGuards;
  }
  dynamic $southern = callFn(v114_ziwei_timed_limit_conditions_bindStar, <dynamic>[
    $timing,
    "文昌",
    get($chang, "branch"),
  ]);
  dynamic $northern = callFn(v114_ziwei_timed_limit_conditions_bindStar, <dynamic>[$timing, "文曲", get($qu, "branch")]);
  final temp3 = valuesOf(get($southern, "guardScopes")).toList();
  dynamic $changScope = arg(temp3, 0);
  final temp4 = valuesOf(get($northern, "guardScopes")).toList();
  dynamic $quScope = arg(temp4, 0);
  if (((truth(($changScope == absent)) || truth(($quScope == absent))) || truth(($changScope == $quScope)))) {
    return $sharedGuards;
  }
  return <dynamic>[
    ...valuesOf($sharedGuards),
    <String, dynamic>{
      "profile": v114_ziwei_timed_limit_conditions_quanshuTimedLimitProfile,
      "ready": true,
      "lunarYear": get($timing, "lunarYear"),
      "sourceFactType": "quanshu_limit_branches",
      "sourceProfile": get(v50_ziwei_limit_branches_quanshuLimitBranchesPolicy, "profile"),
      "limitPlacementProof": get($timing, "limitPlacementProof"),
      "activeInSourceHalf": true,
      "templeChangQuSplitDoubleGuardCandidate": true,
      "templeChangQuSplitDoubleGuardWitness": <String, dynamic>{
        "birthStem": get($context, "birthStem"),
        "chang": <String, dynamic>{"branch": get($chang, "branch"), "scope": $changScope},
        "qu": <String, dynamic>{"branch": get($qu, "branch"), "scope": $quScope},
      },
    },
  ];
  return absent;
}

dynamic v114_ziwei_timed_limit_conditions_quanshuTimedTianji(dynamic self, List argv) {
  dynamic $timing = arg(argv, 0);
  dynamic $context = arg(argv, 1);
  dynamic $source = "quanshu_transform_limits";
  if (!truth(get($context, "ready"))) {
    dynamic $branch = maybeGet(
      invoke(get($timing, "verifiedStarTimings"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "star") == "天机");
        },
      ]),
      "branch",
    );
    return callFn(v114_ziwei_timed_limit_conditions_unverifiedCondition, <dynamic>[
      $timing,
      callFn(v114_ziwei_timed_limit_conditions_bindStar, <dynamic>[$timing, "天机", $branch]),
      $source,
      get(v46_ziwei_transform_limits_quanshuTransformLimitPolicy, "profile"),
    ]);
  }
  dynamic $binding = callFn(v114_ziwei_timed_limit_conditions_bindStar, <dynamic>[
    $timing,
    "天机",
    maybeGet(maybeGet(get(get($context, "seats"), keyOf(0)), "tianji"), "branch"),
  ]);
  dynamic $groups = invoke(
    invoke(get($context, "seats"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $seat = arg(argv, 0);
        return both(
          (get($seat, "branch") == get($binding, "branch")),
          () => invoke(get($binding, "guardScopes"), "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $scope = arg(argv, 0);
              return ($scope == get($seat, "layer"));
            },
          ]),
        );
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $seat = arg(argv, 0);
        return <String, dynamic>{
          "scope": get($seat, "layer"),
          "group": invoke(get($seat, "groups"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $group = arg(argv, 0);
              return (get($group, "layer") == "natal");
            },
          ]),
        };
      },
    ],
  );
  dynamic $any = (dynamic self, List argv) {
    dynamic $states = arg(argv, 0);
    return (truth(invoke($states, "includes", <dynamic>[true]))
        ? true
        : ((truth((get($states, "length") == 0)) || truth(invoke($states, "includes", <dynamic>[absent])))
              ? absent
              : false));
  };
  dynamic $support = (dynamic self, List argv) {
    dynamic $states = arg(argv, 0);
    return (truth((get($binding, "activeInSourceHalf") == true))
        ? callFn($any, <dynamic>[$states])
        : get($binding, "activeInSourceHalf"));
  };
  dynamic $verifiedTianji = maybeGet(
    invoke(get($timing, "verifiedStarTimings"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "star") == "天机");
      },
    ]),
    "branch",
  );
  dynamic $aspectSeats = invoke(
    <dynamic>["decadal", "minor"],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $scope = arg(argv, 0);
        dynamic $seat = invoke(get($context, "seats"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "layer") == $scope);
          },
        ]);
        dynamic $limit = invoke(get($timing, "halves"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "scope") == $scope);
          },
        ]);
        return (((((truth(callFn(v114_ziwei_timed_limit_conditions_verifiedLimit, <dynamic>[$timing, $scope])) &&
                            truth((maybeGet($seat, "branch") == maybeGet($limit, "branch")))) &&
                        truth(($verifiedTianji != absent))) &&
                    truth((maybeGet(maybeGet($seat, "tianji"), "branch") == $verifiedTianji))) &&
                (truth(($scope != "minor")) || truth((maybeGet(get($context, "sourceMinor"), "verified") == true))))
            ? $seat
            : absent);
        return absent;
      },
    ],
  );
  dynamic $tianjiPlainOppositionCandidate = callFn($any, <dynamic>[
    invoke($aspectSeats, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $seat = arg(argv, 0);
        return (truth((maybeGet(maybeGet($seat, "tianji"), "relation") == absent))
            ? absent
            : (get(get($seat, "tianji"), "relation") == "冲"));
      },
    ]),
  ]);
  dynamic $tianjiPlainOppositionWitnesses = invoke($aspectSeats, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $seat = arg(argv, 0);
      return (truth((maybeGet(maybeGet($seat, "tianji"), "relation") == "冲"))
          ? <dynamic>[
              <String, dynamic>{
                "scope": get($seat, "layer"),
                "branch": get($seat, "branch"),
                "tianjiBranch": get(get($seat, "tianji"), "branch"),
              },
            ]
          : <dynamic>[]);
    },
  ]);
  dynamic $tianjiNatalShaOpposedCandidate = callFn($any, <dynamic>[
    invoke($aspectSeats, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $seat = arg(argv, 0);
        return (truth((maybeGet(maybeGet($seat, "tianji"), "relation") == absent))
            ? absent
            : (truth((get(get($seat, "tianji"), "relation") == "冲")) ? get($seat, "tianjiNatalYangTuo") : false));
      },
    ]),
  ]);
  final temp5 = valuesOf($aspectSeats).toList();
  dynamic $decade = arg(temp5, 0);
  dynamic $minor = arg(temp5, 1);
  dynamic $knownNonTrine = invoke($aspectSeats, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $seat = arg(argv, 0);
      return both(
        (maybeGet(maybeGet($seat, "tianji"), "relation") != absent),
        () => (get(get($seat, "tianji"), "relation") != "三合"),
      );
    },
  ]);
  dynamic $tianjiDualTrineLimitCandidate = (truth($knownNonTrine)
      ? false
      : ((truth((maybeGet(maybeGet($decade, "tianji"), "relation") == "三合")) &&
                truth((maybeGet(maybeGet($minor, "tianji"), "relation") == "三合")))
            ? (get($decade, "branch") != get($minor, "branch"))
            : absent));
  dynamic $tianjiDualTrineLimitWitness =
      (((truth(($tianjiDualTrineLimitCandidate == true)) && truth($decade)) && truth($minor))
      ? <String, dynamic>{
          "tianjiBranch": $verifiedTianji,
          "decadalBranch": get($decade, "branch"),
          "minorBranch": get($minor, "branch"),
        }
      : absent);
  dynamic $tianjiSupportWitnesses = invoke($groups, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp6 = arg(argv, 0);
      dynamic $scope = get(temp6, "scope");
      dynamic $group = get(temp6, "group");
      if ((!truth($group) ||
          (truth((get($group, "tianjiSanHua") != true)) && truth((get($group, "tianjiLucunKeQuan") != true))))) {
        return <dynamic>[];
      }
      return <dynamic>[
        <String, dynamic>{
          "scope": $scope,
          "stem": get($group, "stem"),
          "stars": invoke(get($group, "stars"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return either(
                either((get($row, "kind") == "科"), () => (get($row, "kind") == "权")),
                () => both((get($row, "kind") == "禄"), () => (get($group, "tianjiSanHua") == true)),
              );
            },
          ]),
          "lucun": (truth((get($group, "tianjiLucunKeQuan") == true)) ? get($group, "tianjiLucun") : absent),
        },
      ];
      return absent;
    },
  ]);
  dynamic $tianjiAspectWitnesses = invoke($aspectSeats, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $seat = arg(argv, 0);
      if (!truth($seat)) {
        return <dynamic>[];
      }
      dynamic $layers = <dynamic>[
        <String, dynamic>{
          "layer": "natal",
          "matches": get($seat, "tianjiNatalYangTuo"),
          "names": <dynamic>["擎羊", "陀罗"],
        },
        <String, dynamic>{
          "layer": "yearly",
          "matches": get($seat, "tianjiYearYangTuo"),
          "names": <dynamic>["流年擎羊", "流年陀罗"],
        },
      ];
      return invoke(
        invoke($layers, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "matches") == true);
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            final temp7 = arg(argv, 0);
            dynamic $layer = get(temp7, "layer");
            dynamic $names = get(temp7, "names");
            return <String, dynamic>{
              "scope": get($seat, "layer"),
              "branch": get($seat, "branch"),
              "layer": $layer,
              "tianji": get($seat, "tianji"),
              "jumen": get($seat, "jumen"),
              "sha": invoke(get($seat, "hazards"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return invoke($names, "includes", <dynamic>[get($row, "star")]);
                },
              ]),
            };
          },
        ],
      );
      return absent;
    },
  ]);
  return <String, dynamic>{
    ...fields(
      callFn(v114_ziwei_timed_limit_conditions_namedCondition, <dynamic>[
        $timing,
        $binding,
        $source,
        get($context, "profile"),
        <String, dynamic>{
          "tianjiNatalSanHuaCandidate": callFn($support, <dynamic>[
            invoke($groups, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return maybeGet(get($row, "group"), "tianjiSanHua");
              },
            ]),
          ]),
          "tianjiNatalLucunKeQuanCandidate": callFn($support, <dynamic>[
            invoke($groups, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return maybeGet(get($row, "group"), "tianjiLucunKeQuan");
              },
            ]),
          ]),
          "tianjiMingNatalLucunKeQuanDoubleGuardCandidate": callFn(
            v114_ziwei_timed_limit_conditions_verifiedDoubleGuard,
            <dynamic>[
              $binding,
              callFn($support, <dynamic>[
                invoke($groups, "map", <dynamic>[
                  (dynamic self, List argv) {
                    final temp8 = arg(argv, 0);
                    dynamic $group = get(temp8, "group");
                    return (truth((maybeGet($group, "stem") == "庚")) ? false : maybeGet($group, "tianjiLucunKeQuan"));
                  },
                ]),
              ]),
            ],
          ),
          "tianjiNatalLucunPlacementProof": get($context, "tianjiNatalLucunPlacementProof"),
          "tianjiShaAspectCandidate": callFn($any, <dynamic>[
            invoke($aspectSeats, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $seat = arg(argv, 0);
                return both(
                  $seat,
                  () => callFn($any, <dynamic>[
                    <dynamic>[get($seat, "tianjiNatalYangTuo"), get($seat, "tianjiYearYangTuo")],
                  ]),
                );
              },
            ]),
          ]),
          "tianjiPlainOppositionCandidate": $tianjiPlainOppositionCandidate,
          "tianjiNatalShaOpposedCandidate": $tianjiNatalShaOpposedCandidate,
          "tianjiDualTrineLimitCandidate": $tianjiDualTrineLimitCandidate,
        },
      ]),
    ),
    "tianjiSupportWitnesses": $tianjiSupportWitnesses,
    "tianjiAspectWitnesses": $tianjiAspectWitnesses,
    "tianjiPlainOppositionWitnesses": $tianjiPlainOppositionWitnesses,
    "tianjiDualTrineLimitWitness": $tianjiDualTrineLimitWitness,
  };
  return absent;
}

dynamic v114_ziwei_timed_limit_conditions_quanshuTimedBody(dynamic self, List argv) {
  dynamic $timing = arg(argv, 0);
  dynamic $context = arg(argv, 1);
  dynamic $source = "quanshu_body_limit_encounters";
  dynamic $profile = get($context, "profile");
  dynamic $tanlang = callFn(v114_ziwei_timed_limit_conditions_bindStar, <dynamic>[
    $timing,
    "贪狼",
    get(get($context, "tanlang"), "branch"),
  ]);
  dynamic $tanlangXingJiChecks = <dynamic>[
    get($context, "tanlangNatalXingJiCandidate"),
    get($context, "tanlangMingNatalYangTuoJiCandidate"),
    get(
      callFn(v114_ziwei_timed_limit_conditions_bindStar, <dynamic>[
        $timing,
        "贪狼",
        get(get($context, "tanlang"), "branch"),
        "decadal",
      ]),
      "activeInSourceHalf",
    ),
    get(
      callFn(v114_ziwei_timed_limit_conditions_bindStar, <dynamic>[
        $timing,
        "贪狼",
        get(get($context, "tanlang"), "branch"),
        "minor",
      ]),
      "activeInSourceHalf",
    ),
  ];
  dynamic $tanlangMingDoubleGuardXingJiCandidate = (truth(invoke($tanlangXingJiChecks, "includes", <dynamic>[false]))
      ? false
      : (truth(invoke($tanlangXingJiChecks, "includes", <dynamic>[absent])) ? absent : true));
  dynamic $tanlangMingDoubleGuardXingJiWitness =
      ((truth(($tanlangMingDoubleGuardXingJiCandidate == true)) &&
          truth(get($context, "tanlangMingNatalYangTuoJiWitness")))
      ? <String, dynamic>{
          ...fields(get($context, "tanlangMingNatalYangTuoJiWitness")),
          "tianxing": <String, dynamic>{
            "star": "天刑",
            "branch": get($context, "tianxingBranch"),
            "relation": get($context, "tanlangXing"),
          },
        }
      : absent);
  dynamic $qisha = callFn(v114_ziwei_timed_limit_conditions_bindStar, <dynamic>[
    $timing,
    "七杀",
    get(get($context, "qisha"), "branch"),
  ]);
  dynamic $qishaMinor = callFn(v114_ziwei_timed_limit_conditions_bindStar, <dynamic>[
    $timing,
    "七杀",
    get(get($context, "qisha"), "branch"),
    "minor",
  ]);
  dynamic $qishaJielanMinorFlowShaCandidate = (truth((get($context, "qishaJielanMinorFlowShaCandidate") == true))
      ? get($qishaMinor, "activeInSourceHalf")
      : get($context, "qishaJielanMinorFlowShaCandidate"));
  return <dynamic>[
    <String, dynamic>{
      ...fields(
        callFn(v114_ziwei_timed_limit_conditions_namedCondition, <dynamic>[
          $timing,
          $tanlang,
          $source,
          $profile,
          <String, dynamic>{
            "tianxingPlacementProof": get($context, "tianxingPlacementProof"),
            "tanlangNatalXingJiCandidate": get($context, "tanlangNatalXingJiCandidate"),
            "tanlangYearXingJiCandidate": get($context, "tanlangYearXingJiCandidate"),
            "tanlangMingNatalYangJiAspectCandidate": get($context, "tanlangMingNatalYangJiAspectCandidate"),
            "tanlangMingNatalYangTuoJiCandidate": get($context, "tanlangMingNatalYangTuoJiCandidate"),
            "tanlangMingXingJiAliasesCandidate": get($context, "tanlangMingXingJiAliasesCandidate"),
            "tanlangMingDoubleGuardXingJiCandidate": $tanlangMingDoubleGuardXingJiCandidate,
          },
        ]),
      ),
      "tanlangMingNatalYangJiAspectWitness": (truth((get($tanlang, "activeInSourceHalf") == true))
          ? get($context, "tanlangMingNatalYangJiAspectWitness")
          : absent),
      "tanlangMingNatalYangTuoJiWitness": (truth((get($tanlang, "activeInSourceHalf") == true))
          ? get($context, "tanlangMingNatalYangTuoJiWitness")
          : absent),
      "tanlangMingXingJiAliasesWitness": (truth((get($tanlang, "activeInSourceHalf") == true))
          ? get($context, "tanlangMingXingJiAliasesWitness")
          : absent),
      "tanlangMingDoubleGuardXingJiWitness": $tanlangMingDoubleGuardXingJiWitness,
    },
    <String, dynamic>{
      ...fields(
        callFn(v114_ziwei_timed_limit_conditions_namedCondition, <dynamic>[
          $timing,
          $qisha,
          $source,
          $profile,
          <String, dynamic>{
            "qishaPlainLimitCandidate": (truth(($qishaJielanMinorFlowShaCandidate == true))
                ? false
                : get($context, "qishaPlainLimitCandidate")),
            "qishaImperialLuCandidate": (truth((get($context, "qishaImperialLuBodyLifeConflictCandidate") == true))
                ? false
                : get($context, "qishaImperialLuCandidate")),
            "qishaImperialLuBodyLifeConflictCandidate": get($context, "qishaImperialLuBodyLifeConflictCandidate"),
            "qishaFlowShaCandidate": get($context, "qishaFlowShaCandidate"),
            "qishaAnnualTigerGuardCandidate": get($context, "qishaAnnualTigerGuardCandidate"),
            "jielanFlowShaProfile": get($context, "jielanFlowShaProfile"),
            "qishaJielanMinorFlowShaCandidate": $qishaJielanMinorFlowShaCandidate,
          },
        ]),
      ),
      "jielanShaBranches": (truth(($qishaJielanMinorFlowShaCandidate == true))
          ? get($context, "jielanShaBranches")
          : absent),
      "qishaImperialLuBodyLifeConflictWitness": (truth((get($qisha, "activeInSourceHalf") == true))
          ? get($context, "qishaImperialLuBodyLifeConflictWitness")
          : absent),
    },
  ];
  return absent;
}

dynamic v114_ziwei_timed_limit_conditions_quanshuTimedTong(dynamic self, List argv) {
  dynamic $timing = arg(argv, 0);
  dynamic $context = arg(argv, 1);
  dynamic $binding = callFn(v114_ziwei_timed_limit_conditions_bindStar, <dynamic>[
    $timing,
    "天同",
    get(get($context, "tong"), "branch"),
  ]);
  dynamic $voidsOpposed = callFn(v114_ziwei_timed_limit_conditions_verifiedDoubleGuard, <dynamic>[
    $binding,
    get($context, "tongFallenVoidsOpposedAtTaiSuiDoubleGuardCandidate"),
  ]);
  dynamic $natalJiOpposed = callFn(v114_ziwei_timed_limit_conditions_verifiedDoubleGuard, <dynamic>[
    $binding,
    get($context, "tongFallenNatalJiOpposedAtTaiSuiDoubleGuardCandidate"),
  ]);
  return <String, dynamic>{
    ...fields(
      callFn(v114_ziwei_timed_limit_conditions_namedCondition, <dynamic>[
        $timing,
        $binding,
        "quanshu_limit_verse_contacts",
        get($context, "profile"),
        <String, dynamic>{
          "archivedFireBellPlacementProof": v31_ziwei_firebell_positions_archivedFireBellPlacementProof,
          "tongSupportCandidate": get($context, "tongSupportCandidate"),
          "tongFallenOpposedCandidate": get($context, "tongFallenOpposedCandidate"),
          "tongFallenAnnualOpposedCandidate": get($context, "tongFallenAnnualOpposedCandidate"),
          "tongFallenAnnualOpposedAtTaiSuiCandidate": get($context, "tongFallenAnnualOpposedAtTaiSuiCandidate"),
          "tongFallenVoidsOpposedCandidate": get($context, "tongFallenVoidsOpposedCandidate"),
          "tongFallenVoidsOpposedAtTaiSuiDoubleGuardCandidate": $voidsOpposed,
          "tongFallenNatalJiOpposedAtTaiSuiDoubleGuardCandidate": $natalJiOpposed,
          "tongFallenJiOpposedCandidate": get($context, "tongFallenJiOpposedCandidate"),
        },
      ]),
    ),
    "tongFallenVoidsOpposedAtTaiSuiDoubleGuardWitness": (truth(($voidsOpposed == true))
        ? get($context, "tongFallenVoidsOpposedAtTaiSuiDoubleGuardWitness")
        : absent),
    "tongFallenNatalJiOpposedAtTaiSuiDoubleGuardWitness": (truth(($natalJiOpposed == true))
        ? get($context, "tongFallenNatalJiOpposedAtTaiSuiDoubleGuardWitness")
        : absent),
  };
  return absent;
}

dynamic v114_ziwei_timed_limit_conditions_quanshuTimedBell(dynamic self, List argv) {
  dynamic $timing = arg(argv, 0);
  dynamic $context = arg(argv, 1);
  dynamic $editions = <dynamic>[
    <dynamic>["archive", $context],
    <dynamic>["jielan", get($context, "jielanBell")],
    <dynamic>["nanyang", get($context, "quanshuFixedBell")],
  ];
  dynamic $principalAidVerified = (get($timing, "ziweiBirthAnchorVerified") == true);
  dynamic $visible = (dynamic self, List argv) {
    dynamic $row = arg(argv, 0);
    return either(
      either((get($row, "relation") == "守"), () => (get($row, "relation") == "冲")),
      () => (get($row, "relation") == "三合"),
    );
  };
  dynamic $cases = invoke($editions, "map", <dynamic>[
    (dynamic self, List argv) {
      final temp9 = valuesOf(arg(argv, 0)).toList();
      dynamic $edition = arg(temp9, 0);
      dynamic $verse = arg(temp9, 1);
      final temp10 = get($verse, "bell");
      dynamic $branch = get(temp10, "branch");
      dynamic $guards = invoke(get($timing, "halves"), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $seat = arg(argv, 0);
          dynamic $active =
              (((!truth(
                        callFn(v114_ziwei_timed_limit_conditions_verifiedLimit, <dynamic>[
                          $timing,
                          get($seat, "scope"),
                        ]),
                      ) ||
                      truth(($branch == absent))) ||
                  truth((get($seat, "branch") == absent)))
              ? absent
              : (truth(($branch != get($seat, "branch")))
                    ? false
                    : (truth((get($seat, "half") == absent)) ? absent : (get($seat, "half") == "second"))));
          return <String, dynamic>{"scope": get($seat, "scope"), "active": $active};
          return absent;
        },
      ]);
      dynamic $guardScopes = invoke(
        invoke($guards, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "active") == true);
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get($row, "scope");
          },
        ],
      );
      dynamic $activeInSourceHalf = (truth(relation(get($guardScopes, "length"), ">", 0))
          ? true
          : (truth(
                  invoke($guards, "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get($row, "active") == absent);
                    },
                  ]),
                )
                ? absent
                : false));
      dynamic $doubleGuard =
          (truth(
            invoke($guards, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "active") == false);
              },
            ]),
          )
          ? false
          : (truth((get($guardScopes, "length") == 2)) ? true : absent));
      dynamic $inActiveWindow = (dynamic self, List argv) {
        dynamic $candidate = arg(argv, 0);
        return ((truth(($candidate == false)) || truth(($activeInSourceHalf == false)))
            ? false
            : ((truth(($candidate == true)) && truth(($activeInSourceHalf == true))) ? true : absent));
      };
      dynamic $namedAid = invoke(
        (truth($principalAidVerified)
            ? <dynamic>[get($verse, "bellTanlang"), get($verse, "bellWuqu"), ...valuesOf(get($verse, "bellSupport"))]
            : invoke(get($verse, "bellSupport"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return either((get($row, "star") == "左辅"), () => (get($row, "star") == "右弼"));
                },
              ])),
        "filter",
        <dynamic>[$visible],
      );
      dynamic $namedAidPresent = (truth(relation(get($namedAid, "length"), ">", 0))
          ? true
          : (truth($principalAidVerified) ? get($verse, "bellWithNamedSupportCandidate") : absent));
      dynamic $withoutNamedSupport = callFn($inActiveWindow, <dynamic>[
        ((truth(relation(get($namedAid, "length"), ">", 0)) ||
                truth(invoke(get($verse, "bellAdditionalAid"), "some", <dynamic>[$visible])))
            ? false
            : (truth($principalAidVerified) ? get($verse, "bellWithoutNamedSupportCandidate") : absent)),
      ]);
      dynamic $tanlangSamePalaceCandidate = callFn($inActiveWindow, <dynamic>[
        (truth($principalAidVerified) ? get($verse, "bellTanlangAtLimitCandidate") : absent),
      ]);
      dynamic $templeFullNamedSupportCandidate = callFn($inActiveWindow, <dynamic>[
        (truth($principalAidVerified) ? get($verse, "bellTempleFullSupportCandidate") : absent),
      ]);
      dynamic $support =
          ((truth(($tanlangSamePalaceCandidate == true)) || truth(($templeFullNamedSupportCandidate == true)))
          ? <String, dynamic>{
              "edition": $edition,
              "branch": $branch,
              "guardScopes": $guardScopes,
              "tanlang": (truth(($tanlangSamePalaceCandidate == true)) ? get($verse, "bellTanlang") : absent),
              "templeNamedSupport": (truth(($templeFullNamedSupportCandidate == true)) ? $namedAid : absent),
            }
          : absent);
      return <String, dynamic>{
        "window": <String, dynamic>{
          "edition": $edition,
          "branch": $branch,
          "guardScopes": $guardScopes,
          "activeInSourceHalf": $activeInSourceHalf,
          "withoutNamedSupport": $withoutNamedSupport,
          "tanlangSamePalaceCandidate": $tanlangSamePalaceCandidate,
          "templeFullNamedSupportCandidate": $templeFullNamedSupportCandidate,
        },
        "doubleGuard": $doubleGuard,
        "namedAid": $namedAid,
        "namedAidPresent": $namedAidPresent,
        "support": $support,
      };
      return absent;
    },
  ]);
  dynamic $states = invoke($cases, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return get($row, "window");
    },
  ]);
  final temp11 = valuesOf($states).toList();
  dynamic $archive = arg(temp11, 0);
  dynamic $jielan = arg(temp11, 1);
  dynamic $nanyang = arg(temp11, 2);
  dynamic $fixed = get($cases, keyOf(2));
  dynamic $quanshuFixedBellDoubleGuardWithNamedAidCandidate =
      ((truth((get($fixed, "doubleGuard") == false)) || truth((get($fixed, "namedAidPresent") == false)))
      ? false
      : ((truth((get($fixed, "doubleGuard") == true)) && truth((get($fixed, "namedAidPresent") == true)))
            ? true
            : absent));
  dynamic $bellMingDoubleGuardAidWitness = (truth(($quanshuFixedBellDoubleGuardWithNamedAidCandidate == true))
      ? <String, dynamic>{"branch": get($nanyang, "branch"), "assists": get($fixed, "namedAid")}
      : absent);
  dynamic $literaryPositions = invoke(get(get($context, "quanshuFixedBell"), "bellAdditionalAid"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return either((get($row, "star") == "文昌"), () => (get($row, "star") == "文曲"));
    },
  ]);
  dynamic $literaryAid = invoke($literaryPositions, "filter", <dynamic>[$visible]);
  dynamic $literaryAidPresent = (truth(relation(get($literaryAid, "length"), ">", 0))
      ? true
      : (truth(
              invoke($literaryPositions, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "relation") == absent);
                },
              ]),
            )
            ? absent
            : false));
  dynamic $quanshuFixedBellDoubleGuardWithLiteraryAidCandidate =
      (((truth((get($fixed, "doubleGuard") == false)) || truth((get($fixed, "namedAidPresent") == true))) ||
          truth(($literaryAidPresent == false)))
      ? false
      : ((truth((get($fixed, "doubleGuard") == true)) && truth(($literaryAidPresent == true))) ? true : absent));
  dynamic $bellMingDoubleGuardLiteraryAidWitness =
      (truth(($quanshuFixedBellDoubleGuardWithLiteraryAidCandidate == true))
      ? <String, dynamic>{"branch": get($nanyang, "branch"), "assists": $literaryAid}
      : absent);
  dynamic $active = invoke($states, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "activeInSourceHalf") == true);
    },
  ]);
  dynamic $binding = <String, dynamic>{
    "star": "铃星",
    "starGroup": "南斗",
    "activeInSourceHalf": (truth(relation(get($active, "length"), ">", 0))
        ? true
        : (truth(
                invoke($states, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "activeInSourceHalf") == absent);
                  },
                ]),
              )
              ? absent
              : false)),
    "branch": absent,
    "guardScopes": <dynamic>[
      ...valuesOf(
        construct(setFn, <dynamic>[
          invoke($active, "flatMap", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "guardScopes");
            },
          ]),
        ]),
      ),
    ],
  };
  return <String, dynamic>{
    ...fields(
      callFn(v114_ziwei_timed_limit_conditions_namedCondition, <dynamic>[
        $timing,
        $binding,
        "quanshu_limit_verse_contacts",
        get($context, "profile"),
        <String, dynamic>{
          "jielanFireBellProfile": get($context, "jielanFireBellProfile"),
          "quanshuFixedFireBellProfile": get($context, "quanshuFixedFireBellProfile"),
          "bellWithoutNamedSupportCandidate": get($archive, "withoutNamedSupport"),
          "jielanBellWithoutNamedSupportCandidate": get($jielan, "withoutNamedSupport"),
          "quanshuFixedBellWithoutNamedSupportCandidate": get($nanyang, "withoutNamedSupport"),
          "quanshuFixedBellTanlangSamePalaceCandidate": get($nanyang, "tanlangSamePalaceCandidate"),
          "quanshuFixedBellTempleFullSupportCandidate": get($nanyang, "templeFullNamedSupportCandidate"),
          "quanshuFixedBellDoubleGuardWithNamedAidCandidate": $quanshuFixedBellDoubleGuardWithNamedAidCandidate,
          "quanshuFixedBellDoubleGuardWithLiteraryAidCandidate": $quanshuFixedBellDoubleGuardWithLiteraryAidCandidate,
        },
      ]),
    ),
    "bellLimitWindows": $states,
    "bellPositiveSupportWitnesses": invoke($cases, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (truth(get($row, "support")) ? <dynamic>[get($row, "support")] : <dynamic>[]);
      },
    ]),
    "bellMingDoubleGuardAidWitness": $bellMingDoubleGuardAidWitness,
    "bellMingDoubleGuardLiteraryAidWitness": $bellMingDoubleGuardLiteraryAidWitness,
  };
  return absent;
}

dynamic v114_ziwei_timed_limit_conditions_quanshuTimedLianzhen(dynamic self, List argv) {
  dynamic $timing = arg(argv, 0);
  dynamic $context = arg(argv, 1);
  dynamic $source = "quanshu_xing_ji_tiger";
  if (!truth(get($context, "ready"))) {
    dynamic $branch = maybeGet(
      invoke(get($timing, "verifiedStarTimings"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "star") == "廉贞");
        },
      ]),
      "branch",
    );
    return callFn(v114_ziwei_timed_limit_conditions_unverifiedCondition, <dynamic>[
      $timing,
      callFn(v114_ziwei_timed_limit_conditions_bindStar, <dynamic>[$timing, "廉贞", $branch]),
      $source,
      get(v55_ziwei_xing_ji_tiger_quanshuXingJiTigerPolicy, "profile"),
    ]);
  }
  dynamic $binding = callFn(v114_ziwei_timed_limit_conditions_bindStar, <dynamic>[
    $timing,
    "廉贞",
    get(get($context, "lianzhen"), "branch"),
  ]);
  dynamic $doubleGuardInSourceHalf = callFn(v114_ziwei_timed_limit_conditions_verifiedDoubleGuard, <dynamic>[
    $binding,
    get($context, "lianzhenNatalDoubleGuardCandidate"),
  ]);
  dynamic $yearlyDoubleGuard = callFn(v114_ziwei_timed_limit_conditions_verifiedDoubleGuard, <dynamic>[
    $binding,
    get($context, "lianzhenYearSelfJiBladeDoubleGuardCandidate"),
  ]);
  dynamic $wenquDoubleGuard = callFn(v114_ziwei_timed_limit_conditions_verifiedDoubleGuard, <dynamic>[
    $binding,
    get($context, "lianzhenYearWenquJiBladeDoubleGuardCandidate"),
  ]);
  dynamic $wenquOpposed = callFn(v114_ziwei_timed_limit_conditions_verifiedDoubleGuard, <dynamic>[
    $binding,
    get($context, "lianzhenYearWenquJiOpposedDoubleGuardCandidate"),
  ]);
  return <String, dynamic>{
    ...fields(
      callFn(v114_ziwei_timed_limit_conditions_namedCondition, <dynamic>[
        $timing,
        $binding,
        $source,
        get($context, "profile"),
        <String, dynamic>{
          "tianxingPlacementProof": get($context, "tianxingPlacementProof"),
          "lianzhenNatalPlacementProof": get($context, "lianzhenNatalPlacementProof"),
          "lianzhenNatalXingJiBladeCandidate": get($context, "lianzhenNatalXingJiBladeCandidate"),
          "lianzhenYearXingJiBladeCandidate": get($context, "lianzhenYearXingJiBladeCandidate"),
          "lianzhenNatalSelfJiAnnualBladeCandidate": get($context, "lianzhenNatalSelfJiAnnualBladeCandidate"),
          "lianzhenMingGengTabooProfile": get($context, "lianzhenMingGengTabooProfile"),
          "lianzhenMingGengNatalXingJiBladeCandidate": get($context, "lianzhenMingGengNatalXingJiBladeCandidate"),
          "lianzhenMingGengNatalTabooOpposedDoubleGuardCandidate": callFn(
            v114_ziwei_timed_limit_conditions_verifiedDoubleGuard,
            <dynamic>[$binding, get($context, "lianzhenMingGengNatalTabooOpposedDoubleGuardCandidate")],
          ),
          "lianzhenMingGengYearXingJiBladeCandidate": get($context, "lianzhenMingGengYearXingJiBladeCandidate"),
          "lianzhenNatalDoubleGuardActiveCandidate": $doubleGuardInSourceHalf,
          "lianzhenYearSelfJiBladeDoubleGuardCandidate": $yearlyDoubleGuard,
          "lianzhenYearWenquJiBladeDoubleGuardCandidate": $wenquDoubleGuard,
          "lianzhenYearWenquJiOpposedDoubleGuardCandidate": $wenquOpposed,
        },
      ]),
    ),
    "lianzhenNatalDoubleGuardWitness": (truth(($doubleGuardInSourceHalf == true))
        ? get($context, "lianzhenNatalDoubleGuardWitness")
        : absent),
    "lianzhenYearSelfJiBladeDoubleGuardWitness": (truth(($yearlyDoubleGuard == true))
        ? get($context, "lianzhenYearSelfJiBladeDoubleGuardWitness")
        : absent),
    "lianzhenYearWenquJiBladeDoubleGuardWitness": (truth(($wenquDoubleGuard == true))
        ? get($context, "lianzhenYearWenquJiBladeDoubleGuardWitness")
        : absent),
    "lianzhenYearWenquJiOpposedDoubleGuardWitness": (truth(($wenquOpposed == true))
        ? get($context, "lianzhenYearWenquJiOpposedDoubleGuardWitness")
        : absent),
    "lianzhenNatalSelfJiAnnualBladeWitness": (truth((get($binding, "activeInSourceHalf") == true))
        ? get($context, "lianzhenNatalSelfJiAnnualBladeWitness")
        : absent),
    "lianzhenMingGengXingJiWitnesses": (truth((get($binding, "activeInSourceHalf") == true))
        ? get($context, "lianzhenMingGengXingJiWitnesses")
        : <dynamic>[]),
  };
  return absent;
}

dynamic v114_ziwei_timed_limit_conditions_quanshuTimedSupport(dynamic self, List argv) {
  dynamic $timing = arg(argv, 0);
  dynamic $context = arg(argv, 1);
  dynamic $scope = arg(argv, 2);
  dynamic $branch = arg(argv, 3);
  dynamic $independentlyVerified = arg(argv, 4);
  dynamic $source = "quanshu_support_condition";
  dynamic $profile = get(v35_ziwei_source_support_quanshuSupportPolicy, "profile");
  dynamic $liang = callFn(v114_ziwei_timed_limit_conditions_bindStar, <dynamic>[$timing, "天梁", $branch, $scope]);
  dynamic $qu = callFn(v114_ziwei_timed_limit_conditions_bindStar, <dynamic>[$timing, "文曲", $branch, $scope]);
  dynamic $tongVerified =
      (maybeGet(
        invoke(get($timing, "verifiedStarTimings"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "star") == "天同");
          },
        ]),
        "branch",
      ) !=
      absent);
  dynamic $withVerifiedTong = (dynamic self, List argv) {
    dynamic $candidate = arg(argv, 0);
    return (truth($tongVerified) ? $candidate : absent);
  };
  dynamic $otherScope = (truth(($scope == "minor")) ? "decadal" : "minor");
  dynamic $changBranch = maybeGet(
    invoke(get($timing, "verifiedStarTimings"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "star") == "文昌");
      },
    ]),
    "branch",
  );
  dynamic $chang = callFn(v114_ziwei_timed_limit_conditions_bindStar, <dynamic>[
    $timing,
    "文昌",
    $changBranch,
    $otherScope,
  ]);
  dynamic $splitChangQuChecks = <dynamic>[
    get($qu, "activeInSourceHalf"),
    get($chang, "activeInSourceHalf"),
    (truth(($changBranch == absent)) ? absent : ($changBranch != $branch)),
  ];
  dynamic $wenquJielanChangQuSplitActiveCandidate = (truth(invoke($splitChangQuChecks, "includes", <dynamic>[false]))
      ? false
      : (truth(invoke($splitChangQuChecks, "includes", <dynamic>[absent])) ? absent : true));
  dynamic $jielanSplit = <String, dynamic>{
    "wenquJielanChangQuSplitActiveCandidate": $wenquJielanChangQuSplitActiveCandidate,
    "wenquJielanChangQuSplitActiveWitness": (truth(($wenquJielanChangQuSplitActiveCandidate == true))
        ? <String, dynamic>{
            "wenqu": <String, dynamic>{"branch": $branch, "scope": $scope},
            "wenchang": <String, dynamic>{"branch": $changBranch, "scope": $otherScope},
          }
        : absent),
  };
  dynamic $doubleGuard = (dynamic self, List argv) {
    dynamic $binding = arg(argv, 0);
    dynamic $sourceCondition = arg(argv, 1);
    dynamic $companion = callFn(v114_ziwei_timed_limit_conditions_bindStar, <dynamic>[
      $timing,
      get($binding, "star"),
      $branch,
      $otherScope,
    ]);
    dynamic $checks = <dynamic>[
      get($binding, "activeInSourceHalf"),
      get($companion, "activeInSourceHalf"),
      $sourceCondition,
    ];
    return (truth(invoke($checks, "includes", <dynamic>[false]))
        ? false
        : (truth(invoke($checks, "includes", <dynamic>[absent])) ? absent : true));
    return absent;
  };
  dynamic $wenquPlainDoubleGuardCandidate = callFn($doubleGuard, <dynamic>[
    $qu,
    invoke(<dynamic>["巳", "酉", "丑"], "includes", <dynamic>[$branch]),
  ]);
  dynamic $wenquBrightMingDoubleGuardCandidate = callFn($doubleGuard, <dynamic>[
    $qu,
    invoke(<dynamic>["卯", "亥", "未"], "includes", <dynamic>[$branch]),
  ]);
  dynamic $liangClearTemple = (truth($independentlyVerified)
      ? get(get($independentlyVerified, "tianliang"), "clearTemple")
      : (truth(get($context, "ready"))
            ? maybeGet(maybeGet(get($context, "namedSupport"), "tianliang"), "mingClearTemple")
            : absent));
  dynamic $tianliangPlainMingClearDoubleGuardCandidate = callFn($doubleGuard, <dynamic>[$liang, $liangClearTemple]);
  dynamic $liangClearNamedSha = (truth($independentlyVerified)
      ? get(get($independentlyVerified, "tianliang"), "clearNamedSha")
      : (truth(get($context, "ready"))
            ? maybeGet(maybeGet(get($context, "namedSupport"), "tianliang"), "mingClearNamedSha")
            : absent));
  dynamic $tianliangPlainMingClearGuardCandidate = (truth((get($liang, "activeInSourceHalf") != true))
      ? get($liang, "activeInSourceHalf")
      : (truth(($tianliangPlainMingClearDoubleGuardCandidate == true)) ? false : $liangClearNamedSha));
  dynamic $liangDistributed = callFn($doubleGuard, <dynamic>[
    $liang,
    (truth(get($context, "ready"))
        ? get($context, "tianliangMingTempleDistributedGroupAtSeatCandidate")
        : maybeGet(maybeGet($independentlyVerified, "tianliang"), "distributed")),
  ]);
  dynamic $quSeatedTong = callFn($doubleGuard, <dynamic>[
    $qu,
    callFn($withVerifiedTong, <dynamic>[
      (truth(get($context, "ready"))
          ? get($context, "wenquMingSeatedTongTrineAssistantsAtSeatCandidate")
          : maybeGet(maybeGet($independentlyVerified, "wenqu"), "seatedTongTrineAssistants")),
    ]),
  ]);
  dynamic $quDistributed = callFn($doubleGuard, <dynamic>[
    $qu,
    callFn($withVerifiedTong, <dynamic>[
      (truth(get($context, "ready"))
          ? get($context, "wenquMingDistributedAtSeatCandidate")
          : maybeGet(maybeGet($independentlyVerified, "wenqu"), "distributed")),
    ]),
  ]);
  if ((!truth(get($context, "ready")) ||
      !truth(callFn(v114_ziwei_timed_limit_conditions_verifiedLimit, <dynamic>[$timing, $scope])))) {
    dynamic $missingCompanion = both(
      (!truth(get($context, "ready"))),
      () => invoke(
        <dynamic>["inconsistent_source_auxiliary", "incomplete_major_positions"],
        "includes",
        <dynamic>[get($context, "reason")],
      ),
    );
    if (((truth($missingCompanion) && truth($independentlyVerified)) &&
        truth(callFn(v114_ziwei_timed_limit_conditions_verifiedLimit, <dynamic>[$timing, $scope])))) {
      final temp12 = $independentlyVerified;
      dynamic $wenqu = get(temp12, "wenqu");
      dynamic $tianliang = get(temp12, "tianliang");
      dynamic $other = invoke(get($timing, "halves"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "scope") == $otherScope);
        },
      ]);
      dynamic $paired = (dynamic self, List argv) {
        dynamic $candidate = arg(argv, 0);
        dynamic $half = arg(argv, 1);
        return (truth(($candidate == false))
            ? false
            : (((!truth(callFn(v114_ziwei_timed_limit_conditions_verifiedLimit, <dynamic>[$timing, $otherScope])) ||
                          truth((maybeGet($other, "branch") == absent))) ||
                      truth((get($other, "half") == absent)))
                  ? absent
                  : ((truth((get($other, "branch") != $branch)) || truth((get($other, "half") != $half)))
                        ? false
                        : $candidate)));
      };
      dynamic $liangTrine = callFn($paired, <dynamic>[get($tianliang, "trine"), "second"]);
      dynamic $quTrine = callFn($paired, <dynamic>[
        callFn($withVerifiedTong, <dynamic>[get($wenqu, "trine")]),
        "first",
      ]);
      return <dynamic>[
        (truth((get($liang, "activeInSourceHalf") == true))
            ? <String, dynamic>{
                ...fields(
                  callFn(v114_ziwei_timed_limit_conditions_namedCondition, <dynamic>[
                    $timing,
                    $liang,
                    $source,
                    $profile,
                    <String, dynamic>{
                      "namedAuxiliaryLayerProof": get(
                        v35_ziwei_source_support_quanshuSupportPolicy,
                        "namedAuxiliaryLayer",
                      ),
                      "quanshuFixedFireBellProfile": v31_ziwei_firebell_positions_quanshuFixedFireBellProfile,
                      "tianliangPlainGuardCandidate": true,
                      "tianliangPlainMingClearGuardCandidate": $tianliangPlainMingClearGuardCandidate,
                      "tianliangPlainMingClearDoubleGuardCandidate": $tianliangPlainMingClearDoubleGuardCandidate,
                      "tianliangMingTempleDoubleGuardCandidate": callFn($paired, <dynamic>[
                        get($tianliang, "atSeat"),
                        "second",
                      ]),
                      "tianliangMingTempleTrineDoubleGuardCandidate": $liangTrine,
                      "tianliangMingTempleDistributedDoubleGuardCandidate": $liangDistributed,
                    },
                  ]),
                ),
                "tianliangMingTempleTrineDoubleGuardWitness": (truth(($liangTrine == true))
                    ? get($tianliang, "trineWitness")
                    : absent),
                "tianliangMingTempleDistributedDoubleGuardWitness": (truth(($liangDistributed == true))
                    ? get($tianliang, "distributedWitness")
                    : absent),
              }
            : callFn(v114_ziwei_timed_limit_conditions_unverifiedCondition, <dynamic>[
                $timing,
                $liang,
                $source,
                $profile,
              ])),
        (truth((get($qu, "activeInSourceHalf") == true))
            ? <String, dynamic>{
                ...fields(
                  callFn(v114_ziwei_timed_limit_conditions_namedCondition, <dynamic>[
                    $timing,
                    $qu,
                    $source,
                    $profile,
                    <String, dynamic>{
                      "namedAuxiliaryLayerProof": get(
                        v35_ziwei_source_support_quanshuSupportPolicy,
                        "namedAuxiliaryLayer",
                      ),
                      "wenquPlainGuardCandidate": true,
                      "wenquPlainDoubleGuardCandidate": $wenquPlainDoubleGuardCandidate,
                      "wenquBrightMingDoubleGuardCandidate": $wenquBrightMingDoubleGuardCandidate,
                      "wenquMingDoubleGuardCandidate": callFn($paired, <dynamic>[
                        callFn($withVerifiedTong, <dynamic>[get($wenqu, "atSeat")]),
                        "first",
                      ]),
                      "wenquMingTongTrineDoubleGuardCandidate": $quTrine,
                      "wenquMingSeatedTongTrineAssistantsDoubleGuardCandidate": $quSeatedTong,
                      "wenquMingDistributedDoubleGuardCandidate": $quDistributed,
                    },
                  ]),
                ),
                ...fields($jielanSplit),
                "wenquMingDistributedDoubleGuardWitness": (truth(($quDistributed == true))
                    ? get($wenqu, "distributedWitness")
                    : absent),
                "wenquMingTongTrineDoubleGuardWitness": (truth(($quTrine == true))
                    ? get($wenqu, "trineWitness")
                    : absent),
                "wenquMingSeatedTongTrineAssistantsDoubleGuardWitness": (truth(($quSeatedTong == true))
                    ? get($wenqu, "seatedTongTrineAssistantsWitness")
                    : absent),
              }
            : callFn(v114_ziwei_timed_limit_conditions_unverifiedCondition, <dynamic>[
                $timing,
                $qu,
                $source,
                $profile,
              ])),
      ];
    }
    dynamic $wenqu = ((truth($missingCompanion) && truth((get($qu, "activeInSourceHalf") == true)))
        ? <String, dynamic>{
            ...fields(
              callFn(v114_ziwei_timed_limit_conditions_namedCondition, <dynamic>[
                $timing,
                $qu,
                $source,
                $profile,
                <String, dynamic>{
                  "namedAuxiliaryLayerProof": get(v35_ziwei_source_support_quanshuSupportPolicy, "namedAuxiliaryLayer"),
                  "wenquPlainGuardCandidate": true,
                  "wenquPlainDoubleGuardCandidate": $wenquPlainDoubleGuardCandidate,
                  "wenquBrightMingDoubleGuardCandidate": $wenquBrightMingDoubleGuardCandidate,
                },
              ]),
            ),
            ...fields($jielanSplit),
          }
        : callFn(v114_ziwei_timed_limit_conditions_unverifiedCondition, <dynamic>[$timing, $qu, $source, $profile]));
    dynamic $tianliang = ((truth($missingCompanion) && truth((get($liang, "activeInSourceHalf") == true)))
        ? callFn(v114_ziwei_timed_limit_conditions_namedCondition, <dynamic>[
            $timing,
            $liang,
            $source,
            $profile,
            <String, dynamic>{"tianliangPlainGuardCandidate": true},
          ])
        : callFn(v114_ziwei_timed_limit_conditions_unverifiedCondition, <dynamic>[$timing, $liang, $source, $profile]));
    return <dynamic>[$tianliang, $wenqu];
  }
  dynamic $other = invoke(get($timing, "halves"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "scope") == get($context, "otherScope"));
    },
  ]);
  dynamic $companionSeatVerified =
      ((truth((maybeGet($other, "branch") == absent)) ||
          !truth(
            callFn(v114_ziwei_timed_limit_conditions_verifiedLimit, <dynamic>[$timing, get($context, "otherScope")]),
          ))
      ? absent
      : (get($other, "branch") == get($context, "otherBranch")));
  dynamic $pairedAtHalf = (dynamic self, List argv) {
    dynamic $candidate = arg(argv, 0);
    dynamic $ownActive = arg(argv, 1);
    dynamic $activeHalf = arg(argv, 2);
    if (truth(($candidate != true))) {
      return $candidate;
    }
    if (truth(($companionSeatVerified != true))) {
      return $companionSeatVerified;
    }
    if (truth((get($context, "otherBranch") != $branch))) {
      return false;
    }
    return (truth((maybeGet($other, "half") == absent))
        ? absent
        : both((get($other, "half") == $activeHalf), () => $ownActive));
    return absent;
  };
  dynamic $tianliangMingTempleTrineDoubleGuardCandidate = callFn($pairedAtHalf, <dynamic>[
    get($context, "tianliangMingTempleTrineGroupAtSeatCandidate"),
    get($liang, "activeInSourceHalf"),
    "second",
  ]);
  dynamic $wenquMingTongTrineDoubleGuardCandidate = callFn($pairedAtHalf, <dynamic>[
    get($context, "wenquMingTongTrineAtSeatCandidate"),
    get($qu, "activeInSourceHalf"),
    "first",
  ]);
  return <dynamic>[
    <String, dynamic>{
      ...fields(
        callFn(v114_ziwei_timed_limit_conditions_namedCondition, <dynamic>[
          $timing,
          $liang,
          $source,
          $profile,
          <String, dynamic>{
            "archivedFireBellPlacementProof": v31_ziwei_firebell_positions_archivedFireBellPlacementProof,
            "namedAuxiliaryLayerProof": get(v35_ziwei_source_support_quanshuSupportPolicy, "namedAuxiliaryLayer"),
            "tianliangSupportCandidate": get($context, "tianliangSupportCandidate"),
            "tianliangPlainGuardCandidate": get($context, "tianliangPlainGuardCandidate"),
            "tianliangPlainMingClearGuardCandidate": $tianliangPlainMingClearGuardCandidate,
            "tianliangPlainMingClearDoubleGuardCandidate": $tianliangPlainMingClearDoubleGuardCandidate,
            "tianliangTempleSupportCandidate": get($context, "tianliangTempleSupportCandidate"),
            "tianliangMingTempleDoubleGuardCandidate": callFn($pairedAtHalf, <dynamic>[
              get($context, "tianliangMingTempleGroupAtSeatCandidate"),
              get($liang, "activeInSourceHalf"),
              "second",
            ]),
            "tianliangMingTempleTrineDoubleGuardCandidate": $tianliangMingTempleTrineDoubleGuardCandidate,
            "tianliangMingTempleDistributedDoubleGuardCandidate": $liangDistributed,
            "tianliangCombinedShaCandidate": get($context, "tianliangCombinedShaCandidate"),
            "tianliangQuanshuFixedCombinedShaCandidate": get($context, "tianliangQuanshuFixedCombinedShaCandidate"),
            "quanshuFixedFireBellProfile": get($context, "quanshuFixedFireBellProfile"),
            "jielanFireBellProfile": get($context, "jielanFireBellProfile"),
            "tianliangJielanFireBellOpposedTrineCandidate": get(
              $context,
              "tianliangJielanFireBellOpposedTrineCandidate",
            ),
          },
        ]),
      ),
      "tianliangJielanFireBellWitness": (truth((get($liang, "activeInSourceHalf") == true))
          ? get($context, "tianliangJielanFireBellWitness")
          : absent),
      "tianliangMingTempleTrineDoubleGuardWitness": (truth(($tianliangMingTempleTrineDoubleGuardCandidate == true))
          ? get($context, "tianliangMingTempleTrineGroupWitness")
          : absent),
      "tianliangMingTempleDistributedDoubleGuardWitness": (truth(($liangDistributed == true))
          ? get($context, "tianliangMingTempleDistributedGroupWitness")
          : absent),
    },
    <String, dynamic>{
      ...fields(
        callFn(v114_ziwei_timed_limit_conditions_namedCondition, <dynamic>[
          $timing,
          $qu,
          $source,
          $profile,
          <String, dynamic>{
            "namedAuxiliaryLayerProof": get(v35_ziwei_source_support_quanshuSupportPolicy, "namedAuxiliaryLayer"),
            "wenquPlainGuardCandidate": get($qu, "activeInSourceHalf"),
            "wenquPlainDoubleGuardCandidate": $wenquPlainDoubleGuardCandidate,
            "wenquBrightMingDoubleGuardCandidate": $wenquBrightMingDoubleGuardCandidate,
            "wenquSupportCandidate": get($context, "wenquSupportCandidate"),
            "wenquMingDoubleGuardCandidate": callFn($pairedAtHalf, <dynamic>[
              get($context, "wenquMingGroupAtSeatCandidate"),
              get($qu, "activeInSourceHalf"),
              "first",
            ]),
            "wenquMingTongTrineDoubleGuardCandidate": $wenquMingTongTrineDoubleGuardCandidate,
            "wenquMingSeatedTongTrineAssistantsDoubleGuardCandidate": $quSeatedTong,
            "wenquMingDistributedDoubleGuardCandidate": $quDistributed,
            "wenquPairedLimitsCandidate": (truth((get($context, "wenquPairedLimitsCandidate") == true))
                ? $companionSeatVerified
                : get($context, "wenquPairedLimitsCandidate")),
            "wenquJielanChangQuGuardCandidate": (truth(($companionSeatVerified == true))
                ? get($context, "wenquJielanChangQuGuardCandidate")
                : absent),
            "wenquChapterFallenCandidate": get($context, "wenquChapterFallenCandidate"),
            "wenquChapterFallenWeakLifeCandidate": get($context, "wenquChapterFallenWeakLifeCandidate"),
            "jielanDignityProfile": get($context, "jielanDignityProfile"),
            "wenquJielanYinFallenCandidate": get($context, "wenquJielanYinFallenCandidate"),
          },
        ]),
      ),
      ...fields($jielanSplit),
      "wenquJielanYinFallenWitness": (truth((get($qu, "activeInSourceHalf") == true))
          ? get($context, "wenquJielanYinFallenWitness")
          : absent),
      "wenquMingTongTrineDoubleGuardWitness": (truth(($wenquMingTongTrineDoubleGuardCandidate == true))
          ? get($context, "wenquMingTongTrineWitness")
          : absent),
      "wenquMingSeatedTongTrineAssistantsDoubleGuardWitness": (truth(($quSeatedTong == true))
          ? get($context, "wenquMingSeatedTongTrineAssistantsWitness")
          : absent),
      "wenquMingDistributedDoubleGuardWitness": (truth(($quDistributed == true))
          ? get($context, "wenquMingDistributedWitness")
          : absent),
      "wenquJielanChangQuGuardWitness":
          ((truth((get($qu, "activeInSourceHalf") == true)) && truth(($companionSeatVerified == true)))
          ? get($context, "wenquJielanChangQuGuardWitness")
          : absent),
      "wenquChapterFallenWeakLifeWitness": (truth((get($qu, "activeInSourceHalf") == true))
          ? get($context, "wenquChapterFallenWeakLifeWitness")
          : absent),
    },
  ];
  return absent;
}
