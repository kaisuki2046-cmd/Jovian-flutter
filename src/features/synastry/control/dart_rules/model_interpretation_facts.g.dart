// GENERATED from src/features/synastry/model/interpretation-facts.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v131_interpretation_facts_branchPair = "aBranch bBranch aPosition bPosition";
dynamic v131_interpretation_facts_stemPair = "aStem bStem aPosition bPosition";
dynamic v131_interpretation_facts_strength =
    "aMonthRelation bMonthRelation aRootCount bRootCount aMainQiRoots bMainQiRoots aVisibleSupportCount bVisibleSupportCount";
dynamic v131_interpretation_facts_aspect = "angle degrees deviation orb";
dynamic v131_interpretation_facts_longitudes = "aLongitude bLongitude";
dynamic v131_interpretation_facts_factFields = <String, dynamic>{
  "bazi": <String, dynamic>{
    "bazi-cross-year-month": v131_interpretation_facts_branchPair,
    "branch-union": v131_interpretation_facts_branchPair,
    "branch-opposition": v131_interpretation_facts_branchPair,
    "branch-harm": v131_interpretation_facts_branchPair,
    "branch-break": v131_interpretation_facts_branchPair,
    "branch-punishment": ["", textOf(v131_interpretation_facts_branchPair), " kind"].join(),
    "branch-group": [
      "kind combination element formation aBranches bBranches aPositions bPositions ",
      textOf(v131_interpretation_facts_strength),
      "",
    ].join(),
    "day-stem-elements": "aStem bStem relation",
    "relative-ten-god": "observed reference label",
    "stem-combination": [
      "",
      textOf(v131_interpretation_facts_stemPair),
      " pair combinationElement ",
      textOf(v131_interpretation_facts_strength),
      "",
    ].join(),
    "stem-clash": [
      "",
      textOf(v131_interpretation_facts_stemPair),
      " ",
      textOf(v131_interpretation_facts_strength),
      "",
    ].join(),
    "cross-pillar-ten-god": "position observed reference label layer rank",
    "cross-branch-natal-marker": "name branch sourcePosition targetPosition sourcePillars",
    "day-master-strength-context": [
      "",
      textOf(v131_interpretation_facts_strength),
      " aDayStem bDayStem aDayElement bDayElement aMonthBranch bMonthBranch aMonthMainStem bMonthMainStem aRootPositions bRootPositions aVisibleSupportPositions bVisibleSupportPositions",
    ].join(),
  },
  "ziwei": <String, dynamic>{
    "ziwei-palace-by-branch": "source target branch",
    "ziwei-transformation-by-branch": "source target branch star marker",
    "ziwei-cross-palace-sector":
        "source target sourceBranch targetBranch relation offset sourceMajorStars targetMajorStars sourceMinorStars targetMinorStars",
    "ziwei-palace-stem-flight-overlay": "source sourceBranch heavenlyStem marker star nativeLanding branch target",
  },
  "western": <String, dynamic>{
    "western-signs": "planet aSign bSign",
    "western-luminary-sign-aspect": "aBody bBody aSign bSign angle",
    "western-ascendant-sign-comparison": [
      "",
      textOf(v131_interpretation_facts_longitudes),
      " aAscSign bAscSign sameSign",
    ].join(),
    "western-four-places-by-sign":
        "aSunSign bSunSign aMoonSign bMoonSign aAscSign bAscSign aFortuneSign bFortuneSign sameSignCount",
    "western-whole-sign-overlay": "planet longitude house targetAscendant",
    "western-matching-planet-angle": ["planet degrees ", textOf(v131_interpretation_facts_longitudes), ""].join(),
    "western-cross-aspect": [
      "aPlanet bPlanet ",
      textOf(v131_interpretation_facts_longitudes),
      " ",
      textOf(v131_interpretation_facts_aspect),
      "",
    ].join(),
    "western-sun-saturn-contact": [
      "aPlanet bPlanet ",
      textOf(v131_interpretation_facts_longitudes),
      " ",
      textOf(v131_interpretation_facts_aspect),
      "",
    ].join(),
    "western-planet-to-axis": [
      "planet axis longitude axisLongitude ",
      textOf(v131_interpretation_facts_aspect),
      "",
    ].join(),
    "western-axis-aspect": [
      "aAxis bAxis ",
      textOf(v131_interpretation_facts_longitudes),
      " ",
      textOf(v131_interpretation_facts_aspect),
      "",
    ].join(),
    "western-house-ruler-overlay": "house sign ruler longitude targetHouse targetAscendant rulership",
    "western-house-ruler-aspect": [
      "house sign ruler longitude targetPlanet targetLongitude rulership ",
      textOf(v131_interpretation_facts_aspect),
      "",
    ].join(),
    "western-ruler-to-ruler": [
      "aHouse bHouse aSign bSign aRuler bRuler ",
      textOf(v131_interpretation_facts_longitudes),
      " rulership ",
      textOf(v131_interpretation_facts_aspect),
      "",
    ].join(),
  },
};
dynamic v131_interpretation_facts_registeredFactFields(dynamic self, List argv) {
  dynamic $system = arg(argv, 0);
  dynamic $rule = arg(argv, 1);
  dynamic $rules = get(v131_interpretation_facts_factFields, keyOf($system));
  dynamic $fields = ((truth($rules) && truth(invoke(objectClass, "hasOwn", <dynamic>[$rules, $rule])))
      ? get($rules, keyOf($rule))
      : maybeGet(
          invoke(v126_algorithm_profiles_algorithmDefinitions, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $item = arg(argv, 0);
              return both((get($item, "system") == $system), () => (get($item, "rule") == $rule));
            },
          ]),
          "fields",
        ));
  return maybeInvoke($fields, "split", <dynamic>[" "]);
  return absent;
}

dynamic v131_interpretation_facts_factTypeId(dynamic self, List argv) {
  dynamic $system = arg(argv, 0);
  dynamic $rule = arg(argv, 1);
  return ["", textOf($system), ":", textOf($rule), ""].join();
  return absent;
}

dynamic v131_interpretation_facts_identifyInterpretationFact(dynamic self, List argv) {
  dynamic $typeId = arg(argv, 0);
  dynamic $direction = arg(argv, 1);
  dynamic $sources = arg(argv, 2);
  dynamic $facts = arg(argv, 3);
  dynamic $values = invoke(invoke(objectClass, "entries", <dynamic>[$facts]), "sort", <dynamic>[
    (dynamic self, List argv) {
      final temp1 = valuesOf(arg(argv, 0)).toList();
      dynamic $a = arg(temp1, 0);
      final temp2 = valuesOf(arg(argv, 1)).toList();
      dynamic $b = arg(temp2, 0);
      return (truth(relation($a, "<", $b)) ? (-1) : (truth(relation($a, ">", $b)) ? 1 : 0));
    },
  ]);
  dynamic $identity = invoke(jsonClass, "stringify", <dynamic>[
    <dynamic>[$typeId, $direction, $sources, $values],
  ]);
  dynamic $hash = BigInt.parse("14695981039346656037");
  {
    dynamic $index = 0;
    for (; truth(relation($index, "<", get($identity, "length"))); ($index++)) {
      ($hash = invoke(bigIntFn, "asUintN", <dynamic>[
        64,
        (($hash ^
                callFn(bigIntFn, <dynamic>[
                  invoke($identity, "charCodeAt", <dynamic>[$index]),
                ])) *
            BigInt.parse("1099511628211")),
      ]));
    }
  }
  return <String, dynamic>{
    "identity": $identity,
    "id": [
      "",
      textOf($typeId),
      ":",
      textOf(invoke(invoke($hash, "toString", <dynamic>[16]), "padStart", <dynamic>[16, "0"])),
      "",
    ].join(),
  };
  return absent;
}

dynamic v131_interpretation_facts_factPatternId(dynamic self, List argv) {
  final temp3 = arg(argv, 0);
  dynamic $system = get(temp3, "system");
  dynamic $rule = get(temp3, "rule");
  dynamic $parameters = get(temp3, "parameters");
  dynamic $type = callFn(v131_interpretation_facts_factTypeId, <dynamic>[$system, $rule]);
  if (truth(($type == "western:western-cross-aspect"))) {
    final temp4 = $parameters;
    dynamic $aPlanet = get(temp4, "aPlanet");
    dynamic $bPlanet = get(temp4, "bPlanet");
    dynamic $angle = get(temp4, "angle");
    if (((truth((kindOf($aPlanet) == "string")) && truth((kindOf($bPlanet) == "string"))) &&
        truth((kindOf($angle) == "number")))) {
      return ["", textOf($type), ":", textOf($aPlanet), ":", textOf($bPlanet), ":", textOf($angle), ""].join();
    }
  }
  return absent;
  return absent;
}
