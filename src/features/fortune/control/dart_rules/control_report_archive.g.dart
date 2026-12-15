// GENERATED from src/features/fortune/control/report-archive.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v118_report_archive_fortuneArchiveContext(dynamic self, List argv) {
  dynamic $input = arg(argv, 0);
  dynamic $at = arg(argv, 1);
  dynamic $snapshotId = arg(argv, 2);
  dynamic $time = callFn(v19_fact_time_context_buildFactTimeContext, <dynamic>[$input, $at, "preview"]);
  dynamic $localDate = get(get($time, "displayWindow"), "localStart");
  dynamic $targetPeriod = (truth((get($input, "periodType") == "day"))
      ? <String, dynamic>{"date": $localDate}
      : (truth((get($input, "periodType") == "week"))
            ? <String, dynamic>{"weekStartDate": $localDate}
            : <String, dynamic>{
                "year": callFn(numberFn, <dynamic>[
                  invoke($localDate, "slice", <dynamic>[0, 4]),
                ]),
                ...fields(
                  (truth((get($input, "periodType") == "month"))
                      ? <String, dynamic>{
                          "month": callFn(numberFn, <dynamic>[
                            invoke($localDate, "slice", <dynamic>[5, 7]),
                          ]),
                        }
                      : <String, dynamic>{}),
                ),
              }));
  return <String, dynamic>{
    "key": invoke(jsonClass, "stringify", <dynamic>[
      <dynamic>[
        $snapshotId,
        get($input, "periodType"),
        get($input, "displayTimezone"),
        get(get($time, "window"), "start"),
      ],
    ]),
    "window": get($time, "window"),
    "targetPeriod": $targetPeriod,
    "localDate": $localDate,
  };
  return absent;
}

dynamic v118_report_archive_archiveFortuneReport(dynamic self, List argv) {
  dynamic $report = arg(argv, 0);
  dynamic $input = arg(argv, 1);
  dynamic $at = arg(argv, 2);
  if (!truth(get($report, "natalChartSnapshotId"))) {
    throw construct(errorFn, <dynamic>["Missing fortune snapshot"]);
  }
  dynamic $context = callFn(v118_report_archive_fortuneArchiveContext, <dynamic>[
    $input,
    $at,
    get($report, "natalChartSnapshotId"),
  ]);
  dynamic $periodLabel = get(<String, dynamic>{
    "day": "日运势",
    "week": "周运势",
    "month": "月运势",
    "year": "年运势",
  }, keyOf(get($report, "periodType")));
  return <String, dynamic>{
    "version": 1,
    "kind": "fortune",
    "title": plus(plus(get($context, "localDate"), " · "), $periodLabel),
    "contextKey": get($context, "key"),
    "calculatedAt": invoke(construct(dateFn, <dynamic>[]), "toISOString", <dynamic>[]),
    "context": <String, dynamic>{
      "snapshotId": get($report, "natalChartSnapshotId"),
      "periodType": get($report, "periodType"),
      "displayTimezone": get($input, "displayTimezone"),
      "windowStart": get(get($context, "window"), "start"),
      "windowEnd": get(get($context, "window"), "end"),
      "reportId": get($report, "reportId"),
      "calculationRunId": get($report, "calculationRunId"),
      ...fields(
        (truth((get($report, "generationMode") == absent))
            ? <String, dynamic>{}
            : <String, dynamic>{"generationMode": get($report, "generationMode")}),
      ),
    },
    "sections": invoke(v119_interpretation_fortuneReportSections, "map", <dynamic>[
      (dynamic self, List argv) {
        final temp1 = arg(argv, 0);
        dynamic $id = get(temp1, "id");
        dynamic $title = get(temp1, "title");
        dynamic $index = arg(argv, 1);
        return <String, dynamic>{
          "id": $id,
          "title": $title,
          "body": get(get(get($report, "sections"), keyOf($index)), "summary"),
        };
      },
    ]),
  };
  return absent;
}

dynamic v118_report_archive_restoreFortuneReport(dynamic self, List argv) {
  dynamic $archive = arg(argv, 0);
  final temp2 = $archive;
  dynamic $context = get(temp2, "context");
  if (((((truth((get($archive, "kind") != "fortune")) || !truth(get($context, "reportId"))) ||
              !truth(get($context, "calculationRunId"))) ||
          !truth(get($context, "snapshotId"))) ||
      !truth(get($context, "periodType")))) {
    throw construct(errorFn, <dynamic>["Invalid fortune archive"]);
  }
  return <String, dynamic>{
    "reportId": get($context, "reportId"),
    "calculationRunId": get($context, "calculationRunId"),
    "natalChartSnapshotId": get($context, "snapshotId"),
    "periodType": get($context, "periodType"),
    ...fields(
      (truth((get($context, "generationMode") == absent))
          ? <String, dynamic>{}
          : <String, dynamic>{"generationMode": get($context, "generationMode")}),
    ),
    "sections": invoke(v119_interpretation_fortuneReportSections, "map", <dynamic>[
      (dynamic self, List argv) {
        final temp3 = arg(argv, 0);
        dynamic $id = get(temp3, "id");
        dynamic $section = invoke(get($archive, "sections"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $section = arg(argv, 0);
            return (get($section, "id") == $id);
          },
        ]);
        if (!truth($section)) {
          throw construct(errorFn, <dynamic>["Missing fortune section"]);
        }
        return <String, dynamic>{"sectionId": $id, "summary": get($section, "body")};
        return absent;
      },
    ]),
  };
  return absent;
}
