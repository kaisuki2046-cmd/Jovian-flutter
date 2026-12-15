// GENERATED from src/features/destiny/control/regiomontanus.mjs by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v4_regiomontanus_turn = (get(mathClass, "PI") * 2);
dynamic v4_regiomontanus_degrees = (180 / get(mathClass, "PI"));
dynamic v4_regiomontanus_normalize = (dynamic self, List argv) {
  dynamic $angle = arg(argv, 0);
  return remainder(plus(remainder($angle, 360), 360), 360);
};
dynamic v4_regiomontanus_cross = (dynamic self, List argv) {
  dynamic $a = arg(argv, 0);
  dynamic $b = arg(argv, 1);
  return <String, dynamic>{
    "x": ((get($a, "y") * get($b, "z")) - (get($a, "z") * get($b, "y"))),
    "y": ((get($a, "z") * get($b, "x")) - (get($a, "x") * get($b, "z"))),
    "z": ((get($a, "x") * get($b, "y")) - (get($a, "y") * get($b, "x"))),
  };
};
dynamic v4_regiomontanus_regiomontanusHouse(dynamic self, List argv) {
  dynamic $bodyEquatorial = arg(argv, 0);
  dynamic $theta = arg(argv, 1);
  dynamic $latitude = arg(argv, 2);
  if ((!truth(
        invoke(
          <dynamic>[$theta, $latitude, get($bodyEquatorial, "x"), get($bodyEquatorial, "y"), get($bodyEquatorial, "z")],
          "every",
          <dynamic>[get(numberFn, "isFinite")],
        ),
      ) ||
      truth(relation(invoke(mathClass, "abs", <dynamic>[$latitude]), ">=", (get(mathClass, "PI") / 2))))) {
    return null;
  }
  dynamic $north = <String, dynamic>{
    "x": ((-orbitSin($latitude)) * orbitCos($theta)),
    "y": ((-orbitSin($latitude)) * orbitSin($theta)),
    "z": orbitCos($latitude),
  };
  dynamic $normal = callFn(v4_regiomontanus_cross, <dynamic>[$north, $bodyEquatorial]);
  dynamic $x = get($normal, "y");
  dynamic $y = (-get($normal, "x"));
  if (truth(relation(invoke(mathClass, "hypot", <dynamic>[$x, $y]), "<", 1e-12))) {
    return null;
  }
  dynamic $ra = (orbitAtan2($y, $x) * v4_regiomontanus_degrees);
  dynamic $position =
      (callFn(v4_regiomontanus_normalize, <dynamic>[(($ra - ($theta * v4_regiomontanus_degrees)) - 90)]) / 30);
  dynamic $boundary = invoke(mathClass, "round", <dynamic>[$position]);
  return plus(
    (truth(relation(invoke(mathClass, "abs", <dynamic>[($position - $boundary)]), "<", 1e-10))
        ? remainder($boundary, 12)
        : invoke(mathClass, "floor", <dynamic>[$position])),
    1,
  );
  return absent;
}

dynamic v4_regiomontanus_regiomontanusCusps(dynamic self, List argv) {
  dynamic $theta = arg(argv, 0);
  dynamic $latitude = arg(argv, 1);
  dynamic $toEcliptic = arg(argv, 2);
  if (((!truth(invoke(numberFn, "isFinite", <dynamic>[$theta])) ||
          !truth(invoke(numberFn, "isFinite", <dynamic>[$latitude]))) ||
      truth(relation(invoke(mathClass, "abs", <dynamic>[$latitude]), ">=", (get(mathClass, "PI") / 2))))) {
    return null;
  }
  dynamic $north = callFn($toEcliptic, <dynamic>[
    ((-orbitSin($latitude)) * orbitCos($theta)),
    ((-orbitSin($latitude)) * orbitSin($theta)),
    orbitCos($latitude),
  ]);
  dynamic $cusps = invoke(arrayFn, "from", <dynamic>[
    <String, dynamic>{"length": 12},
    (dynamic self, List argv) {
      dynamic $_ = arg(argv, 0);
      dynamic $index = arg(argv, 1);
      dynamic $angle = plus($theta, ((($index - 9) * v4_regiomontanus_turn) / 12));
      dynamic $equatorPoint = callFn($toEcliptic, <dynamic>[orbitCos($angle), orbitSin($angle), 0]);
      dynamic $normal = callFn(v4_regiomontanus_cross, <dynamic>[$north, $equatorPoint]);
      dynamic $x = get($normal, "y");
      dynamic $y = (-get($normal, "x"));
      if (truth(relation(invoke(mathClass, "hypot", <dynamic>[$x, $y]), "<", 1e-12))) {
        return double.nan;
      }
      dynamic $toward = plus(($x * get($equatorPoint, "x")), ($y * get($equatorPoint, "y")));
      return callFn(v4_regiomontanus_normalize, <dynamic>[
        plus((orbitAtan2($y, $x) * v4_regiomontanus_degrees), (truth(relation($toward, "<", 0)) ? 180 : 0)),
      ]);
      return absent;
    },
  ]);
  if (!truth(invoke($cusps, "every", <dynamic>[get(numberFn, "isFinite")]))) {
    return null;
  }
  dynamic $widths = invoke($cusps, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $cusp = arg(argv, 0);
      dynamic $index = arg(argv, 1);
      return callFn(v4_regiomontanus_normalize, <dynamic>[
        (get($cusps, keyOf(remainder(plus($index, 1), 12))) - $cusp),
      ]);
    },
  ]);
  if ((truth(
        invoke($widths, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $width = arg(argv, 0);
            return either(relation($width, "<=", 1e-8), () => relation($width, ">=", 180));
          },
        ]),
      ) ||
      truth(
        relation(
          invoke(mathClass, "abs", <dynamic>[
            (invoke($widths, "reduce", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $a = arg(argv, 0);
                    dynamic $b = arg(argv, 1);
                    return plus($a, $b);
                  },
                  0,
                ]) -
                360),
          ]),
          ">",
          1e-7,
        ),
      ))) {
    return null;
  }
  return $cusps;
  return absent;
}

dynamic v4_regiomontanus_longitudeHouse(dynamic self, List argv) {
  dynamic $longitude = arg(argv, 0);
  dynamic $cusps = arg(argv, 1);
  if (((!truth(invoke(numberFn, "isFinite", <dynamic>[$longitude])) || truth((get($cusps, "length") != 12))) ||
      !truth(invoke($cusps, "every", <dynamic>[get(numberFn, "isFinite")])))) {
    return null;
  }
  dynamic $widths = invoke($cusps, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $cusp = arg(argv, 0);
      dynamic $index = arg(argv, 1);
      return callFn(v4_regiomontanus_normalize, <dynamic>[
        (get($cusps, keyOf(remainder(plus($index, 1), 12))) - $cusp),
      ]);
    },
  ]);
  if ((truth(
        invoke($widths, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $width = arg(argv, 0);
            return either(relation($width, "<=", 1e-8), () => relation($width, ">=", 180));
          },
        ]),
      ) ||
      truth(
        relation(
          invoke(mathClass, "abs", <dynamic>[
            (invoke($widths, "reduce", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $a = arg(argv, 0);
                    dynamic $b = arg(argv, 1);
                    return plus($a, $b);
                  },
                  0,
                ]) -
                360),
          ]),
          ">",
          1e-7,
        ),
      ))) {
    return null;
  }
  dynamic $index = invoke($cusps, "findIndex", <dynamic>[
    (dynamic self, List argv) {
      dynamic $cusp = arg(argv, 0);
      dynamic $index = arg(argv, 1);
      return relation(
        callFn(v4_regiomontanus_normalize, <dynamic>[($longitude - $cusp)]),
        "<",
        get($widths, keyOf($index)),
      );
    },
  ]);
  return (truth(relation($index, "<", 0)) ? null : plus($index, 1));
  return absent;
}
