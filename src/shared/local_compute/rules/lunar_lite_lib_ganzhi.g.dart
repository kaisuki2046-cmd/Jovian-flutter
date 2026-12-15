// GENERATED from node_modules/lunar-lite/lib/ganzhi.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v157_ganzhi_cache = <String, dynamic>{};
Map v157_ganzhi_load() {
  final $exports = v157_ganzhi_cache;
  if ($exports.isNotEmpty) return $exports;
  $exports["__esModule"] = true;
  dynamic $constants_1 = absent;
  dynamic $convertor_1 = absent;
  dynamic $lunar_typescript_1 = absent;
  dynamic $utils_1 = absent;
  dynamic $getHeavenlyStemAndEarthlyBranchByLunarDate = absent;
  dynamic $getHeavenlyStemAndEarthlyBranchBySolarDate = absent;
  late dynamic $calculateMonthlyGanZhi;
  $calculateMonthlyGanZhi = (dynamic self, List argv) {
    dynamic $fixLeap = absent;
    dynamic $gan = absent;
    dynamic $zhi = absent;
    dynamic $yearlyGan = arg(argv, 0);
    dynamic $lunar = arg(argv, 1);
    dynamic $monthlyDivide = arg(argv, 2);

    if (truth(($monthlyDivide == absent))) {
      ($monthlyDivide = "exact");
    }
    if (truth(($monthlyDivide == "exact"))) {
      return <dynamic>[
        invoke($lunar, "getMonthGanExact", <dynamic>[]),
        invoke($lunar, "getMonthZhiExact", <dynamic>[]),
      ];
    }
    $fixLeap =
        ((truth(relation(invoke($lunar, "getMonth", <dynamic>[]), "<", 0)) &&
            truth(relation(invoke($lunar, "getDay", <dynamic>[]), ">", 15)))
        ? 1
        : 0);
    $gan = get(
      get($constants_1, "HEAVENLY_STEMS"),
      keyOf(
        callFn(get($utils_1, "fixIndex"), <dynamic>[
          plus(
            (plus(
                  invoke(get($constants_1, "HEAVENLY_STEMS"), "indexOf", <dynamic>[
                    get(
                      get($constants_1, "FIVE_TIGER"),
                      keyOf(invoke(get($constants_1, "HEAVENLY_STEMS"), "indexOf", <dynamic>[$yearlyGan])),
                    ),
                  ]),
                  invoke(mathClass, "abs", <dynamic>[invoke($lunar, "getMonth", <dynamic>[])]),
                ) -
                1),
            $fixLeap,
          ),
          10,
        ]),
      ),
    );
    $zhi = get(
      get($constants_1, "MONTHLY_EARTHLY_BRANCHES"),
      keyOf(plus((invoke(mathClass, "abs", <dynamic>[invoke($lunar, "getMonth", <dynamic>[])]) - 1), $fixLeap)),
    );
    return <dynamic>[$gan, $zhi];
    return absent;
  };

  put(
    $exports,
    "getHeavenlyStemAndEarthlyBranchBySolarDate",
    put($exports, "getHeavenlyStemAndEarthlyBranchByLunarDate", absent),
  );
  $constants_1 = v161_constants_load();
  $convertor_1 = v158_convertor_load();
  $lunar_typescript_1 = lunarLibrary;
  $utils_1 = v162_utils_load();
  $getHeavenlyStemAndEarthlyBranchByLunarDate = (dynamic self, List argv) {
    dynamic $solarDate = absent;
    dynamic $dateStr = arg(argv, 0);
    dynamic $timeIndex = arg(argv, 1);
    dynamic $isLeap = arg(argv, 2);
    dynamic $options = arg(argv, 3);

    if (truth(($options == absent))) {
      ($options = <String, dynamic>{"year": "normal", "month": "exact"});
    }
    $solarDate = callFn(get($convertor_1, "lunar2solar"), <dynamic>[$dateStr, $isLeap]);
    return callFn(get($exports, "getHeavenlyStemAndEarthlyBranchBySolarDate"), <dynamic>[
      invoke($solarDate, "toString", <dynamic>[]),
      $timeIndex,
      $options,
    ]);
    return absent;
  };
  put($exports, "getHeavenlyStemAndEarthlyBranchByLunarDate", $getHeavenlyStemAndEarthlyBranchByLunarDate);
  $getHeavenlyStemAndEarthlyBranchBySolarDate = (dynamic self, List argv) {
    dynamic $_a = absent;
    dynamic $year = absent;
    dynamic $month = absent;
    dynamic $date = absent;
    dynamic $solar = absent;
    dynamic $lunar = absent;
    dynamic $yearlyGan = absent;
    dynamic $yearlyZhi = absent;
    dynamic $yearly = absent;
    dynamic $monthly = absent;
    dynamic $daily = absent;
    dynamic $hourly = absent;
    dynamic $dateStr = arg(argv, 0);
    dynamic $timeIndex = arg(argv, 1);
    dynamic $options = arg(argv, 2);

    if (truth(($options == absent))) {
      ($options = <String, dynamic>{"year": "exact"});
    }
    $_a = callFn(get($convertor_1, "normalizeDateStr"), <dynamic>[$dateStr]);
    $year = get($_a, keyOf(0));
    $month = get($_a, keyOf(1));
    $date = get($_a, keyOf(2));
    $solar = invoke(get($lunar_typescript_1, "Solar"), "fromYmdHms", <dynamic>[
      $year,
      $month,
      $date,
      invoke(mathClass, "max", <dynamic>[(($timeIndex * 2) - 1), 0]),
      30,
      0,
    ]);
    $lunar = invoke($solar, "getLunar", <dynamic>[]);
    $yearlyGan =
        (truth(
          (((truth(($options == null)) || truth(($options == absent))) ? absent : get($options, "year")) == "normal"),
        )
        ? invoke($lunar, "getYearGan", <dynamic>[])
        : invoke($lunar, "getYearGanByLiChun", <dynamic>[]));
    $yearlyZhi =
        (truth(
          (((truth(($options == null)) || truth(($options == absent))) ? absent : get($options, "year")) == "normal"),
        )
        ? invoke($lunar, "getYearZhi", <dynamic>[])
        : invoke($lunar, "getYearZhiByLiChun", <dynamic>[]));
    $yearly = <dynamic>[$yearlyGan, $yearlyZhi];
    $monthly = callFn($calculateMonthlyGanZhi, <dynamic>[
      $yearlyGan,
      $lunar,
      ((truth(($options == null)) || truth(($options == absent))) ? absent : get($options, "month")),
    ]);
    $daily = <dynamic>[invoke($lunar, "getDayGanExact", <dynamic>[]), invoke($lunar, "getDayZhiExact", <dynamic>[])];
    $hourly = <dynamic>[invoke($lunar, "getTimeGan", <dynamic>[]), invoke($lunar, "getTimeZhi", <dynamic>[])];
    return <String, dynamic>{
      "yearly": $yearly,
      "monthly": $monthly,
      "daily": $daily,
      "hourly": $hourly,
      "toString": (dynamic self, List argv) {
        return invoke(
          invoke(
            invoke(
              invoke("", "concat", <dynamic>[
                invoke($yearly, "join", <dynamic>[""]),
                " ",
              ]),
              "concat",
              <dynamic>[
                invoke($monthly, "join", <dynamic>[""]),
                " ",
              ],
            ),
            "concat",
            <dynamic>[
              invoke($daily, "join", <dynamic>[""]),
              " ",
            ],
          ),
          "concat",
          <dynamic>[
            invoke($hourly, "join", <dynamic>[""]),
          ],
        );
        return absent;
      },
    };
    return absent;
  };
  put($exports, "getHeavenlyStemAndEarthlyBranchBySolarDate", $getHeavenlyStemAndEarthlyBranchBySolarDate);
  return $exports;
}
