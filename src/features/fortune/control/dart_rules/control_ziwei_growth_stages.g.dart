// GENERATED from src/features/fortune/control/ziwei-growth-stages.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v32_ziwei_growth_stages_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v32_ziwei_growth_stages_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v32_ziwei_growth_stages_bureaus = <String, dynamic>{"水": "水二局", "木": "木三局", "金": "金四局", "土": "土五局", "火": "火六局"};
dynamic v32_ziwei_growth_stages_decadalStartAges = <String, dynamic>{"水二局": 2, "木三局": 3, "金四局": 4, "土五局": 5, "火六局": 6};
dynamic v32_ziwei_growth_stages_growthOrigins = <String, dynamic>{
  "水二局": "申",
  "木三局": "亥",
  "金四局": "巳",
  "土五局": "申",
  "火六局": "寅",
};
dynamic v32_ziwei_growth_stages_phases = <dynamic>["长生", "沐浴", "冠带", "临官", "帝旺", "衰", "病", "死", "墓", "绝", "胎", "养"];
dynamic v32_ziwei_growth_stages_quanshuGrowthProfile = "quanshu-volume-two-bureau-growth-by-gender-v1";
dynamic v32_ziwei_growth_stages_quanshuLimitPlacementProof = "quanshu-bureau-and-source-minor-v1";
dynamic v32_ziwei_growth_stages_quanshuPalaceStem(dynamic self, List argv) {
  dynamic $basis = arg(argv, 0);
  dynamic $palaceIndex = arg(argv, 1);
  return get(
    v32_ziwei_growth_stages_stems,
    keyOf(
      remainder(
        plus(
          plus(
            2,
            (2 * remainder(invoke(v32_ziwei_growth_stages_stems, "indexOf", <dynamic>[get($basis, "birthStem")]), 5)),
          ),
          $palaceIndex,
        ),
        10,
      ),
    ),
  );
  return absent;
}

dynamic v32_ziwei_growth_stages_quanshuLifeBureau(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $basis = arg(argv, 1);
  dynamic $palace = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "index") == get($basis, "lifeIndex"));
    },
  ]);
  dynamic $expectedStem = callFn(v32_ziwei_growth_stages_quanshuPalaceStem, <dynamic>[
    $basis,
    get($basis, "lifeIndex"),
  ]);
  dynamic $lifePalacePillar = (truth((maybeGet($palace, "heavenlyStem") == $expectedStem))
      ? plus($expectedStem, get($basis, "lifeBranch"))
      : absent);
  dynamic $lifePalaceNaYin = (truth($lifePalacePillar)
      ? get(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$lifePalacePillar]), "naYin")
      : absent);
  dynamic $bureau = both(
    $lifePalaceNaYin,
    () => get(v32_ziwei_growth_stages_bureaus, keyOf(invoke($lifePalaceNaYin, "slice", <dynamic>[(-1)]))),
  );
  return <String, dynamic>{
    "lifePalacePillar": $lifePalacePillar,
    "lifePalaceNaYin": $lifePalaceNaYin,
    "verifiedLifeBureau": (truth(($bureau == get($natal, "fiveElementsClass"))) ? $bureau : absent),
  };
  return absent;
}

dynamic v32_ziwei_growth_stages_quanshuDecadalVerification(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $basis = arg(argv, 1);
  dynamic $decadal = arg(argv, 2);
  dynamic $lunarYear = arg(argv, 3);
  dynamic $verifiedLifeBureau = defaultValue(
    arg(argv, 4),
    () => get(callFn(v32_ziwei_growth_stages_quanshuLifeBureau, <dynamic>[$natal, $basis]), "verifiedLifeBureau"),
  );
  if (!truth($decadal)) {
    return absent;
  }
  dynamic $nominalAge = plus(($lunarYear - get($basis, "birthYear")), 1);
  dynamic $firstAge = (truth($verifiedLifeBureau)
      ? get(v32_ziwei_growth_stages_decadalStartAges, keyOf($verifiedLifeBureau))
      : absent);
  dynamic $ordinal =
      ((truth(($firstAge == absent)) ||
          !truth(invoke(<dynamic>["男", "女"], "includes", <dynamic>[get($natal, "gender")])))
      ? absent
      : invoke(mathClass, "floor", <dynamic>[(($nominalAge - $firstAge) / 10)]));
  dynamic $forward =
      (invoke("甲丙戊庚壬", "includes", <dynamic>[get($basis, "birthStem")]) == (get($natal, "gender") == "男"));
  dynamic $verified = ((truth(($firstAge == absent)) || truth(($ordinal == absent)))
      ? absent
      : both(
          both(
            both(
              both(relation($ordinal, ">=", 0), () => relation($ordinal, "<", 12)),
              () =>
                  (get($decadal, "index") ==
                  remainder(plus(plus(get($basis, "lifeIndex"), (truth($forward) ? $ordinal : (-$ordinal))), 12), 12)),
            ),
            () => (maybeGet(maybeGet(get($decadal, "decadal"), "range"), keyOf(0)) == plus($firstAge, (10 * $ordinal))),
          ),
          () => get(
            callFn(v30_ziwei_quanshu_quanshuLimitPhase, <dynamic>[
              $natal,
              get($decadal, "index"),
              $nominalAge,
              callFn(v30_ziwei_quanshu_quanshuLunarMidnight, <dynamic>[$lunarYear, 1]),
            ]),
            "ready",
          ),
        ));
  return <String, dynamic>{"branch": get($decadal, "earthlyBranch"), "verified": $verified};
  return absent;
}

dynamic v32_ziwei_growth_stages_quanshuGrowthAtBranch(dynamic self, List argv) {
  dynamic $bureau = arg(argv, 0);
  dynamic $gender = arg(argv, 1);
  dynamic $branch = arg(argv, 2);
  dynamic $origin = get(v32_ziwei_growth_stages_growthOrigins, keyOf($bureau));
  if ((((!truth($origin) || !truth(invoke(<dynamic>["男", "女"], "includes", <dynamic>[$gender]))) ||
          truth((get($branch, "length") != 1))) ||
      !truth(invoke(v32_ziwei_growth_stages_branches, "includes", <dynamic>[$branch])))) {
    return absent;
  }
  dynamic $direction = (truth(($gender == "男")) ? 1 : (-1));
  dynamic $offset =
      ($direction *
      (invoke(v32_ziwei_growth_stages_branches, "indexOf", <dynamic>[$branch]) -
          invoke(v32_ziwei_growth_stages_branches, "indexOf", <dynamic>[$origin])));
  return <String, dynamic>{
    "profile": v32_ziwei_growth_stages_quanshuGrowthProfile,
    "bureau": $bureau,
    "origin": $origin,
    "direction": (truth(($direction == 1)) ? "顺排" : "逆排"),
    "branch": $branch,
    "phase": get(v32_ziwei_growth_stages_phases, keyOf(remainder(plus($offset, 12), 12))),
  };
  return absent;
}
