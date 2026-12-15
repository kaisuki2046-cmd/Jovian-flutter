// GENERATED from src/features/fortune/control/ziwei-verse-seats.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v42_ziwei_verse_seats_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v42_ziwei_verse_seats_seats = <String, dynamic>{
  "太阳": <dynamic>["陷", "陷", "旺", "庙", "旺", "旺", "旺", "得地", "得地", "和平", "陷", "陷"],
  "武曲": <dynamic>["旺", "庙", "得地", "利益", "庙", "和平", "旺", "庙", "得地", "利益", "庙", "和平"],
  "破军": <dynamic>["庙", "旺", "得地", "陷", "旺", absent, "庙", "旺", "得地", "陷", "旺", absent],
};
dynamic v42_ziwei_verse_seats_quanshuVersePolicy = <String, dynamic>{
  "profile": "quanshu-sun-wuqu-pojun-verse-v1",
  "brightness": "volume2-explicit-star-paragraphs-separate-from-volume3-summary",
  "solarPhase": "volume1-yuchan-explicit-seats-not-poem-darkness-definition",
  "contacts": "same-opposite-trine-adjacent-separate-no-fixed-encounter-range",
  "limits": "one-actual-focus-and-partner-at-same-time-not-both-required-to-meet-star",
  "transformations": "natal-source-table-only-no-implied-annual-or-limit-emitter",
};
dynamic v42_ziwei_verse_seats_quanshuVerseSeat(dynamic self, List argv) {
  dynamic $star = arg(argv, 0);
  dynamic $branch = arg(argv, 1);
  if (((!truth(get(v42_ziwei_verse_seats_seats, keyOf($star))) || truth((get($branch, "length") != 1))) ||
      !truth(invoke(v42_ziwei_verse_seats_branches, "includes", <dynamic>[$branch])))) {
    throw construct(errorFn, <dynamic>["Invalid Quanshu verse seat"]);
  }
  dynamic $verseGrade = get(
    get(v42_ziwei_verse_seats_seats, keyOf($star)),
    keyOf(invoke(v42_ziwei_verse_seats_branches, "indexOf", <dynamic>[$branch])),
  );
  dynamic $summaryGrade = callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>[$star, $branch]);
  dynamic $solarPhase = (truth(($star == "太阳"))
      ? maybeGet(
          invoke(
            <dynamic>[
              <String, dynamic>{"seats": "寅卯", "name": "初升"},
              <String, dynamic>{"seats": "辰巳", "name": "升殿"},
              <String, dynamic>{"seats": "午", "name": "中天"},
              <String, dynamic>{"seats": "未申", "name": "偏垣"},
              <String, dynamic>{"seats": "酉", "name": "西没"},
              <String, dynamic>{"seats": "戌亥子", "name": "失辉"},
            ],
            "find",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return invoke(get($row, "seats"), "includes", <dynamic>[$branch]);
              },
            ],
          ),
          "name",
        )
      : absent);
  return <String, dynamic>{
    "star": $star,
    "branch": $branch,
    "verseGrade": $verseGrade,
    "summaryGrade": $summaryGrade,
    "solarPhase": $solarPhase,
    "gradeAgreement": ((truth(($verseGrade != absent)) && truth(($summaryGrade != absent)))
        ? ($verseGrade == $summaryGrade)
        : absent),
  };
  return absent;
}
