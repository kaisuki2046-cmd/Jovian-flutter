// GENERATED from src/features/fortune/control/fortune-fact-submission.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v18_fortune_fact_submission_buildFortuneFactSubmission(dynamic self, List argv) {
  dynamic $input = arg(argv, 0);
  dynamic $asOf = arg(argv, 1);
  dynamic $archive = arg(argv, 2);
  dynamic $returnLocation = arg(argv, 3);
  if (!truth(get($archive, "chart"))) {
    throw construct(errorFn, <dynamic>["Missing fortune chart"]);
  }
  dynamic $time = callFn(v19_fact_time_context_buildFactTimeContext, <dynamic>[$input, $asOf, "client"]);
  dynamic $run = callFn(v22_fortune_facts_calculateFortuneFacts, <dynamic>[
    $input,
    $time,
    v117_fortune_facts_clientFortuneRunId,
    $archive,
    $returnLocation,
  ]);
  return <String, dynamic>{
    "version": get($run, "version"),
    "asOfUtc": get($time, "asOfUtc"),
    "window": get($time, "window"),
    "methods": invoke(objectClass, "fromEntries", <dynamic>[
      invoke(invoke(objectClass, "entries", <dynamic>[get($run, "methods")]), "map", <dynamic>[
        (dynamic self, List argv) {
          final temp1 = valuesOf(arg(argv, 0)).toList();
          dynamic $method = arg(temp1, 0);
          final temp2 = arg(temp1, 1);
          dynamic $status = get(temp2, "status");
          dynamic $warnings = get(temp2, "warnings");
          return <dynamic>[
            $method,
            <String, dynamic>{"status": $status, "warnings": $warnings},
          ];
        },
      ]),
    ]),
    "facts": invoke(get($run, "facts"), "map", <dynamic>[
      (dynamic self, List argv) {
        final temp3 = arg(argv, 0);
        dynamic $_ = get(temp3, "calculationRunId");
        dynamic $_profile = get(temp3, "profileId");
        dynamic $_snapshot = get(temp3, "natalChartSnapshotId");
        dynamic $_period = get(temp3, "periodType");
        dynamic $fact = omit(temp3, ["calculationRunId", "profileId", "natalChartSnapshotId", "periodType"]);
        return $fact;
      },
    ]),
    "adviceThemes": (truth((get($input, "periodType") == "week"))
        ? <String, dynamic>{}
        : callFn(v21_fortune_advice_themes_extractFortuneAdviceThemes, <dynamic>[get($archive, "chart")])),
  };
  return absent;
}
