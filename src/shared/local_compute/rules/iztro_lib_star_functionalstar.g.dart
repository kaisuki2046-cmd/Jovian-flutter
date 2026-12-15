// GENERATED from node_modules/iztro/lib/star/FunctionalStar.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v149_FunctionalStar_cache = <String, dynamic>{};
Map v149_FunctionalStar_load() {
  final $exports = v149_FunctionalStar_cache;
  if ($exports.isNotEmpty) return $exports;
  $exports["__esModule"] = true;
  dynamic $context_1 = absent;
  dynamic $i18n_1 = absent;
  dynamic $toJSON_1 = absent;
  dynamic $FunctionalStar = absent;

  $context_1 = v143_context_load();
  $i18n_1 = ziweiNames;
  $toJSON_1 = v147_toJSON_load();
  $FunctionalStar = callFn((dynamic self, List argv) {
    late dynamic $FunctionalStar;
    $FunctionalStar = (dynamic self, List argv) {
      dynamic $_this = absent;
      dynamic $data = arg(argv, 0);

      $_this = self;
      put(self, "toJSON", (dynamic self, List argv) {
        return callFn(get($toJSON_1, "serialize"), <dynamic>[$_this]);
        return absent;
      });
      put(self, "oppositePalace", (dynamic self, List argv) {
        if ((!truth(get($_this, "_palace")) || !truth(get($_this, "_astrolabe")))) {
          return absent;
        }
        return get(
          invoke(get($_this, "_astrolabe"), "surroundedPalaces", <dynamic>[get(get($_this, "_palace"), "name")]),
          "opposite",
        );
        return absent;
      });
      put(self, "setPalace", (dynamic self, List argv) {
        dynamic $p = arg(argv, 0);

        put($_this, "_palace", $p);
        return absent;
      });
      put(self, "setAstrolabe", (dynamic self, List argv) {
        dynamic $a = arg(argv, 0);

        put($_this, "_astrolabe", $a);
        return absent;
      });
      put(self, "palace", (dynamic self, List argv) {
        return get($_this, "_palace");
        return absent;
      });
      put(self, "surroundedPalaces", (dynamic self, List argv) {
        dynamic $_a = absent;

        if (!truth(get($_this, "_palace"))) {
          return absent;
        }
        return ((truth((($_a = get($_this, "_astrolabe")) == null)) || truth(($_a == absent)))
            ? absent
            : invoke($_a, "surroundedPalaces", <dynamic>[get(get($_this, "_palace"), "name")]));
        return absent;
      });
      put(self, "withMutagen", (dynamic self, List argv) {
        dynamic $mutagen = arg(argv, 0);

        if (truth(invoke(arrayFn, "isArray", <dynamic>[$mutagen]))) {
          return invoke($mutagen, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $mtg = arg(argv, 0);

              return both(
                get($_this, "mutagen"),
                () =>
                    (callFn(get($i18n_1, "kot"), <dynamic>[$mtg]) ==
                    callFn(get($i18n_1, "kot"), <dynamic>[get($_this, "mutagen")])),
              );
              return absent;
            },
          ]);
        }
        return both(
          (!!truth(get($_this, "mutagen"))),
          () =>
              (callFn(get($i18n_1, "kot"), <dynamic>[$mutagen]) ==
              callFn(get($i18n_1, "kot"), <dynamic>[get($_this, "mutagen")])),
        );
        return absent;
      });
      put(self, "withBrightness", (dynamic self, List argv) {
        dynamic $brightness = arg(argv, 0);

        if (truth(invoke(arrayFn, "isArray", <dynamic>[$brightness]))) {
          return invoke($brightness, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $brit = arg(argv, 0);

              return both(
                !equalLoose(get($_this, "brightness"), absent),
                () =>
                    (callFn(get($i18n_1, "kot"), <dynamic>[$brit]) ==
                    callFn(get($i18n_1, "kot"), <dynamic>[get($_this, "brightness")])),
              );
              return absent;
            },
          ]);
        }
        return both(
          (!!truth(get($_this, "brightness"))),
          () =>
              (callFn(get($i18n_1, "kot"), <dynamic>[$brightness]) ==
              callFn(get($i18n_1, "kot"), <dynamic>[get($_this, "brightness")])),
        );
        return absent;
      });
      put(self, "name", get($data, "name"));
      put(self, "type", get($data, "type"));
      put(self, "scope", get($data, "scope"));
      put(self, "brightness", get($data, "brightness"));
      put(self, "mutagen", get($data, "mutagen"));
      return self;
      return absent;
    };
    return $FunctionalStar;
    return absent;
  }, <dynamic>[]);
  put($exports, "default", $FunctionalStar);
  callFn(get($context_1, "registerContextClass"), <dynamic>[get($FunctionalStar, "prototype")]);
  return $exports;
}
