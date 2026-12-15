// GENERATED from src/features/destiny/control/western-fixed-stars.mjs by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v6_western_fixed_stars_westernFixedStarProfile = "hipparcos-2007-ect-v1";
dynamic v6_western_fixed_stars_westernFixedStarNames = invoke(objectClass, "freeze", <dynamic>[
  <String, dynamic>{
    "cor_leonis": "狮子心",
    "spica_virgo": "角宿一",
    "caput_algol": "大陵五",
    "oculus_taurus": "毕宿五",
    "hercules": "北河三",
    "lucida_lancis": "氐宿一",
    "cor_scorpii": "心宿二",
    "sirius": "天狼星",
    "procyon": "南河三",
    "arcturus": "大角星",
    "betelgeuse": "参宿四",
    "capella": "五车二",
  },
]);
dynamic v6_western_fixed_stars_westernAngularStars = <dynamic>[
  "caput_algol",
  "oculus_taurus",
  "cor_scorpii",
  "sirius",
  "procyon",
];
dynamic v6_western_fixed_stars_westernAngularPlanets = <dynamic>["Sun", "Moon", "Jupiter"];
dynamic v6_western_fixed_stars_westernGeometryPlanets = <dynamic>[
  "Sun",
  "Moon",
  "Mercury",
  "Venus",
  "Mars",
  "Jupiter",
  "Saturn",
];
dynamic v6_western_fixed_stars_stars = <dynamic>[
  <String, dynamic>{
    "star": "cor_leonis",
    "ra": 152.09358042,
    "dec": 11.96719519,
    "parallax": 41.13,
    "pmRa": (-248.73),
    "pmDec": 5.59,
  },
  <String, dynamic>{
    "star": "spica_virgo",
    "ra": 201.29835228,
    "dec": (-11.16124494),
    "parallax": 13.06,
    "pmRa": (-42.35),
    "pmDec": (-30.67),
  },
  <String, dynamic>{
    "star": "caput_algol",
    "ra": 47.04220893,
    "dec": 40.95565071,
    "parallax": 36.27,
    "pmRa": 2.99,
    "pmDec": (-1.66),
  },
  <String, dynamic>{
    "star": "oculus_taurus",
    "ra": 68.98000194,
    "dec": 16.50976158,
    "parallax": 48.94,
    "pmRa": 63.45,
    "pmDec": (-188.94),
  },
  <String, dynamic>{
    "star": "hercules",
    "ra": 116.33068294,
    "dec": 28.02631022,
    "parallax": 96.54,
    "pmRa": (-626.55),
    "pmDec": (-45.8),
  },
  <String, dynamic>{
    "star": "lucida_lancis",
    "ra": 222.71990516,
    "dec": (-16.04161027),
    "parallax": 43.03,
    "pmRa": (-105.68),
    "pmDec": (-68.4),
  },
  <String, dynamic>{
    "star": "cor_scorpii",
    "ra": 247.35194829,
    "dec": (-26.43194598),
    "parallax": 5.89,
    "pmRa": (-12.11),
    "pmDec": (-23.3),
  },
  <String, dynamic>{
    "star": "sirius",
    "ra": 101.28854105,
    "dec": (-16.71314306),
    "parallax": 379.21,
    "pmRa": (-546.01),
    "pmDec": (-1223.07),
  },
  <String, dynamic>{
    "star": "procyon",
    "ra": 114.82724202,
    "dec": 5.22750758,
    "parallax": 284.56,
    "pmRa": (-714.59),
    "pmDec": (-1036.8),
  },
  <String, dynamic>{
    "star": "arcturus",
    "ra": 213.91811408,
    "dec": 19.18727046,
    "parallax": 88.83,
    "pmRa": (-1093.39),
    "pmDec": (-2000.06),
  },
  <String, dynamic>{
    "star": "betelgeuse",
    "ra": 88.79287149,
    "dec": 7.40703653,
    "parallax": 6.55,
    "pmRa": 27.54,
    "pmDec": 11.3,
  },
  <String, dynamic>{
    "star": "capella",
    "ra": 79.17206466,
    "dec": 45.99902905,
    "parallax": 76.2,
    "pmRa": 75.25,
    "pmDec": (-426.89),
  },
];
dynamic v6_western_fixed_stars_milliarcseconds = (v3_astronomy_DEG2RAD / 3600000);
dynamic v6_western_fixed_stars_westernFixedStarLongitudes(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $earth = callFn(v3_astronomy_BaryState, <dynamic>[get(v3_astronomy_Body, "Earth"), $time]);
  dynamic $years = plus((get($time, "tt") / 365.25), (2000 - 1991.25));
  return invoke(v6_western_fixed_stars_stars, "map", <dynamic>[
    (dynamic self, List argv) {
      final temp1 = arg(argv, 0);
      dynamic $star = get(temp1, "star");
      dynamic $ra = get(temp1, "ra");
      dynamic $dec = get(temp1, "dec");
      dynamic $parallax = get(temp1, "parallax");
      dynamic $pmRa = get(temp1, "pmRa");
      dynamic $pmDec = get(temp1, "pmDec");
      dynamic $a = ($ra * v3_astronomy_DEG2RAD);
      dynamic $d = ($dec * v3_astronomy_DEG2RAD);
      dynamic $sinRa = orbitSin($a);
      dynamic $cosRa = orbitCos($a);
      dynamic $sinDec = orbitSin($d);
      dynamic $cosDec = orbitCos($d);
      dynamic $east = (($years * $pmRa) * v6_western_fixed_stars_milliarcseconds);
      dynamic $north = (($years * $pmDec) * v6_western_fixed_stars_milliarcseconds);
      dynamic $parallaxRad = ($parallax * v6_western_fixed_stars_milliarcseconds);
      dynamic $x =
          (((($cosDec * $cosRa) - ($east * $sinRa)) - (($north * $sinDec) * $cosRa)) -
          (get($earth, "x") * $parallaxRad));
      dynamic $y =
          ((plus(($cosDec * $sinRa), ($east * $cosRa)) - (($north * $sinDec) * $sinRa)) -
          (get($earth, "y") * $parallaxRad));
      dynamic $z = (plus($sinDec, ($north * $cosDec)) - (get($earth, "z") * $parallaxRad));
      dynamic $scale = (invoke(mathClass, "hypot", <dynamic>[$x, $y, $z]) / v3_astronomy_C_AUDAY);
      dynamic $vector = construct(v3_astronomy_Vector, <dynamic>[
        plus($x, (get($earth, "vx") * $scale)),
        plus($y, (get($earth, "vy") * $scale)),
        plus($z, (get($earth, "vz") * $scale)),
        $time,
      ]);
      final temp2 = callFn(v3_astronomy_Ecliptic, <dynamic>[$vector]);
      dynamic $elon = get(temp2, "elon");
      dynamic $elat = get(temp2, "elat");
      return <String, dynamic>{"star": $star, "longitude": $elon, "latitude": $elat};
      return absent;
    },
  ]);
  return absent;
}
