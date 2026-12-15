// GENERATED from node_modules/iztro/lib/astro/analyzer.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v144_analyzer_cache = <String, dynamic>{};
Map v144_analyzer_load() {
  final $exports = v144_analyzer_cache;
  if ($exports.isNotEmpty) return $exports;
  $exports["__esModule"] = true;
  dynamic $data_1 = absent;
  dynamic $i18n_1 = absent;
  dynamic $utils_1 = absent;
  dynamic $FunctionalSurpalaces_1 = absent;
  dynamic $FunctionalFlankingPalaces_1 = absent;
  dynamic $_concatStars = absent;
  dynamic $_includeAll = absent;
  dynamic $_excludeAll = absent;
  dynamic $_includeOneOf = absent;
  dynamic $_includeMutagen = absent;
  dynamic $_getAllStarsInSurroundedPalaces = absent;
  dynamic $_getAllStarsInFlankingPalaces = absent;
  dynamic $getSurroundedPalaces = absent;
  dynamic $getFlankingPalaces = absent;
  dynamic $getPalace = absent;
  dynamic $hasStars = absent;
  dynamic $hasMutagenInPlace = absent;
  dynamic $notHaveMutagenInPalce = absent;
  dynamic $notHaveStars = absent;
  dynamic $hasOneOfStars = absent;
  dynamic $isSurroundedByStars = absent;
  dynamic $isSurroundedByOneOfStars = absent;
  dynamic $notSurroundedByStars = absent;
  dynamic $isFlankedByStars = absent;
  dynamic $isFlankedByOneOfStars = absent;
  dynamic $notFlankedByStars = absent;
  dynamic $mutagensToStars = absent;

  put(
    $exports,
    "mutagensToStars",
    put(
      $exports,
      "notFlankedByStars",
      put(
        $exports,
        "isFlankedByOneOfStars",
        put(
          $exports,
          "isFlankedByStars",
          put(
            $exports,
            "notSurroundedByStars",
            put(
              $exports,
              "isSurroundedByOneOfStars",
              put(
                $exports,
                "isSurroundedByStars",
                put(
                  $exports,
                  "hasOneOfStars",
                  put(
                    $exports,
                    "notHaveStars",
                    put(
                      $exports,
                      "notHaveMutagenInPalce",
                      put(
                        $exports,
                        "hasMutagenInPlace",
                        put(
                          $exports,
                          "hasStars",
                          put(
                            $exports,
                            "getPalace",
                            put($exports, "getFlankingPalaces", put($exports, "getSurroundedPalaces", absent)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  $data_1 = ziweiTables;
  $i18n_1 = ziweiNames;
  $utils_1 = v135_index_load();
  $FunctionalSurpalaces_1 = v159_FunctionalSurpalaces_load();
  $FunctionalFlankingPalaces_1 = v160_FunctionalFlankingPalaces_load();
  $_concatStars = (dynamic self, List argv) {
    dynamic $stars = absent;
    dynamic $_i = absent;

    $stars = <dynamic>[];
    {
      $_i = 0;
      for (; truth(relation($_i, "<", get(argv, "length"))); ($_i++)) {
        put($stars, keyOf($_i), get(argv, keyOf($_i)));
      }
    }
    return invoke(
      invoke(invoke(arrayFn, "from", <dynamic>[$stars]), "reduce", <dynamic>[
        (dynamic self, List argv) {
          dynamic $prev = arg(argv, 0);
          dynamic $next = arg(argv, 1);

          return callFn(spreadArrayFn, <dynamic>[
            callFn(spreadArrayFn, <dynamic>[<dynamic>[], $prev, true]),
            $next,
            true,
          ]);
          return absent;
        },
        <dynamic>[],
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $item = arg(argv, 0);

          return callFn(get($i18n_1, "kot"), <dynamic>[get($item, "name")]);
          return absent;
        },
      ],
    );
    return absent;
  };
  $_includeAll = (dynamic self, List argv) {
    dynamic $starKeys = absent;
    dynamic $allStarsInPalace = arg(argv, 0);
    dynamic $targetStars = arg(argv, 1);

    $starKeys = invoke($targetStars, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $item = arg(argv, 0);

        return callFn(get($i18n_1, "kot"), <dynamic>[$item]);
        return absent;
      },
    ]);
    return invoke($starKeys, "every", <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);

        return invoke($allStarsInPalace, "includes", <dynamic>[$star]);
        return absent;
      },
    ]);
    return absent;
  };
  $_excludeAll = (dynamic self, List argv) {
    dynamic $starKeys = absent;
    dynamic $allStarsInPalace = arg(argv, 0);
    dynamic $targetStars = arg(argv, 1);

    $starKeys = invoke($targetStars, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $item = arg(argv, 0);

        return callFn(get($i18n_1, "kot"), <dynamic>[$item]);
        return absent;
      },
    ]);
    return invoke($starKeys, "every", <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);

        return (!truth(invoke($allStarsInPalace, "includes", <dynamic>[$star])));
        return absent;
      },
    ]);
    return absent;
  };
  $_includeOneOf = (dynamic self, List argv) {
    dynamic $starKeys = absent;
    dynamic $allStarsInPalace = arg(argv, 0);
    dynamic $targetStars = arg(argv, 1);

    $starKeys = invoke($targetStars, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $item = arg(argv, 0);

        return callFn(get($i18n_1, "kot"), <dynamic>[$item]);
        return absent;
      },
    ]);
    return invoke($starKeys, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);

        return invoke($allStarsInPalace, "includes", <dynamic>[$star]);
        return absent;
      },
    ]);
    return absent;
  };
  $_includeMutagen = (dynamic self, List argv) {
    dynamic $mutagenKey = absent;
    dynamic $stars = arg(argv, 0);
    dynamic $mutagen = arg(argv, 1);

    $mutagenKey = callFn(get($i18n_1, "kot"), <dynamic>[$mutagen]);
    return invoke($stars, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);

        return both(
          get($star, "mutagen"),
          () => (callFn(get($i18n_1, "kot"), <dynamic>[get($star, "mutagen")]) == $mutagenKey),
        );
        return absent;
      },
    ]);
    return absent;
  };
  $_getAllStarsInSurroundedPalaces = (dynamic self, List argv) {
    dynamic $target = absent;
    dynamic $opposite = absent;
    dynamic $wealth = absent;
    dynamic $career = absent;
    dynamic $_a = arg(argv, 0);

    $target = get($_a, "target");
    $opposite = get($_a, "opposite");
    $wealth = get($_a, "wealth");
    $career = get($_a, "career");
    return callFn($_concatStars, <dynamic>[
      get($target, "majorStars"),
      get($target, "minorStars"),
      get($target, "adjectiveStars"),
      get($opposite, "majorStars"),
      get($opposite, "minorStars"),
      get($opposite, "adjectiveStars"),
      get($wealth, "majorStars"),
      get($wealth, "minorStars"),
      get($wealth, "adjectiveStars"),
      get($career, "majorStars"),
      get($career, "minorStars"),
      get($career, "adjectiveStars"),
    ]);
    return absent;
  };
  $_getAllStarsInFlankingPalaces = (dynamic self, List argv) {
    dynamic $previous = absent;
    dynamic $next = absent;
    dynamic $_a = arg(argv, 0);

    $previous = get($_a, "previous");
    $next = get($_a, "next");
    return callFn($_concatStars, <dynamic>[
      get($previous, "majorStars"),
      get($previous, "minorStars"),
      get($previous, "adjectiveStars"),
      get($next, "majorStars"),
      get($next, "minorStars"),
      get($next, "adjectiveStars"),
    ]);
    return absent;
  };
  $getSurroundedPalaces = (dynamic self, List argv) {
    dynamic $palace = absent;
    dynamic $palaceIndex = absent;
    dynamic $palace6 = absent;
    dynamic $palace4 = absent;
    dynamic $palace8 = absent;
    dynamic $$ = arg(argv, 0);
    dynamic $indexOrName = arg(argv, 1);

    $palace = callFn(get($exports, "getPalace"), <dynamic>[$$, $indexOrName]);
    if (!truth($palace)) {
      throw construct(errorFn, <dynamic>["indexOrName is inccorrect."]);
    }
    $palaceIndex = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>[get($palace, "earthlyBranch")]);
    $palace6 = callFn(get($exports, "getPalace"), <dynamic>[
      $$,
      callFn(get($utils_1, "fixIndex"), <dynamic>[plus($palaceIndex, 6)]),
    ]);
    $palace4 = callFn(get($exports, "getPalace"), <dynamic>[
      $$,
      callFn(get($utils_1, "fixIndex"), <dynamic>[plus($palaceIndex, 4)]),
    ]);
    $palace8 = callFn(get($exports, "getPalace"), <dynamic>[
      $$,
      callFn(get($utils_1, "fixIndex"), <dynamic>[plus($palaceIndex, 8)]),
    ]);
    if (((!truth($palace4) || !truth($palace6)) || !truth($palace8))) {
      throw construct(errorFn, <dynamic>["indexOrName is inccorrect."]);
    }
    return construct(get($FunctionalSurpalaces_1, "FunctionalSurpalaces"), <dynamic>[
      <String, dynamic>{"target": $palace, "wealth": $palace8, "opposite": $palace6, "career": $palace4},
    ]);
    return absent;
  };
  put($exports, "getSurroundedPalaces", $getSurroundedPalaces);
  $getFlankingPalaces = (dynamic self, List argv) {
    dynamic $palace = absent;
    dynamic $previousPalace = absent;
    dynamic $nextPalace = absent;
    dynamic $$ = arg(argv, 0);
    dynamic $indexOrName = arg(argv, 1);

    $palace = callFn(get($exports, "getPalace"), <dynamic>[$$, $indexOrName]);
    if (!truth($palace)) {
      throw construct(errorFn, <dynamic>["invalid palace index or name."]);
    }
    $previousPalace = callFn(get($exports, "getPalace"), <dynamic>[
      $$,
      callFn(get($utils_1, "fixIndex"), <dynamic>[(get($palace, "index") - 1)]),
    ]);
    $nextPalace = callFn(get($exports, "getPalace"), <dynamic>[
      $$,
      callFn(get($utils_1, "fixIndex"), <dynamic>[plus(get($palace, "index"), 1)]),
    ]);
    if ((!truth($previousPalace) || !truth($nextPalace))) {
      throw construct(errorFn, <dynamic>["invalid palace index or name."]);
    }
    return construct(get($FunctionalFlankingPalaces_1, "FunctionalFlankingPalaces"), <dynamic>[
      <String, dynamic>{"previous": $previousPalace, "next": $nextPalace},
    ]);
    return absent;
  };
  put($exports, "getFlankingPalaces", $getFlankingPalaces);
  $getPalace = (dynamic self, List argv) {
    dynamic $palace = absent;
    dynamic $palaceKey_1 = absent;
    dynamic $$ = arg(argv, 0);
    dynamic $indexOrName = arg(argv, 1);

    if (truth((kindOf($indexOrName) == "number"))) {
      if ((truth(relation($indexOrName, "<", 0)) || truth(relation($indexOrName, ">", 11)))) {
        throw construct(errorFn, <dynamic>["invalid palace index."]);
      }
      ($palace = get(get($$, "palaces"), keyOf($indexOrName)));
    } else {
      $palaceKey_1 = callFn(get($i18n_1, "kot"), <dynamic>[$indexOrName, "Palace"]);
      ($palace = invoke(get($$, "palaces"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $item = arg(argv, 0);

          if ((truth(($palaceKey_1 == "originalPalace")) && truth(get($item, "isOriginalPalace")))) {
            return $item;
          }
          if ((truth(($palaceKey_1 == "bodyPalace")) && truth(get($item, "isBodyPalace")))) {
            return $item;
          }
          if (truth((callFn(get($i18n_1, "kot"), <dynamic>[get($item, "name"), "Palace"]) == $palaceKey_1))) {
            return $item;
          }
          return absent;
        },
      ]));
    }
    ((truth(($palace == null)) || truth(($palace == absent)))
        ? absent
        : invoke($palace, "setAstrolabe", <dynamic>[$$]));
    return $palace;
    return absent;
  };
  put($exports, "getPalace", $getPalace);
  $hasStars = (dynamic self, List argv) {
    dynamic $allStarsInPalace = absent;
    dynamic $$ = arg(argv, 0);
    dynamic $stars = arg(argv, 1);

    $allStarsInPalace = callFn($_concatStars, <dynamic>[
      get($$, "majorStars"),
      get($$, "minorStars"),
      get($$, "adjectiveStars"),
    ]);
    return callFn($_includeAll, <dynamic>[$allStarsInPalace, $stars]);
    return absent;
  };
  put($exports, "hasStars", $hasStars);
  $hasMutagenInPlace = (dynamic self, List argv) {
    dynamic $allStarsInPalace = absent;
    dynamic $$ = arg(argv, 0);
    dynamic $mutagen = arg(argv, 1);

    $allStarsInPalace = callFn(spreadArrayFn, <dynamic>[
      callFn(spreadArrayFn, <dynamic>[<dynamic>[], get($$, "majorStars"), true]),
      get($$, "minorStars"),
      true,
    ]);
    return callFn($_includeMutagen, <dynamic>[$allStarsInPalace, $mutagen]);
    return absent;
  };
  put($exports, "hasMutagenInPlace", $hasMutagenInPlace);
  $notHaveMutagenInPalce = (dynamic self, List argv) {
    dynamic $$ = arg(argv, 0);
    dynamic $mutagen = arg(argv, 1);

    return (!truth(callFn(get($exports, "hasMutagenInPlace"), <dynamic>[$$, $mutagen])));
    return absent;
  };
  put($exports, "notHaveMutagenInPalce", $notHaveMutagenInPalce);
  $notHaveStars = (dynamic self, List argv) {
    dynamic $allStarsInPalace = absent;
    dynamic $$ = arg(argv, 0);
    dynamic $stars = arg(argv, 1);

    $allStarsInPalace = callFn($_concatStars, <dynamic>[
      get($$, "majorStars"),
      get($$, "minorStars"),
      get($$, "adjectiveStars"),
    ]);
    return callFn($_excludeAll, <dynamic>[$allStarsInPalace, $stars]);
    return absent;
  };
  put($exports, "notHaveStars", $notHaveStars);
  $hasOneOfStars = (dynamic self, List argv) {
    dynamic $allStarsInPalace = absent;
    dynamic $$ = arg(argv, 0);
    dynamic $stars = arg(argv, 1);

    $allStarsInPalace = callFn($_concatStars, <dynamic>[
      get($$, "majorStars"),
      get($$, "minorStars"),
      get($$, "adjectiveStars"),
    ]);
    return callFn($_includeOneOf, <dynamic>[$allStarsInPalace, $stars]);
    return absent;
  };
  put($exports, "hasOneOfStars", $hasOneOfStars);
  $isSurroundedByStars = (dynamic self, List argv) {
    dynamic $allStarsInPalace = absent;
    dynamic $$ = arg(argv, 0);
    dynamic $stars = arg(argv, 1);

    $allStarsInPalace = callFn($_getAllStarsInSurroundedPalaces, <dynamic>[$$]);
    return callFn($_includeAll, <dynamic>[$allStarsInPalace, $stars]);
    return absent;
  };
  put($exports, "isSurroundedByStars", $isSurroundedByStars);
  $isSurroundedByOneOfStars = (dynamic self, List argv) {
    dynamic $allStarsInPalace = absent;
    dynamic $$ = arg(argv, 0);
    dynamic $stars = arg(argv, 1);

    $allStarsInPalace = callFn($_getAllStarsInSurroundedPalaces, <dynamic>[$$]);
    return callFn($_includeOneOf, <dynamic>[$allStarsInPalace, $stars]);
    return absent;
  };
  put($exports, "isSurroundedByOneOfStars", $isSurroundedByOneOfStars);
  $notSurroundedByStars = (dynamic self, List argv) {
    dynamic $allStarsInPalace = absent;
    dynamic $$ = arg(argv, 0);
    dynamic $stars = arg(argv, 1);

    $allStarsInPalace = callFn($_getAllStarsInSurroundedPalaces, <dynamic>[$$]);
    return callFn($_excludeAll, <dynamic>[$allStarsInPalace, $stars]);
    return absent;
  };
  put($exports, "notSurroundedByStars", $notSurroundedByStars);
  $isFlankedByStars = (dynamic self, List argv) {
    dynamic $$ = arg(argv, 0);
    dynamic $stars = arg(argv, 1);

    return callFn($_includeAll, <dynamic>[
      callFn($_getAllStarsInFlankingPalaces, <dynamic>[$$]),
      $stars,
    ]);
    return absent;
  };
  put($exports, "isFlankedByStars", $isFlankedByStars);
  $isFlankedByOneOfStars = (dynamic self, List argv) {
    dynamic $$ = arg(argv, 0);
    dynamic $stars = arg(argv, 1);

    return callFn($_includeOneOf, <dynamic>[
      callFn($_getAllStarsInFlankingPalaces, <dynamic>[$$]),
      $stars,
    ]);
    return absent;
  };
  put($exports, "isFlankedByOneOfStars", $isFlankedByOneOfStars);
  $notFlankedByStars = (dynamic self, List argv) {
    dynamic $$ = arg(argv, 0);
    dynamic $stars = arg(argv, 1);

    return callFn($_excludeAll, <dynamic>[
      callFn($_getAllStarsInFlankingPalaces, <dynamic>[$$]),
      $stars,
    ]);
    return absent;
  };
  put($exports, "notFlankedByStars", $notFlankedByStars);
  $mutagensToStars = (dynamic self, List argv) {
    dynamic $muts = absent;
    dynamic $stars = absent;
    dynamic $mutagenStars = absent;
    dynamic $heavenlyStem = arg(argv, 0);
    dynamic $mutagens = arg(argv, 1);

    $muts = (truth(invoke(arrayFn, "isArray", <dynamic>[$mutagens])) ? $mutagens : <dynamic>[$mutagens]);
    $stars = <dynamic>[];
    $mutagenStars = callFn(get($utils_1, "getMutagensByHeavenlyStem"), <dynamic>[$heavenlyStem]);
    invoke($muts, "forEach", <dynamic>[
      (dynamic self, List argv) {
        dynamic $mutagenIndex = absent;
        dynamic $withMutagen = arg(argv, 0);

        $mutagenIndex = invoke(get($data_1, "MUTAGEN"), "indexOf", <dynamic>[
          callFn(get($i18n_1, "kot"), <dynamic>[$withMutagen]),
        ]);
        if (!truth(get($mutagenStars, keyOf($mutagenIndex)))) {
          return absent;
        }
        invoke($stars, "push", <dynamic>[get($mutagenStars, keyOf($mutagenIndex))]);
        return absent;
      },
    ]);
    return $stars;
    return absent;
  };
  put($exports, "mutagensToStars", $mutagensToStars);
  return $exports;
}
