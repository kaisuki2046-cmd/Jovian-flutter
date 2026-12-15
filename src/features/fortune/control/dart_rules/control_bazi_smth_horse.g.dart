// GENERATED from src/features/fortune/control/bazi-smth-horse.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v76_bazi_smth_horse_progressRestrictions = <String, dynamic>{
  "丙子": "交神",
  "丁丑": "退神",
  "戊寅": "伏神",
  "辛卯": "交神",
  "壬辰": "退神",
  "癸巳": "伏神",
  "丙午": "交神",
  "丁未": "退神",
  "戊申": "伏神",
  "辛酉": "交神",
  "壬戌": "退神",
  "癸亥": "伏神",
};
dynamic v76_bazi_smth_horse_smthHorseSeatReview(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $seat = arg(argv, 1);
  dynamic $pairs = arg(argv, 2);
  dynamic $voidSources = callFn(v33_bazi_calculation_baziNatalVoidSources, <dynamic>[
    $natal,
    get(get($seat, "pillar"), keyOf(1)),
  ]);
  dynamic $contacts = invoke($pairs, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(get($row, "members"), "includes", <dynamic>[get($seat, "position")]);
    },
  ]);
  return <String, dynamic>{
    ...fields($seat),
    "voidSources": $voidSources,
    "voidCombinations": (truth(get($voidSources, "length"))
        ? invoke($contacts, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "kind") == "六合");
            },
          ])
        : <dynamic>[]),
    "breakContacts": invoke($contacts, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "kind") == "六破");
      },
    ]),
    "progressRestriction": get(v76_bazi_smth_horse_progressRestrictions, keyOf(get($seat, "pillar"))),
  };
  return absent;
}
