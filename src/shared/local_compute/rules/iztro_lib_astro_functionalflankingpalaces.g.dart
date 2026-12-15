// GENERATED from node_modules/iztro/lib/astro/FunctionalFlankingPalaces.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v160_FunctionalFlankingPalaces_cache = <String, dynamic>{};
Map v160_FunctionalFlankingPalaces_load() {
  final $exports = v160_FunctionalFlankingPalaces_cache;
  if ($exports.isNotEmpty) return $exports;
  $exports["__esModule"] = true;
  dynamic $context_1 = absent;
  dynamic $toJSON_1 = absent;
  dynamic $analyzer_1 = absent;
  dynamic $FunctionalFlankingPalaces = absent;

  put($exports, "FunctionalFlankingPalaces", absent);
  $context_1 = v143_context_load();
  $toJSON_1 = v147_toJSON_load();
  $analyzer_1 = v144_analyzer_load();
  $FunctionalFlankingPalaces = callFn((dynamic self, List argv) {
    late dynamic $FunctionalFlankingPalaces;
    $FunctionalFlankingPalaces = (dynamic self, List argv) {
      dynamic $_this = absent;
      dynamic $previous = absent;
      dynamic $next = absent;
      dynamic $_a = arg(argv, 0);

      $_this = self;
      $previous = get($_a, "previous");
      $next = get($_a, "next");
      put(self, "toJSON", (dynamic self, List argv) {
        return callFn(get($toJSON_1, "serialize"), <dynamic>[$_this]);
        return absent;
      });
      put(self, "have", (dynamic self, List argv) {
        dynamic $stars = arg(argv, 0);

        return callFn(get($analyzer_1, "isFlankedByStars"), <dynamic>[$_this, $stars]);
        return absent;
      });
      put(self, "notHave", (dynamic self, List argv) {
        dynamic $stars = arg(argv, 0);

        return callFn(get($analyzer_1, "notFlankedByStars"), <dynamic>[$_this, $stars]);
        return absent;
      });
      put(self, "haveOneOf", (dynamic self, List argv) {
        dynamic $stars = arg(argv, 0);

        return callFn(get($analyzer_1, "isFlankedByOneOfStars"), <dynamic>[$_this, $stars]);
        return absent;
      });
      put(self, "haveMutagen", (dynamic self, List argv) {
        dynamic $mutagen = arg(argv, 0);

        return either(
          invoke(get($_this, "previous"), "hasMutagen", <dynamic>[$mutagen]),
          () => invoke(get($_this, "next"), "hasMutagen", <dynamic>[$mutagen]),
        );
        return absent;
      });
      put(self, "notHaveMutagen", (dynamic self, List argv) {
        dynamic $mutagen = arg(argv, 0);

        return (!truth(invoke($_this, "haveMutagen", <dynamic>[$mutagen])));
        return absent;
      });
      put(self, "previous", $previous);
      put(self, "next", $next);
      return absent;
    };
    return $FunctionalFlankingPalaces;
    return absent;
  }, <dynamic>[]);
  put($exports, "FunctionalFlankingPalaces", $FunctionalFlankingPalaces);
  callFn(get($context_1, "registerContextClass"), <dynamic>[get($FunctionalFlankingPalaces, "prototype")]);
  return $exports;
}
