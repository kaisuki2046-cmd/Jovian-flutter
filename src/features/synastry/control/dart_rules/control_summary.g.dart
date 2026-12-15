// GENERATED from src/features/synastry/control/summary.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v132_summary_prepareSynastrySummary(dynamic self, List argv) {
  final temp1 = arg(argv, 0);
  dynamic $rulesVersion = get(temp1, "rulesVersion");
  dynamic $sections = get(temp1, "sections");
  dynamic $facts = invoke($sections, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp2 = arg(argv, 0);
      dynamic $system = get(temp2, "system");
      dynamic $versions = get(temp2, "versions");
      dynamic $evidence = get(temp2, "evidence");
      return invoke($evidence, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          final temp3 = arg(argv, 0);
          dynamic $rule = get(temp3, "rule");
          dynamic $direction = get(temp3, "direction");
          dynamic $facts = get(temp3, "facts");
          dynamic $observation = get(temp3, "observation");
          dynamic $sources = get(temp3, "sources");
          dynamic $fields = callFn(v131_interpretation_facts_registeredFactFields, <dynamic>[$system, $rule]);
          if (!truth($fields)) {
            return <dynamic>[];
          }
          dynamic $parameters = invoke(objectClass, "fromEntries", <dynamic>[
            invoke(
              invoke($fields, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $field = arg(argv, 0);
                  return invoke(objectClass, "hasOwn", <dynamic>[$facts, $field]);
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $field = arg(argv, 0);
                  return <dynamic>[$field, get($facts, keyOf($field))];
                },
              ],
            ),
          ]);
          return <dynamic>[
            <String, dynamic>{
              "system": $system,
              "rule": $rule,
              "direction": $direction,
              "observation": $observation,
              "sources": $sources,
              "facts": $parameters,
              "chartRulesets": $versions,
            },
          ];
          return absent;
        },
      ]);
      return absent;
    },
  ]);
  return <String, dynamic>{"rulesVersion": $rulesVersion, "facts": $facts};
  return absent;
}
