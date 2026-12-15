// GENERATED from src/features/fortune/control/bazi-zpqz-printed-luck.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v107_bazi_zpqz_printed_luck_matchZpqzPrintedLuck(dynamic self, List argv) {
  dynamic $cases = arg(argv, 0);
  dynamic $readings = arg(argv, 1);
  dynamic $luckPillar = arg(argv, 2);
  dynamic $printedLuck = invoke($cases, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp1 = arg(argv, 0);
      dynamic $id = get(temp1, "id");
      dynamic $name = get(temp1, "name");
      dynamic $matches = get(temp1, "matches");
      dynamic $source = (truth(($matches == true)) ? get($readings, keyOf($id)) : absent);
      dynamic $period = maybeInvoke(maybeGet($source, "periods"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return invoke(get($row, "pillars"), "includes", <dynamic>[$luckPillar]);
        },
      ]);
      return ((truth($source) && truth($period))
          ? <dynamic>[
              <String, dynamic>{
                "id": $id,
                "name": $name,
                "premise": get($source, "premise"),
                "assessment": get($period, "assessment"),
              },
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  return <String, dynamic>{
    "printedLuck": $printedLuck,
    "printedLuckCaseIds": invoke($printedLuck, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "id");
      },
    ]),
  };
  return absent;
}
