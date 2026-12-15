// GENERATED from src/features/destiny/model/birth-places.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v10_birth_places_placeKey(dynamic self, List argv) {
  final temp1 = arg(argv, 0);
  dynamic $region = get(temp1, "region");
  dynamic $city = get(temp1, "city");
  dynamic $district = get(temp1, "district");
  return invoke(<dynamic>[$region, $city, fallback($district, () => "")], "join", <dynamic>["/"]);
  return absent;
}

dynamic v10_birth_places_originalChinaKeys = construct(setFn, <dynamic>[
  invoke(
    invoke(v9_birth_profile_birthPlaces, "filter", <dynamic>[
      (dynamic self, List argv) {
        final temp2 = arg(argv, 0);
        dynamic $countryCode = get(temp2, "countryCode");
        return ($countryCode == "CN");
      },
    ]),
    "map",
    <dynamic>[v10_birth_places_placeKey],
  ),
]);
dynamic v10_birth_places_chinaPlaces = invoke(
  invoke(v11_china_birth_places_chinaPlaceRows, "map", <dynamic>[
    (dynamic self, List argv) {
      final temp3 = valuesOf(arg(argv, 0)).toList();
      dynamic $code = arg(temp3, 0);
      dynamic $region = arg(temp3, 1);
      dynamic $city = arg(temp3, 2);
      dynamic $district = arg(temp3, 3);
      dynamic $latitude = arg(temp3, 4);
      dynamic $longitude = arg(temp3, 5);
      dynamic $timeZone = arg(temp3, 6);
      return <String, dynamic>{
        "id": plus("CN-", $code),
        "name": invoke(
          invoke(
            <dynamic>[
              "中国",
              $region,
              ((truth(invoke($region, "startsWith", <dynamic>[$city])) ||
                      truth(invoke($city, "endsWith", <dynamic>["行政区划"])))
                  ? ""
                  : $city),
              $district,
            ],
            "filter",
            <dynamic>[booleanFn],
          ),
          "join",
          <dynamic>[" · "],
        ),
        "countryCode": "CN",
        "country": "中国",
        "region": $region,
        "city": $city,
        "district": either($district, () => absent),
        "adminCode": $code,
        "latitude": $latitude,
        "longitude": $longitude,
        "timeZone": $timeZone,
      };
    },
  ]),
  "filter",
  <dynamic>[
    (dynamic self, List argv) {
      dynamic $place = arg(argv, 0);
      return (!truth(
        invoke(v10_birth_places_originalChinaKeys, "has", <dynamic>[
          callFn(v10_birth_places_placeKey, <dynamic>[$place]),
        ]),
      ));
    },
  ],
);
dynamic v10_birth_places_birthPlaceCatalog = <dynamic>[
  ...valuesOf(v9_birth_profile_birthPlaces),
  ...valuesOf(v10_birth_places_chinaPlaces),
];
dynamic v10_birth_places_placesById = construct(mapFn, <dynamic>[
  invoke(v10_birth_places_birthPlaceCatalog, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $place = arg(argv, 0);
      return <dynamic>[get($place, "id"), $place];
    },
  ]),
]);
dynamic v10_birth_places_findBirthPlace(dynamic self, List argv) {
  dynamic $id = arg(argv, 0);
  return (truth(($id == absent)) ? absent : invoke(v10_birth_places_placesById, "get", <dynamic>[$id]));
  return absent;
}

dynamic v10_birth_places_resolveAccountBirthPlace(dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  dynamic $exact = invoke(v10_birth_places_birthPlaceCatalog, "filter", <dynamic>[
    (dynamic self, List argv) {
      final temp4 = arg(argv, 0);
      dynamic $name = get(temp4, "name");
      return ($name == invoke($value, "trim", <dynamic>[]));
    },
  ]);
  if (truth(get($exact, "length"))) {
    return (truth((get($exact, "length") == 1)) ? get($exact, keyOf(0)) : absent);
  }
  dynamic $compact = (dynamic self, List argv) {
    dynamic $name = arg(argv, 0);
    return invoke($name, "replace", <dynamic>[RegExp("[\\s·・/／,，]+", caseSensitive: true, unicode: true), ""]);
  };
  dynamic $input = callFn($compact, <dynamic>[$value]);
  if (!truth($input)) {
    return absent;
  }
  dynamic $matches = invoke(v10_birth_places_birthPlaceCatalog, "filter", <dynamic>[
    (dynamic self, List argv) {
      final temp5 = arg(argv, 0);
      dynamic $country = get(temp5, "country");
      dynamic $region = get(temp5, "region");
      dynamic $city = get(temp5, "city");
      dynamic $district = get(temp5, "district");
      dynamic $name = get(temp5, "name");
      dynamic $fullPath =
          ((truth(invoke($region, "startsWith", <dynamic>[$city])) ||
              truth(invoke($city, "endsWith", <dynamic>["行政区划"])))
          ? <dynamic>[$region, $district]
          : <dynamic>[$region, $city, $district]);
      dynamic $paths = (truth($district)
          ? <dynamic>[
              $fullPath,
              <dynamic>[$region, $district],
            ]
          : <dynamic>[$fullPath]);
      return invoke(
        <dynamic>[
          $name,
          ...valuesOf(
            invoke($paths, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $path = arg(argv, 0);
                return <dynamic>[
                  invoke($path, "join", <dynamic>[""]),
                  invoke(<dynamic>[$country, ...valuesOf($path)], "join", <dynamic>[""]),
                ];
              },
            ]),
          ),
        ],
        "some",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return (callFn($compact, <dynamic>[$path]) == $input);
          },
        ],
      );
      return absent;
    },
  ]);
  return (truth((get($matches, "length") == 1)) ? get($matches, keyOf(0)) : absent);
  return absent;
}
