// GENERATED from node_modules/iztro/lib/astro/FunctionalHoroscope.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v145_FunctionalHoroscope_cache = <String, dynamic>{};
Map v145_FunctionalHoroscope_load() {
  final $exports = v145_FunctionalHoroscope_cache;
  if ($exports.isNotEmpty) return $exports;
  $exports["__esModule"] = true;
  dynamic $context_1 = absent;
  dynamic $i18n_1 = absent;
  dynamic $utils_1 = absent;
  dynamic $data_1 = absent;
  dynamic $toJSON_1 = absent;
  dynamic $_getHoroscopePalaceIndex = absent;
  dynamic $FunctionalHoroscope = absent;

  $context_1 = v143_context_load();
  $i18n_1 = ziweiNames;
  $utils_1 = v135_index_load();
  $data_1 = ziweiTables;
  $toJSON_1 = v147_toJSON_load();
  $_getHoroscopePalaceIndex = (dynamic self, List argv) {
    dynamic $_a = absent;
    dynamic $_b = absent;
    dynamic $palaceKey = absent;
    dynamic $$ = arg(argv, 0);
    dynamic $scope = arg(argv, 1);
    dynamic $palaceName = arg(argv, 2);

    if (truth(($scope == "origin"))) {
      return ((truth(
                (($_b =
                        ((truth((($_a = invoke(get($$, "astrolabe"), "palace", <dynamic>[$palaceName])) == null)) ||
                            truth(($_a == absent)))
                        ? absent
                        : get($_a, "index"))) !=
                    null),
              ) &&
              truth(($_b != absent)))
          ? $_b
          : (-1));
    }
    $palaceKey = callFn(get($i18n_1, "kot"), <dynamic>[$palaceName, "Palace"]);
    return invoke(get(get($$, keyOf($scope)), "palaceNames"), "findIndex", <dynamic>[
      (dynamic self, List argv) {
        dynamic $name = arg(argv, 0);

        return (callFn(get($i18n_1, "kot"), <dynamic>[$name, "Palace"]) == $palaceKey);
        return absent;
      },
    ]);
    return absent;
  };
  $FunctionalHoroscope = callFn((dynamic self, List argv) {
    late dynamic $FunctionalHoroscope;
    $FunctionalHoroscope = (dynamic self, List argv) {
      dynamic $_this = absent;
      dynamic $data = arg(argv, 0);
      dynamic $astrolabe = arg(argv, 1);

      $_this = self;
      put(self, "toJSON", (dynamic self, List argv) {
        return callFn(get($toJSON_1, "serialize"), <dynamic>[$_this]);
        return absent;
      });
      put(self, "agePalace", (dynamic self, List argv) {
        return invoke(get($_this, "astrolabe"), "palace", <dynamic>[get(get($_this, "age"), "index")]);
        return absent;
      });
      put(self, "palace", (dynamic self, List argv) {
        dynamic $targetPalaceIndex = absent;
        dynamic $palaceName = arg(argv, 0);
        dynamic $scope = arg(argv, 1);

        $targetPalaceIndex = callFn($_getHoroscopePalaceIndex, <dynamic>[$_this, $scope, $palaceName]);
        return (truth(relation($targetPalaceIndex, "<", 0))
            ? absent
            : invoke(get($_this, "astrolabe"), "palace", <dynamic>[$targetPalaceIndex]));
        return absent;
      });
      put(self, "surroundPalaces", (dynamic self, List argv) {
        dynamic $targetPalaceIndex = absent;
        dynamic $palaceName = arg(argv, 0);
        dynamic $scope = arg(argv, 1);

        $targetPalaceIndex = callFn($_getHoroscopePalaceIndex, <dynamic>[$_this, $scope, $palaceName]);
        return (truth(relation($targetPalaceIndex, "<", 0))
            ? absent
            : invoke(get($_this, "astrolabe"), "surroundedPalaces", <dynamic>[$targetPalaceIndex]));
        return absent;
      });
      put(self, "hasHoroscopeStars", (dynamic self, List argv) {
        dynamic $palaceIndex = absent;
        dynamic $stars = absent;
        dynamic $starKeys = absent;
        dynamic $horoscopeStarKeys = absent;
        dynamic $palaceName = arg(argv, 0);
        dynamic $scope = arg(argv, 1);
        dynamic $horoscopeStar = arg(argv, 2);

        if ((!truth(get(get($_this, "decadal"), "stars")) || !truth(get(get($_this, "yearly"), "stars")))) {
          return false;
        }
        $palaceIndex = callFn($_getHoroscopePalaceIndex, <dynamic>[$_this, $scope, $palaceName]);
        if (truth(relation($palaceIndex, "<", 0))) {
          return false;
        }
        $stars = get(
          callFn(get($utils_1, "mergeStars"), <dynamic>[
            get(get($_this, "decadal"), "stars"),
            get(get($_this, "yearly"), "stars"),
          ]),
          keyOf($palaceIndex),
        );
        $starKeys = invoke($stars, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $item = arg(argv, 0);

            return callFn(get($i18n_1, "kot"), <dynamic>[get($item, "name")]);
            return absent;
          },
        ]);
        $horoscopeStarKeys = invoke($horoscopeStar, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $item = arg(argv, 0);

            return callFn(get($i18n_1, "kot"), <dynamic>[$item]);
            return absent;
          },
        ]);
        return invoke($horoscopeStarKeys, "every", <dynamic>[
          (dynamic self, List argv) {
            dynamic $star = arg(argv, 0);

            return invoke($starKeys, "includes", <dynamic>[$star]);
            return absent;
          },
        ]);
        return absent;
      });
      put(self, "notHaveHoroscopeStars", (dynamic self, List argv) {
        dynamic $palaceIndex = absent;
        dynamic $stars = absent;
        dynamic $starKeys = absent;
        dynamic $horoscopeStarKeys = absent;
        dynamic $palaceName = arg(argv, 0);
        dynamic $scope = arg(argv, 1);
        dynamic $horoscopeStar = arg(argv, 2);

        if ((!truth(get(get($_this, "decadal"), "stars")) || !truth(get(get($_this, "yearly"), "stars")))) {
          return false;
        }
        $palaceIndex = callFn($_getHoroscopePalaceIndex, <dynamic>[$_this, $scope, $palaceName]);
        if (truth(relation($palaceIndex, "<", 0))) {
          return false;
        }
        $stars = get(
          callFn(get($utils_1, "mergeStars"), <dynamic>[
            get(get($_this, "decadal"), "stars"),
            get(get($_this, "yearly"), "stars"),
          ]),
          keyOf($palaceIndex),
        );
        $starKeys = invoke($stars, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $item = arg(argv, 0);

            return callFn(get($i18n_1, "kot"), <dynamic>[get($item, "name")]);
            return absent;
          },
        ]);
        $horoscopeStarKeys = invoke($horoscopeStar, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $item = arg(argv, 0);

            return callFn(get($i18n_1, "kot"), <dynamic>[$item]);
            return absent;
          },
        ]);
        return invoke($horoscopeStarKeys, "every", <dynamic>[
          (dynamic self, List argv) {
            dynamic $star = arg(argv, 0);

            return (!truth(invoke($starKeys, "includes", <dynamic>[$star])));
            return absent;
          },
        ]);
        return absent;
      });
      put(self, "hasOneOfHoroscopeStars", (dynamic self, List argv) {
        dynamic $palaceIndex = absent;
        dynamic $stars = absent;
        dynamic $starKeys = absent;
        dynamic $horoscopeStarKeys = absent;
        dynamic $palaceName = arg(argv, 0);
        dynamic $scope = arg(argv, 1);
        dynamic $horoscopeStar = arg(argv, 2);

        if ((!truth(get(get($_this, "decadal"), "stars")) || !truth(get(get($_this, "yearly"), "stars")))) {
          return false;
        }
        $palaceIndex = callFn($_getHoroscopePalaceIndex, <dynamic>[$_this, $scope, $palaceName]);
        if (truth(relation($palaceIndex, "<", 0))) {
          return false;
        }
        $stars = get(
          callFn(get($utils_1, "mergeStars"), <dynamic>[
            get(get($_this, "decadal"), "stars"),
            get(get($_this, "yearly"), "stars"),
          ]),
          keyOf($palaceIndex),
        );
        $starKeys = invoke($stars, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $item = arg(argv, 0);

            return callFn(get($i18n_1, "kot"), <dynamic>[get($item, "name")]);
            return absent;
          },
        ]);
        $horoscopeStarKeys = invoke($horoscopeStar, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $item = arg(argv, 0);

            return callFn(get($i18n_1, "kot"), <dynamic>[$item]);
            return absent;
          },
        ]);
        return invoke($horoscopeStarKeys, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $star = arg(argv, 0);

            return invoke($starKeys, "includes", <dynamic>[$star]);
            return absent;
          },
        ]);
        return absent;
      });
      put(self, "hasHoroscopeMutagen", (dynamic self, List argv) {
        dynamic $_a = absent;
        dynamic $_b = absent;
        dynamic $_c = absent;
        dynamic $_d = absent;
        dynamic $palaceIndex = absent;
        dynamic $majorStars = absent;
        dynamic $minorStars = absent;
        dynamic $stars = absent;
        dynamic $mutagenIndex = absent;
        dynamic $palaceName = arg(argv, 0);
        dynamic $scope = arg(argv, 1);
        dynamic $horoscopeMutagen = arg(argv, 2);

        if (truth(($scope == "origin"))) {
          return false;
        }
        $palaceIndex = callFn($_getHoroscopePalaceIndex, <dynamic>[$_this, $scope, $palaceName]);
        if (truth(relation($palaceIndex, "<", 0))) {
          return false;
        }
        $majorStars =
            ((truth(
                  (($_b =
                          ((truth(
                                (($_a = invoke(get($_this, "astrolabe"), "palace", <dynamic>[$palaceIndex])) == null),
                              ) ||
                              truth(($_a == absent)))
                          ? absent
                          : get($_a, "majorStars"))) !=
                      null),
                ) &&
                truth(($_b != absent)))
            ? $_b
            : <dynamic>[]);
        $minorStars =
            ((truth(
                  (($_d =
                          ((truth(
                                (($_c = invoke(get($_this, "astrolabe"), "palace", <dynamic>[$palaceIndex])) == null),
                              ) ||
                              truth(($_c == absent)))
                          ? absent
                          : get($_c, "minorStars"))) !=
                      null),
                ) &&
                truth(($_d != absent)))
            ? $_d
            : <dynamic>[]);
        $stars = invoke(
          get(
            callFn(get($utils_1, "mergeStars"), <dynamic>[
              <dynamic>[$majorStars],
              <dynamic>[$minorStars],
            ]),
            keyOf(0),
          ),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $star = arg(argv, 0);

              return callFn(get($i18n_1, "kot"), <dynamic>[get($star, "name")]);
              return absent;
            },
          ],
        );
        $mutagenIndex = invoke(get($data_1, "MUTAGEN"), "indexOf", <dynamic>[
          callFn(get($i18n_1, "kot"), <dynamic>[$horoscopeMutagen]),
        ]);
        return invoke($stars, "includes", <dynamic>[
          callFn(get($i18n_1, "kot"), <dynamic>[get(get(get($_this, keyOf($scope)), "mutagen"), keyOf($mutagenIndex))]),
        ]);
        return absent;
      });
      put(self, "lunarDate", get($data, "lunarDate"));
      put(self, "solarDate", get($data, "solarDate"));
      put(self, "decadal", get($data, "decadal"));
      put(self, "age", get($data, "age"));
      put(self, "yearly", get($data, "yearly"));
      put(self, "monthly", get($data, "monthly"));
      put(self, "daily", get($data, "daily"));
      put(self, "hourly", get($data, "hourly"));
      put(self, "astrolabe", $astrolabe);
      return self;
      return absent;
    };
    return $FunctionalHoroscope;
    return absent;
  }, <dynamic>[]);
  put($exports, "default", $FunctionalHoroscope);
  callFn(get($context_1, "registerContextClass"), <dynamic>[get($FunctionalHoroscope, "prototype")]);
  return $exports;
}
