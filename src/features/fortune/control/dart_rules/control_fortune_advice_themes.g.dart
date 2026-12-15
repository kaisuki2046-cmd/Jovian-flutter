// GENERATED from src/features/fortune/control/fortune-advice-themes.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v21_fortune_advice_themes_adviceElements = <dynamic>["木", "火", "土", "金", "水"];
dynamic v21_fortune_advice_themes_adviceSigns = <dynamic>[
  "白羊",
  "金牛",
  "双子",
  "巨蟹",
  "狮子",
  "处女",
  "天秤",
  "天蝎",
  "射手",
  "摩羯",
  "水瓶",
  "双鱼",
];
dynamic v21_fortune_advice_themes_adviceLifeStars = <dynamic>[
  "紫微",
  "天机",
  "太阳",
  "武曲",
  "天同",
  "廉贞",
  "天府",
  "太阴",
  "贪狼",
  "巨门",
  "天相",
  "天梁",
  "七杀",
  "破军",
];
dynamic v21_fortune_advice_themes_common(dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  final temp1 = valuesOf($values).toList();
  dynamic $first = arg(temp1, 0);
  return ((truth($first) &&
          truth(
            invoke($values, "every", <dynamic>[
              (dynamic self, List argv) {
                dynamic $value = arg(argv, 0);
                return ($value == $first);
              },
            ]),
          ))
      ? $first
      : absent);
  return absent;
}

dynamic v21_fortune_advice_themes_extractFortuneAdviceThemes(dynamic self, List argv) {
  dynamic $chart = arg(argv, 0);
  dynamic $dayStem = (truth((maybeGet(get($chart, "bazi"), "rulesetVersion") == "utc8-jie-local-civil-late-zi-next-v1"))
      ? callFn(v21_fortune_advice_themes_common, <dynamic>[
          invoke(get(get($chart, "bazi"), "rawResult"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return maybeGet(get($row, "day"), keyOf(0));
            },
          ]),
        ])
      : absent);
  dynamic $stemIndex = (truth($dayStem) ? invoke("甲乙丙丁戊己庚辛壬癸", "indexOf", <dynamic>[$dayStem]) : (-1));
  dynamic $element = (truth(relation($stemIndex, "<", 0))
      ? absent
      : get(v21_fortune_advice_themes_adviceElements, keyOf(invoke(mathClass, "floor", <dynamic>[($stemIndex / 2)]))));
  dynamic $sign = (truth((maybeGet(get($chart, "western"), "rulesetVersion") == "tropical-whole-sign-v1"))
      ? callFn(v21_fortune_advice_themes_common, <dynamic>[
          invoke(get(get($chart, "western"), "rawResult"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              dynamic $sun = invoke(get($row, "positions"), "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $position = arg(argv, 0);
                  return (get($position, "planet") == "Sun");
                },
              ]);
              return ((truth($sun) && truth(invoke(numberFn, "isFinite", <dynamic>[get($sun, "longitude")])))
                  ? get(
                      v21_fortune_advice_themes_adviceSigns,
                      keyOf(
                        invoke(mathClass, "floor", <dynamic>[
                          (remainder(plus(remainder(get($sun, "longitude"), 360), 360), 360) / 30),
                        ]),
                      ),
                    )
                  : absent);
              return absent;
            },
          ]),
        ])
      : absent);
  dynamic $lifeStar =
      ((truth(get($chart, "timeKnown")) &&
          truth(
            (maybeGet(get($chart, "ziwei"), "rulesetVersion") == "standard-new-year-leap-split-late-zi-current-v1"),
          ))
      ? callFn(v21_fortune_advice_themes_common, <dynamic>[
          invoke(get(get($chart, "ziwei"), "rawResult"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return maybeGet(
                maybeGet(
                  maybeGet(
                    invoke(get($row, "palaces"), "find", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $palace = arg(argv, 0);
                        return (get($palace, "name") == "命宫");
                      },
                    ]),
                    "majorStars",
                  ),
                  keyOf(0),
                ),
                "name",
              );
            },
          ]),
        ])
      : absent);
  return <String, dynamic>{
    "element": $element,
    "sign": $sign,
    "lifeStar":
        ((truth($lifeStar) &&
            truth(invoke(v21_fortune_advice_themes_adviceLifeStars, "includes", <dynamic>[$lifeStar])))
        ? $lifeStar
        : absent),
  };
  return absent;
}
