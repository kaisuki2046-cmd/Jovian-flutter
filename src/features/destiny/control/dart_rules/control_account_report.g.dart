// GENERATED from src/features/destiny/control/account-report.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v1_account_report_toDestinyArchive(dynamic self, List argv) {
  dynamic $reading = arg(argv, 0);
  dynamic $overview = arg(argv, 1);
  final temp1 = valuesOf(get($reading, "charts")).toList();
  dynamic $bazi = arg(temp1, 0);
  dynamic $ziwei = arg(temp1, 1);
  dynamic $western = arg(temp1, 2);
  dynamic $uncertainPalaces = both(get($ziwei, "summary"), () => (!truth(get(get($ziwei, "summary"), "palaces"))));
  return <String, dynamic>{
    "version": 1,
    "calculatedAt": get($reading, "calculatedAt"),
    "timeKnown": get(get(get($reading, "profile"), "time"), "timeKnown"),
    "mode": "deepseek",
    "overview": $overview,
    "charts": <dynamic>[
      <String, dynamic>{
        "method": get($bazi, "method"),
        "engine": get($bazi, "engineName"),
        "note": get($bazi, "warning"),
        "rows": fallback(
          maybeInvoke(get($bazi, "summary"), "map", <dynamic>[
            (dynamic self, List argv) {
              final temp2 = arg(argv, 0);
              dynamic $label = get(temp2, "label");
              dynamic $value = get(temp2, "value");
              dynamic $details = get(temp2, "details");
              return <String, dynamic>{
                "label": $label,
                "value": invoke(
                  <dynamic>[$value, ...valuesOf(fallback($details, () => <dynamic>[]))],
                  "join",
                  <dynamic>["\n"],
                ),
              };
            },
          ]),
          () => <dynamic>[],
        ),
      },
      <String, dynamic>{
        "method": get($ziwei, "method"),
        "engine": get($ziwei, "engineName"),
        "note": fallback(get($ziwei, "warning"), () => (truth($uncertainPalaces) ? "出生时刻未完全确定，十二宫和星曜随时辰变化。" : absent)),
        "rows": (truth(get($ziwei, "summary"))
            ? <dynamic>[
                <String, dynamic>{
                  "label": "生年纳音",
                  "value": plus(
                    plus(get(get($ziwei, "summary"), "yearPillar"), " · "),
                    get(get($ziwei, "summary"), "yearNaYin"),
                  ),
                },
                ...valuesOf(
                  invoke(fallback(get(get($ziwei, "summary"), "palaces"), () => <dynamic>[]), "map", <dynamic>[
                    (dynamic self, List argv) {
                      final temp3 = arg(argv, 0);
                      dynamic $name = get(temp3, "name");
                      dynamic $earthlyBranch = get(temp3, "earthlyBranch");
                      dynamic $majorStars = get(temp3, "majorStars");
                      dynamic $minorStars = get(temp3, "minorStars");
                      dynamic $assistants = invoke(
                        invoke($minorStars, "map", <dynamic>[v2_charts_ziweiAssistantBrightnessLabel]),
                        "filter",
                        <dynamic>[booleanFn],
                      );
                      return <String, dynamic>{
                        "label": $name,
                        "value": invoke(
                          <dynamic>[
                            $earthlyBranch,
                            either(
                              invoke(
                                invoke($majorStars, "map", <dynamic>[
                                  (dynamic self, List argv) {
                                    final temp4 = arg(argv, 0);
                                    dynamic $star = get(temp4, "name");
                                    return $star;
                                  },
                                ]),
                                "join",
                                <dynamic>["、"],
                              ),
                              () => "无主星",
                            ),
                            ...valuesOf($assistants),
                          ],
                          "join",
                          <dynamic>[" · "],
                        ),
                      };
                      return absent;
                    },
                  ]),
                ),
              ]
            : <dynamic>[]),
      },
      <String, dynamic>{
        "method": get($western, "method"),
        "engine": get($western, "engineName"),
        "note": get($western, "warning"),
        "rows": fallback(
          maybeInvoke(maybeGet(get($western, "summary"), "positions"), "map", <dynamic>[
            (dynamic self, List argv) {
              final temp5 = arg(argv, 0);
              dynamic $label = get(temp5, "label");
              dynamic $sign = get(temp5, "sign");
              dynamic $house = get(temp5, "house");
              return <String, dynamic>{
                "label": $label,
                "value": (truth(($house == null)) ? $sign : ["", textOf($sign), " · 第", textOf($house), "宫"].join()),
              };
            },
          ]),
          () => <dynamic>[],
        ),
      },
    ],
  };
  return absent;
}

dynamic v1_account_report_toDestinyArchiveWithSnapshot(dynamic self, List argv) {
  dynamic $reading = arg(argv, 0);
  dynamic $overview = arg(argv, 1);
  return <String, dynamic>{
    ...fields(callFn(v1_account_report_toDestinyArchive, <dynamic>[$reading, $overview])),
    "chartSnapshot": callFn(v7_chart_snapshot_createDestinyChartSnapshot, <dynamic>[$reading]),
  };
  return absent;
}
