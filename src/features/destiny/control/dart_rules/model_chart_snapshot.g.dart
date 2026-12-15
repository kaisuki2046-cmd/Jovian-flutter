// GENERATED from src/features/destiny/model/chart-snapshot.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v7_chart_snapshot_createDestinyChartSnapshot(dynamic self, List argv) {
  dynamic $reading = arg(argv, 0);
  final temp1 = valuesOf(get($reading, "charts")).toList();
  dynamic $bazi = arg(temp1, 0);
  dynamic $ziwei = arg(temp1, 1);
  dynamic $western = arg(temp1, 2);
  dynamic $store(dynamic self, List argv) {
    final temp2 = arg(argv, 0);
    dynamic $engineName = get(temp2, "engineName");
    dynamic $engineVersion = get(temp2, "engineVersion");
    dynamic $rulesetVersion = get(temp2, "rulesetVersion");
    dynamic $rawResult = get(temp2, "rawResult");
    dynamic $warning = get(temp2, "warning");
    return <String, dynamic>{
      "engineName": $engineName,
      "engineVersion": $engineVersion,
      "rulesetVersion": $rulesetVersion,
      "rawResult": $rawResult,
      ...fields((truth($warning) ? <String, dynamic>{"warning": $warning} : <String, dynamic>{})),
    };
    return absent;
  }

  return <String, dynamic>{
    "version": 1,
    "timeKnown": get(get(get($reading, "profile"), "time"), "timeKnown"),
    "samplingVersion": get(get($reading, "versions"), "sampling"),
    ...fields(
      both(get($reading, "birthContext"), () => <String, dynamic>{"birthContext": get($reading, "birthContext")}),
    ),
    "bazi": callFn($store, <dynamic>[$bazi]),
    "ziwei": callFn($store, <dynamic>[$ziwei]),
    "western": callFn($store, <dynamic>[$western]),
  };
  return absent;
}
