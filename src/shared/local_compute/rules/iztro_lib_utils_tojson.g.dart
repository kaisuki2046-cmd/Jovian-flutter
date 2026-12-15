// GENERATED from node_modules/iztro/lib/utils/toJSON.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v147_toJSON_cache = <String, dynamic>{};
Map v147_toJSON_load() {
  final $exports = v147_toJSON_cache;
  if ($exports.isNotEmpty) return $exports;
  $exports["__esModule"] = true;
  dynamic $_clone = absent;
  dynamic $serialize = absent;

  put($exports, "serialize", absent);
  $_clone = (dynamic self, List argv) {
    dynamic $result_1 = absent;
    dynamic $result = absent;
    dynamic $value = arg(argv, 0);
    dynamic $references = arg(argv, 1);

    if ((((truth((kindOf($value) == "function")) || truth((kindOf($value) == "undefined"))) ||
            truth((kindOf($value) == "symbol"))) ||
        truth((kindOf($value) == "bigint")))) {
      return absent;
    }
    if ((truth(($value == null)) || truth((kindOf($value) != "object")))) {
      return ((truth((kindOf($value) == "number")) && !truth(invoke(numberFn, "isFinite", <dynamic>[$value])))
          ? null
          : $value);
    }
    if (truth(invoke($references, "has", <dynamic>[$value]))) {
      return absent;
    }
    invoke($references, "add", <dynamic>[$value]);
    if (truth(invoke(arrayFn, "isArray", <dynamic>[$value]))) {
      $result_1 = invoke($value, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $_a = absent;
          dynamic $item = arg(argv, 0);

          return ((truth((($_a = callFn($_clone, <dynamic>[$item, $references])) != null)) && truth(($_a != absent)))
              ? $_a
              : null);
          return absent;
        },
      ]);
      invoke($references, "delete", <dynamic>[$value]);
      return $result_1;
    }
    $result = <String, dynamic>{};
    invoke(invoke(objectClass, "entries", <dynamic>[$value]), "forEach", <dynamic>[
      (dynamic self, List argv) {
        dynamic $key = absent;
        dynamic $item = absent;
        dynamic $clonedItem = absent;
        dynamic $_a = arg(argv, 0);

        $key = get($_a, keyOf(0));
        $item = get($_a, keyOf(1));
        if (((truth(($key == "plugins")) || truth(($key == "astrolabe"))) ||
            truth(invoke($key, "startsWith", <dynamic>["_"])))) {
          return absent;
        }
        $clonedItem = callFn($_clone, <dynamic>[$item, $references]);
        if (truth((kindOf($clonedItem) != "undefined"))) {
          invoke(objectClass, "defineProperty", <dynamic>[
            $result,
            $key,
            <String, dynamic>{"value": $clonedItem, "enumerable": true, "configurable": true, "writable": true},
          ]);
        }
        return absent;
      },
    ]);
    invoke($references, "delete", <dynamic>[$value]);
    return $result;
    return absent;
  };
  $serialize = (dynamic self, List argv) {
    dynamic $instance = arg(argv, 0);

    return callFn($_clone, <dynamic>[$instance, construct(setFn, <dynamic>[])]);
    return absent;
  };
  put($exports, "serialize", $serialize);
  return $exports;
}
