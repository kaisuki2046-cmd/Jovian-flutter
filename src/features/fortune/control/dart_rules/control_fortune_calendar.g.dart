// GENERATED from src/features/fortune/control/fortune-calendar.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v17_fortune_calendar_minuteMs = 60000;
dynamic v17_fortune_calendar_hourMs = (60 * v17_fortune_calendar_minuteMs);
dynamic v17_fortune_calendar_dayMs = (24 * v17_fortune_calendar_hourMs);
dynamic v17_fortune_calendar_beijingOffset = (8 * v17_fortune_calendar_hourMs);
dynamic v17_fortune_calendar_fortuneReferenceFields(dynamic self, List argv) {
  dynamic $instant = arg(argv, 0);
  dynamic $local = invoke(
    construct(dateFn, <dynamic>[plus($instant, v17_fortune_calendar_beijingOffset)]),
    "toISOString",
    <dynamic>[],
  );
  return <String, dynamic>{
    "date": invoke($local, "slice", <dynamic>[0, 10]),
    "time": invoke($local, "slice", <dynamic>[11, 16]),
  };
  return absent;
}

dynamic v17_fortune_calendar_lunarAtBeijing(dynamic self, List argv) {
  dynamic $instant = arg(argv, 0);
  return callFn(v17_fortune_calendar_lunarAtCivilClock, <dynamic>[plus($instant, v17_fortune_calendar_beijingOffset)]);
  return absent;
}

dynamic v17_fortune_calendar_lunarAtCivilClock(dynamic self, List argv) {
  dynamic $wallTime = arg(argv, 0);
  dynamic $local = construct(dateFn, <dynamic>[$wallTime]);
  dynamic $lunar = invoke(
    invoke(solarClass, "fromYmdHms", <dynamic>[
      invoke($local, "getUTCFullYear", <dynamic>[]),
      plus(invoke($local, "getUTCMonth", <dynamic>[]), 1),
      invoke($local, "getUTCDate", <dynamic>[]),
      invoke($local, "getUTCHours", <dynamic>[]),
      invoke($local, "getUTCMinutes", <dynamic>[]),
      invoke($local, "getUTCSeconds", <dynamic>[]),
    ]),
    "getLunar",
    <dynamic>[],
  );
  return $lunar;
  return absent;
}

dynamic v17_fortune_calendar_pillarsAt(dynamic self, List argv) {
  dynamic $instant = arg(argv, 0);
  dynamic $lunar = callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[$instant]);
  dynamic $sectTwoLunar = $lunar;
  return <String, dynamic>{
    "year": invoke($lunar, "getYearInGanZhiExact", <dynamic>[]),
    "month": invoke($lunar, "getMonthInGanZhiExact", <dynamic>[]),
    "day": invoke($sectTwoLunar, "getDayInGanZhiExact2", <dynamic>[]),
    "hour": invoke($lunar, "getTimeInGanZhi", <dynamic>[]),
  };
  return absent;
}

dynamic v17_fortune_calendar_calculateFortuneCalendar(dynamic self, List argv) {
  dynamic $fields = arg(argv, 0);
  dynamic $date = invoke(RegExp("^(\\d{4})-(\\d{2})-(\\d{2})\$", caseSensitive: true, unicode: true), "exec", <dynamic>[
    invoke(get($fields, "date"), "trim", <dynamic>[]),
  ]);
  dynamic $time = invoke(
    RegExp("^([01]\\d|2[0-3]):([0-5]\\d)\$", caseSensitive: true, unicode: true),
    "exec",
    <dynamic>[invoke(get($fields, "time"), "trim", <dynamic>[])],
  );
  if ((!truth($date) || !truth($time))) {
    return null;
  }
  final temp1 = valuesOf(invoke(invoke($date, "slice", <dynamic>[1]), "map", <dynamic>[numberFn])).toList();
  dynamic $year = arg(temp1, 0);
  dynamic $month = arg(temp1, 1);
  dynamic $day = arg(temp1, 2);
  final temp2 = valuesOf(invoke(invoke($time, "slice", <dynamic>[1]), "map", <dynamic>[numberFn])).toList();
  dynamic $hour = arg(temp2, 0);
  dynamic $minute = arg(temp2, 1);
  if ((((((truth(relation($year, "<", 1900)) || truth(relation($year, ">", 2099))) ||
                  truth(relation($month, "<", 1))) ||
              truth(relation($month, ">", 12))) ||
          truth(relation($day, "<", 1))) ||
      truth(relation($day, ">", 31)))) {
    return null;
  }
  dynamic $localDay = construct(dateFn, <dynamic>[
    invoke(dateFn, "UTC", <dynamic>[$year, ($month - 1), $day]),
  ]);
  if (truth((invoke($localDay, "getUTCDate", <dynamic>[]) != $day))) {
    return null;
  }
  dynamic $dayStart = (invoke($localDay, "getTime", <dynamic>[]) - v17_fortune_calendar_beijingOffset);
  dynamic $monday =
      ($dayStart - (remainder(plus(invoke($localDay, "getUTCDay", <dynamic>[]), 6), 7) * v17_fortune_calendar_dayMs));
  dynamic $referenceAt = plus(
    plus($dayStart, ($hour * v17_fortune_calendar_hourMs)),
    ($minute * v17_fortune_calendar_minuteMs),
  );
  dynamic $actionAt = plus($dayStart, (plus($hour, 1) * v17_fortune_calendar_hourMs));
  return <String, dynamic>{
    "referencePillars": callFn(v17_fortune_calendar_pillarsAt, <dynamic>[$referenceAt]),
    "actionPillars": callFn(v17_fortune_calendar_pillarsAt, <dynamic>[$actionAt]),
    "windows": <dynamic>[
      <String, dynamic>{
        "period": "year",
        "periodStart": (invoke(dateFn, "UTC", <dynamic>[$year, 0, 1]) - v17_fortune_calendar_beijingOffset),
        "start": $referenceAt,
        "end": (invoke(dateFn, "UTC", <dynamic>[plus($year, 1), 0, 1]) - v17_fortune_calendar_beijingOffset),
      },
      <String, dynamic>{
        "period": "month",
        "periodStart": (invoke(dateFn, "UTC", <dynamic>[$year, ($month - 1), 1]) - v17_fortune_calendar_beijingOffset),
        "start": $referenceAt,
        "end": (invoke(dateFn, "UTC", <dynamic>[$year, $month, 1]) - v17_fortune_calendar_beijingOffset),
      },
      <String, dynamic>{
        "period": "week",
        "periodStart": $monday,
        "start": $referenceAt,
        "end": plus($monday, (7 * v17_fortune_calendar_dayMs)),
      },
      <String, dynamic>{
        "period": "day",
        "periodStart": $dayStart,
        "start": $referenceAt,
        "end": plus($dayStart, v17_fortune_calendar_dayMs),
      },
      <String, dynamic>{
        "period": "hour",
        "periodStart": $actionAt,
        "start": $actionAt,
        "end": plus($actionAt, v17_fortune_calendar_hourMs),
      },
    ],
  };
  return absent;
}
