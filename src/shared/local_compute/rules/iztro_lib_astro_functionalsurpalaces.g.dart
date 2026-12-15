// GENERATED from node_modules/iztro/lib/astro/FunctionalSurpalaces.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v159_FunctionalSurpalaces_cache = <String, dynamic>{};
Map v159_FunctionalSurpalaces_load() {
  final $exports = v159_FunctionalSurpalaces_cache;
  if ($exports.isNotEmpty) return $exports;
  $exports["__esModule"] = true;
  dynamic $context_1 = absent;
  dynamic $analyzer_1 = absent;
  dynamic $toJSON_1 = absent;
  dynamic $FunctionalSurpalaces = absent;

  put($exports, "FunctionalSurpalaces", absent);
  $context_1 = v143_context_load();
  $analyzer_1 = v144_analyzer_load();
  $toJSON_1 = v147_toJSON_load();
  $FunctionalSurpalaces = callFn((dynamic self, List argv) {
    late dynamic $FunctionalSurpalaces;
    $FunctionalSurpalaces = (dynamic self, List argv) {
      dynamic $_this = absent;
      dynamic $target = absent;
      dynamic $opposite = absent;
      dynamic $wealth = absent;
      dynamic $career = absent;
      dynamic $_a = arg(argv, 0);

      $_this = self;
      $target = get($_a, "target");
      $opposite = get($_a, "opposite");
      $wealth = get($_a, "wealth");
      $career = get($_a, "career");
      put(self, "toJSON", (dynamic self, List argv) {
        return callFn(get($toJSON_1, "serialize"), <dynamic>[$_this]);
        return absent;
      });
      put(self, "have", (dynamic self, List argv) {
        dynamic $stars = arg(argv, 0);

        return callFn(get($analyzer_1, "isSurroundedByStars"), <dynamic>[$_this, $stars]);
        return absent;
      });
      put(self, "notHave", (dynamic self, List argv) {
        dynamic $stars = arg(argv, 0);

        return callFn(get($analyzer_1, "notSurroundedByStars"), <dynamic>[$_this, $stars]);
        return absent;
      });
      put(self, "haveOneOf", (dynamic self, List argv) {
        dynamic $stars = arg(argv, 0);

        return callFn(get($analyzer_1, "isSurroundedByOneOfStars"), <dynamic>[$_this, $stars]);
        return absent;
      });
      put(self, "haveMutagen", (dynamic self, List argv) {
        dynamic $mutagen = arg(argv, 0);

        return either(
          either(
            either(
              invoke(get($_this, "target"), "hasMutagen", <dynamic>[$mutagen]),
              () => invoke(get($_this, "opposite"), "hasMutagen", <dynamic>[$mutagen]),
            ),
            () => invoke(get($_this, "wealth"), "hasMutagen", <dynamic>[$mutagen]),
          ),
          () => invoke(get($_this, "career"), "hasMutagen", <dynamic>[$mutagen]),
        );
        return absent;
      });
      put(self, "notHaveMutagen", (dynamic self, List argv) {
        dynamic $mutagen = arg(argv, 0);

        return (!truth(invoke($_this, "haveMutagen", <dynamic>[$mutagen])));
        return absent;
      });
      put(self, "target", $target);
      put(self, "opposite", $opposite);
      put(self, "wealth", $wealth);
      put(self, "career", $career);
      return absent;
    };
    return $FunctionalSurpalaces;
    return absent;
  }, <dynamic>[]);
  put($exports, "FunctionalSurpalaces", $FunctionalSurpalaces);
  callFn(get($context_1, "registerContextClass"), <dynamic>[get($FunctionalSurpalaces, "prototype")]);
  return $exports;
}
