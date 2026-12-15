// GENERATED from src/features/synastry/control/interpretation-fact-adapter.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v130_interpretation_fact_adapter_chartReference(dynamic self, List argv) {
  final temp1 = arg(argv, 0);
  dynamic $chart = get(temp1, "chart");
  dynamic $mode = get(temp1, "mode");
  dynamic $system = arg(argv, 1);
  final temp2 = get($chart, keyOf($system));
  dynamic $engineName = get(temp2, "engineName");
  dynamic $engineVersion = get(temp2, "engineVersion");
  dynamic $rulesetVersion = get(temp2, "rulesetVersion");
  return <String, dynamic>{
    "mode": $mode,
    "snapshotId": (truth(hasKey($chart, "snapshotId")) ? get($chart, "snapshotId") : absent),
    "calculatedAt": get($chart, "calculatedAt"),
    "engineName": $engineName,
    "engineVersion": $engineVersion,
    "rulesetVersion": $rulesetVersion,
  };
  return absent;
}

dynamic v130_interpretation_fact_adapter_adaptInterpretationFacts(dynamic self, List argv) {
  final temp3 = arg(argv, 0);
  dynamic $a = get(temp3, "a");
  dynamic $b = get(temp3, "b");
  dynamic $rulesVersion = get(temp3, "rulesVersion");
  dynamic $sections = get(temp3, "sections");
  dynamic $fingerprints = construct(mapFn, <dynamic>[]);
  return invoke($sections, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp4 = arg(argv, 0);
      dynamic $system = get(temp4, "system");
      dynamic $evidence = get(temp4, "evidence");
      dynamic $limitation = get(temp4, "limitation");
      dynamic $chartRefs = <String, dynamic>{
        "a": callFn(v130_interpretation_fact_adapter_chartReference, <dynamic>[$a, $system]),
        "b": callFn(v130_interpretation_fact_adapter_chartReference, <dynamic>[$b, $system]),
      };
      return invoke($evidence, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $item = arg(argv, 0);
          dynamic $typeId = callFn(v131_interpretation_facts_factTypeId, <dynamic>[$system, get($item, "rule")]);
          final temp5 = callFn(v131_interpretation_facts_identifyInterpretationFact, <dynamic>[
            $typeId,
            get($item, "direction"),
            get($item, "sources"),
            fallback(get($item, "facts"), () => <String, dynamic>{}),
          ]);
          dynamic $id = get(temp5, "id");
          dynamic $identity = get(temp5, "identity");
          dynamic $existing = invoke($fingerprints, "get", <dynamic>[$id]);
          if (truth(($existing == $identity))) {
            return <dynamic>[];
          }
          if (truth(($existing != absent))) {
            throw construct(errorFn, <dynamic>[
              ["Interpretation fact ID collision in ", textOf($typeId), "."].join(),
            ]);
          }
          invoke($fingerprints, "set", <dynamic>[$id, $identity]);
          return <dynamic>[
            <String, dynamic>{
              ...fields($item),
              "id": $id,
              "system": $system,
              "ruleVersion": fallback(get($item, "ruleVersion"), () => $rulesVersion),
              "chartRefs": $chartRefs,
              "factTypeId": $typeId,
              "factPatternId": callFn(v131_interpretation_facts_factPatternId, <dynamic>[
                <String, dynamic>{
                  "system": $system,
                  "rule": get($item, "rule"),
                  "parameters": fallback(get($item, "facts"), () => <String, dynamic>{}),
                },
              ]),
              "limitations": <dynamic>[
                ...valuesOf(fallback(get($item, "limitations"), () => <dynamic>[])),
                ...valuesOf((truth($limitation) ? <dynamic>[$limitation] : <dynamic>[])),
              ],
            },
          ];
          return absent;
        },
      ]);
      return absent;
    },
  ]);
  return absent;
}
