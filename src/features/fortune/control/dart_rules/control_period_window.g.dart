// GENERATED from src/features/fortune/control/period-window.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v20_period_window_hourMs = 3600000;
dynamic v20_period_window_dayMs = (24 * v20_period_window_hourMs);
dynamic v20_period_window_periodPolicyVersion = "fortune-iana-civil-v1";
dynamic v20_period_window_deviceDisplayTimezone(dynamic self, List argv) {
  return either(
    get(invoke(invoke(intlClass, "DateTimeFormat", <dynamic>[]), "resolvedOptions", <dynamic>[]), "timeZone"),
    () => "UTC",
  );
  return absent;
}

dynamic v20_period_window_zonedFormatter(dynamic self, List argv) {
  dynamic $timeZone = arg(argv, 0);
  if ((!truth($timeZone) ||
      truth(invoke(RegExp("^[+-]", caseSensitive: true, unicode: true), "test", <dynamic>[$timeZone])))) {
    throw construct(errorFn, <dynamic>["Expected an IANA display time zone"]);
  }
  return construct(get(intlClass, "DateTimeFormat"), <dynamic>[
    "en-GB",
    <String, dynamic>{
      "timeZone": $timeZone,
      "calendar": "gregory",
      "numberingSystem": "latn",
      "hourCycle": "h23",
      "year": "numeric",
      "month": "numeric",
      "day": "numeric",
      "hour": "numeric",
      "minute": "numeric",
      "second": "numeric",
    },
  ]);
  return absent;
}

dynamic v20_period_window_localEpoch(dynamic self, List argv) {
  dynamic $formatter = arg(argv, 0);
  dynamic $instant = arg(argv, 1);
  dynamic $parts = invoke(objectClass, "fromEntries", <dynamic>[
    invoke(invoke($formatter, "formatToParts", <dynamic>[$instant]), "map", <dynamic>[
      (dynamic self, List argv) {
        final temp1 = arg(argv, 0);
        dynamic $type = get(temp1, "type");
        dynamic $value = get(temp1, "value");
        return <dynamic>[
          $type,
          callFn(numberFn, <dynamic>[$value]),
        ];
      },
    ]),
  ]);
  return invoke(dateFn, "UTC", <dynamic>[
    get($parts, "year"),
    (get($parts, "month") - 1),
    get($parts, "day"),
    get($parts, "hour"),
    get($parts, "minute"),
    get($parts, "second"),
  ]);
  return absent;
}

dynamic v20_period_window_civilClockEpoch(dynamic self, List argv) {
  dynamic $instant = arg(argv, 0);
  dynamic $timeZone = arg(argv, 1);
  return callFn(v20_period_window_localEpoch, <dynamic>[
    callFn(v20_period_window_zonedFormatter, <dynamic>[$timeZone]),
    $instant,
  ]);
  return absent;
}

dynamic v20_period_window_startOfCivilDay(dynamic self, List argv) {
  dynamic $formatter = arg(argv, 0);
  dynamic $midnight = arg(argv, 1);
  dynamic $exact = <dynamic>[];
  {
    dynamic $sample = ($midnight - (36 * v20_period_window_hourMs));
    for (
      ;
      truth(relation($sample, "<=", plus($midnight, (36 * v20_period_window_hourMs))));
      ($sample = plus($sample, (6 * v20_period_window_hourMs)))
    ) {
      dynamic $candidate =
          ($midnight - (callFn(v20_period_window_localEpoch, <dynamic>[$formatter, $sample]) - $sample));
      if (truth((callFn(v20_period_window_localEpoch, <dynamic>[$formatter, $candidate]) == $midnight))) {
        invoke($exact, "push", <dynamic>[$candidate]);
      }
    }
  }
  if (truth(get($exact, "length"))) {
    return invoke(mathClass, "min", <dynamic>[...valuesOf($exact)]);
  }
  dynamic $low = ($midnight - (36 * v20_period_window_hourMs));
  dynamic $high = plus($midnight, (36 * v20_period_window_hourMs));
  while (truth(relation(($high - $low), ">", 1000))) {
    dynamic $middle = (invoke(mathClass, "floor", <dynamic>[(plus($low, $high) / 2000)]) * 1000);
    if (truth(relation(callFn(v20_period_window_localEpoch, <dynamic>[$formatter, $middle]), "<", $midnight))) {
      ($low = $middle);
    } else {
      ($high = $middle);
    }
  }
  return $high;
  return absent;
}

dynamic v20_period_window_buildDisplayWindow(dynamic self, List argv) {
  dynamic $asOf = arg(argv, 0);
  dynamic $period = arg(argv, 1);
  final temp2 = defaultValue(
    arg(argv, 2),
    () => <String, dynamic>{"timeZone": callFn(v20_period_window_deviceDisplayTimezone, <dynamic>[])},
  );
  dynamic $timeZone = get(temp2, "timeZone");
  dynamic $weekStartsOn = defaultValue(get(temp2, "weekStartsOn"), () => 1);
  if (((!truth(invoke(numberFn, "isInteger", <dynamic>[$weekStartsOn])) || truth(relation($weekStartsOn, "<", 0))) ||
      truth(relation($weekStartsOn, ">", 6)))) {
    throw construct(errorFn, <dynamic>["Expected a week start from Sunday (0) through Saturday (6)"]);
  }
  dynamic $formatter = callFn(v20_period_window_zonedFormatter, <dynamic>[$timeZone]);
  dynamic $date = construct(dateFn, <dynamic>[
    callFn(v20_period_window_localEpoch, <dynamic>[$formatter, $asOf]),
  ]);
  dynamic $year = invoke($date, "getUTCFullYear", <dynamic>[]);
  dynamic $month = invoke($date, "getUTCMonth", <dynamic>[]);
  dynamic $day = invoke($date, "getUTCDate", <dynamic>[]);
  dynamic $today = invoke(dateFn, "UTC", <dynamic>[$year, $month, $day]);
  dynamic $weekStart =
      ($today -
      (remainder((plus(invoke($date, "getUTCDay", <dynamic>[]), 7) - $weekStartsOn), 7) * v20_period_window_dayMs));
  dynamic $dates = get(<String, dynamic>{
    "day": <dynamic>[$today, plus($today, v20_period_window_dayMs)],
    "week": <dynamic>[$weekStart, plus($weekStart, (7 * v20_period_window_dayMs))],
    "month": <dynamic>[
      invoke(dateFn, "UTC", <dynamic>[$year, $month, 1]),
      invoke(dateFn, "UTC", <dynamic>[$year, plus($month, 1), 1]),
    ],
    "year": <dynamic>[
      invoke(dateFn, "UTC", <dynamic>[$year, 0, 1]),
      invoke(dateFn, "UTC", <dynamic>[plus($year, 1), 0, 1]),
    ],
  }, keyOf($period));
  return <String, dynamic>{
    "start": callFn(v20_period_window_startOfCivilDay, <dynamic>[$formatter, get($dates, keyOf(0))]),
    "end": callFn(v20_period_window_startOfCivilDay, <dynamic>[$formatter, get($dates, keyOf(1))]),
  };
  return absent;
}
