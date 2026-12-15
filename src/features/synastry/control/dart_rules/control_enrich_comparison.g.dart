// GENERATED from src/features/synastry/control/enrich-comparison.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v125_enrich_comparison_enrichComparison(dynamic self, List argv) {
  dynamic $a = arg(argv, 0);
  dynamic $b = arg(argv, 1);
  dynamic $sections = arg(argv, 2);
  dynamic $additions = <String, dynamic>{
    "bazi": callFn(v127_bazi_enrichment_enrichBaZi, <dynamic>[get($a, "bazi"), get($b, "bazi")]),
    "ziwei": callFn(v128_ziwei_enrichment_enrichZiwei, <dynamic>[$a, $b]),
    "western": callFn(v129_western_enrichment_enrichWestern, <dynamic>[get($a, "western"), get($b, "western")]),
  };
  return invoke($sections, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $section = arg(argv, 0);
      return <String, dynamic>{
        ...fields($section),
        "evidence": <dynamic>[
          ...valuesOf(get($section, "evidence")),
          ...valuesOf(
            invoke(get($additions, keyOf(get($section, "system"))), "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $fact = arg(argv, 0);
                dynamic $definition = invoke(v126_algorithm_profiles_algorithmDefinitions, "find", <dynamic>[
                  (dynamic self, List argv) {
                    final temp1 = arg(argv, 0);
                    dynamic $system = get(temp1, "system");
                    dynamic $rule = get(temp1, "rule");
                    return both(($system == get($section, "system")), () => ($rule == get($fact, "rule")));
                  },
                ]);
                return <String, dynamic>{
                  ...fields($fact),
                  "scope": get($definition, "scope"),
                  "layer": (truth(invoke(get($fact, "rule"), "includes", <dynamic>["composite"]))
                      ? "composite"
                      : "natal"),
                  "methodRefs": get($definition, "methods"),
                  "ruleVersion": v126_algorithm_profiles_enrichmentVersion,
                  "calculationProfileId": plus(
                    plus(v126_algorithm_profiles_enrichmentVersion, ":"),
                    get($definition, "rule"),
                  ),
                  "limitations": <dynamic>[get($definition, "limitation")],
                };
                return absent;
              },
            ]),
          ),
        ],
      };
    },
  ]);
  return absent;
}
