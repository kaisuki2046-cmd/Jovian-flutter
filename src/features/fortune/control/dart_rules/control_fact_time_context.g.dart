// GENERATED from src/features/fortune/control/fact-time-context.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v19_fact_time_context_isoUtc = (dynamic self, List argv) {
  dynamic $at = arg(argv, 0);
  return invoke(construct(dateFn, <dynamic>[$at]), "toISOString", <dynamic>[]);
};
dynamic v19_fact_time_context_utcRange = (dynamic self, List argv) {
  dynamic $start = arg(argv, 0);
  dynamic $end = arg(argv, 1);
  return <String, dynamic>{
    "startInstant": callFn(v19_fact_time_context_isoUtc, <dynamic>[$start]),
    "endInstantExclusive": callFn(v19_fact_time_context_isoUtc, <dynamic>[$end]),
  };
};
dynamic v19_fact_time_context_buildFactTimeContext(dynamic self, List argv) {
  dynamic $input = arg(argv, 0);
  dynamic $asOf = arg(argv, 1);
  dynamic $clockSource = arg(argv, 2);
  if ((!truth(invoke(<dynamic>["day", "week", "month", "year"], "includes", <dynamic>[get($input, "periodType")])) ||
      !truth(invoke(numberFn, "isSafeInteger", <dynamic>[$asOf])))) {
    throw construct(errorFn, <dynamic>["Invalid period or clock"]);
  }
  final temp1 = $input;
  dynamic $displayTimezone = get(temp1, "displayTimezone");
  dynamic $periodType = get(temp1, "periodType");
  dynamic $targetPeriod = get(temp1, "targetPeriod");
  dynamic $weekStartsOn = defaultValue(get(temp1, "weekStartsOn"), () => 1);
  if (((truth((kindOf($displayTimezone) != "string")) || !truth($displayTimezone)) ||
      truth(invoke(RegExp("^[+-]", caseSensitive: true, unicode: true), "test", <dynamic>[$displayTimezone])))) {
    throw construct(errorFn, <dynamic>["Expected an IANA time zone"]);
  }
  dynamic $dateFormatter = construct(get(intlClass, "DateTimeFormat"), <dynamic>[
    "sv-SE",
    <String, dynamic>{
      "timeZone": $displayTimezone,
      "calendar": "gregory",
      "numberingSystem": "latn",
      "year": "numeric",
      "month": "2-digit",
      "day": "2-digit",
    },
  ]);
  dynamic $dateAt = (dynamic self, List argv) {
    dynamic $at = arg(argv, 0);
    return invoke($dateFormatter, "format", <dynamic>[$at]);
  };
  dynamic $options = <String, dynamic>{"timeZone": $displayTimezone, "weekStartsOn": $weekStartsOn};
  dynamic $anchor = $asOf;
  if (truth($targetPeriod)) {
    dynamic $required = get(<String, dynamic>{
      "year": <dynamic>["year"],
      "month": <dynamic>["year", "month"],
      "week": <dynamic>["weekStartDate"],
      "day": <dynamic>["date"],
    }, keyOf($periodType));
    if ((truth((get(invoke(objectClass, "keys", <dynamic>[$targetPeriod]), "length") != get($required, "length"))) ||
        truth(
          invoke($required, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $key = arg(argv, 0);
              return (!truth(invoke(objectClass, "hasOwn", <dynamic>[$targetPeriod, $key])));
            },
          ]),
        ))) {
      throw construct(errorFn, <dynamic>["Target fields do not match the period"]);
    }
    dynamic $date = absent;
    if (truth(($periodType == "day"))) {
      ($date = get($targetPeriod, "date"));
    }
    if (truth(($periodType == "week"))) {
      ($date = get($targetPeriod, "weekStartDate"));
    }
    if ((truth(($periodType == "month")) || truth(($periodType == "year")))) {
      dynamic $year = get($targetPeriod, "year");
      dynamic $month = (truth(($periodType == "month")) ? get($targetPeriod, "month") : 1);
      if ((((((((truth((kindOf($year) != "number")) || !truth(invoke(numberFn, "isInteger", <dynamic>[$year]))) ||
                              truth(relation($year, "<", 1900))) ||
                          truth(relation($year, ">", 2099))) ||
                      truth((kindOf($month) != "number"))) ||
                  !truth(invoke(numberFn, "isInteger", <dynamic>[$month]))) ||
              truth(relation($month, "<", 1))) ||
          truth(relation($month, ">", 12)))) {
        throw construct(errorFn, <dynamic>["Invalid calendar year or month"]);
      }
      ($date = plus(
        plus(plus($year, "-"), invoke(callFn(stringFn, <dynamic>[$month]), "padStart", <dynamic>[2, "0"])),
        "-01",
      ));
    }
    if ((truth((kindOf($date) != "string")) ||
        !truth(
          invoke(RegExp("^(19|20)\\d\\d-\\d\\d-\\d\\d\$", caseSensitive: true, unicode: true), "test", <dynamic>[
            $date,
          ]),
        ))) {
      throw construct(errorFn, <dynamic>["Invalid civil date"]);
    }
    dynamic $midday = invoke(dateFn, "parse", <dynamic>[plus($date, "T12:00:00Z")]);
    if ((!truth(invoke(numberFn, "isFinite", <dynamic>[$midday])) ||
        truth(
          (invoke(callFn(v19_fact_time_context_isoUtc, <dynamic>[$midday]), "slice", <dynamic>[0, 10]) != $date),
        ))) {
      throw construct(errorFn, <dynamic>["Invalid civil date"]);
    }
    dynamic $matches = invoke(
      <dynamic>[$midday, ($midday - (24 * 3600000)), plus($midday, (24 * 3600000))],
      "find",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $instant = arg(argv, 0);
          return (callFn($dateAt, <dynamic>[$instant]) == $date);
        },
      ],
    );
    if (truth(($matches == absent))) {
      throw construct(errorFn, <dynamic>["Requested local date does not exist"]);
    }
    ($anchor = $matches);
    if ((truth(($periodType == "week")) &&
        truth(
          (callFn($dateAt, <dynamic>[
                get(callFn(v20_period_window_buildDisplayWindow, <dynamic>[$anchor, $periodType, $options]), "start"),
              ]) !=
              $date),
        ))) {
      throw construct(errorFn, <dynamic>["Requested date is not the configured week start"]);
    }
  }
  dynamic $window = callFn(v20_period_window_buildDisplayWindow, <dynamic>[$anchor, $periodType, $options]);
  dynamic $referenceAt =
      ((truth(relation($asOf, ">=", get($window, "start"))) && truth(relation($asOf, "<", get($window, "end"))))
      ? $asOf
      : get($window, "start"));
  return <String, dynamic>{
    "clockSource": $clockSource,
    "asOfUtc": callFn(v19_fact_time_context_isoUtc, <dynamic>[$asOf]),
    "serverAsOfUtc": (truth(($clockSource == "server"))
        ? callFn(v19_fact_time_context_isoUtc, <dynamic>[$asOf])
        : absent),
    "referenceAt": $referenceAt,
    "displayTimezone": $displayTimezone,
    "weekStartsOn": $weekStartsOn,
    "window": $window,
    "policy": v20_period_window_periodPolicyVersion,
    "displayWindow": <String, dynamic>{
      "periodType": $periodType,
      "localStart": callFn($dateAt, <dynamic>[get($window, "start")]),
      "localEndExclusive": callFn($dateAt, <dynamic>[get($window, "end")]),
      "timezone": $displayTimezone,
      "instantRange": callFn(v19_fact_time_context_utcRange, <dynamic>[get($window, "start"), get($window, "end")]),
    },
  };
  return absent;
}
