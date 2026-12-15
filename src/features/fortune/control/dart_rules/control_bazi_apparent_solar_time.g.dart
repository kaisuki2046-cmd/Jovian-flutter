// GENERATED from src/features/fortune/control/bazi-apparent-solar-time.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v84_bazi_apparent_solar_time_hourMs = 3600000;
dynamic v84_bazi_apparent_solar_time_dayMs = (24 * v84_bazi_apparent_solar_time_hourMs);
dynamic v84_bazi_apparent_solar_time_fateClearSolarDayPolicy = "fateclear-apparent-solar-23h-archive-longitude-v1";
dynamic v84_bazi_apparent_solar_time_apparentSolarEpoch(dynamic self, List argv) {
  dynamic $at = arg(argv, 0);
  dynamic $longitude = arg(argv, 1);
  dynamic $time = construct(dateFn, <dynamic>[$at]);
  dynamic $equator = callFn(v3_astronomy_EquatorFromVector, <dynamic>[
    callFn(v3_astronomy_RotateVector, <dynamic>[
      callFn(v3_astronomy_Rotation_EQJ_EQD, <dynamic>[$time]),
      callFn(v3_astronomy_GeoVector, <dynamic>[get(v3_astronomy_Body, "Sun"), $time, true]),
    ]),
  ]);
  dynamic $utcHour =
      (($at -
          (invoke(mathClass, "floor", <dynamic>[($at / v84_bazi_apparent_solar_time_dayMs)]) *
              v84_bazi_apparent_solar_time_dayMs)) /
      v84_bazi_apparent_solar_time_hourMs);
  dynamic $difference =
      ((plus(12, callFn(v3_astronomy_SiderealTime, <dynamic>[$time])) - get($equator, "ra")) - $utcHour);
  dynamic $equationOfTime = ($difference - (24 * invoke(mathClass, "floor", <dynamic>[(plus($difference, 12) / 24)])));
  return plus($at, (plus(($longitude / 15), $equationOfTime) * v84_bazi_apparent_solar_time_hourMs));
  return absent;
}

dynamic v84_bazi_apparent_solar_time_solarBoundary(dynamic self, List argv) {
  dynamic $target = arg(argv, 0);
  dynamic $longitude = arg(argv, 1);
  dynamic $mean = ($target - (($longitude / 15) * v84_bazi_apparent_solar_time_hourMs));
  dynamic $low = invoke(mathClass, "floor", <dynamic>[($mean - v84_bazi_apparent_solar_time_hourMs)]);
  dynamic $high = invoke(mathClass, "ceil", <dynamic>[plus($mean, v84_bazi_apparent_solar_time_hourMs)]);
  while (truth(relation(($high - $low), ">", 1))) {
    dynamic $middle = invoke(mathClass, "floor", <dynamic>[(plus($low, $high) / 2)]);
    if (truth(
      relation(callFn(v84_bazi_apparent_solar_time_apparentSolarEpoch, <dynamic>[$middle, $longitude]), ">=", $target),
    )) {
      ($high = $middle);
    } else {
      ($low = $middle);
    }
  }
  return $high;
  return absent;
}

dynamic v84_bazi_apparent_solar_time_fateClearSolarDays(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $longitude = arg(argv, 1);
  if ((!truth(invoke(numberFn, "isFinite", <dynamic>[$longitude])) ||
      truth(relation(invoke(mathClass, "abs", <dynamic>[$longitude]), ">", 180)))) {
    return <dynamic>[];
  }
  dynamic $day = invoke(mathClass, "floor", <dynamic>[
    (plus(
          callFn(v84_bazi_apparent_solar_time_apparentSolarEpoch, <dynamic>[get($window, "start"), $longitude]),
          v84_bazi_apparent_solar_time_hourMs,
        ) /
        v84_bazi_apparent_solar_time_dayMs),
  ]);
  dynamic $solarStart = callFn(v84_bazi_apparent_solar_time_solarBoundary, <dynamic>[
    (($day * v84_bazi_apparent_solar_time_dayMs) - v84_bazi_apparent_solar_time_hourMs),
    $longitude,
  ]);
  dynamic $days = <dynamic>[];
  while (truth(relation($solarStart, "<", get($window, "end")))) {
    dynamic $solarEnd = callFn(v84_bazi_apparent_solar_time_solarBoundary, <dynamic>[
      ((plus($day, 1) * v84_bazi_apparent_solar_time_dayMs) - v84_bazi_apparent_solar_time_hourMs),
      $longitude,
    ]);
    dynamic $noon = plus(($day * v84_bazi_apparent_solar_time_dayMs), (12 * v84_bazi_apparent_solar_time_hourMs));
    dynamic $start = invoke(mathClass, "max", <dynamic>[get($window, "start"), $solarStart]);
    dynamic $end = invoke(mathClass, "min", <dynamic>[get($window, "end"), $solarEnd]);
    if (truth(relation($start, "<", $end))) {
      invoke($days, "push", <dynamic>[
        <String, dynamic>{
          "start": $start,
          "end": $end,
          "solarStart": $solarStart,
          "solarEnd": $solarEnd,
          "solarDate": invoke(
            invoke(construct(dateFn, <dynamic>[$noon]), "toISOString", <dynamic>[]),
            "slice",
            <dynamic>[0, 10],
          ),
          "pillar": invoke(
            callFn(v17_fortune_calendar_lunarAtCivilClock, <dynamic>[$noon]),
            "getDayInGanZhiExact",
            <dynamic>[],
          ),
        },
      ]);
    }
    ($day = plus($day, 1));
    ($solarStart = $solarEnd);
  }
  return $days;
  return absent;
}
