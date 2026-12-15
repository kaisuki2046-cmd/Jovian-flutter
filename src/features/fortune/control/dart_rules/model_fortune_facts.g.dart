// GENERATED from src/features/fortune/model/fortune-facts.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v117_fortune_facts_clientFortuneRunId = "client";
dynamic v117_fortune_facts_isFortuneMethodEnabled(dynamic self, List argv) {
  dynamic $period = arg(argv, 0);
  dynamic $method = arg(argv, 1);
  return either(($period != "week"), () => ($method == "western"));
  return absent;
}
