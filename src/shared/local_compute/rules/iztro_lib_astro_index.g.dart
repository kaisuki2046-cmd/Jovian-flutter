// GENERATED from node_modules/iztro/lib/astro/index.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v134_index_cache = <String, dynamic>{};
Map v134_index_load() {
  final $exports = v134_index_cache;
  if ($exports.isNotEmpty) return $exports;
  $exports["__esModule"] = true;
  dynamic $i18n_1 = absent;

  put($exports, "getLanguage", put($exports, "setLanguage", absent));
  callFn(exportFn, <dynamic>[v138_palace_load(), $exports]);
  callFn(exportFn, <dynamic>[v139_astro_load(), $exports]);
  $i18n_1 = ziweiNames;
  $exports["setLanguage"] = callFn((dynamic self, List argv) {
    return get($i18n_1, "setLanguage");
    return absent;
  }, []);
  $exports["getLanguage"] = callFn((dynamic self, List argv) {
    return get($i18n_1, "getLanguage");
    return absent;
  }, []);
  return $exports;
}
