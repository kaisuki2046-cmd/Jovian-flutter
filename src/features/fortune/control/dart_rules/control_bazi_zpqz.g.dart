// GENERATED from src/features/fortune/control/bazi-zpqz.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v90_bazi_zpqz_zpqzLuckPolicy = "zpqz-hidden-roots-luck-atomic-v1";
dynamic v90_bazi_zpqz_zpqzRootPairingPolicy = "zpqz-cross-layer-root-pairing-v3";
dynamic v90_bazi_zpqz_layers = <dynamic>["year", "month", "day", "hour"];
dynamic v90_bazi_zpqz_unique = (dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  return <dynamic>[
    ...valuesOf(construct(setFn, <dynamic>[$values])),
  ];
};
dynamic v90_bazi_zpqz_sourceRoles = <String, dynamic>{
  "寅": <String, dynamic>{"甲": "当旺之气", "丙": "方生之气", "戊": "寄生之气"},
  "辰": <String, dynamic>{"戊": "土之本气", "乙": "春之余气", "癸": "水之墓"},
  "亥": <String, dynamic>{"壬": "壬禄之根", "甲": "甲长生之根"},
};
dynamic v90_bazi_zpqz_groups = <dynamic>[
  <String, dynamic>{"kind": "三合", "values": "申子辰"},
  <String, dynamic>{"kind": "三合", "values": "亥卯未"},
  <String, dynamic>{"kind": "三合", "values": "寅午戌"},
  <String, dynamic>{"kind": "三合", "values": "巳酉丑"},
  <String, dynamic>{"kind": "三会", "values": "亥子丑"},
  <String, dynamic>{"kind": "三会", "values": "寅卯辰"},
  <String, dynamic>{"kind": "三会", "values": "巳午未"},
  <String, dynamic>{"kind": "三会", "values": "申酉戌"},
];
dynamic v90_bazi_zpqz_sourceMeetingByLuckBranch = <String, dynamic>{
  "寅": <String, dynamic>{"natalBranch": "午", "group": "寅午戌"},
  "戌": <String, dynamic>{"natalBranch": "午", "group": "寅午戌"},
  "卯": <String, dynamic>{"natalBranch": "未", "group": "亥卯未"},
  "未": <String, dynamic>{"natalBranch": "卯", "group": "亥卯未"},
};
dynamic v90_bazi_zpqz_fireMeetingNatalWeights = <String, dynamic>{"year": "较重", "day": "次之", "hour": "较缓"};
dynamic v90_bazi_zpqz_fireMeetingTargetSeats = <String, dynamic>{"辛": "酉", "庚": "申"};
dynamic v90_bazi_zpqz_zpqzZhaoMemorialDay = <String, dynamic>{
  "start": invoke(dateFn, "parse", <dynamic>["1929-11-21T00:00:00+08:00"]),
  "end": invoke(dateFn, "parse", <dynamic>["1929-11-22T00:00:00+08:00"]),
};
dynamic v90_bazi_zpqz_zpqzZhaoAnnualGengDay = <String, dynamic>{
  "start": invoke(dateFn, "parse", <dynamic>["1930-07-24T00:00:00+08:00"]),
  "end": invoke(dateFn, "parse", <dynamic>["1930-07-25T00:00:00+08:00"]),
};
dynamic v90_bazi_zpqz_zhaoNatalSequence = "丁亥乙巳丁酉甲辰";
dynamic v90_bazi_zpqz_zhaoBirthHour = <String, dynamic>{
  "start": invoke(dateFn, "parse", <dynamic>["1887-06-01T07:00:00+08:00"]),
  "end": invoke(dateFn, "parse", <dynamic>["1887-06-01T09:00:00+08:00"]),
};
dynamic v90_bazi_zpqz_zpqzZhaoAnnualGengCheck(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $annualPillar = arg(argv, 1);
  if ((truth(($annualPillar != "庚午")) ||
      truth(
        (invoke(
              invoke(v90_bazi_zpqz_layers, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $position = arg(argv, 0);
                  return get($natal, keyOf($position));
                },
              ]),
              "join",
              <dynamic>[""],
            ) !=
            v90_bazi_zpqz_zhaoNatalSequence),
      ))) {
    return absent;
  }
  dynamic $month = <String, dynamic>{
    "position": "month",
    "pillar": get($natal, "month"),
    "stem": get(get($natal, "month"), keyOf(0)),
  };
  dynamic $hour = <String, dynamic>{
    "position": "hour",
    "pillar": get($natal, "hour"),
    "stem": get(get($natal, "hour"), keyOf(0)),
  };
  dynamic $pairs = get(
    callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
      <dynamic>[
        <String, dynamic>{"id": get($month, "position"), "pillar": get($month, "pillar")},
        <String, dynamic>{"id": "annual", "pillar": $annualPillar},
      ],
    ]),
    "pairs",
  );
  return ((truth(
            invoke($pairs, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pair = arg(argv, 0);
                return (get($pair, "kind") == "天干五合");
              },
            ]),
          ) &&
          truth(
            callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($annualPillar, keyOf(0)), get($hour, "stem")]),
          ))
      ? <String, dynamic>{"annualPillar": $annualPillar, "combinesMonthYi": $month, "controlsHourJia": $hour}
      : absent);
  return absent;
}

dynamic v90_bazi_zpqz_zpqzSealReturnBranch(dynamic self, List argv) {
  dynamic $luckBranch = arg(argv, 0);
  return (truth(($luckBranch == "寅")) ? "申" : (truth(($luckBranch == "卯")) ? "酉" : absent));
  return absent;
}

dynamic v90_bazi_zpqz_baziZpqzLuckContext(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $timeKnown = arg(argv, 1);
  dynamic $luckPillar = arg(argv, 2);
  dynamic $native = invoke(
    invoke(v90_bazi_zpqz_layers, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $layer = arg(argv, 0);
        return either(($layer != "hour"), () => $timeKnown);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $layer = arg(argv, 0);
        return <String, dynamic>{
          "position": $layer,
          ...fields(
            callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
              get($natal, keyOf($layer)),
              get(get($natal, "day"), keyOf(0)),
            ]),
          ),
        };
      },
    ],
  );
  dynamic $luck = <String, dynamic>{
    "position": "decadal",
    ...fields(
      callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$luckPillar, get(get($natal, "day"), keyOf(0))]),
    ),
  };
  dynamic $all = <dynamic>[...valuesOf($native), $luck];
  dynamic $exposed = invoke($native, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pillar = arg(argv, 0);
      return (get($pillar, "position") != "day");
    },
  ]);
  dynamic $witness = (dynamic self, List argv) {
    dynamic $pillar = arg(argv, 0);
    return <String, dynamic>{
      "position": get($pillar, "position"),
      "pillar": get($pillar, "pillar"),
      "branch": get($pillar, "branch"),
    };
  };
  dynamic $hiddenActivations = invoke($native, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pillar = arg(argv, 0);
      return invoke(get($pillar, "hiddenStems"), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $hidden = arg(argv, 0);
          dynamic $index = arg(argv, 1);
          return <String, dynamic>{
            ...fields(callFn($witness, <dynamic>[$pillar])),
            "stem": get($hidden, "stem"),
            "tenGod": get($hidden, "tenGod"),
            "hiddenOrder": plus($index, 1),
            "sourceRole": maybeGet(
              get(v90_bazi_zpqz_sourceRoles, keyOf(get($pillar, "branch"))),
              keyOf(get($hidden, "stem")),
            ),
            "natalExposurePositions": invoke(
              invoke($exposed, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "stem") == get($hidden, "stem"));
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return get($row, "position");
                },
              ],
            ),
            "dayMasterSameStem": (get($hidden, "stem") == get(get($natal, "day"), keyOf(0))),
            "luckStemSame": (get($hidden, "stem") == get($luck, "stem")),
            "newlyExposedByLuck":
                (((truth((get($hidden, "stem") == get($luck, "stem"))) &&
                        truth((get($hidden, "stem") != get(get($natal, "day"), keyOf(0))))) &&
                    !truth(
                      invoke($exposed, "some", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return (get($row, "stem") == get($hidden, "stem"));
                        },
                      ]),
                    ))
                ? (truth($timeKnown) ? true : absent)
                : false),
          };
        },
      ]);
    },
  ]);
  dynamic $newlyExposed = invoke($hiddenActivations, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "newlyExposedByLuck") == true);
    },
  ]);
  dynamic $newExposureOrigins = callFn(v90_bazi_zpqz_unique, <dynamic>[
    invoke($newlyExposed, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (truth((get($row, "position") == "month")) ? "month-command" : "other-natal");
      },
    ]),
  ]);
  dynamic $jiaOfficerSeats = (truth((get(get($natal, "day"), keyOf(0)) == "甲"))
      ? invoke(
          invoke($native, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "branch") == "酉");
            },
          ]),
          "map",
          <dynamic>[$witness],
        )
      : <dynamic>[]);
  dynamic $sourceNewExposures = invoke($newlyExposed, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      dynamic $monthCommand = (get($row, "position") == "month");
      dynamic $namedExample = absent;
      if (((truth(get($jiaOfficerSeats, "length")) && truth((get($row, "branch") == "辰"))) &&
          truth((get($row, "stem") == "戊")))) {
        ($namedExample = "jia-you-wu");
      }
      if (((truth(get($jiaOfficerSeats, "length")) &&
              truth(invoke("午未", "includes", <dynamic>[get($row, "branch")]))) &&
          truth((get($row, "stem") == "丁")))) {
        ($namedExample = "jia-you-ding");
      }
      if (((truth((get(get($natal, "day"), keyOf(0)) == "壬")) && truth((get($row, "branch") == "午"))) &&
          truth((get($row, "stem") == "己")))) {
        ($namedExample = "ren-wu-ji");
      }
      if ((!truth($monthCommand) && !truth($namedExample))) {
        return <dynamic>[];
      }
      return <dynamic>[
        <String, dynamic>{
          "position": get($row, "position"),
          "pillar": get($row, "pillar"),
          "branch": get($row, "branch"),
          "stem": get($row, "stem"),
          "tenGod": get($row, "tenGod"),
          "monthCommand": $monthCommand,
          "namedExample": $namedExample,
          "officerSeats": (truth(maybeInvoke($namedExample, "startsWith", <dynamic>["jia-you-"]))
              ? $jiaOfficerSeats
              : <dynamic>[]),
        },
      ];
      return absent;
    },
  ]);
  dynamic $rootWitnesses = invoke(
    callFn(v90_bazi_zpqz_unique, <dynamic>[
      invoke($all, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "stem");
        },
      ]),
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $stem = arg(argv, 0);
        return <String, dynamic>{
          "stem": $stem,
          "stemPositions": invoke(
            invoke($all, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "stem") == $stem);
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "position");
              },
            ],
          ),
          "roots": invoke($all, "flatMap", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pillar = arg(argv, 0);
              dynamic $exact = invoke(get($pillar, "hiddenStems"), "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $hidden = arg(argv, 0);
                  return (get($hidden, "stem") == $stem);
                },
              ]);
              dynamic $sameElement = invoke(get($pillar, "hiddenStems"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $hidden = arg(argv, 0);
                  return (get($hidden, "element") ==
                      get(
                        invoke($all, "find", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $row = arg(argv, 0);
                            return (get($row, "stem") == $stem);
                          },
                        ]),
                        "stemElement",
                      ));
                },
              ]);
              return (truth($sameElement)
                  ? <dynamic>[
                      <String, dynamic>{
                        ...fields(callFn($witness, <dynamic>[$pillar])),
                        "exactStem": (!!truth($exact)),
                        "sourceRole": (truth($exact)
                            ? maybeGet(get(v90_bazi_zpqz_sourceRoles, keyOf(get($pillar, "branch"))), keyOf($stem))
                            : absent),
                      },
                    ]
                  : <dynamic>[]);
              return absent;
            },
          ]),
        };
      },
    ],
  );
  dynamic $compareRoot = (dynamic self, List argv) {
    dynamic $stemRow = arg(argv, 0);
    dynamic $branchRow = arg(argv, 1);
    dynamic $sameElementStems = invoke(
      invoke(get($branchRow, "hiddenStems"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $hidden = arg(argv, 0);
          return (get($hidden, "element") == get($stemRow, "stemElement"));
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $hidden = arg(argv, 0);
          return get($hidden, "stem");
        },
      ],
    );
    dynamic $exact = invoke($sameElementStems, "includes", <dynamic>[get($stemRow, "stem")]);
    dynamic $namedJiaRoot = both(
      (get($stemRow, "stem") == "甲"),
      () => invoke("寅亥卯未", "includes", <dynamic>[get($branchRow, "branch")]),
    );
    return <String, dynamic>{
      "stem": get($stemRow, "stem"),
      "stemPosition": get($stemRow, "position"),
      ...fields(callFn($witness, <dynamic>[$branchRow])),
      "exact": $exact,
      "namedJiaRoot": $namedJiaRoot,
      "sameElementStems": $sameElementStems,
      "role": maybeGet(get(v90_bazi_zpqz_sourceRoles, keyOf(get($branchRow, "branch"))), keyOf(get($stemRow, "stem"))),
    };
    return absent;
  };
  dynamic $rootComparisons = invoke($native, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return <String, dynamic>{
        ...fields(callFn($witness, <dynamic>[$row])),
        "natalStemInLuck": callFn($compareRoot, <dynamic>[$row, $luck]),
        "luckStemInNatal": callFn($compareRoot, <dynamic>[$luck, $row]),
      };
    },
  ]);
  dynamic $crossLayerRoots = invoke(
    invoke(
      <dynamic>[
        ...valuesOf(
          invoke($rootComparisons, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "natalStemInLuck");
            },
          ]),
        ),
        ...valuesOf(
          invoke($rootComparisons, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "luckStemInNatal");
            },
          ]),
        ),
      ],
      "filter",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return either(get($row, "exact"), () => get($row, "namedJiaRoot"));
        },
      ],
    ),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp1 = arg(argv, 0);
        dynamic $stem = get(temp1, "stem");
        dynamic $stemPosition = get(temp1, "stemPosition");
        dynamic $position = get(temp1, "position");
        dynamic $pillar = get(temp1, "pillar");
        dynamic $branch = get(temp1, "branch");
        dynamic $exact = get(temp1, "exact");
        dynamic $role = get(temp1, "role");
        return <String, dynamic>{
          "stem": $stem,
          "stemPosition": $stemPosition,
          "position": $position,
          "pillar": $pillar,
          "branch": $branch,
          "exact": $exact,
          "role": $role,
        };
      },
    ],
  );
  dynamic $crossLayerRootReview = (truth($timeKnown)
      ? <String, dynamic>{
          "columns": $rootComparisons,
          "luckHiddenExposures": invoke(get($luck, "hiddenStems"), "map", <dynamic>[
            (dynamic self, List argv) {
              final temp2 = arg(argv, 0);
              dynamic $stem = get(temp2, "stem");
              return <String, dynamic>{
                "stem": $stem,
                "natalStemPositions": invoke(
                  invoke($native, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get($row, "stem") == $stem);
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return get($row, "position");
                    },
                  ],
                ),
                "alreadyInLuckStem": (get($luck, "stem") == $stem),
              };
            },
          ]),
        }
      : absent);
  dynamic $haiStemPositions = (dynamic self, List argv) {
    dynamic $stem = arg(argv, 0);
    return invoke(
      invoke($all, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "stem") == $stem);
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "position");
        },
      ],
    );
  };
  dynamic $haiRoles = invoke(
    invoke($all, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          (get($row, "branch") == "亥"),
          () => invoke($crossLayerRoots, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $root = arg(argv, 0);
              return (get($root, "position") == get($row, "position"));
            },
          ]),
        );
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields(callFn($witness, <dynamic>[$row])),
          "renPositions": callFn($haiStemPositions, <dynamic>["壬"]),
          "jiaPositions": callFn($haiStemPositions, <dynamic>["甲"]),
        };
      },
    ],
  );
  dynamic $sourceRootOrders = invoke($all, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      if ((!truth(invoke(<dynamic>["寅", "辰"], "includes", <dynamic>[get($row, "branch")])) ||
          !truth(
            invoke($crossLayerRoots, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $root = arg(argv, 0);
                return (get($root, "position") == get($row, "position"));
              },
            ]),
          ))) {
        return <dynamic>[];
      }
      dynamic $members = invoke(
        invoke(objectClass, "entries", <dynamic>[get(v90_bazi_zpqz_sourceRoles, keyOf(get($row, "branch")))]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            final temp3 = valuesOf(arg(argv, 0)).toList();
            dynamic $stem = arg(temp3, 0);
            dynamic $role = arg(temp3, 1);
            return <String, dynamic>{
              "stem": $stem,
              "role": $role,
              "stemPositions": invoke(
                invoke($all, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $holder = arg(argv, 0);
                    return (get($holder, "stem") == $stem);
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $holder = arg(argv, 0);
                    return get($holder, "position");
                  },
                ],
              ),
              "pairedStemPositions": invoke(
                invoke($crossLayerRoots, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $root = arg(argv, 0);
                    return both(
                      both((get($root, "position") == get($row, "position")), () => (get($root, "stem") == $stem)),
                      () => get($root, "exact"),
                    );
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $root = arg(argv, 0);
                    return get($root, "stemPosition");
                  },
                ],
              ),
            };
          },
        ],
      );
      return <dynamic>[
        <String, dynamic>{
          ...fields(callFn($witness, <dynamic>[$row])),
          "members": $members,
        },
      ];
      return absent;
    },
  ]);
  dynamic $natalSequence = (truth($timeKnown)
      ? invoke(
          invoke($native, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "pillar");
            },
          ]),
          "join",
          <dynamic>[""],
        )
      : absent);
  dynamic $birthAt = invoke(dateFn, "parse", <dynamic>[fallback(get($natal, "utc"), () => "")]);
  dynamic $zhaoXinChouNatalExposure = both(
    both(
      both(
        both(
          both($timeKnown, () => ($natalSequence == v90_bazi_zpqz_zhaoNatalSequence)),
          () => (get($luck, "pillar") == "辛丑"),
        ),
        () => relation($birthAt, ">=", get(v90_bazi_zpqz_zhaoBirthHour, "start")),
      ),
      () => relation($birthAt, "<", get(v90_bazi_zpqz_zhaoBirthHour, "end")),
    ),
    () => invoke($newlyExposed, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          both((get($row, "position") == "day"), () => (get($row, "stem") == "辛")),
          () => (get($row, "branch") == "酉"),
        );
      },
    ]),
  );
  dynamic $rootChoiceExample = (truth(($natalSequence == "甲寅丙寅庚寅戊寅"))
      ? "four-yin"
      : (truth(($natalSequence == "戊辰甲寅壬戌丙午")) ? "shi-zai-cun" : absent));
  dynamic $rootChoice = (truth($rootChoiceExample)
      ? <String, dynamic>{
          "example": $rootChoiceExample,
          "yinSeats": invoke(
            invoke($native, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "branch") == "寅");
              },
            ]),
            "map",
            <dynamic>[$witness],
          ),
          "visibleYinStems": invoke(
            <dynamic>["甲", "丙", "戊"],
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $stem = arg(argv, 0);
                return <String, dynamic>{
                  "stem": $stem,
                  "positions": invoke(
                    invoke($exposed, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return (get($row, "stem") == $stem);
                      },
                    ]),
                    "map",
                    <dynamic>[$witness],
                  ),
                };
              },
            ],
          ),
          "natalFireMembers": invoke(
            <dynamic>[...valuesOf("寅午戌")],
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $branch = arg(argv, 0);
                return <String, dynamic>{
                  "branch": $branch,
                  "positions": invoke(
                    invoke($native, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return (get($row, "branch") == $branch);
                      },
                    ]),
                    "map",
                    <dynamic>[$witness],
                  ),
                };
              },
            ],
          ),
          "arrivingWu": ((truth(($rootChoiceExample == "four-yin")) && truth((get($luck, "branch") == "午")))
              ? callFn($witness, <dynamic>[$luck])
              : absent),
        }
      : absent);
  dynamic $interactions = callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
    invoke($all, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{"id": get($row, "position"), "pillar": get($row, "pillar")};
      },
    ]),
  ]);
  dynamic $luckPairs = invoke(
    invoke(get($interactions, "pairs"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return invoke(get($pair, "members"), "includes", <dynamic>["decadal"]);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return <String, dynamic>{
          "kind": get($pair, "kind"),
          "members": invoke(get($pair, "members"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $position = arg(argv, 0);
              return callFn($witness, <dynamic>[
                invoke($all, "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "position") == $position);
                  },
                ]),
              ]);
            },
          ]),
        };
      },
    ],
  );
  dynamic $yinLuckJoinsMonthHai = both(
    (get($luck, "branch") == "寅"),
    () => invoke($luckPairs, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return both(
          (get($pair, "kind") == "六合"),
          () => invoke(get($pair, "members"), "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both((get($row, "position") == "month"), () => (get($row, "branch") == "亥"));
            },
          ]),
        );
      },
    ]),
  );
  dynamic $returnBranch = callFn(v90_bazi_zpqz_zpqzSealReturnBranch, <dynamic>[get($luck, "branch")]);
  dynamic $sealReturnPairs = invoke($luckPairs, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      return both(
        (get($pair, "kind") == "六冲"),
        () => invoke(get($pair, "members"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "position") != "decadal"), () => (get($row, "branch") == $returnBranch));
          },
        ]),
      );
    },
  ]);
  dynamic $groupWitnesses = invoke(
    invoke(v90_bazi_zpqz_groups, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $group = arg(argv, 0);
        return invoke(get($group, "values"), "includes", <dynamic>[get($luck, "branch")]);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $group = arg(argv, 0);
        dynamic $members = invoke(
          <dynamic>[...valuesOf(get($group, "values"))],
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $branch = arg(argv, 0);
              return <String, dynamic>{
                "branch": $branch,
                "natalPositions": invoke(
                  invoke($native, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get($row, "branch") == $branch);
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return get($row, "position");
                    },
                  ],
                ),
                "luckPresent": (get($luck, "branch") == $branch),
              };
            },
          ],
        );
        dynamic $missingBranches = invoke(
          invoke($members, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                (!truth(get(get($row, "natalPositions"), "length"))),
                () => (!truth(get($row, "luckPresent"))),
              );
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "branch");
            },
          ],
        );
        dynamic $nativeComplete = invoke($members, "every", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get(get($row, "natalPositions"), "length");
          },
        ]);
        return <String, dynamic>{
          ...fields($group),
          "members": $members,
          "missingBranches": $missingBranches,
          "nativeComplete": $nativeComplete,
          "complete": (!truth(get($missingBranches, "length")) ? true : (truth($timeKnown) ? false : absent)),
          "completedByLuck": ((!truth(get($missingBranches, "length")) && !truth($nativeComplete))
              ? (truth($timeKnown) ? true : absent)
              : false),
        };
        return absent;
      },
    ],
  );
  dynamic $wood = invoke($groupWitnesses, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "kind") == "三合"), () => (get($row, "values") == "亥卯未"));
    },
  ]);
  dynamic $zhaoXinChouPrintedMeeting = both(
    $zhaoXinChouNatalExposure,
    () => invoke($groupWitnesses, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both((get($row, "values") == "巳酉丑"), () => (get($row, "completedByLuck") == true));
      },
    ]),
  );
  dynamic $jiAtWei = both(
    (get($luck, "branch") == "未"),
    () => (maybeGet(get(get($luck, "hiddenStems"), keyOf(0)), "stem") == "己"),
  );
  dynamic $month = get($native, keyOf(1));
  dynamic $jiOfficers =
      (((truth($timeKnown) && truth((get(get($natal, "day"), keyOf(0)) == "壬"))) &&
          truth((get($month, "branch") == "亥")))
      ? invoke(
          invoke($exposed, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "stem") == "己");
            },
          ]),
          "map",
          <dynamic>[$witness],
        )
      : <dynamic>[]);
  dynamic $renHaiOfficerRoute = (truth($timeKnown) ? "none" : absent);
  if (truth(get($jiOfficers, "length"))) {
    if (truth($yinLuckJoinsMonthHai)) {
      ($renHaiOfficerRoute = "yin-hai");
    } else {
      if ((truth((get($luck, "branch") == "卯")) && truth($wood))) {
        ($renHaiOfficerRoute = "mao-hai");
      } else {
        if ((truth($jiAtWei) && truth(maybeGet($wood, "completedByLuck")))) {
          ($renHaiOfficerRoute = "wei-completes");
        } else {
          if ((truth($jiAtWei) && truth(maybeInvoke(maybeGet($wood, "missingBranches"), "includes", <dynamic>["卯"])))) {
            ($renHaiOfficerRoute = "wei-incomplete");
          } else {
            if ((truth($jiAtWei) && truth(maybeGet($wood, "nativeComplete")))) {
              ($renHaiOfficerRoute = "wei-native-complete");
            }
          }
        }
      }
    }
  }
  dynamic $renHaiOfficerContext = ((truth($renHaiOfficerRoute) && truth(($renHaiOfficerRoute != "none")))
      ? <String, dynamic>{
          "monthLu": callFn($witness, <dynamic>[$month]),
          "jiOfficers": $jiOfficers,
          "weiHollow": (truth(($renHaiOfficerRoute == "wei-incomplete"))
              ? <String, dynamic>{
                  "pair": <dynamic>[
                    callFn($witness, <dynamic>[$month]),
                    callFn($witness, <dynamic>[$luck]),
                  ],
                  "missingBranch": "卯",
                  "monthRoot": invoke(get($month, "hiddenStems"), "find", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $hidden = arg(argv, 0);
                      return (get($hidden, "stem") == "壬");
                    },
                  ]),
                  "incomingOfficerRoot": get(get($luck, "hiddenStems"), keyOf(0)),
                }
              : absent),
          "officerRoots": invoke($all, "flatMap", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              dynamic $index = invoke(get($row, "hiddenStems"), "findIndex", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $hidden = arg(argv, 0);
                  return (get($hidden, "stem") == "己");
                },
              ]);
              return (truth(relation($index, "<", 0))
                  ? <dynamic>[]
                  : <dynamic>[
                      <String, dynamic>{
                        ...fields(callFn($witness, <dynamic>[$row])),
                        "mainQi": ($index == 0),
                      },
                    ]);
              return absent;
            },
          ]),
          "woodContacts": invoke(
            invoke($all, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return either(
                  either((get($row, "position") == "month"), () => (get($row, "position") == "decadal")),
                  () => both(
                    ($renHaiOfficerRoute != "yin-hai"),
                    () => invoke(<dynamic>["卯", "未"], "includes", <dynamic>[get($row, "branch")]),
                  ),
                );
              },
            ]),
            "flatMap",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return invoke(
                  invoke(get($row, "hiddenStems"), "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $hidden = arg(argv, 0);
                      return both(
                        (get($hidden, "element") == "木"),
                        () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($hidden, "stem"), "己"]),
                      );
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $hidden = arg(argv, 0);
                      return <String, dynamic>{
                        ...fields(callFn($witness, <dynamic>[$row])),
                        "stem": get($hidden, "stem"),
                        "tenGod": get($hidden, "tenGod"),
                      };
                    },
                  ],
                );
              },
            ],
          ),
        }
      : absent);
  dynamic $renHaiYinWoodContact = both(
    both(
      both(
        both(
          both($timeKnown, () => ($renHaiOfficerRoute == "yin-hai")),
          () => (maybeGet(get(get($luck, "hiddenStems"), keyOf(0)), "stem") == "甲"),
        ),
        () => maybeInvoke(maybeGet($renHaiOfficerContext, "woodContacts"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both((get($row, "position") == "decadal"), () => (get($row, "stem") == "甲")),
              () => (get($row, "tenGod") == "食神"),
            );
          },
        ]),
      ),
      () => (!truth(
        invoke($all, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return invoke(<dynamic>["庚", "辛"], "includes", <dynamic>[get($row, "stem")]);
          },
        ]),
      )),
    ),
    () => (!truth(
      invoke(get($interactions, "pairs"), "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $pair = arg(argv, 0);
          return both(
            both(
              invoke(<dynamic>["六冲", "六破", "相刑", "六合"], "includes", <dynamic>[get($pair, "kind")]),
              () => either(
                invoke(get($pair, "members"), "includes", <dynamic>["month"]),
                () => invoke(get($pair, "members"), "includes", <dynamic>["decadal"]),
              ),
            ),
            () =>
                (!(truth(invoke(get($pair, "members"), "includes", <dynamic>["month"])) &&
                    truth(invoke(get($pair, "members"), "includes", <dynamic>["decadal"])))),
          );
        },
      ]),
    )),
  );
  dynamic $woodMemberPositions = construct(setFn, <dynamic>[
    maybeInvoke(maybeGet($wood, "members"), "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $member = arg(argv, 0);
        return (truth(get($member, "luckPresent"))
            ? <dynamic>[...valuesOf(get($member, "natalPositions")), "decadal"]
            : get($member, "natalPositions"));
      },
    ]),
  ]);
  dynamic $renHaiMaoWoodContact = both(
    both(
      both(
        both(
          both($timeKnown, () => ($renHaiOfficerRoute == "mao-hai")),
          () => (maybeGet($wood, "completedByLuck") == true),
        ),
        () => maybeInvoke(maybeGet($renHaiOfficerContext, "woodContacts"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both((get($row, "position") == "decadal"), () => (get($row, "stem") == "乙")),
              () => (get($row, "tenGod") == "伤官"),
            );
          },
        ]),
      ),
      () => (!truth(
        invoke($all, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return invoke(<dynamic>["庚", "辛"], "includes", <dynamic>[get($row, "stem")]);
          },
        ]),
      )),
    ),
    () => (!truth(
      invoke(get($interactions, "pairs"), "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $pair = arg(argv, 0);
          return both(
            invoke(<dynamic>["六冲", "六破", "相刑", "六合"], "includes", <dynamic>[get($pair, "kind")]),
            () => invoke(get($pair, "members"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $position = arg(argv, 0);
                return invoke($woodMemberPositions, "has", <dynamic>[$position]);
              },
            ]),
          );
        },
      ]),
    )),
  );
  dynamic $sourceMeeting = get(v90_bazi_zpqz_sourceMeetingByLuckBranch, keyOf(get($luck, "branch")));
  dynamic $meetingGroup = both(
    $sourceMeeting,
    () => invoke($groupWitnesses, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "values") == get($sourceMeeting, "group"));
      },
    ]),
  );
  dynamic $fireControlTargets =
      ((truth((maybeGet($meetingGroup, "values") == "寅午戌")) && truth((get(get($natal, "day"), keyOf(0)) == "甲")))
      ? invoke($exposed, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            dynamic $targetBranch = get(v90_bazi_zpqz_fireMeetingTargetSeats, keyOf(get($row, "stem")));
            if ((!truth($targetBranch) ||
                !truth(callFn(v33_bazi_calculation_baziStemControls, <dynamic>["丁", get($row, "stem")])))) {
              return <dynamic>[];
            }
            dynamic $rootSeats = invoke(
              invoke($native, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $root = arg(argv, 0);
                  return (get($root, "branch") == $targetBranch);
                },
              ]),
              "map",
              <dynamic>[$witness],
            );
            return (truth(get($rootSeats, "length"))
                ? <dynamic>[
                    <String, dynamic>{
                      ...fields(callFn($witness, <dynamic>[$row])),
                      "stem": get($row, "stem"),
                      "tenGod": (truth((get($row, "stem") == "辛")) ? "正官" : "七杀"),
                      "rootSeats": $rootSeats,
                    },
                  ]
                : <dynamic>[]);
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $sourceTwoBranchMeetings = ((truth($sourceMeeting) && truth($meetingGroup))
      ? invoke(
          invoke($native, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "branch") == get($sourceMeeting, "natalBranch"));
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return <String, dynamic>{
                "natal": callFn($witness, <dynamic>[$row]),
                "luck": callFn($witness, <dynamic>[$luck]),
                "group": get($meetingGroup, "values"),
                "missingBranches": (truth($timeKnown) ? get($meetingGroup, "missingBranches") : absent),
                "luckAddsBranch": (truth($timeKnown)
                    ? (!truth(
                        invoke($native, "some", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $pillar = arg(argv, 0);
                            return (get($pillar, "branch") == get($luck, "branch"));
                          },
                        ]),
                      ))
                    : absent),
                "sourceFireWeight": (truth((get($meetingGroup, "values") == "寅午戌"))
                    ? get(v90_bazi_zpqz_fireMeetingNatalWeights, keyOf(get($row, "position")))
                    : absent),
                "fireControlTargets": invoke($fireControlTargets, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $target = arg(argv, 0);
                    return (get($target, "position") != get($row, "position"));
                  },
                ]),
              };
            },
          ],
        )
      : <dynamic>[]);
  dynamic $kangJiExposure = (truth(($natalSequence == "戊午乙卯壬子庚子"))
      ? invoke($sourceNewExposures, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "position") == "year"), () => (get($row, "namedExample") == "ren-wu-ji"));
          },
        ])
      : absent);
  dynamic $kangExposureContext =
      ((truth(($natalSequence == "戊午乙卯壬子庚子")) &&
          (truth($kangJiExposure) || truth(invoke(<dynamic>["午", "未"], "includes", <dynamic>[get($luck, "branch")]))))
      ? <String, dynamic>{
          "natalWu": invoke($hiddenActivations, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                (get($row, "position") == "year"),
                () => invoke(<dynamic>["丁", "己"], "includes", <dynamic>[get($row, "stem")]),
              );
            },
          ]),
          "natalKiller": <String, dynamic>{
            ...fields(callFn($witness, <dynamic>[get($native, keyOf(0))])),
            "stem": get(get($native, keyOf(0)), "stem"),
            "tenGod": get(get($native, keyOf(0)), "tenGod"),
          },
          "jiExposure": $kangJiExposure,
          "jiControls": (truth($kangJiExposure)
              ? invoke($hiddenActivations, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return both(
                      (get($row, "branch") == "子"),
                      () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>["己", get($row, "stem")]),
                    );
                  },
                ])
              : <dynamic>[]),
          "wuClashes": (truth((get($luck, "branch") == "午"))
              ? invoke($luckPairs, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $pair = arg(argv, 0);
                    return (get($pair, "kind") == "六冲");
                  },
                ])
              : <dynamic>[]),
          "maoWeiMeetings": (truth((get($luck, "branch") == "未")) ? $sourceTwoBranchMeetings : <dynamic>[]),
        }
      : absent);
  dynamic $yaoWealth = (truth(($natalSequence == "丁丑丁未丁酉丁未"))
      ? invoke($hiddenActivations, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "position") == "day"), () => (get($row, "stem") == "辛"));
          },
        ])
      : absent);
  dynamic $yaoFood = (truth($yaoWealth)
      ? invoke($hiddenActivations, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              (get($row, "tenGod") == "食神"),
              () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($row, "stem"), get($yaoWealth, "stem")]),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $yaoMaoSeal = (truth((get($luck, "branch") == "卯"))
      ? invoke(get($luck, "hiddenStems"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "stem") == "乙");
          },
        ])
      : absent);
  dynamic $yaoExposureContext =
      ((truth($yaoWealth) && truth(invoke(<dynamic>["巳", "卯"], "includes", <dynamic>[get($luck, "branch")])))
      ? <String, dynamic>{
          "wealth": $yaoWealth,
          "food": $yaoFood,
          "metalGroup": invoke($groupWitnesses, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "values") == "巳酉丑");
            },
          ]),
          "siWealth": (truth((get($luck, "branch") == "巳"))
              ? invoke(get($luck, "hiddenStems"), "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "stem") == "庚");
                  },
                ])
              : absent),
          "maoSeal": $yaoMaoSeal,
          "maoControls": (truth($yaoMaoSeal)
              ? invoke($yaoFood, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                      get($yaoMaoSeal, "stem"),
                      get($row, "stem"),
                    ]);
                  },
                ])
              : <dynamic>[]),
          "maoWeiMeetings": (truth((get($luck, "branch") == "卯")) ? $sourceTwoBranchMeetings : <dynamic>[]),
          "maoClashes": (truth((get($luck, "branch") == "卯"))
              ? invoke($luckPairs, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $pair = arg(argv, 0);
                    return (get($pair, "kind") == "六冲");
                  },
                ])
              : <dynamic>[]),
        }
      : absent);
  return <String, dynamic>{
    "profile": v90_bazi_zpqz_zpqzLuckPolicy,
    "timeKnown": $timeKnown,
    "dayMaster": get(get($natal, "day"), keyOf(0)),
    "natalMonthBranch": get(get($natal, "month"), keyOf(1)),
    "natalExposedStems": callFn(v90_bazi_zpqz_unique, <dynamic>[
      invoke($exposed, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "stem");
        },
      ]),
    ]),
    "luckPillar": $luckPillar,
    "luckStem": get($luck, "stem"),
    "luckBranch": get($luck, "branch"),
    "luckHiddenStems": get($luck, "hiddenStems"),
    "hiddenActivations": $hiddenActivations,
    "rootWitnesses": $rootWitnesses,
    "luckPairs": $luckPairs,
    "groupWitnesses": $groupWitnesses,
    "newExposureOrigins": $newExposureOrigins,
    "sourceNewExposures": $sourceNewExposures,
    "kangExposureContext": $kangExposureContext,
    "yaoExposureContext": $yaoExposureContext,
    "zhaoXinChouPrintedMeeting": $zhaoXinChouPrintedMeeting,
    "sourceExposureProfile": "zpqz-month-and-named-exposure-v2",
    "yinLuckJoinsMonthHai": $yinLuckJoinsMonthHai,
    "sealReturnPairs": $sealReturnPairs,
    "hasMatchingSealReturnClash": (truth(relation(get($sealReturnPairs, "length"), ">", 0))
        ? true
        : (truth($timeKnown) ? false : absent)),
    "crossLayerRoots": $crossLayerRoots,
    "crossLayerRootReview": $crossLayerRootReview,
    "crossLayerRootReviewComplete": callFn(booleanFn, <dynamic>[$crossLayerRootReview]),
    "haiRoles": $haiRoles,
    "sourceRootOrders": $sourceRootOrders,
    "rootChoice": $rootChoice,
    "hasPrintedYinWuComparison": callFn(booleanFn, <dynamic>[maybeGet($rootChoice, "arrivingWu")]),
    "hasCrossLayerRoot": (truth(get($crossLayerRoots, "length")) ? true : (truth($timeKnown) ? false : absent)),
    "hasNewlyExposedStem": (truth(get($newlyExposed, "length")) ? true : (truth($timeKnown) ? false : absent)),
    "hasLuckCombination":
        ((truth(
              invoke($luckPairs, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "kind") == "六合");
                },
              ]),
            ) ||
            truth(
              invoke($groupWitnesses, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "completedByLuck") == true);
                },
              ]),
            ))
        ? true
        : (truth($timeKnown) ? false : absent)),
    "sourceTwoBranchMeetings": $sourceTwoBranchMeetings,
    "sourceMeetingProfile": "zpqz-two-branch-meeting-locators-v3",
    "hasSourceTwoBranchMeeting": (truth(get($sourceTwoBranchMeetings, "length"))
        ? true
        : (truth($timeKnown) ? false : absent)),
    "woodComplete": maybeGet($wood, "complete"),
    "woodCompletedByLuck": maybeGet($wood, "completedByLuck"),
    "woodMissingBranches": (truth($timeKnown) ? maybeGet($wood, "missingBranches") : absent),
    "jiAtWei": $jiAtWei,
    "renHaiOfficerRoute": $renHaiOfficerRoute,
    "renHaiOfficerContext": $renHaiOfficerContext,
    "renHaiYinWoodContact": (truth($timeKnown) ? ($renHaiYinWoodContact == true) : absent),
    "renHaiMaoWoodContact": (truth($timeKnown) ? ($renHaiMaoWoodContact == true) : absent),
    "effectTiming": "source-five-year-unresolved",
  };
  return absent;
}
