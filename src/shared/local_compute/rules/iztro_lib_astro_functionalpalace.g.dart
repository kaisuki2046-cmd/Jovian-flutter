// GENERATED from node_modules/iztro/lib/astro/FunctionalPalace.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v148_FunctionalPalace_cache = <String, dynamic>{};
Map v148_FunctionalPalace_load() {
  final $exports = v148_FunctionalPalace_cache;
  if ($exports.isNotEmpty) return $exports;
  $exports["__esModule"] = true;
  dynamic $context_1 = absent;
  dynamic $analyzer_1 = absent;
  dynamic $toJSON_1 = absent;
  dynamic $FunctionalPalace = absent;

  $context_1 = v143_context_load();
  $analyzer_1 = v144_analyzer_load();
  $toJSON_1 = v147_toJSON_load();
  $FunctionalPalace = callFn((dynamic self, List argv) {
    late dynamic $FunctionalPalace;
    $FunctionalPalace = (dynamic self, List argv) {
      dynamic $_this = absent;
      dynamic $data = arg(argv, 0);

      $_this = self;
      put(self, "toJSON", (dynamic self, List argv) {
        return callFn(get($toJSON_1, "serialize"), <dynamic>[$_this]);
        return absent;
      });
      put(self, "has", (dynamic self, List argv) {
        dynamic $stars = arg(argv, 0);

        return callFn(get($analyzer_1, "hasStars"), <dynamic>[$_this, $stars]);
        return absent;
      });
      put(self, "notHave", (dynamic self, List argv) {
        dynamic $stars = arg(argv, 0);

        return callFn(get($analyzer_1, "notHaveStars"), <dynamic>[$_this, $stars]);
        return absent;
      });
      put(self, "hasOneOf", (dynamic self, List argv) {
        dynamic $stars = arg(argv, 0);

        return callFn(get($analyzer_1, "hasOneOfStars"), <dynamic>[$_this, $stars]);
        return absent;
      });
      put(self, "hasMutagen", (dynamic self, List argv) {
        dynamic $mutagen = arg(argv, 0);

        return callFn(get($analyzer_1, "hasMutagenInPlace"), <dynamic>[$_this, $mutagen]);
        return absent;
      });
      put(self, "notHaveMutagen", (dynamic self, List argv) {
        dynamic $mutagen = arg(argv, 0);

        return callFn(get($analyzer_1, "notHaveMutagenInPalce"), <dynamic>[$_this, $mutagen]);
        return absent;
      });
      put(self, "isEmpty", (dynamic self, List argv) {
        dynamic $_a = absent;
        dynamic $excludeStars = arg(argv, 0);

        if (truth(
          ((truth((($_a = get($_this, "majorStars")) == null)) || truth(($_a == absent)))
              ? absent
              : get(
                  invoke($_a, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $star = arg(argv, 0);

                      return (get($star, "type") == "major");
                      return absent;
                    },
                  ]),
                  "length",
                )),
        )) {
          return false;
        }
        if ((truth(
              ((truth(($excludeStars == null)) || truth(($excludeStars == absent)))
                  ? absent
                  : get($excludeStars, "length")),
            ) &&
            truth(invoke($_this, "hasOneOf", <dynamic>[$excludeStars])))) {
          return false;
        }
        return true;
        return absent;
      });
      put(self, "setAstrolabe", (dynamic self, List argv) {
        dynamic $astro = arg(argv, 0);

        return put($_this, "_astrolabe", $astro);
        return absent;
      });
      put(self, "astrolabe", (dynamic self, List argv) {
        return get($_this, "_astrolabe");
        return absent;
      });
      put(self, "fliesTo", (dynamic self, List argv) {
        dynamic $_a = absent;
        dynamic $toPalace = absent;
        dynamic $heavenlyStem = absent;
        dynamic $stars = absent;
        dynamic $to = arg(argv, 0);
        dynamic $withMutagens = arg(argv, 1);

        $toPalace = ((truth((($_a = invoke($_this, "astrolabe", <dynamic>[])) == null)) || truth(($_a == absent)))
            ? absent
            : invoke($_a, "palace", <dynamic>[$to]));
        if (!truth($toPalace)) {
          return false;
        }
        $heavenlyStem = get($_this, "heavenlyStem");
        $stars = callFn(get($analyzer_1, "mutagensToStars"), <dynamic>[$heavenlyStem, $withMutagens]);
        if ((!truth($stars) || !truth(get($stars, "length")))) {
          return false;
        }
        return invoke($toPalace, "has", <dynamic>[$stars]);
        return absent;
      });
      put(self, "fliesOneOfTo", (dynamic self, List argv) {
        dynamic $_a = absent;
        dynamic $toPalace = absent;
        dynamic $heavenlyStem = absent;
        dynamic $stars = absent;
        dynamic $to = arg(argv, 0);
        dynamic $withMutagens = arg(argv, 1);

        $toPalace = ((truth((($_a = invoke($_this, "astrolabe", <dynamic>[])) == null)) || truth(($_a == absent)))
            ? absent
            : invoke($_a, "palace", <dynamic>[$to]));
        if (!truth($toPalace)) {
          return false;
        }
        $heavenlyStem = get($_this, "heavenlyStem");
        $stars = callFn(get($analyzer_1, "mutagensToStars"), <dynamic>[$heavenlyStem, $withMutagens]);
        if ((!truth($stars) || !truth(get($stars, "length")))) {
          return true;
        }
        return invoke($toPalace, "hasOneOf", <dynamic>[$stars]);
        return absent;
      });
      put(self, "notFlyTo", (dynamic self, List argv) {
        dynamic $_a = absent;
        dynamic $toPalace = absent;
        dynamic $heavenlyStem = absent;
        dynamic $stars = absent;
        dynamic $to = arg(argv, 0);
        dynamic $withMutagens = arg(argv, 1);

        $toPalace = ((truth((($_a = invoke($_this, "astrolabe", <dynamic>[])) == null)) || truth(($_a == absent)))
            ? absent
            : invoke($_a, "palace", <dynamic>[$to]));
        if (!truth($toPalace)) {
          return false;
        }
        $heavenlyStem = get($_this, "heavenlyStem");
        $stars = callFn(get($analyzer_1, "mutagensToStars"), <dynamic>[$heavenlyStem, $withMutagens]);
        if ((!truth($stars) || !truth(get($stars, "length")))) {
          return true;
        }
        return invoke($toPalace, "notHave", <dynamic>[$stars]);
        return absent;
      });
      put(self, "selfMutaged", (dynamic self, List argv) {
        dynamic $heavenlyStem = absent;
        dynamic $stars = absent;
        dynamic $withMutagens = arg(argv, 0);

        $heavenlyStem = get($_this, "heavenlyStem");
        $stars = callFn(get($analyzer_1, "mutagensToStars"), <dynamic>[$heavenlyStem, $withMutagens]);
        return invoke($_this, "has", <dynamic>[$stars]);
        return absent;
      });
      put(self, "selfMutagedOneOf", (dynamic self, List argv) {
        dynamic $muts = absent;
        dynamic $heavenlyStem = absent;
        dynamic $stars = absent;
        dynamic $withMutagens = arg(argv, 0);

        $muts = <dynamic>[];
        if ((!truth($withMutagens) || !truth(get($withMutagens, "length")))) {
          ($muts = <dynamic>["禄", "权", "科", "忌"]);
        } else {
          ($muts = $withMutagens);
        }
        $heavenlyStem = get($_this, "heavenlyStem");
        $stars = callFn(get($analyzer_1, "mutagensToStars"), <dynamic>[$heavenlyStem, $muts]);
        return invoke($_this, "hasOneOf", <dynamic>[$stars]);
        return absent;
      });
      put(self, "notSelfMutaged", (dynamic self, List argv) {
        dynamic $muts = absent;
        dynamic $heavenlyStem = absent;
        dynamic $stars = absent;
        dynamic $withMutagens = arg(argv, 0);

        $muts = <dynamic>[];
        if ((!truth($withMutagens) || !truth(get($withMutagens, "length")))) {
          ($muts = <dynamic>["禄", "权", "科", "忌"]);
        } else {
          ($muts = $withMutagens);
        }
        $heavenlyStem = get($_this, "heavenlyStem");
        $stars = callFn(get($analyzer_1, "mutagensToStars"), <dynamic>[$heavenlyStem, $muts]);
        return invoke($_this, "notHave", <dynamic>[$stars]);
        return absent;
      });
      put(self, "mutagedPlaces", (dynamic self, List argv) {
        dynamic $heavenlyStem = absent;
        dynamic $astrolabe = absent;
        dynamic $stars = absent;

        $heavenlyStem = get($_this, "heavenlyStem");
        $astrolabe = invoke($_this, "astrolabe", <dynamic>[]);
        if (!truth($astrolabe)) {
          return <dynamic>[];
        }
        $stars = callFn(get($analyzer_1, "mutagensToStars"), <dynamic>[
          $heavenlyStem,
          <dynamic>["禄", "权", "科", "忌"],
        ]);
        return invoke($stars, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $star = arg(argv, 0);

            return invoke(invoke($astrolabe, "star", <dynamic>[$star]), "palace", <dynamic>[]);
            return absent;
          },
        ]);
        return absent;
      });
      put(self, "index", get($data, "index"));
      put(self, "name", get($data, "name"));
      put(self, "isBodyPalace", get($data, "isBodyPalace"));
      put(self, "isOriginalPalace", get($data, "isOriginalPalace"));
      put(self, "heavenlyStem", get($data, "heavenlyStem"));
      put(self, "earthlyBranch", get($data, "earthlyBranch"));
      put(self, "majorStars", get($data, "majorStars"));
      put(self, "minorStars", get($data, "minorStars"));
      put(self, "adjectiveStars", get($data, "adjectiveStars"));
      put(self, "changsheng12", get($data, "changsheng12"));
      put(self, "boshi12", get($data, "boshi12"));
      put(self, "jiangqian12", get($data, "jiangqian12"));
      put(self, "suiqian12", get($data, "suiqian12"));
      put(self, "decadal", get($data, "decadal"));
      put(self, "ages", get($data, "ages"));
      return self;
      return absent;
    };
    return $FunctionalPalace;
    return absent;
  }, <dynamic>[]);
  put($exports, "default", $FunctionalPalace);
  callFn(get($context_1, "registerContextClass"), <dynamic>[get($FunctionalPalace, "prototype")]);
  return $exports;
}
