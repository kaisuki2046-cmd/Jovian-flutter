// GENERATED from src/features/fortune/control/ziwei-kongjie.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v34_ziwei_kongjie_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v34_ziwei_kongjie_mod = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return remainder(plus(remainder($value, 12), 12), 12);
};
dynamic v34_ziwei_kongjie_stars = (dynamic self, List argv) {
  dynamic $palace = arg(argv, 0);
  return <dynamic>[
    ...valuesOf(get($palace, "majorStars")),
    ...valuesOf(get($palace, "minorStars")),
    ...valuesOf(get($palace, "adjectiveStars")),
  ];
};
dynamic v34_ziwei_kongjie_quanshuKongJiePolicy = <String, dynamic>{
  "profile": "quanshu-kongjie-hour-four-flying-v1",
  "placement": "hai-zi-forward-jie-backward-kong",
  "archiveNames": <String, dynamic>{"sourceSky": "地空", "sourceRobbery": "地劫"},
  "annual": "sui-plus2-mourning-minus2-visitor-opposites-tiger-official",
  "calendar": "product-native-lunar-new-year-and-civil-midnight",
  "interpretation": "source-rescue-contact-and-annual-sha-still-unresolved",
};
dynamic v34_ziwei_kongjie_quanshuKongJiePositions(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $basis = callFn(v30_ziwei_quanshu_readQuanshuNatal, <dynamic>[$natal]);
  if (truth((get($basis, "status") != "ready"))) {
    return <String, dynamic>{"ready": false, "reason": get($basis, "status")};
  }
  dynamic $birthHour = get(get(get(get($natal, "rawDates"), "chineseDate"), "hourly"), keyOf(1));
  dynamic $hour = invoke(v34_ziwei_kongjie_branches, "indexOf", <dynamic>[$birthHour]);
  dynamic $skyBranch = get(v34_ziwei_kongjie_branches, keyOf(callFn(v34_ziwei_kongjie_mod, <dynamic>[(11 - $hour)])));
  dynamic $robberyBranch = get(
    v34_ziwei_kongjie_branches,
    keyOf(callFn(v34_ziwei_kongjie_mod, <dynamic>[plus(11, $hour)])),
  );
  dynamic $placementVerified = (dynamic self, List argv) {
    dynamic $name = arg(argv, 0);
    dynamic $branch = arg(argv, 1);
    dynamic $placements = invoke(get($natal, "palaces"), "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $p = arg(argv, 0);
        return invoke(
          invoke(callFn(v34_ziwei_kongjie_stars, <dynamic>[$p]), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $s = arg(argv, 0);
              return (get($s, "name") == $name);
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
    return both(
      both((get($placements, "length") == 1), () => (get($placements, keyOf(0)) == $branch)),
      () =>
          (maybeInvoke(
            maybeGet(
              invoke(get($natal, "palaces"), "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $p = arg(argv, 0);
                  return (get($p, "earthlyBranch") == $branch);
                },
              ]),
              "minorStars",
            ),
            "some",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "name") == $name);
              },
            ],
          ) ==
          true),
    );
    return absent;
  };
  dynamic $skyVerified = callFn($placementVerified, <dynamic>["地空", $skyBranch]);
  dynamic $robberyVerified = callFn($placementVerified, <dynamic>["地劫", $robberyBranch]);
  if (!truth($skyVerified)) {
    return <String, dynamic>{
      "ready": false,
      "reason": "inconsistent_地空",
      "verifiedRobberyBranch": (truth($robberyVerified) ? $robberyBranch : absent),
    };
  }
  if (!truth($robberyVerified)) {
    return <String, dynamic>{"ready": false, "reason": "inconsistent_地劫", "verifiedSkyBranch": $skyBranch};
  }
  return <String, dynamic>{
    "ready": true,
    "birthHour": $birthHour,
    "skyBranch": $skyBranch,
    "robberyBranch": $robberyBranch,
    "modernSkyBranches": invoke(get($natal, "palaces"), "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $p = arg(argv, 0);
        return invoke(
          invoke(callFn(v34_ziwei_kongjie_stars, <dynamic>[$p]), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $s = arg(argv, 0);
              return (get($s, "name") == "天空");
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
    ]),
    "skyRobberyTogether": ($skyBranch == $robberyBranch),
  };
  return absent;
}

dynamic v34_ziwei_kongjie_quanshuFourFlying(dynamic self, List argv) {
  dynamic $lunarYear = arg(argv, 0);
  if (((!truth(invoke(numberFn, "isInteger", <dynamic>[$lunarYear])) || truth(relation($lunarYear, "<", 1))) ||
      truth(relation($lunarYear, ">", 9999)))) {
    throw construct(errorFn, <dynamic>["Invalid source lunar year"]);
  }
  dynamic $year = callFn(v34_ziwei_kongjie_mod, <dynamic>[($lunarYear - 4)]);
  return <String, dynamic>{
    "lunarYear": $lunarYear,
    "yearBranch": get(v34_ziwei_kongjie_branches, keyOf($year)),
    "placements": <dynamic>[
      <String, dynamic>{
        "name": "丧门",
        "branch": get(v34_ziwei_kongjie_branches, keyOf(callFn(v34_ziwei_kongjie_mod, <dynamic>[plus($year, 2)]))),
      },
      <String, dynamic>{
        "name": "吊客",
        "branch": get(v34_ziwei_kongjie_branches, keyOf(callFn(v34_ziwei_kongjie_mod, <dynamic>[($year - 2)]))),
      },
      <String, dynamic>{
        "name": "白虎",
        "branch": get(v34_ziwei_kongjie_branches, keyOf(callFn(v34_ziwei_kongjie_mod, <dynamic>[plus($year, 8)]))),
      },
      <String, dynamic>{
        "name": "官府",
        "branch": get(v34_ziwei_kongjie_branches, keyOf(callFn(v34_ziwei_kongjie_mod, <dynamic>[plus($year, 4)]))),
      },
    ],
  };
  return absent;
}

dynamic v34_ziwei_kongjie_quanshuKongJieCondition(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $palaceIndex = arg(argv, 1);
  dynamic $lunarYear = arg(argv, 2);
  dynamic $basis = callFn(v34_ziwei_kongjie_quanshuKongJiePositions, <dynamic>[$natal]);
  dynamic $palace = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "index") == $palaceIndex);
    },
  ]);
  if ((!truth(get($basis, "ready")) || !truth($palace))) {
    return <String, dynamic>{
      "ready": false,
      "reason": (!truth(get($basis, "ready")) ? get($basis, "reason") : "missing_limit_palace"),
    };
  }
  if (((!truth(invoke(numberFn, "isInteger", <dynamic>[$lunarYear])) || truth(relation($lunarYear, "<", 1))) ||
      truth(relation($lunarYear, ">", 9999)))) {
    return <String, dynamic>{"ready": false, "reason": "invalid_lunar_year"};
  }
  dynamic $annual = callFn(v34_ziwei_kongjie_quanshuFourFlying, <dynamic>[$lunarYear]);
  dynamic $branch = get($palace, "earthlyBranch");
  dynamic $index = invoke(v34_ziwei_kongjie_branches, "indexOf", <dynamic>[$branch]);
  return <String, dynamic>{
    ...fields($basis),
    "profile": get(v34_ziwei_kongjie_quanshuKongJiePolicy, "profile"),
    "palaceIndex": $palaceIndex,
    "branch": $branch,
    "natalName": get($palace, "name"),
    "localSourceVoids": <dynamic>[
      ...valuesOf((truth(($branch == get($basis, "skyBranch"))) ? <dynamic>["天空"] : <dynamic>[])),
      ...valuesOf((truth(($branch == get($basis, "robberyBranch"))) ? <dynamic>["地劫"] : <dynamic>[])),
    ],
    "archivedMajorStarNames": invoke(get($palace, "majorStars"), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $s = arg(argv, 0);
        return get($s, "name");
      },
    ]),
    ...fields($annual),
    "annualAtPalace": invoke(
      invoke(get($annual, "placements"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $s = arg(argv, 0);
          return (get($s, "branch") == $branch);
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $s = arg(argv, 0);
          return get($s, "name");
        },
      ],
    ),
    "annualOpposite": invoke(
      invoke(get($annual, "placements"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $s = arg(argv, 0);
          return (get($s, "branch") ==
              get(v34_ziwei_kongjie_branches, keyOf(callFn(v34_ziwei_kongjie_mod, <dynamic>[plus($index, 6)]))));
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $s = arg(argv, 0);
          return get($s, "name");
        },
      ],
    ),
    "annualTriad": invoke(
      invoke(get($annual, "placements"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $s = arg(argv, 0);
          return invoke(
            <dynamic>[
              get(v34_ziwei_kongjie_branches, keyOf(callFn(v34_ziwei_kongjie_mod, <dynamic>[plus($index, 4)]))),
              get(v34_ziwei_kongjie_branches, keyOf(callFn(v34_ziwei_kongjie_mod, <dynamic>[plus($index, 8)]))),
            ],
            "includes",
            <dynamic>[get($s, "branch")],
          );
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $s = arg(argv, 0);
          return get($s, "name");
        },
      ],
    ),
    "calendarPolicy": get(v34_ziwei_kongjie_quanshuKongJiePolicy, "calendar"),
  };
  return absent;
}
