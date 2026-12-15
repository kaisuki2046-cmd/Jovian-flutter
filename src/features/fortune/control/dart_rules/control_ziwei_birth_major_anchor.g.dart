// GENERATED from src/features/fortune/control/ziwei-birth-major-anchor.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v29_ziwei_birth_major_anchor_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v29_ziwei_birth_major_anchor_bureauNumbers = <String, dynamic>{
  "水二局": 2,
  "木三局": 3,
  "金四局": 4,
  "土五局": 5,
  "火六局": 6,
};
dynamic v29_ziwei_birth_major_anchor_quanshuZiweiBirthAnchorProof = "quanshu-natal-ziwei-bureau-lunar-day-v1";
dynamic v29_ziwei_birth_major_anchor_verifiedLunarBirthDay(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $solar = invoke(
    RegExp("^(\\d{4})-(\\d{1,2})-(\\d{1,2})\$", caseSensitive: true, unicode: true),
    "exec",
    <dynamic>[get($natal, "solarDate")],
  );
  if (!truth($solar)) {
    return absent;
  }
  final temp1 = valuesOf(invoke(invoke($solar, "slice", <dynamic>[1]), "map", <dynamic>[numberFn])).toList();
  dynamic $year = arg(temp1, 0);
  dynamic $month = arg(temp1, 1);
  dynamic $day = arg(temp1, 2);
  dynamic $civilDay = construct(dateFn, <dynamic>[
    invoke(dateFn, "UTC", <dynamic>[$year, ($month - 1), $day]),
  ]);
  if (((truth((invoke($civilDay, "getUTCFullYear", <dynamic>[]) != $year)) ||
          truth((plus(invoke($civilDay, "getUTCMonth", <dynamic>[]), 1) != $month))) ||
      truth((invoke($civilDay, "getUTCDate", <dynamic>[]) != $day)))) {
    return absent;
  }
  dynamic $lunar = callFn(v17_fortune_calendar_lunarAtCivilClock, <dynamic>[invoke($civilDay, "getTime", <dynamic>[])]);
  dynamic $archive = get(get($natal, "rawDates"), "lunarDate");
  return (((truth((invoke($lunar, "getYear", <dynamic>[]) == get($archive, "lunarYear"))) &&
              truth(
                (invoke($lunar, "getMonth", <dynamic>[]) ==
                    (truth(get($archive, "isLeap")) ? (-get($archive, "lunarMonth")) : get($archive, "lunarMonth"))),
              )) &&
          truth((invoke($lunar, "getDay", <dynamic>[]) == get($archive, "lunarDay"))))
      ? get($archive, "lunarDay")
      : absent);
  return absent;
}

dynamic v29_ziwei_birth_major_anchor_quanshuZiweiBirthAnchor(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $verifiedLifeBureau = arg(argv, 1);
  dynamic $bureau = (truth($verifiedLifeBureau)
      ? get(v29_ziwei_birth_major_anchor_bureauNumbers, keyOf($verifiedLifeBureau))
      : absent);
  if (truth(($bureau == absent))) {
    return absent;
  }
  dynamic $day = callFn(v29_ziwei_birth_major_anchor_verifiedLunarBirthDay, <dynamic>[$natal]);
  if (truth(($day == absent))) {
    return absent;
  }
  dynamic $quotient = invoke(mathClass, "ceil", <dynamic>[($day / $bureau)]);
  dynamic $remainder = (($quotient * $bureau) - $day);
  dynamic $fromYin = plus(($quotient - 1), (truth((remainder($remainder, 2) == 0)) ? $remainder : (-$remainder)));
  return get(
    v29_ziwei_birth_major_anchor_branches,
    keyOf(
      remainder(plus(plus(invoke(v29_ziwei_birth_major_anchor_branches, "indexOf", <dynamic>["寅"]), $fromYin), 12), 12),
    ),
  );
  return absent;
}

dynamic v29_ziwei_birth_major_anchor_quanshuBirthAnchoredMajorPositions(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $verifiedLifeBureau = arg(argv, 1);
  dynamic $archiveMajor = arg(argv, 2);
  dynamic $positions = callFn(v30_ziwei_quanshu_quanshuVerifiedMajorPositions, <dynamic>[$archiveMajor]);
  dynamic $expected = callFn(v29_ziwei_birth_major_anchor_quanshuZiweiBirthAnchor, <dynamic>[
    $natal,
    $verifiedLifeBureau,
  ]);
  dynamic $archived = invoke($positions, "get", <dynamic>["紫微"]);
  dynamic $ziweiBirthAnchorVerified = ((truth(($expected == absent)) || truth(($archived == absent)))
      ? absent
      : ($archived == $expected));
  return <String, dynamic>{
    "positions": (truth(($ziweiBirthAnchorVerified == true)) ? $positions : construct(mapFn, <dynamic>[])),
    "ziweiBirthAnchorVerified": $ziweiBirthAnchorVerified,
  };
  return absent;
}
