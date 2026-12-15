// GENERATED from src/features/destiny/control/birth-clock.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v12_birth_clock_minuteMs = 60000;
dynamic v12_birth_clock_hoursMs = (60 * v12_birth_clock_minuteMs);
dynamic v12_birth_clock_sampleIntervalMinutes = 30;
dynamic v12_birth_clock_samplingVersion = "known-time-parts-v2";
dynamic v12_birth_clock_birthClockVersion = "gregory-iana-intl-v1";
dynamic v12_birth_clock_localClock(dynamic self, List argv) {
  dynamic $timeZone = arg(argv, 0);
  dynamic $formatter = absent;
  try {
    ($formatter = construct(get(intlClass, "DateTimeFormat"), <dynamic>[
      "en-GB",
      <String, dynamic>{
        "timeZone": $timeZone,
        "calendar": "gregory",
        "numberingSystem": "latn",
        "hourCycle": "h23",
        "year": "numeric",
        "month": "2-digit",
        "day": "2-digit",
        "hour": "2-digit",
        "minute": "2-digit",
        "second": "2-digit",
      },
    ]));
  } catch (caughtError, caughtStack) {
    traceFailure(caughtError, caughtStack);
    {
      throw construct(errorFn, <dynamic>["此设备无法读取出生地时区，请换一台支持该时区的设备。"]);
    }
  }
  return (dynamic self, List argv) {
    dynamic $instant = arg(argv, 0);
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
  };
  return absent;
}

dynamic v12_birth_clock_birthInstants(dynamic self, List argv) {
  dynamic $date = arg(argv, 0);
  dynamic $time = arg(argv, 1);
  dynamic $timeZone = arg(argv, 2);
  dynamic $wallClock = callFn(v12_birth_clock_localClock, <dynamic>[$timeZone]);
  dynamic $localMidnight = invoke(dateFn, "UTC", <dynamic>[
    get($date, "year"),
    (get($date, "month") - 1),
    get($date, "day"),
  ]);
  dynamic $offsets = construct(setFn, <dynamic>[]);
  {
    dynamic $hour = (-36);
    for (; truth(relation($hour, "<=", 36)); ($hour = plus($hour, 6))) {
      dynamic $instant = plus($localMidnight, ($hour * v12_birth_clock_hoursMs));
      invoke($offsets, "add", <dynamic>[
        (callFn($wallClock, <dynamic>[$instant]) - $instant),
      ]);
    }
  }
  dynamic $localMinutes = absent;
  if (truth(get($time, "timeKnown"))) {
    ($localMinutes = <dynamic>[plus((get($time, "hour") * 60), get($time, "minute"))]);
  } else {
    if (truth((get($time, "hour") != null))) {
      dynamic $start = (get($time, "hour") * 60);
      ($localMinutes = <dynamic>[
        ...valuesOf(
          invoke(arrayFn, "from", <dynamic>[
            <String, dynamic>{"length": 12},
            (dynamic self, List argv) {
              dynamic $_ = arg(argv, 0);
              dynamic $index = arg(argv, 1);
              return plus($start, ($index * 5));
            },
          ]),
        ),
        plus($start, 59),
      ]);
    } else {
      if (truth((get($time, "minute") != null))) {
        dynamic $minute = get($time, "minute");
        ($localMinutes = invoke(arrayFn, "from", <dynamic>[
          <String, dynamic>{"length": 24},
          (dynamic self, List argv) {
            dynamic $_ = arg(argv, 0);
            dynamic $hour = arg(argv, 1);
            return plus(($hour * 60), $minute);
          },
        ]));
      } else {
        ($localMinutes = <dynamic>[
          ...valuesOf(
            invoke(arrayFn, "from", <dynamic>[
              <String, dynamic>{"length": (1440 / v12_birth_clock_sampleIntervalMinutes)},
              (dynamic self, List argv) {
                dynamic $_ = arg(argv, 0);
                dynamic $index = arg(argv, 1);
                return ($index * v12_birth_clock_sampleIntervalMinutes);
              },
            ]),
          ),
          1439,
        ]);
      }
    }
  }
  dynamic $instants = invoke(
    invoke($localMinutes, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $minute = arg(argv, 0);
        dynamic $wallTime = plus($localMidnight, ($minute * v12_birth_clock_minuteMs));
        return invoke(
          invoke(
            <dynamic>[...valuesOf($offsets)],
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $offset = arg(argv, 0);
                return ($wallTime - $offset);
              },
            ],
          ),
          "filter",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $instant = arg(argv, 0);
              return (callFn($wallClock, <dynamic>[$instant]) == $wallTime);
            },
          ],
        );
        return absent;
      },
    ]),
    "sort",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $a = arg(argv, 0);
        dynamic $b = arg(argv, 1);
        return ($a - $b);
      },
    ],
  );
  if (truth((get($instants, "length") == 0))) {
    throw construct(errorFn, <dynamic>[
      ((truth((get($time, "hour") != null)) || truth((get($time, "minute") != null)))
          ? "出生地当天没有符合该输入的当地时刻，请修改时间。"
          : "出生地没有这个当地日期，请核对日期和地点。"),
    ]);
  }
  if ((truth(get($time, "timeKnown")) && truth((get($instants, "length") != 1)))) {
    throw construct(errorFn, <dynamic>["出生地当天发生时间回拨，该时刻出现了两次，无法仅凭填写的时分确定对应时刻。"]);
  }
  return $instants;
  return absent;
}
