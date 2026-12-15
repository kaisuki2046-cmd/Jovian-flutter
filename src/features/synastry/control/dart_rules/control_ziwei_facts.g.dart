// GENERATED from src/features/synastry/control/ziwei-facts.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v123_ziwei_facts_ziweiBranches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v123_ziwei_facts_sectorRelations = <String, dynamic>{"0": "同支", "4": "顺四支三合", "6": "对宫", "8": "逆四支三合"};
dynamic v123_ziwei_facts_stars = (dynamic self, List argv) {
  dynamic $palace = arg(argv, 0);
  return <dynamic>[
    ...valuesOf(get($palace, "majorStars")),
    ...valuesOf(get($palace, "minorStars")),
    ...valuesOf(get($palace, "adjectiveStars")),
  ];
};
dynamic v123_ziwei_facts_branchIndex = (dynamic self, List argv) {
  dynamic $branch = arg(argv, 0);
  return ((truth((kindOf($branch) == "string")) && truth((get($branch, "length") == 1)))
      ? invoke(v123_ziwei_facts_ziweiBranches, "indexOf", <dynamic>[$branch])
      : (-1));
};
dynamic v123_ziwei_facts_knownPalaces(dynamic self, List argv) {
  dynamic $chart = arg(argv, 0);
  dynamic $names = construct(mapFn, <dynamic>[]);
  dynamic $branches = construct(mapFn, <dynamic>[]);
  for (final loop1 in valuesOf(get($chart, "palaces"))) {
    final temp2 = loop1;
    dynamic $name = get(temp2, "name");
    dynamic $earthlyBranch = get(temp2, "earthlyBranch");
    {
      invoke($names, "set", <dynamic>[
        $name,
        plus(fallback(invoke($names, "get", <dynamic>[$name]), () => 0), 1),
      ]);
      invoke($branches, "set", <dynamic>[
        $earthlyBranch,
        plus(fallback(invoke($branches, "get", <dynamic>[$earthlyBranch]), () => 0), 1),
      ]);
    }
  }
  dynamic $result = construct(mapFn, <dynamic>[]);
  for (final loop3 in valuesOf(get($chart, "palaces"))) {
    dynamic $palace = loop3;
    {
      if ((((((((truth((invoke($names, "get", <dynamic>[get($palace, "name")]) != 1)) ||
                                  truth((invoke($branches, "get", <dynamic>[get($palace, "earthlyBranch")]) != 1))) ||
                              truth(
                                relation(
                                  callFn(v123_ziwei_facts_branchIndex, <dynamic>[get($palace, "earthlyBranch")]),
                                  "<",
                                  0,
                                ),
                              )) ||
                          truth((kindOf(get($palace, "name")) != "string"))) ||
                      !truth(invoke(get($palace, "name"), "trim", <dynamic>[]))) ||
                  !truth(invoke(arrayFn, "isArray", <dynamic>[get($palace, "majorStars")]))) ||
              !truth(invoke(arrayFn, "isArray", <dynamic>[get($palace, "minorStars")]))) ||
          !truth(invoke(arrayFn, "isArray", <dynamic>[get($palace, "adjectiveStars")])))) {
        continue;
      }
      invoke($result, "set", <dynamic>[get($palace, "earthlyBranch"), $palace]);
    }
  }
  return $result;
  return absent;
}

dynamic v123_ziwei_facts_palaceAtOffset(dynamic self, List argv) {
  dynamic $source = arg(argv, 0);
  dynamic $targets = arg(argv, 1);
  dynamic $offset = arg(argv, 2);
  dynamic $index = callFn(v123_ziwei_facts_branchIndex, <dynamic>[get($source, "earthlyBranch")]);
  return (truth(relation($index, "<", 0))
      ? absent
      : invoke($targets, "get", <dynamic>[
          get(
            v123_ziwei_facts_ziweiBranches,
            keyOf(
              remainder(
                plus(plus($index, $offset), get(v123_ziwei_facts_ziweiBranches, "length")),
                get(v123_ziwei_facts_ziweiBranches, "length"),
              ),
            ),
          ),
        ]));
  return absent;
}

dynamic v123_ziwei_facts_palaceSectors(dynamic self, List argv) {
  dynamic $source = arg(argv, 0);
  dynamic $targets = arg(argv, 1);
  dynamic $offsets = arg(argv, 2);
  return invoke($offsets, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $step = arg(argv, 0);
      dynamic $target = callFn(v123_ziwei_facts_palaceAtOffset, <dynamic>[$source, $targets, $step]);
      if (!truth($target)) {
        return <dynamic>[];
      }
      dynamic $geometry = callFn(v123_ziwei_facts_palaceSectorGeometry, <dynamic>[
        get($source, "earthlyBranch"),
        get($target, "earthlyBranch"),
      ]);
      return (truth($geometry)
          ? <dynamic>[
              <String, dynamic>{"target": $target, "geometry": $geometry},
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  return absent;
}

dynamic v123_ziwei_facts_palaceSectorGeometry(dynamic self, List argv) {
  dynamic $sourceBranch = arg(argv, 0);
  dynamic $targetBranch = arg(argv, 1);
  dynamic $source = callFn(v123_ziwei_facts_branchIndex, <dynamic>[$sourceBranch]);
  dynamic $target = callFn(v123_ziwei_facts_branchIndex, <dynamic>[$targetBranch]);
  if ((truth(relation($source, "<", 0)) || truth(relation($target, "<", 0)))) {
    return absent;
  }
  dynamic $offset = remainder(
    plus(($target - $source), get(v123_ziwei_facts_ziweiBranches, "length")),
    get(v123_ziwei_facts_ziweiBranches, "length"),
  );
  if (!truth(invoke(objectClass, "hasOwn", <dynamic>[v123_ziwei_facts_sectorRelations, $offset]))) {
    return absent;
  }
  return <String, dynamic>{
    "sourceBranch": $sourceBranch,
    "targetBranch": $targetBranch,
    "offset": $offset,
    "relation": get(v123_ziwei_facts_sectorRelations, keyOf($offset)),
  };
  return absent;
}

dynamic v123_ziwei_facts_compareZiweiDetails(dynamic self, List argv) {
  dynamic $source = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  dynamic $from = arg(argv, 2);
  dynamic $to = (truth(($from == "A")) ? "B" : "A");
  dynamic $direction = (truth(($from == "A")) ? "a_to_b" : "b_to_a");
  dynamic $sourceByBranch = callFn(v123_ziwei_facts_knownPalaces, <dynamic>[$source]);
  dynamic $targetByBranch = callFn(v123_ziwei_facts_knownPalaces, <dynamic>[$target]);
  dynamic $nativeStars = construct(mapFn, <dynamic>[]);
  for (final loop4 in valuesOf(invoke($sourceByBranch, "values", <dynamic>[]))) {
    dynamic $palace = loop4;
    {
      for (final loop5 in valuesOf(
        construct(setFn, <dynamic>[
          invoke(callFn(v123_ziwei_facts_stars, <dynamic>[$palace]), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $star = arg(argv, 0);
              return get($star, "name");
            },
          ]),
        ]),
      )) {
        dynamic $name = loop5;
        {
          dynamic $matches = fallback(invoke($nativeStars, "get", <dynamic>[$name]), () => <dynamic>[]);
          invoke($matches, "push", <dynamic>[$palace]);
          invoke($nativeStars, "set", <dynamic>[$name, $matches]);
        }
      }
    }
  }
  dynamic $evidence = <dynamic>[];
  dynamic $flightsAvailable = both(
    (get($sourceByBranch, "size") == get(v123_ziwei_facts_ziweiBranches, "length")),
    () => (get($targetByBranch, "size") == get(v123_ziwei_facts_ziweiBranches, "length")),
  );
  for (final loop6 in valuesOf(invoke($sourceByBranch, "values", <dynamic>[]))) {
    dynamic $palace = loop6;
    {
      for (final loop7 in valuesOf(
        callFn(v123_ziwei_facts_palaceSectors, <dynamic>[
          $palace,
          $targetByBranch,
          <dynamic>[0, 4, 6, 8],
        ]),
      )) {
        final temp8 = loop7;
        dynamic $match = get(temp8, "target");
        dynamic $geometry = get(temp8, "geometry");
        {
          invoke($evidence, "push", <dynamic>[
            <String, dynamic>{
              "rule": "ziwei-cross-palace-sector",
              "direction": $direction,
              "sources": <dynamic>[
                [
                  "",
                  textOf($from),
                  " ",
                  textOf(get($palace, "name")),
                  " · ",
                  textOf(get($palace, "earthlyBranch")),
                  "",
                ].join(),
                [
                  "",
                  textOf($to),
                  " ",
                  textOf(get($match, "name")),
                  " · ",
                  textOf(get($match, "earthlyBranch")),
                  "",
                ].join(),
              ],
              "observation": ["三方四正对照 · ", textOf(get($geometry, "relation")), ""].join(),
              "facts": <String, dynamic>{
                "source": get($palace, "name"),
                "target": get($match, "name"),
                ...fields($geometry),
                "sourceMajorStars": invoke(
                  invoke(get($palace, "majorStars"), "map", <dynamic>[
                    (dynamic self, List argv) {
                      final temp9 = arg(argv, 0);
                      dynamic $name = get(temp9, "name");
                      return $name;
                    },
                  ]),
                  "join",
                  <dynamic>["、"],
                ),
                "targetMajorStars": invoke(
                  invoke(get($match, "majorStars"), "map", <dynamic>[
                    (dynamic self, List argv) {
                      final temp10 = arg(argv, 0);
                      dynamic $name = get(temp10, "name");
                      return $name;
                    },
                  ]),
                  "join",
                  <dynamic>["、"],
                ),
                "sourceMinorStars": invoke(
                  invoke(get($palace, "minorStars"), "map", <dynamic>[
                    (dynamic self, List argv) {
                      final temp11 = arg(argv, 0);
                      dynamic $name = get(temp11, "name");
                      return $name;
                    },
                  ]),
                  "join",
                  <dynamic>["、"],
                ),
                "targetMinorStars": invoke(
                  invoke(get($match, "minorStars"), "map", <dynamic>[
                    (dynamic self, List argv) {
                      final temp12 = arg(argv, 0);
                      dynamic $name = get(temp12, "name");
                      return $name;
                    },
                  ]),
                  "join",
                  <dynamic>["、"],
                ),
              },
            },
          ]);
        }
      }
      final temp13 = $palace;
      dynamic $heavenlyStem = get(temp13, "heavenlyStem");
      dynamic $stemTransformations = get(temp13, "stemTransformations");
      if ((((!truth($heavenlyStem) ||
                  !truth(
                    invoke(RegExp("^[甲乙丙丁戊己庚辛壬癸]\$", caseSensitive: true, unicode: false), "test", <dynamic>[
                      $heavenlyStem,
                    ]),
                  )) ||
              truth((maybeGet($stemTransformations, "length") != 4))) ||
          !truth(
            invoke(
              <dynamic>["禄", "权", "科", "忌"],
              "every",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $marker = arg(argv, 0);
                  return invoke($stemTransformations, "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $rule = arg(argv, 0);
                      return (get($rule, "marker") == $marker);
                    },
                  ]);
                },
              ],
            ),
          ))) {
        ($flightsAvailable = false);
        continue;
      }
      for (final loop14 in valuesOf($stemTransformations)) {
        final temp15 = loop14;
        dynamic $marker = get(temp15, "marker");
        dynamic $star = get(temp15, "star");
        {
          dynamic $landings = invoke($nativeStars, "get", <dynamic>[$star]);
          dynamic $landing = (truth((maybeGet($landings, "length") == 1)) ? get($landings, keyOf(0)) : absent);
          dynamic $match = both(
            $landing,
            () => invoke($targetByBranch, "get", <dynamic>[get($landing, "earthlyBranch")]),
          );
          if ((!truth($landing) || !truth($match))) {
            ($flightsAvailable = false);
            continue;
          }
          invoke($evidence, "push", <dynamic>[
            <String, dynamic>{
              "rule": "ziwei-palace-stem-flight-overlay",
              "direction": $direction,
              "sources": <dynamic>[
                [
                  "",
                  textOf($from),
                  " ",
                  textOf(get($palace, "name")),
                  "",
                  textOf($heavenlyStem),
                  " · ",
                  textOf($star),
                  "化",
                  textOf($marker),
                  "入本盘",
                  textOf(get($landing, "name")),
                  " ",
                  textOf(get($landing, "earthlyBranch")),
                  "",
                ].join(),
                [
                  "",
                  textOf($to),
                  " ",
                  textOf(get($match, "name")),
                  " · ",
                  textOf(get($match, "earthlyBranch")),
                  "",
                ].join(),
              ],
              "observation": ["宫干飞化落点对照 · ", textOf($star), "化", textOf($marker), ""].join(),
              "facts": <String, dynamic>{
                "source": get($palace, "name"),
                "sourceBranch": get($palace, "earthlyBranch"),
                "heavenlyStem": $heavenlyStem,
                "marker": $marker,
                "star": $star,
                "nativeLanding": get($landing, "name"),
                "branch": get($landing, "earthlyBranch"),
                "target": get($match, "name"),
              },
            },
          ]);
        }
      }
    }
  }
  return <String, dynamic>{"evidence": $evidence, "flightsAvailable": $flightsAvailable};
  return absent;
}
