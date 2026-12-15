// GENERATED from node_modules/lunar-lite/lib/utils.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v162_utils_cache = <String, dynamic>{};
Map v162_utils_load() {
  final $exports = v162_utils_cache;
  if ($exports.isNotEmpty) return $exports;
  $exports["__esModule"] = true;
  dynamic $fixIndex = absent;

  put($exports, "fixIndex", absent);
  $fixIndex = (dynamic self, List argv) {
    dynamic $res = absent;
    dynamic $index = arg(argv, 0);
    dynamic $max = arg(argv, 1);

    if (truth(($max == absent))) {
      ($max = 12);
    }
    if (truth(relation($index, "<", 0))) {
      return callFn(get($exports, "fixIndex"), <dynamic>[plus($index, $max), $max]);
    }
    if (truth(relation($index, ">", ($max - 1)))) {
      return callFn(get($exports, "fixIndex"), <dynamic>[($index - $max), $max]);
    }
    $res = (truth(((1 / $index) == (-double.infinity))) ? 0 : $index);
    return $res;
    return absent;
  };
  put($exports, "fixIndex", $fixIndex);
  return $exports;
}
