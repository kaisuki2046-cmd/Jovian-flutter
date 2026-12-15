// GENERATED from src/features/fortune/control/ziwei-limit-timing.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v51_ziwei_limit_timing_quanshuLimitTimingPolicy = <String, dynamic>{
  "profile": "quanshu-north-south-limit-halves-v1",
  "decadal": "sixth-native-lunar-year-new-year",
  "minor": "first-day-of-regular-lunar-month-seven-with-leap-month-in-its-namesake-half",
  "verifiedSeats": "nanyang-birth-day-ziwei-anchor-major-sequence-and-source-hour-chang-qu",
  "stars": <String, dynamic>{
    "七杀": "南斗",
    "破军": "北斗",
    "武曲": "北斗",
    "贪狼": "北斗",
    "天同": "南斗",
    "廉贞": "北斗",
    "天梁": "南斗",
    "文曲": "北斗",
    "天机": "南斗",
    "文昌": "南斗",
  },
};
dynamic v51_ziwei_limit_timing_quanshuLimitTiming(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $limits = arg(argv, 1);
  dynamic $window = arg(argv, 2);
  dynamic $frame = arg(argv, 3);
  if (!truth(get($limits, "ready"))) {
    return <dynamic>[];
  }
  final temp1 = $limits;
  dynamic $lunarYear = get(temp1, "lunarYear");
  dynamic $decadalBranch = get(temp1, "decadalBranch");
  dynamic $minorBranch = get(temp1, "minorBranch");
  dynamic $principalPositions = get(temp1, "principalPositions");
  dynamic $birthAnchoredMajorBranches = get(temp1, "birthAnchoredMajorBranches");
  dynamic $ziweiBirthAnchorVerified = get(temp1, "ziweiBirthAnchorVerified");
  dynamic $decade = (truth((get($frame, "decadalIndex") == absent))
      ? absent
      : callFn(v30_ziwei_quanshu_quanshuLimitPhase, <dynamic>[
          $natal,
          get($frame, "decadalIndex"),
          get($frame, "age"),
          get($window, "start"),
        ]));
  dynamic $decadalMidpoint = ((truth(maybeGet($decade, "ready")) && truth((get($decade, "branch") == $decadalBranch)))
      ? invoke(dateFn, "parse", <dynamic>[get($decade, "midpoint")])
      : absent);
  dynamic $minorMidpoint = (truth(($minorBranch == absent))
      ? absent
      : callFn(v30_ziwei_quanshu_quanshuLunarMidnight, <dynamic>[$lunarYear, 7]));
  dynamic $layers = <dynamic>[
    <String, dynamic>{"scope": "decadal", "branch": $decadalBranch, "midpoint": $decadalMidpoint},
    <String, dynamic>{"scope": "minor", "branch": $minorBranch, "midpoint": $minorMidpoint},
  ];
  dynamic $cutoffs = invoke($layers, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp2 = arg(argv, 0);
      dynamic $midpoint = get(temp2, "midpoint");
      return (((truth(($midpoint != absent)) && truth(relation(get($window, "start"), "<", $midpoint))) &&
              truth(relation($midpoint, "<", get($window, "end"))))
          ? <dynamic>[$midpoint]
          : <dynamic>[]);
    },
  ]);
  dynamic $edges = invoke(
    <dynamic>[
      ...valuesOf(
        construct(setFn, <dynamic>[
          <dynamic>[get($window, "start"), ...valuesOf($cutoffs), get($window, "end")],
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
  dynamic $starBranch = (dynamic self, List argv) {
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
  dynamic $roster = invoke(objectClass, "keys", <dynamic>[
    get(v51_ziwei_limit_timing_quanshuLimitTimingPolicy, "stars"),
  ]);
  dynamic $verifiedBranches = construct(mapFn, <dynamic>[
    invoke($roster, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return <dynamic>[
          $star,
          ((truth(($star == "文曲")) || truth(($star == "文昌")))
              ? callFn($starBranch, <dynamic>[$star])
              : get($birthAnchoredMajorBranches, keyOf($star))),
        ];
      },
    ]),
  ]);
  dynamic $unverifiedTimingStars = invoke($roster, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $star = arg(argv, 0);
      return (invoke($verifiedBranches, "get", <dynamic>[$star]) == absent);
    },
  ]);
  return invoke(invoke($edges, "slice", <dynamic>[0, (-1)]), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $start = arg(argv, 0);
      dynamic $index = arg(argv, 1);
      dynamic $end = get($edges, keyOf(plus($index, 1)));
      dynamic $halves = invoke($layers, "map", <dynamic>[
        (dynamic self, List argv) {
          final temp3 = arg(argv, 0);
          dynamic $scope = get(temp3, "scope");
          dynamic $branch = get(temp3, "branch");
          dynamic $midpoint = get(temp3, "midpoint");
          return <String, dynamic>{
            "scope": $scope,
            "branch": $branch,
            "midpoint": (truth(($midpoint == absent))
                ? absent
                : invoke(construct(dateFn, <dynamic>[$midpoint]), "toISOString", <dynamic>[])),
            "half": (truth(($midpoint == absent))
                ? absent
                : (truth(relation($start, "<", $midpoint)) ? "first" : "second")),
          };
        },
      ]);
      dynamic $verifiedSeats = invoke($halves, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $layer = arg(argv, 0);
          dynamic $proof = (truth((get($layer, "scope") == "decadal"))
              ? get($limits, "sourceDecadal")
              : get($limits, "sourceMinor"));
          return ((truth((maybeGet($proof, "verified") == true)) &&
                  truth((get($proof, "branch") == get($layer, "branch"))))
              ? $layer
              : <String, dynamic>{...fields($layer), "branch": absent});
          return absent;
        },
      ]);
      dynamic $starAtHalf = (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        dynamic $branch = arg(argv, 1);
        dynamic $seats = defaultValue(arg(argv, 2), () => $halves);
        dynamic $group = get(get(v51_ziwei_limit_timing_quanshuLimitTimingPolicy, "stars"), keyOf($star));
        dynamic $activeHalf = (truth(($group == "北斗")) ? "first" : "second");
        dynamic $guards = invoke($seats, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $layer = arg(argv, 0);
            return both(($branch != absent), () => (get($layer, "branch") == $branch));
          },
        ]);
        dynamic $matches = invoke($guards, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $layer = arg(argv, 0);
            return (get($layer, "half") == $activeHalf);
          },
        ]);
        dynamic $candidate = (truth(relation(get($matches, "length"), ">", 0))
            ? true
            : ((truth(($branch == absent)) ||
                      truth(
                        invoke($seats, "some", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $layer = arg(argv, 0);
                            return either(
                              (get($layer, "branch") == absent),
                              () => both((get($layer, "branch") == $branch), () => (get($layer, "half") == absent)),
                            );
                          },
                        ]),
                      ))
                  ? absent
                  : false));
        return <String, dynamic>{
          "star": $star,
          "group": $group,
          "branch": $branch,
          "activeScopes": invoke($matches, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $layer = arg(argv, 0);
              return get($layer, "scope");
            },
          ]),
          "candidate": $candidate,
        };
        return absent;
      };
      dynamic $verifiedAtHalf = (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return callFn($starAtHalf, <dynamic>[
          $star,
          invoke($verifiedBranches, "get", <dynamic>[$star]),
          $verifiedSeats,
        ]);
      };
      dynamic $qisha = callFn($starAtHalf, <dynamic>[
        "七杀",
        callFn($starBranch, <dynamic>["七杀"]),
      ]);
      dynamic $pojun = callFn($starAtHalf, <dynamic>[
        "破军",
        callFn($starBranch, <dynamic>["破军"]),
      ]);
      dynamic $verifiedQisha = callFn($verifiedAtHalf, <dynamic>["七杀"]);
      dynamic $verifiedPojun = callFn($verifiedAtHalf, <dynamic>["破军"]);
      final temp4 = get($limits, "qishaTianfu");
      dynamic $qishaBranch = get(temp4, "qishaBranch");
      dynamic $tianfuBranch = get(temp4, "tianfuBranch");
      dynamic $qishaTianfuRelation = get(temp4, "relation");
      dynamic $qishaTianfuActiveCandidate =
          ((truth((get($verifiedQisha, "candidate") == false)) ||
              (truth(($qishaTianfuRelation != absent)) && truth(($qishaTianfuRelation != "冲"))))
          ? false
          : ((truth((get($verifiedQisha, "candidate") == true)) && truth(($qishaTianfuRelation == "冲")))
                ? true
                : absent));
      dynamic $qishaTianfuActiveWitness = (truth(($qishaTianfuActiveCandidate == true))
          ? <String, dynamic>{
              "qishaBranch": $qishaBranch,
              "tianfuBranch": $tianfuBranch,
              "guardScopes": get($verifiedQisha, "activeScopes"),
            }
          : absent);
      dynamic $wuqu = callFn($verifiedAtHalf, <dynamic>["武曲"]);
      dynamic $tanlang = callFn($verifiedAtHalf, <dynamic>["贪狼"]);
      dynamic $tiantong = callFn($verifiedAtHalf, <dynamic>["天同"]);
      dynamic $lianzhen = callFn($verifiedAtHalf, <dynamic>["廉贞"]);
      dynamic $tianliang = callFn($verifiedAtHalf, <dynamic>["天梁"]);
      dynamic $wenqu = callFn($verifiedAtHalf, <dynamic>["文曲"]);
      dynamic $tianji = callFn($verifiedAtHalf, <dynamic>["天机"]);
      return <String, dynamic>{
        "start": $start,
        "end": $end,
        "data": <String, dynamic>{
          "profile": get(v51_ziwei_limit_timing_quanshuLimitTimingPolicy, "profile"),
          "lunarYear": $lunarYear,
          "halves": $halves,
          "qisha": $qisha,
          "pojun": $pojun,
          "qishaPhaseCandidate": get($qisha, "candidate"),
          "pojunPhaseCandidate": get($pojun, "candidate"),
          "limitPlacementProof": v32_ziwei_growth_stages_quanshuLimitPlacementProof,
          "starPlacementProof": get($limits, "starPlacementProof"),
          "sourceDecadalVerified": maybeGet(get($limits, "sourceDecadal"), "verified"),
          "sourceMinorVerified": maybeGet(get($limits, "sourceMinor"), "verified"),
          "ziweiBirthAnchorVerified": $ziweiBirthAnchorVerified,
          "unverifiedTimingStars": $unverifiedTimingStars,
          "verifiedStarTimings": <dynamic>[
            $verifiedQisha,
            $verifiedPojun,
            $wuqu,
            $tanlang,
            $tiantong,
            $lianzhen,
            $tianliang,
            $wenqu,
            $tianji,
            callFn($verifiedAtHalf, <dynamic>["文昌"]),
          ],
          "qishaVerifiedPhaseCandidate": get($verifiedQisha, "candidate"),
          "wuquPhaseCandidate": get($wuqu, "candidate"),
          "tanlangPhaseCandidate": get($tanlang, "candidate"),
          "qishaTianfuActiveCandidate": $qishaTianfuActiveCandidate,
          "qishaTianfuActiveWitness": $qishaTianfuActiveWitness,
          "tiantongPhaseCandidate": get($tiantong, "candidate"),
          "lianzhenPhaseCandidate": get($lianzhen, "candidate"),
          "tianjiPhaseCandidate": get($tianji, "candidate"),
          "tianliangPhaseCandidate": get($tianliang, "candidate"),
          "wenquPhaseCandidate": get($wenqu, "candidate"),
        },
      };
      return absent;
    },
  ]);
  return absent;
}
