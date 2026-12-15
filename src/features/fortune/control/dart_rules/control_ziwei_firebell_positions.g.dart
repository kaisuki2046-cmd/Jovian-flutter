// GENERATED from src/features/fortune/control/ziwei-firebell-positions.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v31_ziwei_firebell_positions_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v31_ziwei_firebell_positions_birthGroups = <dynamic>[
  <String, dynamic>{"years": "寅午戌", "quanshu": "丑卯", "jielan": "丑卯"},
  <String, dynamic>{"years": "申子辰", "quanshu": "寅戌", "jielan": "寅戌"},
  <String, dynamic>{"years": "巳酉丑", "quanshu": "卯戌", "jielan": "戌卯"},
  <String, dynamic>{"years": "亥卯未", "quanshu": "酉戌", "jielan": "酉戌"},
];
dynamic v31_ziwei_firebell_positions_jielanFireBellProfile = "jielan-named-firebell-hour-v1";
dynamic v31_ziwei_firebell_positions_quanshuFixedFireBellProfile = "quanshu-nanyangtang-fixed-firebell-v1";
dynamic v31_ziwei_firebell_positions_archivedFireBellPlacementProof = "quanshu-archive-firebell-helper-layer-v1";
dynamic v31_ziwei_firebell_positions_birthGroup(dynamic self, List argv) {
  dynamic $birthYearBranch = arg(argv, 0);
  if ((truth((get($birthYearBranch, "length") != 1)) ||
      !truth(invoke(v31_ziwei_firebell_positions_branches, "includes", <dynamic>[$birthYearBranch])))) {
    throw construct(errorFn, <dynamic>["Invalid fire/bell birth-year branch"]);
  }
  return invoke(v31_ziwei_firebell_positions_birthGroups, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(get($row, "years"), "includes", <dynamic>[$birthYearBranch]);
    },
  ]);
  return absent;
}

dynamic v31_ziwei_firebell_positions_namedPair(dynamic self, List argv) {
  dynamic $pair = arg(argv, 0);
  return <dynamic>[
    <String, dynamic>{"star": "火星", "branch": get($pair, keyOf(0))},
    <String, dynamic>{"star": "铃星", "branch": get($pair, keyOf(1))},
  ];
  return absent;
}

dynamic v31_ziwei_firebell_positions_quanshuFireBellAnchors(dynamic self, List argv) {
  dynamic $birthYearBranch = arg(argv, 0);
  dynamic $group = callFn(v31_ziwei_firebell_positions_birthGroup, <dynamic>[$birthYearBranch]);
  return <String, dynamic>{
    "birthGroup": get($group, "years"),
    "sourcePair": <dynamic>[...valuesOf(get($group, "quanshu"))],
    "engineNamedAnchors": callFn(v31_ziwei_firebell_positions_namedPair, <dynamic>[get($group, "quanshu")]),
  };
  return absent;
}

dynamic v31_ziwei_firebell_positions_readQuanshuArchivedFireBell(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $birthYearBranch = arg(argv, 1);
  dynamic $birthHour = arg(argv, 2);
  dynamic $anchors = callFn(v31_ziwei_firebell_positions_quanshuFireBellAnchors, <dynamic>[$birthYearBranch]);
  dynamic $quanshuFixedFireBell = get($anchors, "engineNamedAnchors");
  if ((truth((get($birthHour, "length") != 1)) ||
      !truth(invoke(v31_ziwei_firebell_positions_branches, "includes", <dynamic>[$birthHour])))) {
    throw construct(errorFn, <dynamic>["Invalid fire/bell birth-hour branch"]);
  }
  dynamic $hour = invoke(v31_ziwei_firebell_positions_branches, "indexOf", <dynamic>[$birthHour]);
  dynamic $advanceFromZi = (dynamic self, List argv) {
    dynamic $rows = arg(argv, 0);
    return invoke($rows, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          "branch": get(
            v31_ziwei_firebell_positions_branches,
            keyOf(
              remainder(
                plus(invoke(v31_ziwei_firebell_positions_branches, "indexOf", <dynamic>[get($row, "branch")]), $hour),
                12,
              ),
            ),
          ),
        };
      },
    ]);
  };
  dynamic $archivedFireBell = callFn($advanceFromZi, <dynamic>[get($anchors, "engineNamedAnchors")]);
  dynamic $jielanAnchors = callFn(v31_ziwei_firebell_positions_namedPair, <dynamic>[
    get(callFn(v31_ziwei_firebell_positions_birthGroup, <dynamic>[$birthYearBranch]), "jielan"),
  ]);
  dynamic $jielanFireBell = callFn($advanceFromZi, <dynamic>[$jielanAnchors]);
  dynamic $verifiedArchivedFireBell = invoke($archivedFireBell, "map", <dynamic>[
    (dynamic self, List argv) {
      final temp1 = arg(argv, 0);
      dynamic $star = get(temp1, "star");
      dynamic $branch = get(temp1, "branch");
      dynamic $positions = invoke(get($natal, "palaces"), "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $palace = arg(argv, 0);
          return invoke(
            invoke(
              <dynamic>[
                ...valuesOf(get($palace, "majorStars")),
                ...valuesOf(get($palace, "minorStars")),
                ...valuesOf(get($palace, "adjectiveStars")),
              ],
              "filter",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "name") == $star);
                },
              ],
            ),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                return get($palace, "earthlyBranch");
              },
            ],
          );
        },
      ]);
      dynamic $inMinorLayer = maybeInvoke(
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
      );
      return <String, dynamic>{
        "star": $star,
        "branch":
            (((truth((get($positions, "length") == 1)) && truth((get($positions, keyOf(0)) == $branch))) &&
                truth($inMinorLayer))
            ? $branch
            : absent),
      };
      return absent;
    },
  ]);
  dynamic $inconsistentStar = maybeGet(
    invoke($verifiedArchivedFireBell, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "branch") == absent);
      },
    ]),
    "star",
  );
  return <String, dynamic>{
    "anchors": $anchors,
    "archivedFireBell": $archivedFireBell,
    "verifiedArchivedFireBell": $verifiedArchivedFireBell,
    "inconsistentStar": $inconsistentStar,
    "jielanAnchors": $jielanAnchors,
    "jielanFireBell": $jielanFireBell,
    "quanshuFixedFireBell": $quanshuFixedFireBell,
  };
  return absent;
}
