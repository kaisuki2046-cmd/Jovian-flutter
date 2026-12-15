// GENERATED from src/features/fortune/control/almanac.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v16_almanac_almanacSource = "lunar-javascript@1.7.8";
dynamic v16_almanac_almanacRuleset = "fortune-almanac-beijing-noon-v1";
dynamic v16_almanac_buildAlmanacDay(dynamic self, List argv) {
  dynamic $asOf = arg(argv, 0);
  final temp1 = callFn(v17_fortune_calendar_fortuneReferenceFields, <dynamic>[$asOf]);
  dynamic $date = get(temp1, "date");
  dynamic $lunar = callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[
    invoke(dateFn, "parse", <dynamic>[plus($date, "T12:00:00+08:00")]),
  ]);
  dynamic $activities = (dynamic self, List argv) {
    dynamic $values = arg(argv, 0);
    return <dynamic>[
      ...valuesOf(
        construct(setFn, <dynamic>[
          invoke($values, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $value = arg(argv, 0);
              return both($value, () => ($value != "无"));
            },
          ]),
        ]),
      ),
    ];
  };
  dynamic $yi = callFn($activities, <dynamic>[invoke($lunar, "getDayYi", <dynamic>[])]);
  dynamic $ji = callFn($activities, <dynamic>[invoke($lunar, "getDayJi", <dynamic>[])]);
  return <String, dynamic>{
    "date": $date,
    "timeZone": "Asia/Shanghai",
    "lunarDate": invoke($lunar, "toString", <dynamic>[]),
    "dayPillar": invoke($lunar, "getDayInGanZhi", <dynamic>[]),
    "solarTerm": either(invoke($lunar, "getJieQi", <dynamic>[]), () => null),
    "officer": invoke($lunar, "getZhiXing", <dynamic>[]),
    "yi": $yi,
    "ji": $ji,
    "source": v16_almanac_almanacSource,
    "ruleset": v16_almanac_almanacRuleset,
    "completeness": ((truth(get($yi, "length")) && truth(get($ji, "length"))) ? "complete" : "partial"),
  };
  return absent;
}
