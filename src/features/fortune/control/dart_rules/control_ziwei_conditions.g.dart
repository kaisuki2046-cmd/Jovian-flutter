// GENERATED from src/features/fortune/control/ziwei-conditions.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v113_ziwei_conditions_ziweiConditionVersion = "fortune-ziwei-palace-conditions-v1";
dynamic v113_ziwei_conditions_unique = (dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  return <dynamic>[
    ...valuesOf(construct(setFn, <dynamic>[$values])),
  ];
};
dynamic v113_ziwei_conditions_movingAliases = <String, dynamic>{
  "流马": "天马",
  "运马": "天马",
  "流禄": "禄存",
  "运禄": "禄存",
  "流羊": "擎羊",
  "运羊": "擎羊",
  "流陀": "陀罗",
  "运陀": "陀罗",
  "流昌": "文昌",
  "运昌": "文昌",
  "流曲": "文曲",
  "运曲": "文曲",
  "流魁": "天魁",
  "运魁": "天魁",
  "流钺": "天钺",
  "运钺": "天钺",
  "流鸾": "红鸾",
  "运鸾": "红鸾",
  "流喜": "天喜",
  "运喜": "天喜",
};
dynamic v113_ziwei_conditions_allNames = (dynamic self, List argv) {
  dynamic $palace = arg(argv, 0);
  return callFn(v113_ziwei_conditions_unique, <dynamic>[
    <dynamic>[
      ...valuesOf(
        invoke(get($palace, "natalStars"), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $star = arg(argv, 0);
            return get($star, "name");
          },
        ]),
      ),
      ...valuesOf(
        invoke(fallback(get($palace, "movingStarIds"), () => <dynamic>[]), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $name = arg(argv, 0);
            return fallback(get(v113_ziwei_conditions_movingAliases, keyOf($name)), () => $name);
          },
        ]),
      ),
    ],
  ]);
};
dynamic v113_ziwei_conditions_ziweiPalaceConditions(dynamic self, List argv) {
  dynamic $palace = arg(argv, 0);
  dynamic $palaces = arg(argv, 1);
  dynamic $transformations = arg(argv, 2);
  dynamic $opposite = invoke($palaces, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "index") == get($palace, "oppositeIndex"));
    },
  ]);
  dynamic $triads = invoke($palaces, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(get($palace, "triadIndices"), "includes", <dynamic>[get($row, "index")]);
    },
  ]);
  dynamic $area = <dynamic>[
    get($palace, "index"),
    get($palace, "oppositeIndex"),
    ...valuesOf(get($palace, "triadIndices")),
  ];
  return <String, dynamic>{
    "conditionVersion": v113_ziwei_conditions_ziweiConditionVersion,
    "palaceIndex": get($palace, "index"),
    "branch": get($palace, "branch"),
    "flowName": get($palace, "flowName"),
    "natalName": get($palace, "natalName"),
    "natalStarNames": invoke(get($palace, "natalStars"), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return get($star, "name");
      },
    ]),
    "movingStarNames": fallback(get($palace, "movingStarIds"), () => <dynamic>[]),
    "localStarNames": callFn(v113_ziwei_conditions_allNames, <dynamic>[$palace]),
    "oppositeStarNames": (truth($opposite) ? callFn(v113_ziwei_conditions_allNames, <dynamic>[$opposite]) : absent),
    "triadStarNames": (truth((get($triads, "length") == 2))
        ? callFn(v113_ziwei_conditions_unique, <dynamic>[
            invoke($triads, "flatMap", <dynamic>[v113_ziwei_conditions_allNames]),
          ])
        : absent),
    "surroundingStarNames": ((truth($opposite) && truth((get($triads, "length") == 2)))
        ? callFn(v113_ziwei_conditions_unique, <dynamic>[
            invoke(
              <dynamic>[$palace, $opposite, ...valuesOf($triads)],
              "flatMap",
              <dynamic>[v113_ziwei_conditions_allNames],
            ),
          ])
        : absent),
    "starBrightness": invoke(get($palace, "natalStars"), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return <String, dynamic>{
          "name": get($star, "name"),
          "brightness": either(get($star, "brightness"), () => absent),
        };
      },
    ]),
    "fallenStarNames": invoke(
      invoke(get($palace, "natalStars"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $star = arg(argv, 0);
          return (get($star, "brightness") == "陷");
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $star = arg(argv, 0);
          return get($star, "name");
        },
      ],
    ),
    "brightStarNames": invoke(
      invoke(get($palace, "natalStars"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $star = arg(argv, 0);
          return invoke(
            <dynamic>["庙", "旺", "得", "利"],
            "includes",
            <dynamic>[fallback(get($star, "brightness"), () => "")],
          );
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $star = arg(argv, 0);
          return get($star, "name");
        },
      ],
    ),
    "localNatalTransformations": invoke(
      invoke(get($palace, "natalStars"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $star = arg(argv, 0);
          return get($star, "mutagen");
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $star = arg(argv, 0);
          return plus(plus(get($star, "mutagen"), ":"), get($star, "name"));
        },
      ],
    ),
    "localFlowTransformations": invoke(
      invoke($transformations, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return invoke(get($row, "natalPalaceIndices"), "includes", <dynamic>[get($palace, "index")]);
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return plus(plus(get($row, "kind"), ":"), get($row, "star"));
        },
      ],
    ),
    "surroundingFlowTransformations": invoke(
      invoke($transformations, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return invoke(get($row, "natalPalaceIndices"), "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $index = arg(argv, 0);
              return invoke($area, "includes", <dynamic>[$index]);
            },
          ]);
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return plus(plus(get($row, "kind"), ":"), get($row, "star"));
        },
      ],
    ),
    "yearlySuiqianStar": get($palace, "yearlySuiqianStar"),
    "yearlyJiangqianStar": get($palace, "yearlyJiangqianStar"),
  };
  return absent;
}
