// GENERATED from tool/legacy_compute/worker.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

dynamic v0_worker_run(dynamic self, List argv) async {
  dynamic $operation = arg(argv, 0);
  switch (get($operation, "name")) {
    case "calculateDestiny":
      {
        {
          dynamic $reading = (await callFn(v8_local_reading_runReading, <dynamic>[
            get($operation, "profile"),
            get(construct(abortFn, <dynamic>[]), "signal"),
            (dynamic self, List argv) {
              dynamic $stage = arg(argv, 0);
              return callFn(progressEvent, <dynamic>[
                <String, dynamic>{"stage": $stage},
              ]);
            },
          ]));
          return <String, dynamic>{
            "reading": $reading,
            "archive": callFn(v1_account_report_toDestinyArchiveWithSnapshot, <dynamic>[$reading, ""]),
            "reportRequest": callFn(v15_report_buildReportRequest, <dynamic>[$reading]),
            "presentation": callFn(v133_destiny_presentation_destinyPresentation, <dynamic>[get($reading, "charts")]),
          };
        }
      }
    case "restoreDestinyPresentation":
      {
        return callFn(v133_destiny_presentation_archivedDestinyPresentation, <dynamic>[get($operation, "snapshot")]);
      }
    case "calculateManualSubjectChart":
      {
        return callFn(v14_manual_subject_calculateManualSubjectChart, <dynamic>[get($operation, "profile")]);
      }
    case "compareSynastry":
      {
        {
          if ((truth(callFn(v120_compare_hasUnknownBirthTime, <dynamic>[get(get($operation, "a"), "chart")])) ||
              truth(callFn(v120_compare_hasUnknownBirthTime, <dynamic>[get(get($operation, "b"), "chart")])))) {
            throw construct(errorFn, <dynamic>["请补齐两方出生时刻。"]);
          }
          dynamic $comparison = callFn(v120_compare_compareCharts, <dynamic>[
            get($operation, "a"),
            get($operation, "b"),
          ]);
          return <String, dynamic>{
            "comparison": <String, dynamic>{
              "rulesVersion": get($comparison, "rulesVersion"),
              "sections": get($comparison, "sections"),
            },
            "facts": callFn(v130_interpretation_fact_adapter_adaptInterpretationFacts, <dynamic>[$comparison]),
            "summaryRequest": callFn(v132_summary_prepareSynastrySummary, <dynamic>[$comparison]),
          };
        }
      }
    case "buildFortuneFactSubmission":
      {
        return callFn(v18_fortune_fact_submission_buildFortuneFactSubmission, <dynamic>[
          get($operation, "input"),
          get($operation, "asOf"),
          get($operation, "archive"),
          get($operation, "returnLocation"),
        ]);
      }
    case "previewFortune":
      {
        {
          final temp1 = $operation;
          dynamic $asOf = get(temp1, "asOf");
          dynamic $period = get(temp1, "period");
          dynamic $timeZone = get(temp1, "timeZone");
          dynamic $archive = get(temp1, "archive");
          dynamic $natal = (truth($archive) ? callFn(v28_fortune_preview_readNatalDay, <dynamic>[$archive]) : null);
          dynamic $preview = callFn(v28_fortune_preview_buildFortunePreview, <dynamic>[
            $asOf,
            $period,
            $natal,
            <String, dynamic>{"timeZone": $timeZone},
          ]);
          return <String, dynamic>{
            "preview": $preview,
            "almanac": (truth(($period == "day")) ? callFn(v16_almanac_buildAlmanacDay, <dynamic>[$asOf]) : null),
          };
        }
      }
    case "queryFortuneCalendar":
      {
        return <String, dynamic>{
          "calendar": callFn(v17_fortune_calendar_calculateFortuneCalendar, <dynamic>[get($operation, "reference")]),
        };
      }
    case "prepareFortunePeriod":
      {
        {
          final temp2 = $operation;
          dynamic $input = get(temp2, "input");
          dynamic $asOf = get(temp2, "asOf");
          dynamic $archive = get(temp2, "archive");
          dynamic $context = callFn(v118_report_archive_fortuneArchiveContext, <dynamic>[
            $input,
            $asOf,
            get($archive, "snapshotId"),
          ]);
          dynamic $date = construct(get(intlClass, "DateTimeFormat"), <dynamic>[
            "sv-SE",
            <String, dynamic>{
              "timeZone": get($input, "displayTimezone"),
              "calendar": "gregory",
              "numberingSystem": "latn",
              "year": "numeric",
              "month": "2-digit",
              "day": "2-digit",
            },
          ]);
          dynamic $returnAt = ((truth((get($input, "periodType") == "year")) && truth(get($archive, "chart")))
              ? callFn(v86_lilly_returns_lillyReturnLocationTarget, <dynamic>[
                  get($context, "window"),
                  get($archive, "chart"),
                ])
              : absent);
          return <String, dynamic>{
            ...fields($context),
            "lastDate": invoke($date, "format", <dynamic>[(get(get($context, "window"), "end") - 1)]),
            "returnAt": $returnAt,
          };
        }
      }
    case "archiveFortuneReport":
      {
        return callFn(v118_report_archive_archiveFortuneReport, <dynamic>[
          get($operation, "report"),
          get($operation, "input"),
          get($operation, "asOf"),
        ]);
      }
  }
  throw construct(errorFn, <dynamic>["不支持的本机计算类型。"]);
  return absent;
}
