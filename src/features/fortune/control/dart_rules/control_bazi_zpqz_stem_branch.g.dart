// GENERATED from src/features/fortune/control/bazi-zpqz-stem-branch.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v98_bazi_zpqz_stem_branch_positions = <dynamic>["year", "month", "day", "hour"];
dynamic v98_bazi_zpqz_stem_branch_elements = "木火土金水";
dynamic v98_bazi_zpqz_stem_branch_metalRootBranches = <String, dynamic>{"辛": "酉", "庚": "申"};
dynamic v98_bazi_zpqz_stem_branch_sourceRootlessPillars = construct(setFn, <dynamic>[
  <dynamic>["庚寅", "庚午", "丙子", "丙申"],
]);
dynamic v98_bazi_zpqz_stem_branch_sourceGeneratingPillars = construct(setFn, <dynamic>[
  <dynamic>["庚辰", "辛丑", "丙寅", "丁卯"],
]);
dynamic v98_bazi_zpqz_stem_branch_zpqzStemBranchPolicy = <String, dynamic>{
  "profile": "zpqz-stem-branch-components-and-exact-return-clashes-v1",
  "scope": "one-natal-and-luck-stage; annual-fragment-preserved-by-parent-fact",
  "contacts": "actual-visible-and-hidden-components-not-effective-remedy-or-branch-transformation",
  "returnClash": "Shen-Yin-or-You-Mao-must-be-the-same-pair; Wei-is-a-separate-source-branch",
  "fire": "Wu-hidden-Ding-Ji-and-real-Yin-Wu-Xu-members-not-a-guessed-complete-fire-frame",
};
dynamic v98_bazi_zpqz_stem_branch_baziZpqzStemBranch(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $timeKnown = arg(argv, 1);
  dynamic $luckPillar = arg(argv, 2);
  dynamic $native = invoke(v98_bazi_zpqz_stem_branch_positions, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $position = arg(argv, 0);
      dynamic $index = arg(argv, 1);
      return ((truth(($position == "hour")) && !truth($timeKnown))
          ? <dynamic>[]
          : <dynamic>[
              <String, dynamic>{
                "position": $position,
                "index": $index,
                ...fields(
                  callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
                    get($natal, keyOf($position)),
                    get(get($natal, "day"), keyOf(0)),
                  ]),
                ),
              },
            ]);
    },
  ]);
  dynamic $luck = callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
    $luckPillar,
    get(get($natal, "day"), keyOf(0)),
  ]);
  dynamic $seen = (dynamic self, List argv) {
    dynamic $yes = arg(argv, 0);
    return (truth($yes) ? true : (truth($timeKnown) ? false : absent));
  };
  dynamic $exposed = invoke(
    invoke($native, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "position") != "day");
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          "position": get($row, "position"),
          "index": get($row, "index"),
          "pillar": get($row, "pillar"),
          "stem": get($row, "stem"),
          "branch": get($row, "branch"),
          "god": get($row, "tenGod"),
          "element": get($row, "stemElement"),
          "kind": "透干",
        };
      },
    ],
  );
  dynamic $hidden = invoke($native, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(get($row, "hiddenStems"), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $h = arg(argv, 0);
          return <String, dynamic>{
            "position": get($row, "position"),
            "index": get($row, "index"),
            "pillar": get($row, "pillar"),
            "branch": get($row, "branch"),
            "stem": get($h, "stem"),
            "god": get($h, "tenGod"),
            "element": get($h, "element"),
            "kind": "支藏",
          };
        },
      ]);
    },
  ]);
  dynamic $day = invoke($native, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "position") == "day");
    },
  ]);
  dynamic $dayRow = <String, dynamic>{
    "position": "day",
    "index": 2,
    "pillar": get($day, "pillar"),
    "stem": get($day, "stem"),
    "branch": get($day, "branch"),
    "god": "日元",
    "element": get($day, "stemElement"),
    "kind": "日干",
  };
  dynamic $movingRows = <dynamic>[
    <String, dynamic>{
      "position": "decadal",
      "pillar": $luckPillar,
      "stem": get($luck, "stem"),
      "branch": get($luck, "branch"),
      "god": get($luck, "tenGod"),
      "element": get($luck, "stemElement"),
      "kind": "运干",
    },
    ...valuesOf(
      invoke(get($luck, "hiddenStems"), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $h = arg(argv, 0);
          return <String, dynamic>{
            "position": "decadal",
            "pillar": $luckPillar,
            "stem": get($h, "stem"),
            "branch": get($luck, "branch"),
            "god": get($h, "tenGod"),
            "element": get($h, "element"),
            "kind": "运支藏干",
          };
        },
      ]),
    ),
  ];
  final temp1 = valuesOf($movingRows).toList();
  dynamic $movingStem = arg(temp1, 0);
  dynamic $luckHidden = temp1.skip(1).toList();
  dynamic $relation = (dynamic self, List argv) {
    dynamic $a = arg(argv, 0);
    dynamic $b = arg(argv, 1);
    dynamic $step = remainder(
      plus(
        (invoke(v98_bazi_zpqz_stem_branch_elements, "indexOf", <dynamic>[$b]) -
            invoke(v98_bazi_zpqz_stem_branch_elements, "indexOf", <dynamic>[$a])),
        5,
      ),
      5,
    );
    return (truth(($step == 0)) ? "同五行" : (truth(($step == 1)) ? "生" : (truth(($step == 2)) ? "克" : absent)));
    return absent;
  };
  dynamic $movingComponentContacts = invoke($movingRows, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $from = arg(argv, 0);
      return invoke(
        <dynamic>[...valuesOf($exposed), ...valuesOf($hidden), $dayRow],
        "flatMap",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $to = arg(argv, 0);
            dynamic $kind = callFn($relation, <dynamic>[get($from, "element"), get($to, "element")]);
            return (truth($kind)
                ? <dynamic>[
                    <String, dynamic>{"from": $from, "to": $to, "relation": $kind},
                  ]
                : <dynamic>[]);
            return absent;
          },
        ],
      );
    },
  ]);
  dynamic $natalComponentContacts = invoke(
    <dynamic>[...valuesOf($exposed), ...valuesOf($hidden)],
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $from = arg(argv, 0);
        return invoke($movingRows, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $to = arg(argv, 0);
            dynamic $kind = callFn($relation, <dynamic>[get($from, "element"), get($to, "element")]);
            return (truth($kind)
                ? <dynamic>[
                    <String, dynamic>{"from": $from, "to": $to, "relation": $kind},
                  ]
                : <dynamic>[]);
            return absent;
          },
        ]);
      },
    ],
  );
  dynamic $wuOpportunity = both(
    both((get($day, "stem") == "丁"), () => (get(get($natal, "month"), keyOf(1)) == "辰")),
    () => (get($luck, "stem") == "戊"),
  );
  dynamic $monthSeal = (truth($wuOpportunity)
      ? invoke($hidden, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both((get($row, "position") == "month"), () => (get($row, "stem") == "乙")),
              () => (get($row, "god") == "偏印"),
            );
          },
        ])
      : absent);
  dynamic $monthHurt = (truth($wuOpportunity)
      ? invoke($hidden, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both((get($row, "position") == "month"), () => (get($row, "stem") == "戊")),
              () => (get($row, "god") == "伤官"),
            );
          },
        ])
      : absent);
  dynamic $sealToHurt = (truth($wuOpportunity)
      ? invoke($natalComponentContacts, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return both(
              both(
                both(
                  both((get($link, "to") == $movingStem), () => (get($link, "relation") == "克")),
                  () => (get(get($link, "from"), "kind") == "透干"),
                ),
                () => (get(get($link, "from"), "stem") == "甲"),
              ),
              () => (get(get($link, "from"), "god") == "正印"),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $hurtToOfficer = (truth($wuOpportunity)
      ? invoke($movingComponentContacts, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return both(
              both(
                both(
                  both((get($link, "from") == $movingStem), () => (get($link, "relation") == "克")),
                  () => (get(get($link, "to"), "kind") == "透干"),
                ),
                () => (get(get($link, "to"), "stem") == "壬"),
              ),
              () => (get(get($link, "to"), "god") == "正官"),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $chenOfficerGuard =
      ((((truth($monthSeal) && truth($monthHurt)) && truth(get($sealToHurt, "length"))) &&
          truth(get($hurtToOfficer, "length")))
      ? <String, dynamic>{
          "monthSeal": $monthSeal,
          "monthHurt": $monthHurt,
          "movingHurt": $movingStem,
          "sealToHurt": $sealToHurt,
          "hurtToOfficer": $hurtToOfficer,
        }
      : absent);
  dynamic $luckPillarElementLinks = invoke($luckHidden, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $hidden = arg(argv, 0);
      dynamic $toStem = callFn($relation, <dynamic>[get($hidden, "element"), get($movingStem, "element")]);
      dynamic $fromStem = callFn($relation, <dynamic>[get($movingStem, "element"), get($hidden, "element")]);
      return <dynamic>[
        ...valuesOf(
          (truth($toStem)
              ? <dynamic>[
                  <String, dynamic>{"from": $hidden, "to": $movingStem, "relation": $toStem},
                ]
              : <dynamic>[]),
        ),
        ...valuesOf(
          (truth($fromStem)
              ? <dynamic>[
                  <String, dynamic>{"from": $movingStem, "to": $hidden, "relation": $fromStem},
                ]
              : <dynamic>[]),
        ),
      ];
      return absent;
    },
  ]);
  dynamic $interactions = callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
    <dynamic>[
      ...valuesOf(
        invoke($native, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return <String, dynamic>{"id": get($row, "position"), "pillar": get($row, "pillar")};
          },
        ]),
      ),
      <String, dynamic>{"id": "decadal", "pillar": $luckPillar},
    ],
  ]);
  dynamic $branchRelations = invoke(get($interactions, "pairs"), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      return <String, dynamic>{
        "kind": get($pair, "kind"),
        "members": invoke(get($pair, "members"), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $position = arg(argv, 0);
            return (truth(($position == "decadal"))
                ? <String, dynamic>{"position": $position, "pillar": $luckPillar, "branch": get($luck, "branch")}
                : <String, dynamic>{
                    "position": $position,
                    "pillar": get(
                      invoke($native, "find", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return (get($row, "position") == $position);
                        },
                      ]),
                      "pillar",
                    ),
                    "branch": get(
                      invoke($native, "find", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return (get($row, "position") == $position);
                        },
                      ]),
                      "branch",
                    ),
                  });
          },
        ]),
      };
    },
  ]);
  dynamic $clashesAt = (dynamic self, List argv) {
    dynamic $positions = argv.skip(0).toList();
    return invoke($branchRelations, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return both(
          (get($pair, "kind") == "六冲"),
          () => invoke(get($pair, "members"), "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $member = arg(argv, 0);
              return invoke($positions, "includes", <dynamic>[get($member, "position")]);
            },
          ]),
        );
      },
    ]);
  };
  dynamic $year = get($native, keyOf(0));
  dynamic $month = get($native, keyOf(1));
  dynamic $dayLuBranch = get(
    callFn(v99_bazi_zpqz_month_zpqzMonthPositions, <dynamic>[get($day, "stem"), get($month, "branch")]),
    "luBranch",
  );
  dynamic $wuMaoOfficer =
      ((((truth($timeKnown) && truth((get($day, "stem") == "戊"))) && truth((get($month, "branch") == "卯"))) &&
          truth(invoke(<dynamic>["子", "丑"], "includes", <dynamic>[get($year, "branch")])))
      ? invoke($hidden, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both((get($row, "position") == "month"), () => (get($row, "stem") == "乙")),
              () => (get($row, "god") == "正官"),
            );
          },
        ])
      : absent);
  dynamic $shenRen = (truth((get($luck, "branch") == "申"))
      ? invoke($luckHidden, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "stem") == "壬");
          },
        ])
      : absent);
  dynamic $ziGui = (truth((get($year, "branch") == "子"))
      ? invoke($hidden, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "position") == "year"), () => (get($row, "stem") == "癸"));
          },
        ])
      : absent);
  dynamic $youXin = (truth((get($luck, "branch") == "酉"))
      ? invoke($luckHidden, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "stem") == "辛"), () => (get($row, "god") == "伤官"));
          },
        ])
      : absent);
  dynamic $chouXin = (truth((get($year, "branch") == "丑"))
      ? invoke($hidden, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "position") == "year"), () => (get($row, "stem") == "辛"));
          },
        ])
      : absent);
  dynamic $wuMaoBranchRoute = "none";
  if (truth($wuMaoOfficer)) {
    if (((truth($ziGui) && truth($shenRen)) &&
        truth(
          invoke(
            <dynamic>[$ziGui, $shenRen],
            "every",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                  get($row, "stem"),
                  get($wuMaoOfficer, "stem"),
                ]);
              },
            ],
          ),
        ))) {
      ($wuMaoBranchRoute = "zi-shen-water");
    } else {
      if (((truth($ziGui) && truth($youXin)) &&
          truth(
            callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($youXin, "stem"), get($wuMaoOfficer, "stem")]),
          ))) {
        ($wuMaoBranchRoute = "zi-you-officer");
      } else {
        if ((truth($chouXin) && truth((get($luck, "branch") == "申")))) {
          ($wuMaoBranchRoute = "chou-shen-birth");
        } else {
          if ((truth($chouXin) && truth($youXin))) {
            ($wuMaoBranchRoute = "chou-you-metal");
          }
        }
      }
    }
  }
  dynamic $ziYearRoute = either(($wuMaoBranchRoute == "zi-shen-water"), () => ($wuMaoBranchRoute == "zi-you-officer"));
  dynamic $routeNatalPosition = (truth(($wuMaoBranchRoute == "zi-shen-water")) ? "year" : "month");
  dynamic $hasPosition = (dynamic self, List argv) {
    dynamic $pair = arg(argv, 0);
    dynamic $position = arg(argv, 1);
    return invoke(get($pair, "members"), "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "position") == $position);
      },
    ]);
  };
  dynamic $natalYearMonthPunishment = (truth($ziYearRoute)
      ? invoke($branchRelations, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return both(
              both((get($pair, "kind") == "相刑"), () => callFn($hasPosition, <dynamic>[$pair, "year"])),
              () => callFn($hasPosition, <dynamic>[$pair, "month"]),
            );
          },
        ])
      : absent);
  dynamic $natalMonthDayCombine = (truth($ziYearRoute)
      ? invoke($branchRelations, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return both(
              both((get($pair, "kind") == "六合"), () => callFn($hasPosition, <dynamic>[$pair, "month"])),
              () => callFn($hasPosition, <dynamic>[$pair, "day"]),
            );
          },
        ])
      : absent);
  dynamic $hour = invoke($native, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "position") == "hour");
    },
  ]);
  dynamic $natalHourFireBranch =
      (((truth($natalMonthDayCombine) && truth($hour)) &&
          truth(invoke("寅午", "includes", <dynamic>[get($hour, "branch")])))
      ? <String, dynamic>{"pillar": get($hour, "pillar"), "branch": get($hour, "branch")}
      : absent);
  dynamic $branchReview = (truth($ziYearRoute)
      ? <String, dynamic>{
          "natalYearMonthPunishment": $natalYearMonthPunishment,
          "natalMonthDayCombine": $natalMonthDayCombine,
          "natalHourFireBranch": $natalHourFireBranch,
          "otherEndpointClashes": invoke($branchRelations, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return both(
                (get($pair, "kind") == "六冲"),
                () =>
                    (callFn($hasPosition, <dynamic>[$pair, $routeNatalPosition]) !=
                    callFn($hasPosition, <dynamic>[$pair, "decadal"])),
              );
            },
          ]),
          "endpointCombinations": invoke($branchRelations, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return both(
                (get($pair, "kind") == "六合"),
                () => either(
                  callFn($hasPosition, <dynamic>[$pair, $routeNatalPosition]),
                  () => callFn($hasPosition, <dynamic>[$pair, "decadal"]),
                ),
              );
            },
          ]),
        }
      : absent);
  dynamic $wuMaoLuckContext = ((truth($wuMaoOfficer) && truth(($wuMaoBranchRoute != "none")))
      ? <String, dynamic>{
          "route": $wuMaoBranchRoute,
          "yearPillar": get($year, "pillar"),
          "monthOfficer": $wuMaoOfficer,
          "exposedOfficers": invoke($exposed, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both((get($row, "stem") == "乙"), () => (get($row, "god") == "正官"));
            },
          ]),
          "birthPhase": (truth(($wuMaoBranchRoute == "chou-shen-birth"))
              ? <String, dynamic>{
                  "text": "长生",
                  "engine": get(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$luckPillar, "戊"]), "phase"),
                }
              : absent),
          "supports": (truth(($wuMaoBranchRoute == "zi-shen-water")) ? <dynamic>[$ziGui, $shenRen] : <dynamic>[]),
          "hurts": (truth(($wuMaoBranchRoute == "zi-you-officer"))
              ? <dynamic>[$youXin]
              : (truth(($wuMaoBranchRoute == "chou-you-metal")) ? <dynamic>[$chouXin, $youXin] : <dynamic>[])),
          "branchReview": $branchReview,
        }
      : absent);
  dynamic $youWealth =
      (((truth($timeKnown) && truth((get($day, "stem") == "丁"))) && truth((get($month, "branch") == "酉")))
      ? invoke($hidden, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both((get($row, "position") == "month"), () => (get($row, "stem") == "辛")),
              () => (get($row, "god") == "偏财"),
            );
          },
        ])
      : absent);
  dynamic $wuDing = invoke($luckHidden, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "stem") == "丁");
    },
  ]);
  dynamic $wuJi = invoke($luckHidden, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "stem") == "己");
    },
  ]);
  dynamic $dingYouWuContacts =
      (((((((truth($youWealth) && truth((get($luck, "branch") == "午"))) &&
                          truth(($dayLuBranch == get($luck, "branch")))) &&
                      truth((maybeGet($wuDing, "god") == "比肩"))) &&
                  truth((maybeGet($wuJi, "god") == "食神"))) &&
              truth(
                callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($wuDing, "stem"), get($youWealth, "stem")]),
              )) &&
          truth(callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($wuJi, "stem"), get($youWealth, "stem")])))
      ? <String, dynamic>{"youWealth": $youWealth, "wuDing": $wuDing, "wuJi": $wuJi}
      : absent);
  dynamic $siGeng = ((truth($youWealth) && truth((get($luck, "branch") == "巳")))
      ? invoke($luckHidden, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "stem") == "庚"), () => (get($row, "god") == "正财"));
          },
        ])
      : absent);
  dynamic $dingYouSiWealth = ((truth($youWealth) && truth($siGeng))
      ? <String, dynamic>{
          "youWealth": $youWealth,
          "siGeng": $siGeng,
          "natalGroupWealth": invoke($hidden, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                invoke(<dynamic>["巳", "酉", "丑"], "includes", <dynamic>[get($row, "branch")]),
                () => invoke(<dynamic>["正财", "偏财"], "includes", <dynamic>[get($row, "god")]),
              );
            },
          ]),
          "competingClashes": callFn($clashesAt, <dynamic>[get($youWealth, "position"), get($siGeng, "position")]),
        }
      : absent);
  dynamic $chenYouCombination =
      (((truth($youWealth) && truth((get($year, "branch") == "辰"))) && truth((get($luck, "branch") == "子")))
      ? invoke($branchRelations, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return both(
              both((get($pair, "kind") == "六合"), () => callFn($hasPosition, <dynamic>[$pair, "year"])),
              () => callFn($hasPosition, <dynamic>[$pair, "month"]),
            );
          },
        ])
      : absent);
  dynamic $chenWu = (truth($chenYouCombination)
      ? invoke($hidden, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "position") == "year"), () => (get($row, "stem") == "戊"));
          },
        ])
      : absent);
  dynamic $luckZiGui = (truth($chenYouCombination)
      ? invoke($luckHidden, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "stem") == "癸"), () => (get($row, "god") == "七杀"));
          },
        ])
      : absent);
  dynamic $dingYouZiChain =
      ((((((truth($chenYouCombination) && truth($chenWu)) && truth($youWealth)) && truth($luckZiGui)) &&
              truth(
                callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($chenWu, "stem"), get($youWealth, "stem")]),
              )) &&
          truth(
            callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($youWealth, "stem"), get($luckZiGui, "stem")]),
          ))
      ? <String, dynamic>{
          "chenWu": $chenWu,
          "youWealth": $youWealth,
          "luckZiGui": $luckZiGui,
          "chenYouCombination": $chenYouCombination,
          "competingClashes": callFn($clashesAt, <dynamic>[
            get($chenWu, "position"),
            get($youWealth, "position"),
            get($luckZiGui, "position"),
          ]),
        }
      : absent);
  dynamic $sourcePillarExample =
      (truth(invoke(v98_bazi_zpqz_stem_branch_sourceRootlessPillars, "has", <dynamic>[$luckPillar]))
      ? <String, dynamic>{"kind": "rootless"}
      : (truth(invoke(v98_bazi_zpqz_stem_branch_sourceGeneratingPillars, "has", <dynamic>[$luckPillar]))
            ? <String, dynamic>{
                "kind": "generating",
                "generatingStems": invoke(
                  invoke($luckPillarElementLinks, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $link = arg(argv, 0);
                      return both((get(get($link, "from"), "kind") == "运支藏干"), () => (get($link, "relation") == "生"));
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $link = arg(argv, 0);
                      return get(get($link, "from"), "stem");
                    },
                  ],
                ),
              }
            : absent));
  dynamic $dingHaiGui = both(
    both((get($day, "stem") == "丁"), () => (get(get($natal, "month"), keyOf(1)) == "亥")),
    () => (get($luck, "stem") == "癸"),
  );
  dynamic $renOfficers = (truth($dingHaiGui)
      ? invoke($exposed, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "stem") == "壬");
          },
        ])
      : <dynamic>[]);
  dynamic $wuTargets = (truth(get($renOfficers, "length"))
      ? invoke($exposed, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              (get($row, "stem") == "戊"),
              () => invoke(get($interactions, "pairs"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $pair = arg(argv, 0);
                  return both(
                    both(
                      (get($pair, "kind") == "天干五合"),
                      () => invoke(get($pair, "members"), "includes", <dynamic>["decadal"]),
                    ),
                    () => invoke(get($pair, "members"), "includes", <dynamic>[get($row, "position")]),
                  );
                },
              ]),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $officerHurtCombination = (truth(get($wuTargets, "length"))
      ? <String, dynamic>{"officers": $renOfficers, "hurtTargets": $wuTargets}
      : absent);
  dynamic $exposedXin =
      (((truth((get($day, "stem") == "甲")) && truth((get(get($natal, "month"), keyOf(1)) == "酉"))) &&
          truth(invoke(<dynamic>["申", "酉"], "includes", <dynamic>[get($luck, "branch")])))
      ? invoke($exposed, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "stem") == "辛");
          },
        ])
      : <dynamic>[]);
  dynamic $xinRootsInLuck = (truth(get($exposedXin, "length"))
      ? <String, dynamic>{
          "officers": $exposedXin,
          "metalStems": invoke(
            invoke(get($luck, "hiddenStems"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "element") == "金");
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "stem");
              },
            ],
          ),
        }
      : absent);
  dynamic $returnBranch = callFn(v90_bazi_zpqz_zpqzSealReturnBranch, <dynamic>[get($luck, "branch")]);
  dynamic $returnClashes = invoke(
    invoke($native, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "branch") == $returnBranch);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          "natal": <String, dynamic>{
            "position": get($row, "position"),
            "pillar": get($row, "pillar"),
            "branch": get($row, "branch"),
            "hiddenStems": get($row, "hiddenStems"),
          },
          "moving": <String, dynamic>{"position": "decadal", "pillar": $luckPillar, "branch": get($luck, "branch")},
        };
      },
    ],
  );
  dynamic $wuPillars = invoke($native, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "branch") == "午");
    },
  ]);
  dynamic $columnsBetween = (dynamic self, List argv) {
    dynamic $one = arg(argv, 0);
    dynamic $other = arg(argv, 1);
    return invoke(
      invoke($native, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both(
            relation(invoke(mathClass, "min", <dynamic>[$one, $other]), "<", get($row, "index")),
            () => relation(get($row, "index"), "<", invoke(mathClass, "max", <dynamic>[$one, $other])),
          );
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return <String, dynamic>{"position": get($row, "position"), "pillar": get($row, "pillar")};
        },
      ],
    );
  };
  dynamic $fireTargetLayouts = invoke(
    invoke($exposed, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return invoke(<dynamic>["庚", "辛"], "includes", <dynamic>[get($row, "stem")]);
      },
    ]),
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $target = arg(argv, 0);
        dynamic $namedRoots = invoke($hidden, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              (get($row, "branch") == get(v98_bazi_zpqz_stem_branch_metalRootBranches, keyOf(get($target, "stem")))),
              () => (get($row, "stem") == get($target, "stem")),
            );
          },
        ]);
        return invoke($wuPillars, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $wu = arg(argv, 0);
            return <String, dynamic>{
              "target": $target,
              "namedRoots": $namedRoots,
              "wu": <String, dynamic>{
                "position": get($wu, "position"),
                "pillar": get($wu, "pillar"),
                "branch": get($wu, "branch"),
                "hiddenStems": get($wu, "hiddenStems"),
              },
              "columnDistance": invoke(mathClass, "abs", <dynamic>[(get($target, "index") - get($wu, "index"))]),
              "sameColumn": (get($target, "index") == get($wu, "index")),
              "between": callFn($columnsBetween, <dynamic>[get($target, "index"), get($wu, "index")]),
            };
          },
        ]);
        return absent;
      },
    ],
  );
  dynamic $movingMeetingFire =
      (((truth($timeKnown) && truth((get($day, "stem") == "甲"))) &&
          truth(invoke(<dynamic>["寅", "戌"], "includes", <dynamic>[get($luck, "branch")])))
      ? invoke($luckHidden, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "element") == "火");
          },
        ])
      : absent);
  dynamic $fireMeetingPaths = (truth($movingMeetingFire)
      ? invoke(
          invoke($fireTargetLayouts, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $layout = arg(argv, 0);
              return both(
                (!truth(get($layout, "sameColumn"))),
                () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                  get($movingMeetingFire, "stem"),
                  get(get($layout, "target"), "stem"),
                ]),
              );
            },
          ]),
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $layout = arg(argv, 0);
              dynamic $wuFire = invoke($hidden, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both(
                    (get($row, "position") == get(get($layout, "wu"), "position")),
                    () => (get($row, "stem") == "丁"),
                  );
                },
              ]);
              if ((!truth($wuFire) ||
                  !truth(
                    callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                      get($wuFire, "stem"),
                      get(get($layout, "target"), "stem"),
                    ]),
                  ))) {
                return <dynamic>[];
              }
              return invoke(get($layout, "namedRoots"), "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $root = arg(argv, 0);
                  return <String, dynamic>{
                    "target": get($layout, "target"),
                    "root": $root,
                    "wuFire": $wuFire,
                    "movingFire": $movingMeetingFire,
                    "stemColumnDistance": get($layout, "columnDistance"),
                    "betweenStemAndWu": get($layout, "between"),
                    "rootColumnDistance": invoke(mathClass, "abs", <dynamic>[
                      (get($root, "index") - get($wuFire, "index")),
                    ]),
                    "betweenRootAndWu": callFn($columnsBetween, <dynamic>[get($root, "index"), get($wuFire, "index")]),
                    "rootClashes": callFn($clashesAt, <dynamic>[get($root, "position")]),
                    "wuClashes": callFn($clashesAt, <dynamic>[get($wuFire, "position")]),
                    "movingClashes": callFn($clashesAt, <dynamic>["decadal"]),
                  };
                },
              ]);
              return absent;
            },
          ],
        )
      : <dynamic>[]);
  dynamic $fireMeetingTargetStems = <dynamic>[
    ...valuesOf(
      construct(setFn, <dynamic>[
        invoke($fireMeetingPaths, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get(get($row, "target"), "stem");
          },
        ]),
      ]),
    ),
  ];
  dynamic $concealedXinNeighbors =
      (((truth($timeKnown) && truth((get($day, "stem") == "甲"))) &&
          !truth(
            invoke($exposed, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "stem") == "辛");
              },
            ]),
          ))
      ? invoke(
          invoke($hidden, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both((get($row, "branch") == "酉"), () => (get($row, "stem") == "辛"));
            },
          ]),
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $you = arg(argv, 0);
              return invoke(
                invoke($hidden, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $wu = arg(argv, 0);
                    return both(
                      both(
                        both((get($wu, "branch") == "午"), () => (get($wu, "stem") == "丁")),
                        () => (invoke(mathClass, "abs", <dynamic>[(get($you, "index") - get($wu, "index"))]) == 1),
                      ),
                      () =>
                          callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($wu, "stem"), get($you, "stem")]),
                    );
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $wu = arg(argv, 0);
                    return <String, dynamic>{"you": $you, "wu": $wu};
                  },
                ],
              );
            },
          ],
        )
      : <dynamic>[]);
  dynamic $stemLuCoordinates = invoke($exposed, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return <String, dynamic>{
        ...fields($row),
        "luBranch": get(
          callFn(v99_bazi_zpqz_month_zpqzMonthPositions, <dynamic>[
            get($row, "stem"),
            get(get($natal, "month"), keyOf(1)),
          ]),
          "luBranch",
        ),
        "luckAtLu":
            (get($luck, "branch") ==
            get(
              callFn(v99_bazi_zpqz_month_zpqzMonthPositions, <dynamic>[
                get($row, "stem"),
                get(get($natal, "month"), keyOf(1)),
              ]),
              "luBranch",
            )),
      };
    },
  ]);
  dynamic $jia = (get($day, "stem") == "甲");
  final temp2 = valuesOf($luckHidden).toList();
  dynamic $mainQi = arg(temp2, 0);
  dynamic $jiWealth = (truth($jia)
      ? invoke($exposed, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "stem") == "己");
          },
        ])
      : <dynamic>[]);
  dynamic $youOfficers = (truth($jia)
      ? invoke($hidden, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "branch") == "酉"), () => (get($row, "stem") == "辛"));
          },
        ])
      : <dynamic>[]);
  dynamic $exposedXinOfficers = (truth($jia)
      ? invoke($exposed, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "stem") == "辛");
          },
        ])
      : <dynamic>[]);
  dynamic $jiaOfficerTargets = <dynamic>[...valuesOf($youOfficers), ...valuesOf($exposedXinOfficers)];
  dynamic $jiAtLu = invoke($stemLuCoordinates, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(both($jia, () => (get($row, "stem") == "己")), () => get($row, "luckAtLu"));
    },
  ]);
  dynamic $combinesMovingStem = (dynamic self, List argv) {
    dynamic $row = arg(argv, 0);
    return both(
      (get($row, "kind") == "透干"),
      () => invoke(get($interactions, "pairs"), "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $pair = arg(argv, 0);
          return both(
            both((get($pair, "kind") == "天干五合"), () => invoke(get($pair, "members"), "includes", <dynamic>["decadal"])),
            () => invoke(get($pair, "members"), "includes", <dynamic>[get($row, "position")]),
          );
        },
      ]),
    );
  };
  dynamic $jiaWuWealthLu =
      (((((truth((get($luck, "branch") == "午")) && truth(get($youOfficers, "length"))) &&
                  truth(get($jiAtLu, "length"))) &&
              truth($wuDing)) &&
          truth($wuJi))
      ? <String, dynamic>{
          "officers": $youOfficers,
          "exposedOfficers": $exposedXinOfficers,
          "wealthAtLu": $jiAtLu,
          "hurtHidden": $wuDing,
          "wealthHidden": $wuJi,
          "wealthFeedsOfficer": invoke($jiAtLu, "flatMap", <dynamic>[
            (dynamic self, List argv) {
              dynamic $wealth = arg(argv, 0);
              return invoke(
                invoke($youOfficers, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $officer = arg(argv, 0);
                    return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                      get($wealth, "stem"),
                      get($officer, "stem"),
                    ]);
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $officer = arg(argv, 0);
                    return <String, dynamic>{"wealth": $wealth, "officer": $officer};
                  },
                ],
              );
            },
          ]),
          "hiddenHurtControls": invoke($movingComponentContacts, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return both(
                both((get($link, "from") == $wuDing), () => (get($link, "relation") == "克")),
                () => invoke($jiaOfficerTargets, "includes", <dynamic>[get($link, "to")]),
              );
            },
          ]),
        }
      : absent);
  dynamic $jiaDingOfficerHurt =
      ((((truth($timeKnown) && truth((get($luck, "stem") == "丁"))) && truth(get($youOfficers, "length"))) &&
          truth(get($jiWealth, "length")))
      ? <String, dynamic>{
          "wealth": $jiWealth,
          "controls": invoke($movingComponentContacts, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return both(
                both((get($link, "from") == $movingStem), () => (get($link, "relation") == "克")),
                () => invoke($jiaOfficerTargets, "includes", <dynamic>[get($link, "to")]),
              );
            },
          ]),
        }
      : absent);
  dynamic $jiaWealthAttacks =
      ((truth(get($jiWealth, "length")) &&
          truth(invoke(<dynamic>["甲", "乙"], "includes", <dynamic>[get($luck, "stem")])))
      ? invoke(
          invoke($movingComponentContacts, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return both(
                both((get($link, "from") == $movingStem), () => (get($link, "relation") == "克")),
                () => invoke($jiWealth, "includes", <dynamic>[get($link, "to")]),
              );
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return <String, dynamic>{
                ...fields($link),
                "combines": callFn($combinesMovingStem, <dynamic>[get($link, "to")]),
              };
            },
          ],
        )
      : <dynamic>[]);
  dynamic $jiaWealthStem = (truth(get($jiaWealthAttacks, "length"))
      ? <String, dynamic>{
          "attacks": $jiaWealthAttacks,
          "officerControls": invoke($natalComponentContacts, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return both(
                both(
                  invoke($exposedXinOfficers, "includes", <dynamic>[get($link, "from")]),
                  () => (get($link, "to") == $movingStem),
                ),
                () => (get($link, "relation") == "克"),
              );
            },
          ]),
          "outputBridges": invoke(
            invoke($movingComponentContacts, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $link = arg(argv, 0);
                return both(
                  both(
                    both((get($link, "from") == $movingStem), () => (get($link, "relation") == "生")),
                    () => (get(get($link, "to"), "kind") == "透干"),
                  ),
                  () => invoke(<dynamic>["食神", "伤官"], "includes", <dynamic>[get(get($link, "to"), "god")]),
                );
              },
            ]),
            "flatMap",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $link = arg(argv, 0);
                return invoke(
                  invoke($jiaWealthAttacks, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $attack = arg(argv, 0);
                      return (callFn($relation, <dynamic>[
                            get(get($link, "to"), "element"),
                            get(get($attack, "to"), "element"),
                          ]) ==
                          "生");
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $attack = arg(argv, 0);
                      return <String, dynamic>{
                        "from": $movingStem,
                        "through": get($link, "to"),
                        "wealth": get($attack, "to"),
                      };
                    },
                  ],
                );
              },
            ],
          ),
        }
      : absent);
  dynamic $jiaWealthBranch =
      (((truth(get($jiWealth, "length")) &&
              truth(invoke(<dynamic>["寅", "卯"], "includes", <dynamic>[get($luck, "branch")]))) &&
          truth(
            invoke($movingComponentContacts, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $link = arg(argv, 0);
                return both(
                  both((get($link, "from") == $mainQi), () => (get($link, "to") == $dayRow)),
                  () => (get($link, "relation") == "同五行"),
                );
              },
            ]),
          ))
      ? <String, dynamic>{
          "mainQi": $mainQi,
          "wealth": $jiWealth,
          "concealedYouOfficers": (truth(get($exposedXinOfficers, "length")) ? <dynamic>[] : $youOfficers),
        }
      : absent);
  dynamic $guiSeals = (truth($jia)
      ? invoke(
          <dynamic>[...valuesOf($exposed), ...valuesOf($hidden)],
          "filter",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "stem") == "癸");
            },
          ],
        )
      : <dynamic>[]);
  dynamic $jiaSealStem =
      ((truth(get($guiSeals, "length")) &&
          truth(invoke(<dynamic>["戊", "己"], "includes", <dynamic>[get($luck, "stem")])))
      ? invoke(
          invoke($movingComponentContacts, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return both(
                both((get($link, "from") == $movingStem), () => (get($link, "relation") == "克")),
                () => invoke($guiSeals, "includes", <dynamic>[get($link, "to")]),
              );
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return <String, dynamic>{
                ...fields($link),
                "combines": callFn($combinesMovingStem, <dynamic>[get($link, "to")]),
              };
            },
          ],
        )
      : <dynamic>[]);
  dynamic $jiaSealStorehouse =
      ((truth(get($guiSeals, "length")) &&
          truth(invoke(<dynamic>["辰", "戌", "丑", "未"], "includes", <dynamic>[get($luck, "branch")])))
      ? <String, dynamic>{
          "seals": $guiSeals,
          "hidden": $luckHidden,
          "contacts": invoke($movingComponentContacts, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              return both(
                (get(get($link, "from"), "kind") == "运支藏干"),
                () => invoke($guiSeals, "includes", <dynamic>[get($link, "to")]),
              );
            },
          ]),
        }
      : absent);
  dynamic $jiaLuckRoutes = invoke(
    <dynamic>[
      both($jiaWuWealthLu, () => "wu-wealth-lu"),
      both($jiaDingOfficerHurt, () => "ding-officer-hurt"),
      both($jiaWealthStem, () => "wealth-stem"),
      both($jiaWealthBranch, () => "wealth-branch"),
      both(relation(get($jiaSealStem, "length"), ">", 0), () => "seal-stem"),
      both($jiaSealStorehouse, () => "seal-storehouse"),
    ],
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $route = arg(argv, 0);
        return (kindOf($route) == "string");
      },
    ],
  );
  return <String, dynamic>{
    "stemBranchProfile": get(v98_bazi_zpqz_stem_branch_zpqzStemBranchPolicy, "profile"),
    "natalExposedStems": <dynamic>[
      ...valuesOf(
        construct(setFn, <dynamic>[
          invoke($exposed, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "stem");
            },
          ]),
        ]),
      ),
    ],
    "natalPresentStems": <dynamic>[
      ...valuesOf(
        construct(setFn, <dynamic>[
          invoke(
            <dynamic>[...valuesOf($exposed), ...valuesOf($hidden)],
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "stem");
              },
            ],
          ),
        ]),
      ),
    ],
    "exposedComponents": $exposed,
    "hiddenComponents": $hidden,
    "movingComponents": $movingRows,
    "movingComponentContacts": $movingComponentContacts,
    "natalComponentContacts": $natalComponentContacts,
    "luckPillarElementLinks": $luckPillarElementLinks,
    "branchRelations": $branchRelations,
    "returnClashes": $returnClashes,
    "hasMatchingSealReturnClash": callFn($seen, <dynamic>[relation(get($returnClashes, "length"), ">", 0)]),
    "sourcePillarExample": $sourcePillarExample,
    "officerHurtCombination": $officerHurtCombination,
    "xinRootsInLuck": $xinRootsInLuck,
    "hasSourceStemBranchExample": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[
        either(either($sourcePillarExample, () => $officerHurtCombination), () => $xinRootsInLuck),
      ]),
    ]),
    "chenOfficerGuard": $chenOfficerGuard,
    "hasChenOfficerGuard": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[$chenOfficerGuard]),
    ]),
    "jiaLuckRoutes": $jiaLuckRoutes,
    "jiaWuWealthLu": $jiaWuWealthLu,
    "jiaDingOfficerHurt": $jiaDingOfficerHurt,
    "jiaWealthStem": $jiaWealthStem,
    "jiaWealthBranch": $jiaWealthBranch,
    "jiaSealStem": $jiaSealStem,
    "jiaSealStorehouse": $jiaSealStorehouse,
    "fireTargetLayouts": $fireTargetLayouts,
    "fireMeetingTargetStems": $fireMeetingTargetStems,
    "fireMeetingPaths": $fireMeetingPaths,
    "concealedXinNeighbors": $concealedXinNeighbors,
    "stemLuCoordinates": $stemLuCoordinates,
    "dayLuBranch": $dayLuBranch,
    "luckAtDayLu": (get($luck, "branch") == $dayLuBranch),
    "luckBranchMainQiGod": maybeGet(get(get($luck, "hiddenStems"), keyOf(0)), "tenGod"),
    "wuMaoBranchRoute": $wuMaoBranchRoute,
    "wuMaoLuckContext": $wuMaoLuckContext,
    "dingYouZiChain": $dingYouZiChain,
    "hasDingYouZiChain": callFn(booleanFn, <dynamic>[$dingYouZiChain]),
    "dingYouWuContacts": $dingYouWuContacts,
    "hasDingYouWuContacts": callFn(booleanFn, <dynamic>[$dingYouWuContacts]),
    "dingYouSiWealth": $dingYouSiWealth,
    "hasDingYouSiWealth": callFn(booleanFn, <dynamic>[$dingYouSiWealth]),
    "stemBranchEffectsVerified": false,
  };
  return absent;
}
