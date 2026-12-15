// GENERATED from node_modules/astronomy-engine/esm/astronomy.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

dynamic v3_astronomy_C_AUDAY = 173.1446326846693;
dynamic v3_astronomy_KM_PER_AU = 149597870.69098932;
dynamic v3_astronomy_AU_PER_LY = 63241.07708807546;
dynamic v3_astronomy_DEG2RAD = 0.017453292519943295;
dynamic v3_astronomy_HOUR2RAD = 0.26179938779914946;
dynamic v3_astronomy_RAD2DEG = 57.29577951308232;
dynamic v3_astronomy_RAD2HOUR = 3.819718634205488;
dynamic v3_astronomy_JUPITER_EQUATORIAL_RADIUS_KM = 71492;
dynamic v3_astronomy_JUPITER_POLAR_RADIUS_KM = 66854;
dynamic v3_astronomy_JUPITER_MEAN_RADIUS_KM = 69911;
dynamic v3_astronomy_IO_RADIUS_KM = 1821.6;
dynamic v3_astronomy_EUROPA_RADIUS_KM = 1560.8;
dynamic v3_astronomy_GANYMEDE_RADIUS_KM = 2631.2;
dynamic v3_astronomy_CALLISTO_RADIUS_KM = 2410.3;
dynamic v3_astronomy_DAYS_PER_TROPICAL_YEAR = 365.24217;
dynamic v3_astronomy_J2000 = construct(dateFn, <dynamic>["2000-01-01T12:00:00Z"]);
dynamic v3_astronomy_PI2 = (2 * get(mathClass, "PI"));
dynamic v3_astronomy_ARC = (3600 * (180 / get(mathClass, "PI")));
dynamic v3_astronomy_ASEC2RAD = 0.00000484813681109536;
dynamic v3_astronomy_ASEC180 = ((180 * 60) * 60);
dynamic v3_astronomy_ASEC360 = (2 * v3_astronomy_ASEC180);
dynamic v3_astronomy_ANGVEL = 0.00007292115;
dynamic v3_astronomy_AU_PER_PARSEC = (v3_astronomy_ASEC180 / get(mathClass, "PI"));
dynamic v3_astronomy_SUN_MAG_1AU = ((-0.17) - (5 * invoke(mathClass, "log10", <dynamic>[v3_astronomy_AU_PER_PARSEC])));
dynamic v3_astronomy_MEAN_SYNODIC_MONTH = 29.530588;
dynamic v3_astronomy_SECONDS_PER_DAY = (24 * 3600);
dynamic v3_astronomy_MILLIS_PER_DAY = (v3_astronomy_SECONDS_PER_DAY * 1000);
dynamic v3_astronomy_SOLAR_DAYS_PER_SIDEREAL_DAY = 0.9972695717592592;
dynamic v3_astronomy_SUN_RADIUS_KM = 695700;
dynamic v3_astronomy_SUN_RADIUS_AU = (v3_astronomy_SUN_RADIUS_KM / v3_astronomy_KM_PER_AU);
dynamic v3_astronomy_EARTH_FLATTENING = 0.996647180302104;
dynamic v3_astronomy_EARTH_FLATTENING_SQUARED = (v3_astronomy_EARTH_FLATTENING * v3_astronomy_EARTH_FLATTENING);
dynamic v3_astronomy_EARTH_EQUATORIAL_RADIUS_KM = 6378.1366;
dynamic v3_astronomy_EARTH_EQUATORIAL_RADIUS_AU = (v3_astronomy_EARTH_EQUATORIAL_RADIUS_KM / v3_astronomy_KM_PER_AU);
dynamic v3_astronomy_EARTH_POLAR_RADIUS_KM = (v3_astronomy_EARTH_EQUATORIAL_RADIUS_KM * v3_astronomy_EARTH_FLATTENING);
dynamic v3_astronomy_EARTH_MEAN_RADIUS_KM = 6371;
dynamic v3_astronomy_EARTH_ATMOSPHERE_KM = 88;
dynamic v3_astronomy_EARTH_ECLIPSE_RADIUS_KM = plus(
  v3_astronomy_EARTH_MEAN_RADIUS_KM,
  v3_astronomy_EARTH_ATMOSPHERE_KM,
);
dynamic v3_astronomy_MOON_EQUATORIAL_RADIUS_KM = 1738.1;
dynamic v3_astronomy_MOON_EQUATORIAL_RADIUS_AU = (v3_astronomy_MOON_EQUATORIAL_RADIUS_KM / v3_astronomy_KM_PER_AU);
dynamic v3_astronomy_MOON_MEAN_RADIUS_KM = 1737.4;
dynamic v3_astronomy_MOON_POLAR_RADIUS_KM = 1736;
dynamic v3_astronomy_MOON_POLAR_RADIUS_AU = (v3_astronomy_MOON_POLAR_RADIUS_KM / v3_astronomy_KM_PER_AU);
dynamic v3_astronomy_REFRACTION_NEAR_HORIZON = (34 / 60);
dynamic v3_astronomy_EARTH_MOON_MASS_RATIO = 81.30056;
dynamic v3_astronomy_SUN_GM = 0.0002959122082855911;
dynamic v3_astronomy_MERCURY_GM = 4.912547451450812e-11;
dynamic v3_astronomy_VENUS_GM = 7.243452486162703e-10;
dynamic v3_astronomy_EARTH_GM = 8.887692390113509e-10;
dynamic v3_astronomy_MARS_GM = 9.549535105779258e-11;
dynamic v3_astronomy_JUPITER_GM = 2.825345909524226e-7;
dynamic v3_astronomy_SATURN_GM = 8.459715185680659e-8;
dynamic v3_astronomy_URANUS_GM = 1.292024916781969e-8;
dynamic v3_astronomy_NEPTUNE_GM = 1.524358900784276e-8;
dynamic v3_astronomy_PLUTO_GM = 2.18869976542597e-12;
dynamic v3_astronomy_MOON_GM = (v3_astronomy_EARTH_GM / v3_astronomy_EARTH_MOON_MASS_RATIO);
dynamic v3_astronomy_MassProduct(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  switch ($body) {
    case "Sun":
      {
        return v3_astronomy_SUN_GM;
      }
    case "Mercury":
      {
        return v3_astronomy_MERCURY_GM;
      }
    case "Venus":
      {
        return v3_astronomy_VENUS_GM;
      }
    case "Earth":
      {
        return v3_astronomy_EARTH_GM;
      }
    case "Moon":
      {
        return v3_astronomy_MOON_GM;
      }
    case "EMB":
      {
        return plus(v3_astronomy_EARTH_GM, v3_astronomy_MOON_GM);
      }
    case "Mars":
      {
        return v3_astronomy_MARS_GM;
      }
    case "Jupiter":
      {
        return v3_astronomy_JUPITER_GM;
      }
    case "Saturn":
      {
        return v3_astronomy_SATURN_GM;
      }
    case "Uranus":
      {
        return v3_astronomy_URANUS_GM;
      }
    case "Neptune":
      {
        return v3_astronomy_NEPTUNE_GM;
      }
    case "Pluto":
      {
        return v3_astronomy_PLUTO_GM;
      }
    default:
      {
        throw ["Do not know mass product for body: ", textOf($body), ""].join();
      }
  }
  return absent;
}

dynamic v3_astronomy_VerifyBoolean(dynamic self, List argv) {
  dynamic $b = arg(argv, 0);
  if ((truth(($b != true)) && truth(($b != false)))) {
    invoke(debugClass, "trace", <dynamic>[]);
    throw ["Value is not boolean: ", textOf($b), ""].join();
  }
  return $b;
  return absent;
}

dynamic v3_astronomy_VerifyNumber(dynamic self, List argv) {
  dynamic $x = arg(argv, 0);
  if (!truth(invoke(numberFn, "isFinite", <dynamic>[$x]))) {
    invoke(debugClass, "trace", <dynamic>[]);
    throw ["Value is not a finite number: ", textOf($x), ""].join();
  }
  return $x;
  return absent;
}

dynamic v3_astronomy_Frac(dynamic self, List argv) {
  dynamic $x = arg(argv, 0);
  return ($x - invoke(mathClass, "floor", <dynamic>[$x]));
  return absent;
}

dynamic v3_astronomy_AngleBetween(dynamic self, List argv) {
  dynamic $a = arg(argv, 0);
  dynamic $b = arg(argv, 1);
  dynamic $aa = plus(plus((get($a, "x") * get($a, "x")), (get($a, "y") * get($a, "y"))), (get($a, "z") * get($a, "z")));
  if (truth(relation(invoke(mathClass, "abs", <dynamic>[$aa]), "<", 1e-8))) {
    throw ["AngleBetween: first vector is too short."].join();
  }
  dynamic $bb = plus(plus((get($b, "x") * get($b, "x")), (get($b, "y") * get($b, "y"))), (get($b, "z") * get($b, "z")));
  if (truth(relation(invoke(mathClass, "abs", <dynamic>[$bb]), "<", 1e-8))) {
    throw ["AngleBetween: second vector is too short."].join();
  }
  dynamic $dot =
      (plus(plus((get($a, "x") * get($b, "x")), (get($a, "y") * get($b, "y"))), (get($a, "z") * get($b, "z"))) /
      math.sqrt(($aa * $bb)));
  if (truth(relation($dot, "<=", (-1)))) {
    return 180;
  }
  if (truth(relation($dot, ">=", numberOf(1)))) {
    return 0;
  }
  return (v3_astronomy_RAD2DEG * math.acos($dot));
  return absent;
}

dynamic v3_astronomy_Body = <String, dynamic>{
  "Sun": "Sun",
  "Moon": "Moon",
  "Mercury": "Mercury",
  "Venus": "Venus",
  "Earth": "Earth",
  "Mars": "Mars",
  "Jupiter": "Jupiter",
  "Saturn": "Saturn",
  "Uranus": "Uranus",
  "Neptune": "Neptune",
  "Pluto": "Pluto",
  "SSB": "SSB",
  "EMB": "EMB",
  "Star1": "Star1",
  "Star2": "Star2",
  "Star3": "Star3",
  "Star4": "Star4",
  "Star5": "Star5",
  "Star6": "Star6",
  "Star7": "Star7",
  "Star8": "Star8",
};
dynamic v3_astronomy_StarList = <dynamic>[
  get(v3_astronomy_Body, "Star1"),
  get(v3_astronomy_Body, "Star2"),
  get(v3_astronomy_Body, "Star3"),
  get(v3_astronomy_Body, "Star4"),
  get(v3_astronomy_Body, "Star5"),
  get(v3_astronomy_Body, "Star6"),
  get(v3_astronomy_Body, "Star7"),
  get(v3_astronomy_Body, "Star8"),
];

dynamic v3_astronomy_StarTable = <dynamic>[
  <String, dynamic>{"ra": 0, "dec": 0, "dist": 0},
  <String, dynamic>{"ra": 0, "dec": 0, "dist": 0},
  <String, dynamic>{"ra": 0, "dec": 0, "dist": 0},
  <String, dynamic>{"ra": 0, "dec": 0, "dist": 0},
  <String, dynamic>{"ra": 0, "dec": 0, "dist": 0},
  <String, dynamic>{"ra": 0, "dec": 0, "dist": 0},
  <String, dynamic>{"ra": 0, "dec": 0, "dist": 0},
  <String, dynamic>{"ra": 0, "dec": 0, "dist": 0},
];
dynamic v3_astronomy_GetStar(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $index = invoke(v3_astronomy_StarList, "indexOf", <dynamic>[$body]);
  return (truth(relation($index, ">=", 0)) ? get(v3_astronomy_StarTable, keyOf($index)) : null);
  return absent;
}

dynamic v3_astronomy_UserDefinedStar(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $star = callFn(v3_astronomy_GetStar, <dynamic>[$body]);
  return ((truth($star) && truth(relation(get($star, "dist"), ">", 0))) ? $star : null);
  return absent;
}

dynamic v3_astronomy_DefineStar(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $ra = arg(argv, 1);
  dynamic $dec = arg(argv, 2);
  dynamic $distanceLightYears = arg(argv, 3);
  dynamic $star = callFn(v3_astronomy_GetStar, <dynamic>[$body]);
  if (!truth($star)) {
    throw ["Invalid star body: ", textOf($body), ""].join();
  }
  callFn(v3_astronomy_VerifyNumber, <dynamic>[$ra]);
  callFn(v3_astronomy_VerifyNumber, <dynamic>[$dec]);
  callFn(v3_astronomy_VerifyNumber, <dynamic>[$distanceLightYears]);
  if ((truth(relation($ra, "<", 0)) || truth(relation($ra, ">=", 24)))) {
    throw ["Invalid right ascension for star: ", textOf($ra), ""].join();
  }
  if ((truth(relation($dec, "<", (-90))) || truth(relation($dec, ">", numberOf(90))))) {
    throw ["Invalid declination for star: ", textOf($dec), ""].join();
  }
  if (truth(relation($distanceLightYears, "<", 1))) {
    throw ["Invalid star distance: ", textOf($distanceLightYears), ""].join();
  }
  put($star, "ra", $ra);
  put($star, "dec", $dec);
  put($star, "dist", ($distanceLightYears * v3_astronomy_AU_PER_LY));
  return absent;
}

dynamic v3_astronomy_PrecessDirection = <String, dynamic>{
  "0": "From2000",
  "1": "Into2000",
  "From2000": 0,
  "Into2000": 1,
};
dynamic v3_astronomy_Planet = <String, dynamic>{
  "Mercury": <String, dynamic>{"OrbitalPeriod": 87.969},
  "Venus": <String, dynamic>{"OrbitalPeriod": 224.701},
  "Earth": <String, dynamic>{"OrbitalPeriod": 365.256},
  "Mars": <String, dynamic>{"OrbitalPeriod": 686.98},
  "Jupiter": <String, dynamic>{"OrbitalPeriod": 4332.589},
  "Saturn": <String, dynamic>{"OrbitalPeriod": 10759.22},
  "Uranus": <String, dynamic>{"OrbitalPeriod": 30685.4},
  "Neptune": <String, dynamic>{"OrbitalPeriod": 60189},
  "Pluto": <String, dynamic>{"OrbitalPeriod": 90560},
};
dynamic v3_astronomy_PlanetOrbitalPeriod(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  if (truth(hasKey(v3_astronomy_Planet, $body))) {
    return get(get(v3_astronomy_Planet, keyOf($body)), "OrbitalPeriod");
  }
  throw ["Unknown orbital period for: ", textOf($body), ""].join();
  return absent;
}

dynamic v3_astronomy_vsop = <String, dynamic>{
  "Mercury": <dynamic>[
    <dynamic>[
      <dynamic>[
        <dynamic>[4.40250710144, 0, 0],
        <dynamic>[0.40989414977, 1.48302034195, 26087.9031415742],
        <dynamic>[0.050462942, 4.47785489551, 52175.8062831484],
        <dynamic>[0.00855346844, 1.16520322459, 78263.70942472259],
        <dynamic>[0.00165590362, 4.11969163423, 104351.61256629678],
        <dynamic>[0.00034561897, 0.77930768443, 130439.51570787099],
        <dynamic>[0.00007583476, 3.71348404924, 156527.41884944518],
      ],
      <dynamic>[
        <dynamic>[26087.90313685529, 0, 0],
        <dynamic>[0.01131199811, 6.21874197797, 26087.9031415742],
        <dynamic>[0.00292242298, 3.04449355541, 52175.8062831484],
        <dynamic>[0.00075775081, 6.08568821653, 78263.70942472259],
        <dynamic>[0.00019676525, 2.80965111777, 104351.61256629678],
      ],
    ],
    <dynamic>[
      <dynamic>[
        <dynamic>[0.11737528961, 1.98357498767, 26087.9031415742],
        <dynamic>[0.02388076996, 5.03738959686, 52175.8062831484],
        <dynamic>[0.01222839532, 3.14159265359, 0],
        <dynamic>[0.0054325181, 1.79644363964, 78263.70942472259],
        <dynamic>[0.0012977877, 4.83232503958, 104351.61256629678],
        <dynamic>[0.00031866927, 1.58088495658, 130439.51570787099],
        <dynamic>[0.00007963301, 4.60972126127, 156527.41884944518],
      ],
      <dynamic>[
        <dynamic>[0.00274646065, 3.95008450011, 26087.9031415742],
        <dynamic>[0.00099737713, 3.14159265359, 0],
      ],
    ],
    <dynamic>[
      <dynamic>[
        <dynamic>[0.39528271651, 0, 0],
        <dynamic>[0.07834131818, 6.19233722598, 26087.9031415742],
        <dynamic>[0.00795525558, 2.95989690104, 52175.8062831484],
        <dynamic>[0.00121281764, 6.01064153797, 78263.70942472259],
        <dynamic>[0.00021921969, 2.77820093972, 104351.61256629678],
        <dynamic>[0.00004354065, 5.82894543774, 130439.51570787099],
      ],
      <dynamic>[
        <dynamic>[0.0021734774, 4.65617158665, 26087.9031415742],
        <dynamic>[0.00044141826, 1.42385544001, 52175.8062831484],
      ],
    ],
  ],
  "Venus": <dynamic>[
    <dynamic>[
      <dynamic>[
        <dynamic>[3.17614666774, 0, 0],
        <dynamic>[0.01353968419, 5.59313319619, 10213.285546211],
        <dynamic>[0.00089891645, 5.30650047764, 20426.571092422],
        <dynamic>[0.00005477194, 4.41630661466, 7860.4193924392],
        <dynamic>[0.00003455741, 2.6996444782, 11790.6290886588],
        <dynamic>[0.00002372061, 2.99377542079, 3930.2096962196],
        <dynamic>[0.00001317168, 5.18668228402, 26.2983197998],
        <dynamic>[0.00001664146, 4.25018630147, 1577.3435424478],
        <dynamic>[0.00001438387, 4.15745084182, 9683.5945811164],
        <dynamic>[0.00001200521, 6.15357116043, 30639.856638633],
      ],
      <dynamic>[
        <dynamic>[10213.28554621638, 0, 0],
        <dynamic>[0.00095617813, 2.4640651111, 10213.285546211],
        <dynamic>[0.00007787201, 0.6247848222, 20426.571092422],
      ],
    ],
    <dynamic>[
      <dynamic>[
        <dynamic>[0.05923638472, 0.26702775812, 10213.285546211],
        <dynamic>[0.00040107978, 1.14737178112, 20426.571092422],
        <dynamic>[0.00032814918, 3.14159265359, 0],
      ],
      <dynamic>[
        <dynamic>[0.00287821243, 1.88964962838, 10213.285546211],
      ],
    ],
    <dynamic>[
      <dynamic>[
        <dynamic>[0.72334820891, 0, 0],
        <dynamic>[0.00489824182, 4.02151831717, 10213.285546211],
        <dynamic>[0.00001658058, 4.90206728031, 20426.571092422],
        <dynamic>[0.00001378043, 1.12846591367, 11790.6290886588],
        <dynamic>[0.00001632096, 2.84548795207, 7860.4193924392],
        <dynamic>[0.00000498395, 2.58682193892, 9683.5945811164],
        <dynamic>[0.00000221985, 2.01346696541, 19367.1891622328],
        <dynamic>[0.00000237454, 2.55136053886, 15720.8387848784],
      ],
      <dynamic>[
        <dynamic>[0.00034551041, 0.89198706276, 10213.285546211],
      ],
    ],
  ],
  "Earth": <dynamic>[
    <dynamic>[
      <dynamic>[
        <dynamic>[1.75347045673, 0, 0],
        <dynamic>[0.03341656453, 4.66925680415, 6283.0758499914],
        <dynamic>[0.00034894275, 4.62610242189, 12566.1516999828],
        <dynamic>[0.00003417572, 2.82886579754, 3.523118349],
        <dynamic>[0.00003497056, 2.74411783405, 5753.3848848968],
        <dynamic>[0.00003135899, 3.62767041756, 77713.7714681205],
        <dynamic>[0.00002676218, 4.41808345438, 7860.4193924392],
        <dynamic>[0.00002342691, 6.13516214446, 3930.2096962196],
        <dynamic>[0.00001273165, 2.03709657878, 529.6909650946],
        <dynamic>[0.00001324294, 0.74246341673, 11506.7697697936],
        <dynamic>[0.00000901854, 2.04505446477, 26.2983197998],
        <dynamic>[0.00001199167, 1.10962946234, 1577.3435424478],
        <dynamic>[0.00000857223, 3.50849152283, 398.1490034082],
        <dynamic>[0.00000779786, 1.17882681962, 5223.6939198022],
        <dynamic>[0.0000099025, 5.23268072088, 5884.9268465832],
        <dynamic>[0.00000753141, 2.53339052847, 5507.5532386674],
        <dynamic>[0.00000505267, 4.58292599973, 18849.2275499742],
        <dynamic>[0.00000492392, 4.20505711826, 775.522611324],
        <dynamic>[0.00000356672, 2.91954114478, 0.0673103028],
        <dynamic>[0.00000284125, 1.89869240932, 796.2980068164],
        <dynamic>[0.00000242879, 0.34481445893, 5486.777843175],
        <dynamic>[0.00000317087, 5.84901948512, 11790.6290886588],
        <dynamic>[0.00000271112, 0.31486255375, 10977.078804699],
        <dynamic>[0.00000206217, 4.80646631478, 2544.3144198834],
        <dynamic>[0.00000205478, 1.86953770281, 5573.1428014331],
        <dynamic>[0.00000202318, 2.45767790232, 6069.7767545534],
        <dynamic>[0.00000126225, 1.08295459501, 20.7753954924],
        <dynamic>[0.00000155516, 0.83306084617, 213.299095438],
      ],
      <dynamic>[
        <dynamic>[6283.0758499914, 0, 0],
        <dynamic>[0.00206058863, 2.67823455808, 6283.0758499914],
        <dynamic>[0.00004303419, 2.63512233481, 12566.1516999828],
      ],
      <dynamic>[
        <dynamic>[0.00008721859, 1.07253635559, 6283.0758499914],
      ],
    ],
    <dynamic>[
      <dynamic>[],
      <dynamic>[
        <dynamic>[0.00227777722, 3.4137662053, 6283.0758499914],
        <dynamic>[0.00003805678, 3.37063423795, 12566.1516999828],
      ],
    ],
    <dynamic>[
      <dynamic>[
        <dynamic>[1.00013988784, 0, 0],
        <dynamic>[0.01670699632, 3.09846350258, 6283.0758499914],
        <dynamic>[0.00013956024, 3.05524609456, 12566.1516999828],
        <dynamic>[0.0000308372, 5.19846674381, 77713.7714681205],
        <dynamic>[0.00001628463, 1.17387558054, 5753.3848848968],
        <dynamic>[0.00001575572, 2.84685214877, 7860.4193924392],
        <dynamic>[0.00000924799, 5.45292236722, 11506.7697697936],
        <dynamic>[0.00000542439, 4.56409151453, 3930.2096962196],
        <dynamic>[0.0000047211, 3.66100022149, 5884.9268465832],
        <dynamic>[8.5831e-7, 1.27079125277, 161000.6857376741],
        <dynamic>[5.7056e-7, 2.01374292245, 83996.84731811189],
        <dynamic>[5.5736e-7, 5.2415979917, 71430.69561812909],
        <dynamic>[0.00000174844, 3.01193636733, 18849.2275499742],
        <dynamic>[0.00000243181, 4.2734953079, 11790.6290886588],
      ],
      <dynamic>[
        <dynamic>[0.00103018607, 1.10748968172, 6283.0758499914],
        <dynamic>[0.00001721238, 1.06442300386, 12566.1516999828],
      ],
      <dynamic>[
        <dynamic>[0.00004359385, 5.78455133808, 6283.0758499914],
      ],
    ],
  ],
  "Mars": <dynamic>[
    <dynamic>[
      <dynamic>[
        <dynamic>[6.20347711581, 0, 0],
        <dynamic>[0.18656368093, 5.0503710027, 3340.6124266998],
        <dynamic>[0.01108216816, 5.40099836344, 6681.2248533996],
        <dynamic>[0.00091798406, 5.75478744667, 10021.8372800994],
        <dynamic>[0.00027744987, 5.97049513147, 3.523118349],
        <dynamic>[0.00010610235, 2.93958560338, 2281.2304965106],
        <dynamic>[0.00012315897, 0.84956094002, 2810.9214616052],
        <dynamic>[0.00008926784, 4.15697846427, 0.0172536522],
        <dynamic>[0.00008715691, 6.11005153139, 13362.4497067992],
        <dynamic>[0.00006797556, 0.36462229657, 398.1490034082],
        <dynamic>[0.00007774872, 3.33968761376, 5621.8429232104],
        <dynamic>[0.00003575078, 1.6618650571, 2544.3144198834],
        <dynamic>[0.00004161108, 0.22814971327, 2942.4634232916],
        <dynamic>[0.00003075252, 0.85696614132, 191.4482661116],
        <dynamic>[0.00002628117, 0.64806124465, 3337.0893083508],
        <dynamic>[0.00002937546, 6.07893711402, 0.0673103028],
        <dynamic>[0.00002389414, 5.03896442664, 796.2980068164],
        <dynamic>[0.00002579844, 0.02996736156, 3344.1355450488],
        <dynamic>[0.00001528141, 1.14979301996, 6151.533888305],
        <dynamic>[0.00001798806, 0.65634057445, 529.6909650946],
        <dynamic>[0.00001264357, 3.62275122593, 5092.1519581158],
        <dynamic>[0.00001286228, 3.06796065034, 2146.1654164752],
        <dynamic>[0.00001546404, 2.91579701718, 1751.539531416],
        <dynamic>[0.00001024902, 3.69334099279, 8962.4553499102],
        <dynamic>[0.00000891566, 0.18293837498, 16703.062133499],
        <dynamic>[0.00000858759, 2.4009381194, 2914.0142358238],
        <dynamic>[0.00000832715, 2.46418619474, 3340.5951730476],
        <dynamic>[0.0000083272, 4.49495782139, 3340.629680352],
        <dynamic>[0.00000712902, 3.66335473479, 1059.3819301892],
        <dynamic>[0.00000748723, 3.82248614017, 155.4203994342],
        <dynamic>[0.00000723861, 0.67497311481, 3738.761430108],
        <dynamic>[0.00000635548, 2.92182225127, 8432.7643848156],
        <dynamic>[0.00000655162, 0.48864064125, 3127.3133312618],
        <dynamic>[0.00000550474, 3.81001042328, 0.9803210682],
        <dynamic>[0.0000055275, 4.47479317037, 1748.016413067],
        <dynamic>[0.00000425966, 0.55364317304, 6283.0758499914],
        <dynamic>[0.00000415131, 0.49662285038, 213.299095438],
        <dynamic>[0.00000472167, 3.62547124025, 1194.4470102246],
        <dynamic>[0.00000306551, 0.38052848348, 6684.7479717486],
        <dynamic>[0.00000312141, 0.99853944405, 6677.7017350506],
        <dynamic>[0.00000293198, 4.22131299634, 20.7753954924],
        <dynamic>[0.00000302375, 4.48618007156, 3532.0606928114],
        <dynamic>[0.00000274027, 0.54222167059, 3340.545116397],
        <dynamic>[0.00000281079, 5.88163521788, 1349.8674096588],
        <dynamic>[0.00000231183, 1.28242156993, 3870.3033917944],
        <dynamic>[0.00000283602, 5.7688543494, 3149.1641605882],
        <dynamic>[0.00000236117, 5.75503217933, 3333.498879699],
        <dynamic>[0.00000274033, 0.13372524985, 3340.6797370026],
        <dynamic>[0.00000299395, 2.78323740866, 6254.6266625236],
      ],
      <dynamic>[
        <dynamic>[3340.61242700512, 0, 0],
        <dynamic>[0.01457554523, 3.60433733236, 3340.6124266998],
        <dynamic>[0.00168414711, 3.92318567804, 6681.2248533996],
        <dynamic>[0.00020622975, 4.26108844583, 10021.8372800994],
        <dynamic>[0.00003452392, 4.7321039319, 3.523118349],
        <dynamic>[0.00002586332, 4.60670058555, 13362.4497067992],
        <dynamic>[0.00000841535, 4.45864030426, 2281.2304965106],
      ],
      <dynamic>[
        <dynamic>[0.00058152577, 2.04961712429, 3340.6124266998],
        <dynamic>[0.00013459579, 2.45738706163, 6681.2248533996],
      ],
    ],
    <dynamic>[
      <dynamic>[
        <dynamic>[0.03197134986, 3.76832042431, 3340.6124266998],
        <dynamic>[0.00298033234, 4.10616996305, 6681.2248533996],
        <dynamic>[0.00289104742, 0, 0],
        <dynamic>[0.00031365539, 4.4465105309, 10021.8372800994],
        <dynamic>[0.000034841, 4.7881254926, 13362.4497067992],
      ],
      <dynamic>[
        <dynamic>[0.00217310991, 6.04472194776, 3340.6124266998],
        <dynamic>[0.00020976948, 3.14159265359, 0],
        <dynamic>[0.00012834709, 1.60810667915, 6681.2248533996],
      ],
    ],
    <dynamic>[
      <dynamic>[
        <dynamic>[1.53033488271, 0, 0],
        <dynamic>[0.1418495316, 3.47971283528, 3340.6124266998],
        <dynamic>[0.00660776362, 3.81783443019, 6681.2248533996],
        <dynamic>[0.00046179117, 4.15595316782, 10021.8372800994],
        <dynamic>[0.00008109733, 5.55958416318, 2810.9214616052],
        <dynamic>[0.00007485318, 1.77239078402, 5621.8429232104],
        <dynamic>[0.00005523191, 1.3643630377, 2281.2304965106],
        <dynamic>[0.0000382516, 4.49407183687, 13362.4497067992],
        <dynamic>[0.00002306537, 0.09081579001, 2544.3144198834],
        <dynamic>[0.00001999396, 5.36059617709, 3337.0893083508],
        <dynamic>[0.00002484394, 4.9254563992, 2942.4634232916],
        <dynamic>[0.00001960195, 4.74249437639, 3344.1355450488],
        <dynamic>[0.00001167119, 2.11260868341, 5092.1519581158],
        <dynamic>[0.00001102816, 5.00908403998, 398.1490034082],
        <dynamic>[0.00000899066, 4.40791133207, 529.6909650946],
        <dynamic>[0.00000992252, 5.83861961952, 6151.533888305],
        <dynamic>[0.00000807354, 2.10217065501, 1059.3819301892],
        <dynamic>[0.00000797915, 3.44839203899, 796.2980068164],
        <dynamic>[0.00000740975, 1.49906336885, 2146.1654164752],
      ],
      <dynamic>[
        <dynamic>[0.01107433345, 2.03250524857, 3340.6124266998],
        <dynamic>[0.00103175887, 2.37071847807, 6681.2248533996],
        <dynamic>[0.000128772, 0, 0],
        <dynamic>[0.0001081588, 2.70888095665, 10021.8372800994],
      ],
      <dynamic>[
        <dynamic>[0.00044242249, 0.47930604954, 3340.6124266998],
        <dynamic>[0.00008138042, 0.86998389204, 6681.2248533996],
      ],
    ],
  ],
  "Jupiter": <dynamic>[
    <dynamic>[
      <dynamic>[
        <dynamic>[0.59954691494, 0, 0],
        <dynamic>[0.09695898719, 5.06191793158, 529.6909650946],
        <dynamic>[0.00573610142, 1.44406205629, 7.1135470008],
        <dynamic>[0.00306389205, 5.41734730184, 1059.3819301892],
        <dynamic>[0.00097178296, 4.14264726552, 632.7837393132],
        <dynamic>[0.00072903078, 3.64042916389, 522.5774180938],
        <dynamic>[0.00064263975, 3.41145165351, 103.0927742186],
        <dynamic>[0.00039806064, 2.29376740788, 419.4846438752],
        <dynamic>[0.00038857767, 1.27231755835, 316.3918696566],
        <dynamic>[0.00027964629, 1.7845459182, 536.8045120954],
        <dynamic>[0.0001358973, 5.7748104079, 1589.0728952838],
        <dynamic>[0.00008246349, 3.5822792584, 206.1855484372],
        <dynamic>[0.00008768704, 3.63000308199, 949.1756089698],
        <dynamic>[0.00007368042, 5.0810119427, 735.8765135318],
        <dynamic>[0.0000626315, 0.02497628807, 213.299095438],
        <dynamic>[0.00006114062, 4.51319998626, 1162.4747044078],
        <dynamic>[0.00004905396, 1.32084470588, 110.2063212194],
        <dynamic>[0.00005305285, 1.30671216791, 14.2270940016],
        <dynamic>[0.00005305441, 4.18625634012, 1052.2683831884],
        <dynamic>[0.00004647248, 4.69958103684, 3.9321532631],
        <dynamic>[0.00003045023, 4.31676431084, 426.598190876],
        <dynamic>[0.00002609999, 1.56667394063, 846.0828347512],
        <dynamic>[0.00002028191, 1.06376530715, 3.1813937377],
        <dynamic>[0.00001764763, 2.14148655117, 1066.49547719],
        <dynamic>[0.00001722972, 3.88036268267, 1265.5674786264],
        <dynamic>[0.00001920945, 0.97168196472, 639.897286314],
        <dynamic>[0.00001633223, 3.58201833555, 515.463871093],
        <dynamic>[0.00001431999, 4.29685556046, 625.6701923124],
        <dynamic>[0.00000973272, 4.09764549134, 95.9792272178],
      ],
      <dynamic>[
        <dynamic>[529.69096508814, 0, 0],
        <dynamic>[0.00489503243, 4.2208293947, 529.6909650946],
        <dynamic>[0.00228917222, 6.02646855621, 7.1135470008],
        <dynamic>[0.00030099479, 4.54540782858, 1059.3819301892],
        <dynamic>[0.0002072092, 5.45943156902, 522.5774180938],
        <dynamic>[0.00012103653, 0.16994816098, 536.8045120954],
        <dynamic>[0.00006067987, 4.42422292017, 103.0927742186],
        <dynamic>[0.00005433968, 3.98480737746, 419.4846438752],
        <dynamic>[0.00004237744, 5.89008707199, 14.2270940016],
      ],
      <dynamic>[
        <dynamic>[0.00047233601, 4.32148536482, 7.1135470008],
        <dynamic>[0.00030649436, 2.929777887, 529.6909650946],
        <dynamic>[0.00014837605, 3.14159265359, 0],
      ],
    ],
    <dynamic>[
      <dynamic>[
        <dynamic>[0.02268615702, 3.55852606721, 529.6909650946],
        <dynamic>[0.00109971634, 3.90809347197, 1059.3819301892],
        <dynamic>[0.00110090358, 0, 0],
        <dynamic>[0.00008101428, 3.60509572885, 522.5774180938],
        <dynamic>[0.00006043996, 4.25883108339, 1589.0728952838],
        <dynamic>[0.00006437782, 0.30627119215, 536.8045120954],
      ],
      <dynamic>[
        <dynamic>[0.00078203446, 1.52377859742, 529.6909650946],
      ],
    ],
    <dynamic>[
      <dynamic>[
        <dynamic>[5.20887429326, 0, 0],
        <dynamic>[0.25209327119, 3.49108639871, 529.6909650946],
        <dynamic>[0.00610599976, 3.84115365948, 1059.3819301892],
        <dynamic>[0.00282029458, 2.57419881293, 632.7837393132],
        <dynamic>[0.00187647346, 2.07590383214, 522.5774180938],
        <dynamic>[0.00086792905, 0.71001145545, 419.4846438752],
        <dynamic>[0.00072062974, 0.21465724607, 536.8045120954],
        <dynamic>[0.00065517248, 5.9799588479, 316.3918696566],
        <dynamic>[0.00029134542, 1.67759379655, 103.0927742186],
        <dynamic>[0.00030135335, 2.16132003734, 949.1756089698],
        <dynamic>[0.00023453271, 3.54023522184, 735.8765135318],
        <dynamic>[0.00022283743, 4.19362594399, 1589.0728952838],
        <dynamic>[0.00023947298, 0.2745803748, 7.1135470008],
        <dynamic>[0.00013032614, 2.96042965363, 1162.4747044078],
        <dynamic>[0.0000970336, 1.90669633585, 206.1855484372],
        <dynamic>[0.00012749023, 2.71550286592, 1052.2683831884],
        <dynamic>[0.00007057931, 2.18184839926, 1265.5674786264],
        <dynamic>[0.00006137703, 6.26418240033, 846.0828347512],
        <dynamic>[0.00002616976, 2.00994012876, 1581.959348283],
      ],
      <dynamic>[
        <dynamic>[0.0127180152, 2.64937512894, 529.6909650946],
        <dynamic>[0.00061661816, 3.00076460387, 1059.3819301892],
        <dynamic>[0.00053443713, 3.89717383175, 522.5774180938],
        <dynamic>[0.00031185171, 4.88276958012, 536.8045120954],
        <dynamic>[0.00041390269, 0, 0],
      ],
    ],
  ],
  "Saturn": <dynamic>[
    <dynamic>[
      <dynamic>[
        <dynamic>[0.87401354025, 0, 0],
        <dynamic>[0.11107659762, 3.96205090159, 213.299095438],
        <dynamic>[0.01414150957, 4.58581516874, 7.1135470008],
        <dynamic>[0.00398379389, 0.52112032699, 206.1855484372],
        <dynamic>[0.00350769243, 3.30329907896, 426.598190876],
        <dynamic>[0.00206816305, 0.24658372002, 103.0927742186],
        <dynamic>[0.000792713, 3.84007056878, 220.4126424388],
        <dynamic>[0.00023990355, 4.66976924553, 110.2063212194],
        <dynamic>[0.00016573588, 0.43719228296, 419.4846438752],
        <dynamic>[0.00014906995, 5.76903183869, 316.3918696566],
        <dynamic>[0.0001582029, 0.93809155235, 632.7837393132],
        <dynamic>[0.00014609559, 1.56518472, 3.9321532631],
        <dynamic>[0.00013160301, 4.44891291899, 14.2270940016],
        <dynamic>[0.00015053543, 2.71669915667, 639.897286314],
        <dynamic>[0.00013005299, 5.98119023644, 11.0457002639],
        <dynamic>[0.00010725067, 3.12939523827, 202.2533951741],
        <dynamic>[0.00005863206, 0.23656938524, 529.6909650946],
        <dynamic>[0.00005227757, 4.20783365759, 3.1813937377],
        <dynamic>[0.00006126317, 1.76328667907, 277.0349937414],
        <dynamic>[0.00005019687, 3.17787728405, 433.7117378768],
        <dynamic>[0.0000459255, 0.61977744975, 199.0720014364],
        <dynamic>[0.00004005867, 2.24479718502, 63.7358983034],
        <dynamic>[0.00002953796, 0.98280366998, 95.9792272178],
        <dynamic>[0.0000387367, 3.22283226966, 138.5174968707],
        <dynamic>[0.00002461186, 2.03163875071, 735.8765135318],
        <dynamic>[0.00003269484, 0.77492638211, 949.1756089698],
        <dynamic>[0.00001758145, 3.2658010994, 522.5774180938],
        <dynamic>[0.00001640172, 5.5050445305, 846.0828347512],
        <dynamic>[0.00001391327, 4.02333150505, 323.5054166574],
        <dynamic>[0.00001580648, 4.37265307169, 309.2783226558],
        <dynamic>[0.00001123498, 2.83726798446, 415.5524906121],
        <dynamic>[0.00001017275, 3.71700135395, 227.5261894396],
        <dynamic>[0.00000848642, 3.1915017083, 209.3669421749],
      ],
      <dynamic>[
        <dynamic>[213.2990952169, 0, 0],
        <dynamic>[0.01297370862, 1.82834923978, 213.299095438],
        <dynamic>[0.00564345393, 2.88499717272, 7.1135470008],
        <dynamic>[0.00093734369, 1.06311793502, 426.598190876],
        <dynamic>[0.00107674962, 2.27769131009, 206.1855484372],
        <dynamic>[0.00040244455, 2.04108104671, 220.4126424388],
        <dynamic>[0.00019941774, 1.2795439047, 103.0927742186],
        <dynamic>[0.00010511678, 2.7488034213, 14.2270940016],
        <dynamic>[0.00006416106, 0.38238295041, 639.897286314],
        <dynamic>[0.00004848994, 2.43037610229, 419.4846438752],
        <dynamic>[0.00004056892, 2.92133209468, 110.2063212194],
        <dynamic>[0.00003768635, 3.6496533078, 3.9321532631],
      ],
      <dynamic>[
        <dynamic>[0.0011644133, 1.17988132879, 7.1135470008],
        <dynamic>[0.00091841837, 0.0732519584, 213.299095438],
        <dynamic>[0.00036661728, 0, 0],
        <dynamic>[0.00015274496, 4.06493179167, 206.1855484372],
      ],
    ],
    <dynamic>[
      <dynamic>[
        <dynamic>[0.04330678039, 3.60284428399, 213.299095438],
        <dynamic>[0.00240348302, 2.85238489373, 426.598190876],
        <dynamic>[0.00084745939, 0, 0],
        <dynamic>[0.00030863357, 3.48441504555, 220.4126424388],
        <dynamic>[0.00034116062, 0.57297307557, 206.1855484372],
        <dynamic>[0.0001473407, 2.11846596715, 639.897286314],
        <dynamic>[0.00009916667, 5.79003188904, 419.4846438752],
        <dynamic>[0.00006993564, 4.7360468972, 7.1135470008],
        <dynamic>[0.00004807588, 5.43305312061, 316.3918696566],
      ],
      <dynamic>[
        <dynamic>[0.00198927992, 4.93901017903, 213.299095438],
        <dynamic>[0.00036947916, 3.14159265359, 0],
        <dynamic>[0.00017966989, 0.5197943111, 426.598190876],
      ],
    ],
    <dynamic>[
      <dynamic>[
        <dynamic>[9.55758135486, 0, 0],
        <dynamic>[0.52921382865, 2.39226219573, 213.299095438],
        <dynamic>[0.01873679867, 5.2354960466, 206.1855484372],
        <dynamic>[0.01464663929, 1.64763042902, 426.598190876],
        <dynamic>[0.00821891141, 5.93520042303, 316.3918696566],
        <dynamic>[0.00547506923, 5.0153261898, 103.0927742186],
        <dynamic>[0.0037168465, 2.27114821115, 220.4126424388],
        <dynamic>[0.00361778765, 3.13904301847, 7.1135470008],
        <dynamic>[0.00140617506, 5.70406606781, 632.7837393132],
        <dynamic>[0.00108974848, 3.29313390175, 110.2063212194],
        <dynamic>[0.00069006962, 5.94099540992, 419.4846438752],
        <dynamic>[0.00061053367, 0.94037691801, 639.897286314],
        <dynamic>[0.00048913294, 1.55733638681, 202.2533951741],
        <dynamic>[0.00034143772, 0.19519102597, 277.0349937414],
        <dynamic>[0.00032401773, 5.47084567016, 949.1756089698],
        <dynamic>[0.00020936596, 0.46349251129, 735.8765135318],
        <dynamic>[0.00009796004, 5.20477537945, 1265.5674786264],
        <dynamic>[0.00011993338, 5.98050967385, 846.0828347512],
        <dynamic>[0.000208393, 1.52102476129, 433.7117378768],
        <dynamic>[0.00015298404, 3.0594381494, 529.6909650946],
        <dynamic>[0.00006465823, 0.17732249942, 1052.2683831884],
        <dynamic>[0.00011380257, 1.7310542704, 522.5774180938],
        <dynamic>[0.00003419618, 4.94550542171, 1581.959348283],
      ],
      <dynamic>[
        <dynamic>[0.0618298134, 0.2584351148, 213.299095438],
        <dynamic>[0.00506577242, 0.71114625261, 206.1855484372],
        <dynamic>[0.00341394029, 5.79635741658, 426.598190876],
        <dynamic>[0.00188491195, 0.47215589652, 220.4126424388],
        <dynamic>[0.00186261486, 3.14159265359, 0],
        <dynamic>[0.00143891146, 1.40744822888, 7.1135470008],
      ],
      <dynamic>[
        <dynamic>[0.00436902572, 4.78671677509, 213.299095438],
      ],
    ],
  ],
  "Uranus": <dynamic>[
    <dynamic>[
      <dynamic>[
        <dynamic>[5.48129294297, 0, 0],
        <dynamic>[0.09260408234, 0.89106421507, 74.7815985673],
        <dynamic>[0.01504247898, 3.6271926092, 1.4844727083],
        <dynamic>[0.00365981674, 1.89962179044, 73.297125859],
        <dynamic>[0.00272328168, 3.35823706307, 149.5631971346],
        <dynamic>[0.00070328461, 5.39254450063, 63.7358983034],
        <dynamic>[0.00068892678, 6.09292483287, 76.2660712756],
        <dynamic>[0.00061998615, 2.26952066061, 2.9689454166],
        <dynamic>[0.00061950719, 2.85098872691, 11.0457002639],
        <dynamic>[0.0002646877, 3.14152083966, 71.8126531507],
        <dynamic>[0.00025710476, 6.11379840493, 454.9093665273],
        <dynamic>[0.0002107885, 4.36059339067, 148.0787244263],
        <dynamic>[0.00017818647, 1.74436930289, 36.6485629295],
        <dynamic>[0.00014613507, 4.73732166022, 3.9321532631],
        <dynamic>[0.00011162509, 5.8268179635, 224.3447957019],
        <dynamic>[0.0001099791, 0.48865004018, 138.5174968707],
        <dynamic>[0.00009527478, 2.95516862826, 35.1640902212],
        <dynamic>[0.00007545601, 5.236265824, 109.9456887885],
        <dynamic>[0.00004220241, 3.23328220918, 70.8494453042],
        <dynamic>[0.000040519, 2.277550173, 151.0476698429],
        <dynamic>[0.00003354596, 1.0654900738, 4.4534181249],
        <dynamic>[0.00002926718, 4.62903718891, 9.5612275556],
        <dynamic>[0.0000349034, 5.48306144511, 146.594251718],
        <dynamic>[0.00003144069, 4.75199570434, 77.7505439839],
        <dynamic>[0.00002922333, 5.35235361027, 85.8272988312],
        <dynamic>[0.00002272788, 4.36600400036, 70.3281804424],
        <dynamic>[0.00002051219, 1.51773566586, 0.1118745846],
        <dynamic>[0.00002148602, 0.60745949945, 38.1330356378],
        <dynamic>[0.00001991643, 4.92437588682, 277.0349937414],
        <dynamic>[0.00001376226, 2.04283539351, 65.2203710117],
        <dynamic>[0.00001666902, 3.62744066769, 380.12776796],
        <dynamic>[0.00001284107, 3.11347961505, 202.2533951741],
        <dynamic>[0.00001150429, 0.93343589092, 3.1813937377],
        <dynamic>[0.00001533221, 2.58594681212, 52.6901980395],
        <dynamic>[0.00001281604, 0.54271272721, 222.8603229936],
        <dynamic>[0.00001372139, 4.19641530878, 111.4301614968],
        <dynamic>[0.00001221029, 0.1990065003, 108.4612160802],
        <dynamic>[0.00000946181, 1.19253165736, 127.4717966068],
        <dynamic>[0.00001150989, 4.17898916639, 33.6796175129],
      ],
      <dynamic>[
        <dynamic>[74.7815986091, 0, 0],
        <dynamic>[0.00154332863, 5.24158770553, 74.7815985673],
        <dynamic>[0.00024456474, 1.71260334156, 1.4844727083],
        <dynamic>[0.00009258442, 0.4282973235, 11.0457002639],
        <dynamic>[0.00008265977, 1.50218091379, 63.7358983034],
        <dynamic>[0.0000915016, 1.41213765216, 149.5631971346],
      ],
    ],
    <dynamic>[
      <dynamic>[
        <dynamic>[0.01346277648, 2.61877810547, 74.7815985673],
        <dynamic>[0.000623414, 5.08111189648, 149.5631971346],
        <dynamic>[0.00061601196, 3.14159265359, 0],
        <dynamic>[0.00009963722, 1.61603805646, 76.2660712756],
        <dynamic>[0.0000992616, 0.57630380333, 73.297125859],
      ],
      <dynamic>[
        <dynamic>[0.00034101978, 0.01321929936, 74.7815985673],
      ],
    ],
    <dynamic>[
      <dynamic>[
        <dynamic>[19.21264847206, 0, 0],
        <dynamic>[0.88784984413, 5.60377527014, 74.7815985673],
        <dynamic>[0.03440836062, 0.32836099706, 73.297125859],
        <dynamic>[0.0205565386, 1.7829515933, 149.5631971346],
        <dynamic>[0.0064932241, 4.52247285911, 76.2660712756],
        <dynamic>[0.00602247865, 3.86003823674, 63.7358983034],
        <dynamic>[0.00496404167, 1.40139935333, 454.9093665273],
        <dynamic>[0.00338525369, 1.58002770318, 138.5174968707],
        <dynamic>[0.00243509114, 1.57086606044, 71.8126531507],
        <dynamic>[0.00190522303, 1.99809394714, 1.4844727083],
        <dynamic>[0.00161858838, 2.79137786799, 148.0787244263],
        <dynamic>[0.00143706183, 1.38368544947, 11.0457002639],
        <dynamic>[0.00093192405, 0.17437220467, 36.6485629295],
        <dynamic>[0.00071424548, 4.24509236074, 224.3447957019],
        <dynamic>[0.00089806014, 3.66105364565, 109.9456887885],
        <dynamic>[0.00039009723, 1.66971401684, 70.8494453042],
        <dynamic>[0.00046677296, 1.39976401694, 35.1640902212],
        <dynamic>[0.00039025624, 3.36234773834, 277.0349937414],
        <dynamic>[0.00036755274, 3.88649278513, 146.594251718],
        <dynamic>[0.00030348723, 0.70100838798, 151.0476698429],
        <dynamic>[0.00029156413, 3.180563367, 77.7505439839],
        <dynamic>[0.00022637073, 0.72518687029, 529.6909650946],
        <dynamic>[0.00011959076, 1.7504339214, 984.6003316219],
        <dynamic>[0.00025620756, 5.25656086672, 380.12776796],
      ],
      <dynamic>[
        <dynamic>[0.01479896629, 3.67205697578, 74.7815985673],
      ],
    ],
  ],
  "Neptune": <dynamic>[
    <dynamic>[
      <dynamic>[
        <dynamic>[5.31188633046, 0, 0],
        <dynamic>[0.0179847553, 2.9010127389, 38.1330356378],
        <dynamic>[0.01019727652, 0.48580922867, 1.4844727083],
        <dynamic>[0.00124531845, 4.83008090676, 36.6485629295],
        <dynamic>[0.00042064466, 5.41054993053, 2.9689454166],
        <dynamic>[0.00037714584, 6.09221808686, 35.1640902212],
        <dynamic>[0.00033784738, 1.24488874087, 76.2660712756],
        <dynamic>[0.00016482741, 0.00007727998, 491.5579294568],
        <dynamic>[0.00009198584, 4.93747051954, 39.6175083461],
        <dynamic>[0.0000899425, 0.27462171806, 175.1660598002],
      ],
      <dynamic>[
        <dynamic>[38.13303563957, 0, 0],
        <dynamic>[0.00016604172, 4.86323329249, 1.4844727083],
        <dynamic>[0.00015744045, 2.27887427527, 38.1330356378],
      ],
    ],
    <dynamic>[
      <dynamic>[
        <dynamic>[0.03088622933, 1.44104372644, 38.1330356378],
        <dynamic>[0.00027780087, 5.91271884599, 76.2660712756],
        <dynamic>[0.00027623609, 0, 0],
        <dynamic>[0.00015355489, 2.52123799551, 36.6485629295],
        <dynamic>[0.00015448133, 3.50877079215, 39.6175083461],
      ],
    ],
    <dynamic>[
      <dynamic>[
        <dynamic>[30.07013205828, 0, 0],
        <dynamic>[0.27062259632, 1.32999459377, 38.1330356378],
        <dynamic>[0.01691764014, 3.25186135653, 36.6485629295],
        <dynamic>[0.00807830553, 5.18592878704, 1.4844727083],
        <dynamic>[0.0053776051, 4.52113935896, 35.1640902212],
        <dynamic>[0.00495725141, 1.5710564165, 491.5579294568],
        <dynamic>[0.00274571975, 1.84552258866, 175.1660598002],
        <dynamic>[0.0001201232, 1.92059384991, 1021.2488945514],
        <dynamic>[0.00121801746, 5.79754470298, 76.2660712756],
        <dynamic>[0.00100896068, 0.3770272493, 73.297125859],
        <dynamic>[0.00135134092, 3.37220609835, 39.6175083461],
        <dynamic>[0.00007571796, 1.07149207335, 388.4651552382],
      ],
    ],
  ],
};
dynamic v3_astronomy_DeltaT_EspenakMeeus(dynamic self, List argv) {
  dynamic $ut = arg(argv, 0);
  dynamic $u = absent;
  dynamic $u2 = absent;
  dynamic $u3 = absent;
  dynamic $u4 = absent;
  dynamic $u5 = absent;
  dynamic $u6 = absent;
  dynamic $u7 = absent;
  dynamic $y = plus(2000, (($ut - 14) / v3_astronomy_DAYS_PER_TROPICAL_YEAR));
  if (truth(relation($y, "<", (-500)))) {
    ($u = (($y - 1820) / 100));
    return plus((-20), ((32 * $u) * $u));
  }
  if (truth(relation($y, "<", 500))) {
    ($u = ($y / 100));
    ($u2 = ($u * $u));
    ($u3 = ($u * $u2));
    ($u4 = ($u2 * $u2));
    ($u5 = ($u2 * $u3));
    ($u6 = ($u3 * $u3));
    return plus(
      plus(
        ((plus((10583.6 - (1014.41 * $u)), (33.78311 * $u2)) - (5.952053 * $u3)) - (0.1798452 * $u4)),
        (0.022174192 * $u5),
      ),
      (0.0090316521 * $u6),
    );
  }
  if (truth(relation($y, "<", 1600))) {
    ($u = (($y - 1000) / 100));
    ($u2 = ($u * $u));
    ($u3 = ($u * $u2));
    ($u4 = ($u2 * $u2));
    ($u5 = ($u2 * $u3));
    ($u6 = ($u3 * $u3));
    return plus(
      ((plus(plus((1574.2 - (556.01 * $u)), (71.23472 * $u2)), (0.319781 * $u3)) - (0.8503463 * $u4)) -
          (0.005050998 * $u5)),
      (0.0083572073 * $u6),
    );
  }
  if (truth(relation($y, "<", 1700))) {
    ($u = ($y - 1600));
    ($u2 = ($u * $u));
    ($u3 = ($u * $u2));
    return plus(((120 - (0.9808 * $u)) - (0.01532 * $u2)), ($u3 / 7129));
  }
  if (truth(relation($y, "<", 1800))) {
    ($u = ($y - 1700));
    ($u2 = ($u * $u));
    ($u3 = ($u * $u2));
    ($u4 = ($u2 * $u2));
    return (plus((plus(8.83, (0.1603 * $u)) - (0.0059285 * $u2)), (0.00013336 * $u3)) - ($u4 / 1174000));
  }
  if (truth(relation($y, "<", 1860))) {
    ($u = ($y - 1800));
    ($u2 = ($u * $u));
    ($u3 = ($u * $u2));
    ($u4 = ($u2 * $u2));
    ($u5 = ($u2 * $u3));
    ($u6 = ($u3 * $u3));
    ($u7 = ($u3 * $u4));
    return plus(
      (plus(
            (plus(plus((13.72 - (0.332447 * $u)), (0.0068612 * $u2)), (0.0041116 * $u3)) - (0.00037436 * $u4)),
            (0.0000121272 * $u5),
          ) -
          (1.699e-7 * $u6)),
      (8.75e-10 * $u7),
    );
  }
  if (truth(relation($y, "<", 1900))) {
    ($u = ($y - 1860));
    ($u2 = ($u * $u));
    ($u3 = ($u * $u2));
    ($u4 = ($u2 * $u2));
    ($u5 = ($u2 * $u3));
    return plus(
      (plus((plus(7.62, (0.5737 * $u)) - (0.251754 * $u2)), (0.01680668 * $u3)) - (0.0004473624 * $u4)),
      ($u5 / 233174),
    );
  }
  if (truth(relation($y, "<", 1920))) {
    ($u = ($y - 1900));
    ($u2 = ($u * $u));
    ($u3 = ($u * $u2));
    ($u4 = ($u2 * $u2));
    return (plus((plus((-2.79), (1.494119 * $u)) - (0.0598939 * $u2)), (0.0061966 * $u3)) - (0.000197 * $u4));
  }
  if (truth(relation($y, "<", 1941))) {
    ($u = ($y - 1920));
    ($u2 = ($u * $u));
    ($u3 = ($u * $u2));
    return plus((plus(21.2, (0.84493 * $u)) - (0.0761 * $u2)), (0.0020936 * $u3));
  }
  if (truth(relation($y, "<", 1961))) {
    ($u = ($y - 1950));
    ($u2 = ($u * $u));
    ($u3 = ($u * $u2));
    return plus((plus(29.07, (0.407 * $u)) - ($u2 / 233)), ($u3 / 2547));
  }
  if (truth(relation($y, "<", 1986))) {
    ($u = ($y - 1975));
    ($u2 = ($u * $u));
    ($u3 = ($u * $u2));
    return ((plus(45.45, (1.067 * $u)) - ($u2 / 260)) - ($u3 / 718));
  }
  if (truth(relation($y, "<", 2005))) {
    ($u = ($y - 2000));
    ($u2 = ($u * $u));
    ($u3 = ($u * $u2));
    ($u4 = ($u2 * $u2));
    ($u5 = ($u2 * $u3));
    return plus(
      plus(plus((plus(63.86, (0.3345 * $u)) - (0.060374 * $u2)), (0.0017275 * $u3)), (0.000651814 * $u4)),
      (0.00002373599 * $u5),
    );
  }
  if (truth(relation($y, "<", 2050))) {
    ($u = ($y - 2000));
    return plus(plus(62.92, (0.32217 * $u)), ((0.005589 * $u) * $u));
  }
  if (truth(relation($y, "<", 2150))) {
    ($u = (($y - 1820) / 100));
    return (plus((-20), ((32 * $u) * $u)) - (0.5628 * (2150 - $y)));
  }
  ($u = (($y - 1820) / 100));
  return plus((-20), ((32 * $u) * $u));
  return absent;
}

dynamic v3_astronomy_DeltaT_JplHorizons(dynamic self, List argv) {
  dynamic $ut = arg(argv, 0);
  return callFn(v3_astronomy_DeltaT_EspenakMeeus, <dynamic>[
    invoke(mathClass, "min", <dynamic>[$ut, (17 * v3_astronomy_DAYS_PER_TROPICAL_YEAR)]),
  ]);
  return absent;
}

dynamic v3_astronomy_DeltaT = v3_astronomy_DeltaT_EspenakMeeus;
dynamic v3_astronomy_SetDeltaTFunction(dynamic self, List argv) {
  dynamic $func = arg(argv, 0);
  (v3_astronomy_DeltaT = $func);
  return absent;
}

dynamic v3_astronomy_TerrestrialTime(dynamic self, List argv) {
  dynamic $ut = arg(argv, 0);
  return plus($ut, (callFn(v3_astronomy_DeltaT, <dynamic>[$ut]) / 86400));
  return absent;
}

dynamic v3_astronomy_AstroTime = DartClass(
  "AstroTime",
  (dynamic self, List argv) {
    dynamic $date = arg(argv, 0);
    if (truth(isKind($date, v3_astronomy_AstroTime))) {
      put(self, "date", get($date, "date"));
      put(self, "ut", get($date, "ut"));
      put(self, "tt", get($date, "tt"));
      return absent;
    }
    dynamic $MillisPerDay = ((1000 * 3600) * 24);
    if ((truth(isKind($date, dateFn)) &&
        truth(invoke(numberFn, "isFinite", <dynamic>[invoke($date, "getTime", <dynamic>[])])))) {
      put(self, "date", $date);
      put(
        self,
        "ut",
        ((invoke($date, "getTime", <dynamic>[]) - invoke(v3_astronomy_J2000, "getTime", <dynamic>[])) / $MillisPerDay),
      );
      put(self, "tt", callFn(v3_astronomy_TerrestrialTime, <dynamic>[get(self, "ut")]));
      return absent;
    }
    if (truth(invoke(numberFn, "isFinite", <dynamic>[$date]))) {
      put(
        self,
        "date",
        construct(dateFn, <dynamic>[plus(invoke(v3_astronomy_J2000, "getTime", <dynamic>[]), ($date * $MillisPerDay))]),
      );
      put(self, "ut", $date);
      put(self, "tt", callFn(v3_astronomy_TerrestrialTime, <dynamic>[get(self, "ut")]));
      return absent;
    }
    throw "Argument must be a Date object, an AstroTime object, or a numeric UTC Julian date.";
    return absent;
  },
  <String, dynamic>{
    "toString": (dynamic self, List argv) {
      return invoke(get(self, "date"), "toISOString", <dynamic>[]);
      return absent;
    },
    "AddDays": (dynamic self, List argv) {
      dynamic $days = arg(argv, 0);
      return construct(v3_astronomy_AstroTime, <dynamic>[plus(get(self, "ut"), $days)]);
      return absent;
    },
  },
  <String, dynamic>{
    "FromTerrestrialTime": (dynamic self, List argv) {
      dynamic $tt = arg(argv, 0);
      dynamic $time = construct(v3_astronomy_AstroTime, <dynamic>[$tt]);
      {
        for (; true;) {
          dynamic $err = ($tt - get($time, "tt"));
          if (truth(relation(invoke(mathClass, "abs", <dynamic>[$err]), "<", 1e-12))) {
            return $time;
          }
          ($time = invoke($time, "AddDays", <dynamic>[$err]));
        }
      }
      return absent;
    },
  },
);
dynamic v3_astronomy_InterpolateTime(dynamic self, List argv) {
  dynamic $time1 = arg(argv, 0);
  dynamic $time2 = arg(argv, 1);
  dynamic $fraction = arg(argv, 2);
  return construct(v3_astronomy_AstroTime, <dynamic>[
    plus(get($time1, "ut"), ($fraction * (get($time2, "ut") - get($time1, "ut")))),
  ]);
  return absent;
}

dynamic v3_astronomy_MakeTime(dynamic self, List argv) {
  dynamic $date = arg(argv, 0);
  if (truth(isKind($date, v3_astronomy_AstroTime))) {
    return $date;
  }
  return construct(v3_astronomy_AstroTime, <dynamic>[$date]);
  return absent;
}

dynamic v3_astronomy_iau2000b(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $mod(dynamic self, List argv) {
    dynamic $x = arg(argv, 0);
    return (remainder($x, v3_astronomy_ASEC360) * v3_astronomy_ASEC2RAD);
    return absent;
  }

  dynamic $t = (get($time, "tt") / 36525);
  dynamic $elp = callFn($mod, <dynamic>[plus(1287104.79305, ($t * 129596581.0481))]);
  dynamic $f = callFn($mod, <dynamic>[plus(335779.526232, ($t * 1739527262.8478))]);
  dynamic $d = callFn($mod, <dynamic>[plus(1072260.70369, ($t * 1602961601.209))]);
  dynamic $om = callFn($mod, <dynamic>[(450160.398036 - ($t * 6962890.5431))]);
  dynamic $sarg = orbitSin($om);
  dynamic $carg = orbitCos($om);
  dynamic $dp = plus((((-172064161) - (174666 * $t)) * $sarg), (33386 * $carg));
  dynamic $de = plus((plus(92052331, (9086 * $t)) * $carg), (15377 * $sarg));
  dynamic $arg = (2 * plus(($f - $d), $om));
  ($sarg = orbitSin($arg));
  ($carg = orbitCos($arg));
  ($dp = plus($dp, ((((-13170906) - (1675 * $t)) * $sarg) - (13696 * $carg))));
  ($de = plus($de, (((5730336 - (3015 * $t)) * $carg) - (4587 * $sarg))));
  ($arg = (2 * plus($f, $om)));
  ($sarg = orbitSin($arg));
  ($carg = orbitCos($arg));
  ($dp = plus($dp, plus((((-2276413) - (234 * $t)) * $sarg), (2796 * $carg))));
  ($de = plus($de, plus(((978459 - (485 * $t)) * $carg), (1374 * $sarg))));
  ($arg = (2 * $om));
  ($sarg = orbitSin($arg));
  ($carg = orbitCos($arg));
  ($dp = plus($dp, ((plus(2074554, (207 * $t)) * $sarg) - (698 * $carg))));
  ($de = plus($de, ((plus((-897492), (470 * $t)) * $carg) - (291 * $sarg))));
  ($sarg = orbitSin($elp));
  ($carg = orbitCos($elp));
  ($dp = plus($dp, plus(((1475877 - (3633 * $t)) * $sarg), (11817 * $carg))));
  ($de = plus($de, (((73871 - (184 * $t)) * $carg) - (1924 * $sarg))));
  return <String, dynamic>{"dpsi": plus((-0.000135), ($dp * 1e-7)), "deps": plus(numberOf(0.000388), ($de * 1e-7))};
  return absent;
}

dynamic v3_astronomy_mean_obliq(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $t = (get($time, "tt") / 36525);
  dynamic $asec = plus(
    (((((plus(((((-4.34e-8) * $t) - 5.76e-7) * $t), 0.0020034) * $t) - 0.0001831) * $t) - 46.836769) * $t),
    84381.406,
  );
  return ($asec / 3600);
  return absent;
}

dynamic v3_astronomy_cache_e_tilt = absent;
dynamic v3_astronomy_e_tilt(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  if ((!truth(v3_astronomy_cache_e_tilt) ||
      truth(
        relation(
          invoke(mathClass, "abs", <dynamic>[(get(v3_astronomy_cache_e_tilt, "tt") - get($time, "tt"))]),
          ">",
          0.000001,
        ),
      ))) {
    dynamic $nut = callFn(v3_astronomy_iau2000b, <dynamic>[$time]);
    dynamic $mean_ob = callFn(v3_astronomy_mean_obliq, <dynamic>[$time]);
    dynamic $true_ob = plus($mean_ob, (get($nut, "deps") / 3600));
    (v3_astronomy_cache_e_tilt = <String, dynamic>{
      "tt": get($time, "tt"),
      "dpsi": get($nut, "dpsi"),
      "deps": get($nut, "deps"),
      "ee": ((get($nut, "dpsi") * orbitCos(($mean_ob * v3_astronomy_DEG2RAD))) / 15),
      "mobl": $mean_ob,
      "tobl": $true_ob,
    });
  }
  return v3_astronomy_cache_e_tilt;
  return absent;
}

dynamic v3_astronomy_obl_ecl2equ_vec(dynamic self, List argv) {
  dynamic $oblDegrees = arg(argv, 0);
  dynamic $pos = arg(argv, 1);
  dynamic $obl = ($oblDegrees * v3_astronomy_DEG2RAD);
  dynamic $cos_obl = orbitCos($obl);
  dynamic $sin_obl = orbitSin($obl);
  return <dynamic>[
    get($pos, keyOf(0)),
    ((get($pos, keyOf(1)) * $cos_obl) - (get($pos, keyOf(2)) * $sin_obl)),
    plus((get($pos, keyOf(1)) * $sin_obl), (get($pos, keyOf(2)) * $cos_obl)),
  ];
  return absent;
}

dynamic v3_astronomy_ecl2equ_vec(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $pos = arg(argv, 1);
  return callFn(v3_astronomy_obl_ecl2equ_vec, <dynamic>[
    callFn(v3_astronomy_mean_obliq, <dynamic>[$time]),
    $pos,
  ]);
  return absent;
}

dynamic v3_astronomy_CalcMoonCount = 0;
dynamic v3_astronomy_CalcMoon(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  (++v3_astronomy_CalcMoonCount);
  dynamic $T = (get($time, "tt") / 36525);
  dynamic $DeclareArray1(dynamic self, List argv) {
    dynamic $xmin = arg(argv, 0);
    dynamic $xmax = arg(argv, 1);
    dynamic $array = <dynamic>[];
    dynamic $i = absent;
    {
      ($i = 0);
      for (; truth(relation($i, "<=", ($xmax - $xmin))); (++$i)) {
        invoke($array, "push", <dynamic>[0]);
      }
    }
    return <String, dynamic>{"min": $xmin, "array": $array};
    return absent;
  }

  dynamic $DeclareArray2(dynamic self, List argv) {
    dynamic $xmin = arg(argv, 0);
    dynamic $xmax = arg(argv, 1);
    dynamic $ymin = arg(argv, 2);
    dynamic $ymax = arg(argv, 3);
    dynamic $array = <dynamic>[];
    {
      dynamic $i = 0;
      for (; truth(relation($i, "<=", ($xmax - $xmin))); (++$i)) {
        invoke($array, "push", <dynamic>[
          callFn($DeclareArray1, <dynamic>[$ymin, $ymax]),
        ]);
      }
    }
    return <String, dynamic>{"min": $xmin, "array": $array};
    return absent;
  }

  dynamic $ArrayGet2(dynamic self, List argv) {
    dynamic $a = arg(argv, 0);
    dynamic $x = arg(argv, 1);
    dynamic $y = arg(argv, 2);
    dynamic $m = get(get($a, "array"), keyOf(($x - get($a, "min"))));
    return get(get($m, "array"), keyOf(($y - get($m, "min"))));
    return absent;
  }

  dynamic $ArraySet2(dynamic self, List argv) {
    dynamic $a = arg(argv, 0);
    dynamic $x = arg(argv, 1);
    dynamic $y = arg(argv, 2);
    dynamic $v = arg(argv, 3);
    dynamic $m = get(get($a, "array"), keyOf(($x - get($a, "min"))));
    put(get($m, "array"), keyOf(($y - get($m, "min"))), $v);
    return absent;
  }

  dynamic $S = absent;
  dynamic $MAX = absent;
  dynamic $ARG = absent;
  dynamic $FAC = absent;
  dynamic $I = absent;
  dynamic $J = absent;
  dynamic $T2 = absent;
  dynamic $DGAM = absent;
  dynamic $DLAM = absent;
  dynamic $N = absent;
  dynamic $GAM1C = absent;
  dynamic $SINPI = absent;
  dynamic $L0 = absent;
  dynamic $L = absent;
  dynamic $LS = absent;
  dynamic $F = absent;
  dynamic $D = absent;
  dynamic $DL0 = absent;
  dynamic $DL = absent;
  dynamic $DLS = absent;
  dynamic $DF = absent;
  dynamic $DD = absent;
  dynamic $DS = absent;
  dynamic $coArray = callFn($DeclareArray2, <dynamic>[(-6), 6, 1, 4]);
  dynamic $siArray = callFn($DeclareArray2, <dynamic>[(-6), 6, 1, 4]);
  dynamic $CO(dynamic self, List argv) {
    dynamic $x = arg(argv, 0);
    dynamic $y = arg(argv, 1);
    return callFn($ArrayGet2, <dynamic>[$coArray, $x, $y]);
    return absent;
  }

  dynamic $SI(dynamic self, List argv) {
    dynamic $x = arg(argv, 0);
    dynamic $y = arg(argv, 1);
    return callFn($ArrayGet2, <dynamic>[$siArray, $x, $y]);
    return absent;
  }

  dynamic $SetCO(dynamic self, List argv) {
    dynamic $x = arg(argv, 0);
    dynamic $y = arg(argv, 1);
    dynamic $v = arg(argv, 2);
    return callFn($ArraySet2, <dynamic>[$coArray, $x, $y, $v]);
    return absent;
  }

  dynamic $SetSI(dynamic self, List argv) {
    dynamic $x = arg(argv, 0);
    dynamic $y = arg(argv, 1);
    dynamic $v = arg(argv, 2);
    return callFn($ArraySet2, <dynamic>[$siArray, $x, $y, $v]);
    return absent;
  }

  dynamic $AddThe(dynamic self, List argv) {
    dynamic $c1 = arg(argv, 0);
    dynamic $s1 = arg(argv, 1);
    dynamic $c2 = arg(argv, 2);
    dynamic $s2 = arg(argv, 3);
    dynamic $func = arg(argv, 4);
    callFn($func, <dynamic>[(($c1 * $c2) - ($s1 * $s2)), plus(($s1 * $c2), ($c1 * $s2))]);
    return absent;
  }

  dynamic $Sine(dynamic self, List argv) {
    dynamic $phi = arg(argv, 0);
    return orbitSin((v3_astronomy_PI2 * $phi));
    return absent;
  }

  ($T2 = ($T * $T));
  ($DLAM = 0);
  ($DS = 0);
  ($GAM1C = 0);
  ($SINPI = 3422.7);
  dynamic $S1 = callFn($Sine, <dynamic>[plus(0.19833, (0.05611 * $T))]);
  dynamic $S2 = callFn($Sine, <dynamic>[plus(0.27869, (0.04508 * $T))]);
  dynamic $S3 = callFn($Sine, <dynamic>[(0.16827 - (0.36903 * $T))]);
  dynamic $S4 = callFn($Sine, <dynamic>[(0.34734 - (5.37261 * $T))]);
  dynamic $S5 = callFn($Sine, <dynamic>[(0.10498 - (5.37899 * $T))]);
  dynamic $S6 = callFn($Sine, <dynamic>[(0.42681 - (0.41855 * $T))]);
  dynamic $S7 = callFn($Sine, <dynamic>[(0.14943 - (5.37511 * $T))]);
  ($DL0 = plus(
    plus(plus(plus(plus((0.84 * $S1), (0.31 * $S2)), (14.27 * $S3)), (7.26 * $S4)), (0.28 * $S5)),
    (0.24 * $S6),
  ));
  ($DL = plus(
    plus(plus(plus(plus((2.94 * $S1), (0.31 * $S2)), (14.27 * $S3)), (9.34 * $S4)), (1.12 * $S5)),
    (0.83 * $S6),
  ));
  ($DLS = (((-6.4) * $S1) - (1.89 * $S6)));
  ($DF =
      (plus(((plus(plus((0.21 * $S1), (0.31 * $S2)), (14.27 * $S3)) - (88.7 * $S4)) - (15.3 * $S5)), (0.24 * $S6)) -
      (1.86 * $S7)));
  ($DD = ($DL0 - $DLS));
  ($DGAM =
      ((((-0.000003332) * callFn($Sine, <dynamic>[(0.59734 - (5.37261 * $T))])) -
          (5.39e-7 * callFn($Sine, <dynamic>[(0.35498 - (5.37899 * $T))]))) -
      (6.4e-8 * callFn($Sine, <dynamic>[(0.39943 - (5.37511 * $T))]))));
  ($L0 = plus(
    (v3_astronomy_PI2 *
        callFn(v3_astronomy_Frac, <dynamic>[(plus(0.60643382, (1336.85522467 * $T)) - (0.00000313 * $T2))])),
    ($DL0 / v3_astronomy_ARC),
  ));
  ($L = plus(
    (v3_astronomy_PI2 *
        callFn(v3_astronomy_Frac, <dynamic>[plus(plus(0.37489701, (1325.55240982 * $T)), (0.00002565 * $T2))])),
    ($DL / v3_astronomy_ARC),
  ));
  ($LS = plus(
    (v3_astronomy_PI2 * callFn(v3_astronomy_Frac, <dynamic>[(plus(0.99312619, (99.99735956 * $T)) - (4.4e-7 * $T2))])),
    ($DLS / v3_astronomy_ARC),
  ));
  ($F = plus(
    (v3_astronomy_PI2 *
        callFn(v3_astronomy_Frac, <dynamic>[(plus(0.25909118, (1342.2278298 * $T)) - (0.00000892 * $T2))])),
    ($DF / v3_astronomy_ARC),
  ));
  ($D = plus(
    (v3_astronomy_PI2 *
        callFn(v3_astronomy_Frac, <dynamic>[(plus(0.82736186, (1236.85308708 * $T)) - (0.00000397 * $T2))])),
    ($DD / v3_astronomy_ARC),
  ));
  {
    ($I = 1);
    for (; truth(relation($I, "<=", 4)); (++$I)) {
      switch ($I) {
        case 1:
          {
            ($ARG = $L);
            ($MAX = 4);
            ($FAC = 1.000002208);
            break;
          }
        case 2:
          {
            ($ARG = $LS);
            ($MAX = 3);
            ($FAC = (0.997504612 - (0.002495388 * $T)));
            break;
          }
        case 3:
          {
            ($ARG = $F);
            ($MAX = 4);
            ($FAC = plus(1.000002708, (139.978 * $DGAM)));
            break;
          }
        case 4:
          {
            ($ARG = $D);
            ($MAX = 6);
            ($FAC = 1);
            break;
          }
        default:
          {
            throw ["Internal error: I = ", textOf($I), ""].join();
          }
      }
      callFn($SetCO, <dynamic>[0, $I, 1]);
      callFn($SetCO, <dynamic>[1, $I, (orbitCos($ARG) * $FAC)]);
      callFn($SetSI, <dynamic>[0, $I, 0]);
      callFn($SetSI, <dynamic>[1, $I, (orbitSin($ARG) * $FAC)]);
      {
        ($J = 2);
        for (; truth(relation($J, "<=", $MAX)); (++$J)) {
          callFn($AddThe, <dynamic>[
            callFn($CO, <dynamic>[($J - 1), $I]),
            callFn($SI, <dynamic>[($J - 1), $I]),
            callFn($CO, <dynamic>[1, $I]),
            callFn($SI, <dynamic>[1, $I]),
            (dynamic self, List argv) {
              dynamic $c = arg(argv, 0);
              dynamic $s = arg(argv, 1);
              return [
                callFn($SetCO, <dynamic>[$J, $I, $c]),
                callFn($SetSI, <dynamic>[$J, $I, $s]),
              ].last;
            },
          ]);
        }
      }
      {
        ($J = 1);
        for (; truth(relation($J, "<=", $MAX)); (++$J)) {
          callFn($SetCO, <dynamic>[
            (-$J),
            $I,
            callFn($CO, <dynamic>[$J, $I]),
          ]);
          callFn($SetSI, <dynamic>[
            (-$J),
            $I,
            (-callFn($SI, <dynamic>[$J, $I])),
          ]);
        }
      }
    }
  }
  dynamic $Term(dynamic self, List argv) => lunarTerm($coArray, $siArray, argv);
  dynamic $AddSol(dynamic self, List argv) {
    dynamic $coeffl = arg(argv, 0);
    dynamic $coeffs = arg(argv, 1);
    dynamic $coeffg = arg(argv, 2);
    dynamic $coeffp = arg(argv, 3);
    dynamic $p = arg(argv, 4);
    dynamic $q = arg(argv, 5);
    dynamic $r = arg(argv, 6);
    dynamic $s = arg(argv, 7);
    dynamic $result = callFn($Term, <dynamic>[$p, $q, $r, $s]);
    ($DLAM = plus($DLAM, ($coeffl * get($result, "y"))));
    ($DS = plus($DS, ($coeffs * get($result, "y"))));
    ($GAM1C = plus($GAM1C, ($coeffg * get($result, "x"))));
    ($SINPI = plus($SINPI, ($coeffp * get($result, "x"))));
    return absent;
  }

  callFn($AddSol, <dynamic>[13.902, 14.06, (-0.001), 0.2607, 0, 0, 0, 4]);
  callFn($AddSol, <dynamic>[0.403, (-4.01), 0.394, 0.0023, 0, 0, 0, 3]);
  callFn($AddSol, <dynamic>[2369.912, 2373.36, 0.601, 28.2333, 0, 0, 0, 2]);
  callFn($AddSol, <dynamic>[(-125.154), (-112.79), (-0.725), (-0.9781), 0, 0, 0, 1]);
  callFn($AddSol, <dynamic>[1.979, 6.98, (-0.445), 0.0433, 1, 0, 0, 4]);
  callFn($AddSol, <dynamic>[191.953, 192.72, 0.029, 3.0861, 1, 0, 0, 2]);
  callFn($AddSol, <dynamic>[(-8.466), (-13.51), 0.455, (-0.1093), 1, 0, 0, 1]);
  callFn($AddSol, <dynamic>[22639.5, 22609.07, 0.079, 186.5398, 1, 0, 0, 0]);
  callFn($AddSol, <dynamic>[18.609, 3.59, (-0.094), 0.0118, 1, 0, 0, (-1)]);
  callFn($AddSol, <dynamic>[(-4586.465), (-4578.13), (-0.077), 34.3117, 1, 0, 0, (-2)]);
  callFn($AddSol, <dynamic>[3.215, 5.44, 0.192, (-0.0386), 1, 0, 0, (-3)]);
  callFn($AddSol, <dynamic>[(-38.428), (-38.64), 0.001, 0.6008, 1, 0, 0, (-4)]);
  callFn($AddSol, <dynamic>[(-0.393), (-1.43), (-0.092), 0.0086, 1, 0, 0, (-6)]);
  callFn($AddSol, <dynamic>[(-0.289), (-1.59), 0.123, (-0.0053), 0, 1, 0, 4]);
  callFn($AddSol, <dynamic>[(-24.42), (-25.1), 0.04, (-0.3), 0, 1, 0, 2]);
  callFn($AddSol, <dynamic>[18.023, 17.93, 0.007, 0.1494, 0, 1, 0, 1]);
  callFn($AddSol, <dynamic>[(-668.146), (-126.98), (-1.302), (-0.3997), 0, 1, 0, 0]);
  callFn($AddSol, <dynamic>[0.56, 0.32, (-0.001), (-0.0037), 0, 1, 0, (-1)]);
  callFn($AddSol, <dynamic>[(-165.145), (-165.06), 0.054, 1.9178, 0, 1, 0, (-2)]);
  callFn($AddSol, <dynamic>[(-1.877), (-6.46), (-0.416), 0.0339, 0, 1, 0, (-4)]);
  callFn($AddSol, <dynamic>[0.213, 1.02, (-0.074), 0.0054, 2, 0, 0, 4]);
  callFn($AddSol, <dynamic>[14.387, 14.78, (-0.017), 0.2833, 2, 0, 0, 2]);
  callFn($AddSol, <dynamic>[(-0.586), (-1.2), 0.054, (-0.01), 2, 0, 0, 1]);
  callFn($AddSol, <dynamic>[769.016, 767.96, 0.107, 10.1657, 2, 0, 0, 0]);
  callFn($AddSol, <dynamic>[1.75, 2.01, (-0.018), 0.0155, 2, 0, 0, (-1)]);
  callFn($AddSol, <dynamic>[(-211.656), (-152.53), 5.679, (-0.3039), 2, 0, 0, (-2)]);
  callFn($AddSol, <dynamic>[1.225, 0.91, (-0.03), (-0.0088), 2, 0, 0, (-3)]);
  callFn($AddSol, <dynamic>[(-30.773), (-34.07), (-0.308), 0.3722, 2, 0, 0, (-4)]);
  callFn($AddSol, <dynamic>[(-0.57), (-1.4), (-0.074), 0.0109, 2, 0, 0, (-6)]);
  callFn($AddSol, <dynamic>[(-2.921), (-11.75), 0.787, (-0.0484), 1, 1, 0, 2]);
  callFn($AddSol, <dynamic>[1.267, 1.52, (-0.022), 0.0164, 1, 1, 0, 1]);
  callFn($AddSol, <dynamic>[(-109.673), (-115.18), 0.461, (-0.949), 1, 1, 0, 0]);
  callFn($AddSol, <dynamic>[(-205.962), (-182.36), 2.056, 1.4437, 1, 1, 0, (-2)]);
  callFn($AddSol, <dynamic>[0.233, 0.36, 0.012, (-0.0025), 1, 1, 0, (-3)]);
  callFn($AddSol, <dynamic>[(-4.391), (-9.66), (-0.471), 0.0673, 1, 1, 0, (-4)]);
  callFn($AddSol, <dynamic>[0.283, 1.53, (-0.111), 0.006, 1, (-1), 0, 4]);
  callFn($AddSol, <dynamic>[14.577, 31.7, (-1.54), 0.2302, 1, (-1), 0, 2]);
  callFn($AddSol, <dynamic>[147.687, 138.76, 0.679, 1.1528, 1, (-1), 0, 0]);
  callFn($AddSol, <dynamic>[(-1.089), 0.55, 0.021, 0, 1, (-1), 0, (-1)]);
  callFn($AddSol, <dynamic>[28.475, 23.59, (-0.443), (-0.2257), 1, (-1), 0, (-2)]);
  callFn($AddSol, <dynamic>[(-0.276), (-0.38), (-0.006), (-0.0036), 1, (-1), 0, (-3)]);
  callFn($AddSol, <dynamic>[0.636, 2.27, 0.146, (-0.0102), 1, (-1), 0, (-4)]);
  callFn($AddSol, <dynamic>[(-0.189), (-1.68), 0.131, (-0.0028), 0, 2, 0, 2]);
  callFn($AddSol, <dynamic>[(-7.486), (-0.66), (-0.037), (-0.0086), 0, 2, 0, 0]);
  callFn($AddSol, <dynamic>[(-8.096), (-16.35), (-0.74), 0.0918, 0, 2, 0, (-2)]);
  callFn($AddSol, <dynamic>[(-5.741), (-0.04), 0, (-0.0009), 0, 0, 2, 2]);
  callFn($AddSol, <dynamic>[0.255, 0, 0, 0, 0, 0, 2, 1]);
  callFn($AddSol, <dynamic>[(-411.608), (-0.2), 0, (-0.0124), 0, 0, 2, 0]);
  callFn($AddSol, <dynamic>[0.584, 0.84, 0, 0.0071, 0, 0, 2, (-1)]);
  callFn($AddSol, <dynamic>[(-55.173), (-52.14), 0, (-0.1052), 0, 0, 2, (-2)]);
  callFn($AddSol, <dynamic>[0.254, 0.25, 0, (-0.0017), 0, 0, 2, (-3)]);
  callFn($AddSol, <dynamic>[0.025, (-1.67), 0, 0.0031, 0, 0, 2, (-4)]);
  callFn($AddSol, <dynamic>[1.06, 2.96, (-0.166), 0.0243, 3, 0, 0, 2]);
  callFn($AddSol, <dynamic>[36.124, 50.64, (-1.3), 0.6215, 3, 0, 0, 0]);
  callFn($AddSol, <dynamic>[(-13.193), (-16.4), 0.258, (-0.1187), 3, 0, 0, (-2)]);
  callFn($AddSol, <dynamic>[(-1.187), (-0.74), 0.042, 0.0074, 3, 0, 0, (-4)]);
  callFn($AddSol, <dynamic>[(-0.293), (-0.31), (-0.002), 0.0046, 3, 0, 0, (-6)]);
  callFn($AddSol, <dynamic>[(-0.29), (-1.45), 0.116, (-0.0051), 2, 1, 0, 2]);
  callFn($AddSol, <dynamic>[(-7.649), (-10.56), 0.259, (-0.1038), 2, 1, 0, 0]);
  callFn($AddSol, <dynamic>[(-8.627), (-7.59), 0.078, (-0.0192), 2, 1, 0, (-2)]);
  callFn($AddSol, <dynamic>[(-2.74), (-2.54), 0.022, 0.0324, 2, 1, 0, (-4)]);
  callFn($AddSol, <dynamic>[1.181, 3.32, (-0.212), 0.0213, 2, (-1), 0, 2]);
  callFn($AddSol, <dynamic>[9.703, 11.67, (-0.151), 0.1268, 2, (-1), 0, 0]);
  callFn($AddSol, <dynamic>[(-0.352), (-0.37), 0.001, (-0.0028), 2, (-1), 0, (-1)]);
  callFn($AddSol, <dynamic>[(-2.494), (-1.17), (-0.003), (-0.0017), 2, (-1), 0, (-2)]);
  callFn($AddSol, <dynamic>[0.36, 0.2, (-0.012), (-0.0043), 2, (-1), 0, (-4)]);
  callFn($AddSol, <dynamic>[(-1.167), (-1.25), 0.008, (-0.0106), 1, 2, 0, 0]);
  callFn($AddSol, <dynamic>[(-7.412), (-6.12), 0.117, 0.0484, 1, 2, 0, (-2)]);
  callFn($AddSol, <dynamic>[(-0.311), (-0.65), (-0.032), 0.0044, 1, 2, 0, (-4)]);
  callFn($AddSol, <dynamic>[0.757, 1.82, (-0.105), 0.0112, 1, (-2), 0, 2]);
  callFn($AddSol, <dynamic>[2.58, 2.32, 0.027, 0.0196, 1, (-2), 0, 0]);
  callFn($AddSol, <dynamic>[2.533, 2.4, (-0.014), (-0.0212), 1, (-2), 0, (-2)]);
  callFn($AddSol, <dynamic>[(-0.344), (-0.57), (-0.025), 0.0036, 0, 3, 0, (-2)]);
  callFn($AddSol, <dynamic>[(-0.992), (-0.02), 0, 0, 1, 0, 2, 2]);
  callFn($AddSol, <dynamic>[(-45.099), (-0.02), 0, (-0.001), 1, 0, 2, 0]);
  callFn($AddSol, <dynamic>[(-0.179), (-9.52), 0, (-0.0833), 1, 0, 2, (-2)]);
  callFn($AddSol, <dynamic>[(-0.301), (-0.33), 0, 0.0014, 1, 0, 2, (-4)]);
  callFn($AddSol, <dynamic>[(-6.382), (-3.37), 0, (-0.0481), 1, 0, (-2), 2]);
  callFn($AddSol, <dynamic>[39.528, 85.13, 0, (-0.7136), 1, 0, (-2), 0]);
  callFn($AddSol, <dynamic>[9.366, 0.71, 0, (-0.0112), 1, 0, (-2), (-2)]);
  callFn($AddSol, <dynamic>[0.202, 0.02, 0, 0, 1, 0, (-2), (-4)]);
  callFn($AddSol, <dynamic>[0.415, 0.1, 0, 0.0013, 0, 1, 2, 0]);
  callFn($AddSol, <dynamic>[(-2.152), (-2.26), 0, (-0.0066), 0, 1, 2, (-2)]);
  callFn($AddSol, <dynamic>[(-1.44), (-1.3), 0, 0.0014, 0, 1, (-2), 2]);
  callFn($AddSol, <dynamic>[0.384, (-0.04), 0, 0, 0, 1, (-2), (-2)]);
  callFn($AddSol, <dynamic>[1.938, 3.6, (-0.145), 0.0401, 4, 0, 0, 0]);
  callFn($AddSol, <dynamic>[(-0.952), (-1.58), 0.052, (-0.013), 4, 0, 0, (-2)]);
  callFn($AddSol, <dynamic>[(-0.551), (-0.94), 0.032, (-0.0097), 3, 1, 0, 0]);
  callFn($AddSol, <dynamic>[(-0.482), (-0.57), 0.005, (-0.0045), 3, 1, 0, (-2)]);
  callFn($AddSol, <dynamic>[0.681, 0.96, (-0.026), 0.0115, 3, (-1), 0, 0]);
  callFn($AddSol, <dynamic>[(-0.297), (-0.27), 0.002, (-0.0009), 2, 2, 0, (-2)]);
  callFn($AddSol, <dynamic>[0.254, 0.21, (-0.003), 0, 2, (-2), 0, (-2)]);
  callFn($AddSol, <dynamic>[(-0.25), (-0.22), 0.004, 0.0014, 1, 3, 0, (-2)]);
  callFn($AddSol, <dynamic>[(-3.996), 0, 0, 0.0004, 2, 0, 2, 0]);
  callFn($AddSol, <dynamic>[0.557, (-0.75), 0, (-0.009), 2, 0, 2, (-2)]);
  callFn($AddSol, <dynamic>[(-0.459), (-0.38), 0, (-0.0053), 2, 0, (-2), 2]);
  callFn($AddSol, <dynamic>[(-1.298), 0.74, 0, 0.0004, 2, 0, (-2), 0]);
  callFn($AddSol, <dynamic>[0.538, 1.14, 0, (-0.0141), 2, 0, (-2), (-2)]);
  callFn($AddSol, <dynamic>[0.263, 0.02, 0, 0, 1, 1, 2, 0]);
  callFn($AddSol, <dynamic>[0.426, 0.07, 0, (-0.0006), 1, 1, (-2), (-2)]);
  callFn($AddSol, <dynamic>[(-0.304), 0.03, 0, 0.0003, 1, (-1), 2, 0]);
  callFn($AddSol, <dynamic>[(-0.372), (-0.19), 0, (-0.0027), 1, (-1), (-2), 2]);
  callFn($AddSol, <dynamic>[0.418, 0, 0, 0, 0, 0, 4, 0]);
  callFn($AddSol, <dynamic>[(-0.33), (-0.04), 0, 0, 3, 0, 2, 0]);
  dynamic $ADDN(dynamic self, List argv) {
    dynamic $coeffn = arg(argv, 0);
    dynamic $p = arg(argv, 1);
    dynamic $q = arg(argv, 2);
    dynamic $r = arg(argv, 3);
    dynamic $s = arg(argv, 4);
    return ($coeffn * get(callFn($Term, <dynamic>[$p, $q, $r, $s]), "y"));
    return absent;
  }

  ($N = 0);
  ($N = plus($N, callFn($ADDN, <dynamic>[(-526.069), 0, 0, 1, (-2)])));
  ($N = plus($N, callFn($ADDN, <dynamic>[(-3.352), 0, 0, 1, (-4)])));
  ($N = plus($N, callFn($ADDN, <dynamic>[numberOf(44.297), numberOf(1), 0, 1, (-2)])));
  ($N = plus($N, callFn($ADDN, <dynamic>[(-6), numberOf(1), 0, 1, (-4)])));
  ($N = plus($N, callFn($ADDN, <dynamic>[numberOf(20.599), (-1), 0, 1, 0])));
  ($N = plus($N, callFn($ADDN, <dynamic>[(-30.598), (-1), 0, 1, (-2)])));
  ($N = plus($N, callFn($ADDN, <dynamic>[(-24.649), (-2), 0, 1, 0])));
  ($N = plus($N, callFn($ADDN, <dynamic>[(-2), (-2), 0, 1, (-2)])));
  ($N = plus($N, callFn($ADDN, <dynamic>[(-22.571), 0, numberOf(1), 1, (-2)])));
  ($N = plus($N, callFn($ADDN, <dynamic>[numberOf(10.985), 0, (-1), 1, (-2)])));
  ($DLAM = plus(
    $DLAM,
    plus(
      plus(
        plus(
          plus(
            plus(
              plus(
                plus(
                  plus(
                    plus(
                      plus(
                        (numberOf(0.82) * callFn($Sine, <dynamic>[(0.7736 - (62.5512 * $T))])),
                        (0.31 * callFn($Sine, <dynamic>[(0.0466 - (125.1025 * $T))])),
                      ),
                      (0.35 * callFn($Sine, <dynamic>[(0.5785 - (25.1042 * $T))])),
                    ),
                    (0.66 * callFn($Sine, <dynamic>[plus(0.4591, (1335.8075 * $T))])),
                  ),
                  (0.64 * callFn($Sine, <dynamic>[(0.313 - (91.568 * $T))])),
                ),
                (1.14 * callFn($Sine, <dynamic>[plus(0.148, (1331.2898 * $T))])),
              ),
              (0.21 * callFn($Sine, <dynamic>[plus(0.5918, (1056.5859 * $T))])),
            ),
            (0.44 * callFn($Sine, <dynamic>[plus(0.5784, (1322.8595 * $T))])),
          ),
          (0.24 * callFn($Sine, <dynamic>[(0.2275 - (5.7374 * $T))])),
        ),
        (0.28 * callFn($Sine, <dynamic>[plus(0.2965, (2.6929 * $T))])),
      ),
      (0.33 * callFn($Sine, <dynamic>[plus(0.3132, (6.3368 * $T))])),
    ),
  ));
  ($S = plus($F, ($DS / v3_astronomy_ARC)));
  dynamic $lat_seconds = plus(
    (((plus(1.000002708, (139.978 * $DGAM)) * plus(plus(18518.511, 1.189), $GAM1C)) * orbitSin($S)) -
        (6.24 * orbitSin((3 * $S)))),
    $N,
  );
  return <String, dynamic>{
    "geo_eclip_lon":
        (v3_astronomy_PI2 *
        callFn(v3_astronomy_Frac, <dynamic>[(plus($L0, ($DLAM / v3_astronomy_ARC)) / v3_astronomy_PI2)])),
    "geo_eclip_lat": ((get(mathClass, "PI") / (180 * 3600)) * $lat_seconds),
    "distance_au": ((v3_astronomy_ARC * v3_astronomy_EARTH_EQUATORIAL_RADIUS_AU) / (0.999953253 * $SINPI)),
  };
  return absent;
}

dynamic v3_astronomy_LibrationInfo = DartClass(
  "LibrationInfo",
  (dynamic self, List argv) {
    dynamic $elat = arg(argv, 0);
    dynamic $elon = arg(argv, 1);
    dynamic $mlat = arg(argv, 2);
    dynamic $mlon = arg(argv, 3);
    dynamic $dist_km = arg(argv, 4);
    dynamic $diam_deg = arg(argv, 5);
    put(self, "elat", $elat);
    put(self, "elon", $elon);
    put(self, "mlat", $mlat);
    put(self, "mlon", $mlon);
    put(self, "dist_km", $dist_km);
    put(self, "diam_deg", $diam_deg);
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_Libration(dynamic self, List argv) {
  dynamic $date = arg(argv, 0);
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
  dynamic $t = (get($time, "tt") / 36525);
  dynamic $t2 = ($t * $t);
  dynamic $t3 = ($t2 * $t);
  dynamic $t4 = ($t2 * $t2);
  dynamic $moon = callFn(v3_astronomy_CalcMoon, <dynamic>[$time]);
  dynamic $mlon = get($moon, "geo_eclip_lon");
  dynamic $mlat = get($moon, "geo_eclip_lat");
  dynamic $dist_km = (get($moon, "distance_au") * v3_astronomy_KM_PER_AU);
  dynamic $I = (v3_astronomy_DEG2RAD * 1.543);
  dynamic $f =
      (v3_astronomy_DEG2RAD *
      callFn(v3_astronomy_NormalizeLongitude, <dynamic>[
        plus(((plus(93.272095, (483202.0175233 * $t)) - (0.0036539 * $t2)) - ($t3 / 3526000)), ($t4 / 863310000)),
      ]));
  dynamic $omega =
      (v3_astronomy_DEG2RAD *
      callFn(v3_astronomy_NormalizeLongitude, <dynamic>[
        (plus(plus((125.0445479 - (1934.1362891 * $t)), (0.0020754 * $t2)), ($t3 / 467441)) - ($t4 / 60616000)),
      ]));
  dynamic $m =
      (v3_astronomy_DEG2RAD *
      callFn(v3_astronomy_NormalizeLongitude, <dynamic>[
        plus((plus(357.5291092, (35999.0502909 * $t)) - (0.0001536 * $t2)), ($t3 / 24490000)),
      ]));
  dynamic $mdash =
      (v3_astronomy_DEG2RAD *
      callFn(v3_astronomy_NormalizeLongitude, <dynamic>[
        (plus(plus(plus(134.9633964, (477198.8675055 * $t)), (0.0087414 * $t2)), ($t3 / 69699)) - ($t4 / 14712000)),
      ]));
  dynamic $d =
      (v3_astronomy_DEG2RAD *
      callFn(v3_astronomy_NormalizeLongitude, <dynamic>[
        (plus((plus(297.8501921, (445267.1114034 * $t)) - (0.0018819 * $t2)), ($t3 / 545868)) - ($t4 / 113065000)),
      ]));
  dynamic $e = ((1 - (0.002516 * $t)) - (0.0000074 * $t2));
  dynamic $w = ($mlon - $omega);
  dynamic $a = orbitAtan2(
    (((orbitSin($w) * orbitCos($mlat)) * orbitCos($I)) - (orbitSin($mlat) * orbitSin($I))),
    (orbitCos($w) * orbitCos($mlat)),
  );
  dynamic $ldash = callFn(v3_astronomy_LongitudeOffset, <dynamic>[(v3_astronomy_RAD2DEG * ($a - $f))]);
  dynamic $bdash = math.asin(((((-orbitSin($w)) * orbitCos($mlat)) * orbitSin($I)) - (orbitSin($mlat) * orbitCos($I))));
  dynamic $k1 = (v3_astronomy_DEG2RAD * plus(119.75, (131.849 * $t)));
  dynamic $k2 = (v3_astronomy_DEG2RAD * plus(72.56, (20.186 * $t)));
  dynamic $rho = plus(
    plus(
      plus(
        plus(
          plus(
            plus(
              plus(
                plus(
                  plus(((-0.02752) * orbitCos($mdash)), ((-0.02245) * orbitSin($f))),
                  (numberOf(0.00684) * orbitCos(($mdash - (2 * $f)))),
                ),
                ((-0.00293) * orbitCos((2 * $f))),
              ),
              ((-0.00085) * orbitCos(((2 * $f) - (2 * $d)))),
            ),
            ((-0.00054) * orbitCos(($mdash - (2 * $d)))),
          ),
          ((-0.0002) * orbitSin(plus($mdash, $f))),
        ),
        ((-0.0002) * orbitCos(plus($mdash, (2 * $f)))),
      ),
      ((-0.0002) * orbitCos(($mdash - $f))),
    ),
    (numberOf(0.00014) * orbitCos((plus($mdash, (2 * $f)) - (2 * $d)))),
  );
  dynamic $sigma = plus(
    plus(
      plus(
        plus(
          plus(
            plus(
              plus(
                plus(
                  plus(
                    plus(
                      plus(
                        plus(((-0.02816) * orbitSin($mdash)), (numberOf(0.02244) * orbitCos($f))),
                        ((-0.00682) * orbitSin(($mdash - (2 * $f)))),
                      ),
                      ((-0.00279) * orbitSin((2 * $f))),
                    ),
                    ((-0.00083) * orbitSin(((2 * $f) - (2 * $d)))),
                  ),
                  (numberOf(0.00069) * orbitSin(($mdash - (2 * $d)))),
                ),
                (numberOf(0.0004) * orbitCos(plus($mdash, $f))),
              ),
              ((-0.00025) * orbitSin((2 * $mdash))),
            ),
            ((-0.00023) * orbitSin(plus($mdash, (2 * $f)))),
          ),
          (numberOf(0.0002) * orbitCos(($mdash - $f))),
        ),
        (numberOf(0.00019) * orbitSin(($mdash - $f))),
      ),
      (numberOf(0.00013) * orbitSin((plus($mdash, (2 * $f)) - (2 * $d)))),
    ),
    ((-0.0001) * orbitCos(($mdash - (3 * $f)))),
  );
  dynamic $tau = plus(
    plus(
      plus(
        plus(
          plus(
            plus(
              plus(
                plus(
                  plus(
                    plus(
                      plus(
                        plus(
                          plus(
                            plus(
                              plus(
                                plus(
                                  plus(
                                    plus(
                                      ((numberOf(0.0252) * $e) * orbitSin($m)),
                                      (numberOf(0.00473) * orbitSin(((2 * $mdash) - (2 * $f)))),
                                    ),
                                    ((-0.00467) * orbitSin($mdash)),
                                  ),
                                  (numberOf(0.00396) * orbitSin($k1)),
                                ),
                                (numberOf(0.00276) * orbitSin(((2 * $mdash) - (2 * $d)))),
                              ),
                              (numberOf(0.00196) * orbitSin($omega)),
                            ),
                            ((-0.00183) * orbitCos(($mdash - $f))),
                          ),
                          (numberOf(0.00115) * orbitSin(($mdash - (2 * $d)))),
                        ),
                        ((-0.00096) * orbitSin(($mdash - $d))),
                      ),
                      (numberOf(0.00046) * orbitSin(((2 * $f) - (2 * $d)))),
                    ),
                    ((-0.00039) * orbitSin(($mdash - $f))),
                  ),
                  ((-0.00032) * orbitSin((($mdash - $m) - $d))),
                ),
                (numberOf(0.00027) * orbitSin((((2 * $mdash) - $m) - (2 * $d)))),
              ),
              (numberOf(0.00023) * orbitSin($k2)),
            ),
            ((-0.00014) * orbitSin((2 * $d))),
          ),
          (numberOf(0.00014) * orbitCos(((2 * $mdash) - (2 * $f)))),
        ),
        ((-0.00012) * orbitSin(($mdash - (2 * $f)))),
      ),
      ((-0.00012) * orbitSin((2 * $mdash))),
    ),
    (numberOf(0.00011) * orbitSin((((2 * $mdash) - (2 * $m)) - (2 * $d)))),
  );
  dynamic $ldash2 = plus((-$tau), (plus(($rho * orbitCos($a)), ($sigma * orbitSin($a))) * math.tan($bdash)));
  dynamic $bdash2 = (($sigma * orbitCos($a)) - ($rho * orbitSin($a)));
  dynamic $diam_deg =
      ((2 * v3_astronomy_RAD2DEG) *
      orbitAtan(
        (v3_astronomy_MOON_MEAN_RADIUS_KM /
            math.sqrt((($dist_km * $dist_km) - (v3_astronomy_MOON_MEAN_RADIUS_KM * v3_astronomy_MOON_MEAN_RADIUS_KM)))),
      ));
  return construct(v3_astronomy_LibrationInfo, <dynamic>[
    plus((v3_astronomy_RAD2DEG * $bdash), $bdash2),
    plus($ldash, $ldash2),
    (v3_astronomy_RAD2DEG * $mlat),
    (v3_astronomy_RAD2DEG * $mlon),
    $dist_km,
    $diam_deg,
  ]);
  return absent;
}

dynamic v3_astronomy_rotate(dynamic self, List argv) {
  dynamic $rot = arg(argv, 0);
  dynamic $vec = arg(argv, 1);
  return <dynamic>[
    plus(
      plus(
        (get(get(get($rot, "rot"), keyOf(0)), keyOf(0)) * get($vec, keyOf(0))),
        (get(get(get($rot, "rot"), keyOf(1)), keyOf(0)) * get($vec, keyOf(1))),
      ),
      (get(get(get($rot, "rot"), keyOf(2)), keyOf(0)) * get($vec, keyOf(2))),
    ),
    plus(
      plus(
        (get(get(get($rot, "rot"), keyOf(0)), keyOf(1)) * get($vec, keyOf(0))),
        (get(get(get($rot, "rot"), keyOf(1)), keyOf(1)) * get($vec, keyOf(1))),
      ),
      (get(get(get($rot, "rot"), keyOf(2)), keyOf(1)) * get($vec, keyOf(2))),
    ),
    plus(
      plus(
        (get(get(get($rot, "rot"), keyOf(0)), keyOf(2)) * get($vec, keyOf(0))),
        (get(get(get($rot, "rot"), keyOf(1)), keyOf(2)) * get($vec, keyOf(1))),
      ),
      (get(get(get($rot, "rot"), keyOf(2)), keyOf(2)) * get($vec, keyOf(2))),
    ),
  ];
  return absent;
}

dynamic v3_astronomy_precession(dynamic self, List argv) {
  dynamic $pos = arg(argv, 0);
  dynamic $time = arg(argv, 1);
  dynamic $dir = arg(argv, 2);
  dynamic $r = callFn(v3_astronomy_precession_rot, <dynamic>[$time, $dir]);
  return callFn(v3_astronomy_rotate, <dynamic>[$r, $pos]);
  return absent;
}

dynamic v3_astronomy_precession_posvel(dynamic self, List argv) {
  dynamic $state = arg(argv, 0);
  dynamic $time = arg(argv, 1);
  dynamic $dir = arg(argv, 2);
  dynamic $r = callFn(v3_astronomy_precession_rot, <dynamic>[$time, $dir]);
  return callFn(v3_astronomy_RotateState, <dynamic>[$r, $state]);
  return absent;
}

dynamic v3_astronomy_precession_rot(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $dir = arg(argv, 1);
  dynamic $t = (get($time, "tt") / 36525);
  dynamic $eps0 = 84381.406;
  dynamic $psia =
      (plus((((((plus(((-9.51e-8) * $t), 0.000132851) * $t) - 0.00114045) * $t) - 1.0790069) * $t), 5038.481507) * $t);
  dynamic $omegaa = plus(
    (((plus((((((numberOf(3.337e-7) * $t) - 4.67e-7) * $t) - 0.00772503) * $t), 0.0512623) * $t) - 0.025754) * $t),
    $eps0,
  );
  dynamic $chia =
      (plus((((((plus(((-5.6e-8) * $t), 0.000170663) * $t) - 0.00121197) * $t) - 2.3814292) * $t), 10.556403) * $t);
  ($eps0 = ($eps0 * v3_astronomy_ASEC2RAD));
  ($psia = ($psia * v3_astronomy_ASEC2RAD));
  ($omegaa = ($omegaa * v3_astronomy_ASEC2RAD));
  ($chia = ($chia * v3_astronomy_ASEC2RAD));
  dynamic $sa = orbitSin($eps0);
  dynamic $ca = orbitCos($eps0);
  dynamic $sb = orbitSin((-$psia));
  dynamic $cb = orbitCos((-$psia));
  dynamic $sc = orbitSin((-$omegaa));
  dynamic $cc = orbitCos((-$omegaa));
  dynamic $sd = orbitSin($chia);
  dynamic $cd = orbitCos($chia);
  dynamic $xx = (($cd * $cb) - (($sb * $sd) * $cc));
  dynamic $yx = (plus((($cd * $sb) * $ca), ((($sd * $cc) * $cb) * $ca)) - (($sa * $sd) * $sc));
  dynamic $zx = plus(plus((($cd * $sb) * $sa), ((($sd * $cc) * $cb) * $sa)), (($ca * $sd) * $sc));
  dynamic $xy = (((-$sd) * $cb) - (($sb * $cd) * $cc));
  dynamic $yy = (plus((((-$sd) * $sb) * $ca), ((($cd * $cc) * $cb) * $ca)) - (($sa * $cd) * $sc));
  dynamic $zy = plus(plus((((-$sd) * $sb) * $sa), ((($cd * $cc) * $cb) * $sa)), (($ca * $cd) * $sc));
  dynamic $xz = ($sb * $sc);
  dynamic $yz = ((((-$sc) * $cb) * $ca) - ($sa * $cc));
  dynamic $zz = plus((((-$sc) * $cb) * $sa), ($cc * $ca));
  if (truth(($dir == get(v3_astronomy_PrecessDirection, "Into2000")))) {
    return construct(v3_astronomy_RotationMatrix, <dynamic>[
      <dynamic>[
        <dynamic>[$xx, $yx, $zx],
        <dynamic>[$xy, $yy, $zy],
        <dynamic>[$xz, $yz, $zz],
      ],
    ]);
  }
  if (truth(($dir == get(v3_astronomy_PrecessDirection, "From2000")))) {
    return construct(v3_astronomy_RotationMatrix, <dynamic>[
      <dynamic>[
        <dynamic>[$xx, $xy, $xz],
        <dynamic>[$yx, $yy, $yz],
        <dynamic>[$zx, $zy, $zz],
      ],
    ]);
  }
  throw "Invalid precess direction";
  return absent;
}

dynamic v3_astronomy_era(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $thet1 = plus(0.779057273264, (0.00273781191135448 * get($time, "ut")));
  dynamic $thet3 = remainder(get($time, "ut"), 1);
  dynamic $theta = (360 * remainder(plus($thet1, $thet3), 1));
  if (truth(relation($theta, "<", 0))) {
    ($theta = plus($theta, 360));
  }
  return $theta;
  return absent;
}

dynamic v3_astronomy_sidereal_time_cache = absent;
dynamic v3_astronomy_sidereal_time(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  if ((!truth(v3_astronomy_sidereal_time_cache) ||
      truth((get(v3_astronomy_sidereal_time_cache, "tt") != get($time, "tt"))))) {
    dynamic $t = (get($time, "tt") / 36525);
    dynamic $eqeq = (15 * get(callFn(v3_astronomy_e_tilt, <dynamic>[$time]), "ee"));
    dynamic $theta = callFn(v3_astronomy_era, <dynamic>[$time]);
    dynamic $st = plus(
      plus($eqeq, 0.014506),
      (plus((plus(((((((-3.68e-8) * $t) - 0.000029956) * $t) - 4.4e-7) * $t), 1.3915817) * $t), 4612.156534) * $t),
    );
    dynamic $gst = (remainder(plus(($st / 3600), $theta), 360) / 15);
    if (truth(relation($gst, "<", 0))) {
      ($gst = plus($gst, 24));
    }
    (v3_astronomy_sidereal_time_cache = <String, dynamic>{"tt": get($time, "tt"), "st": $gst});
  }
  return get(v3_astronomy_sidereal_time_cache, "st");
  return absent;
}

dynamic v3_astronomy_SiderealTime(dynamic self, List argv) {
  dynamic $date = arg(argv, 0);
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
  return callFn(v3_astronomy_sidereal_time, <dynamic>[$time]);
  return absent;
}

dynamic v3_astronomy_inverse_terra(dynamic self, List argv) {
  dynamic $ovec = arg(argv, 0);
  dynamic $st = arg(argv, 1);
  dynamic $x = (get($ovec, keyOf(0)) * v3_astronomy_KM_PER_AU);
  dynamic $y = (get($ovec, keyOf(1)) * v3_astronomy_KM_PER_AU);
  dynamic $z = (get($ovec, keyOf(2)) * v3_astronomy_KM_PER_AU);
  dynamic $p = invoke(mathClass, "hypot", <dynamic>[$x, $y]);
  dynamic $lon_deg = absent;
  dynamic $lat_deg = absent;
  dynamic $height_km = absent;
  if (truth(relation($p, "<", 0.000001))) {
    ($lon_deg = 0);
    ($lat_deg = (truth(relation($z, ">", 0)) ? numberOf(90) : (-90)));
    ($height_km = (invoke(mathClass, "abs", <dynamic>[$z]) - v3_astronomy_EARTH_POLAR_RADIUS_KM));
  } else {
    dynamic $stlocl = orbitAtan2($y, $x);
    ($lon_deg = ((v3_astronomy_RAD2DEG * $stlocl) - (15 * $st)));
    while (truth(relation($lon_deg, "<=", (-180)))) {
      ($lon_deg = plus($lon_deg, 360));
    }
    while (truth(relation($lon_deg, ">", numberOf(180)))) {
      ($lon_deg = ($lon_deg - 360));
    }
    dynamic $lat = orbitAtan2($z, $p);
    dynamic $cos = absent;
    dynamic $sin = absent;
    dynamic $denom = absent;
    dynamic $count = 0;
    {
      for (; true;) {
        if (truth(relation((++$count), ">", 10))) {
          throw ["inverse_terra failed to converge."].join();
        }
        ($cos = orbitCos($lat));
        ($sin = orbitSin($lat));
        dynamic $factor = ((v3_astronomy_EARTH_FLATTENING_SQUARED - 1) * v3_astronomy_EARTH_EQUATORIAL_RADIUS_KM);
        dynamic $cos2 = ($cos * $cos);
        dynamic $sin2 = ($sin * $sin);
        dynamic $radicand = plus($cos2, (v3_astronomy_EARTH_FLATTENING_SQUARED * $sin2));
        ($denom = math.sqrt($radicand));
        dynamic $W = plus((((($factor * $sin) * $cos) / $denom) - ($z * $cos)), ($p * $sin));
        if (truth(relation(invoke(mathClass, "abs", <dynamic>[$W]), "<", 1e-8))) {
          break;
        }
        dynamic $D = plus(
          plus(
            ($factor *
                ((($cos2 - $sin2) / $denom) -
                    ((($sin2 * $cos2) * (v3_astronomy_EARTH_FLATTENING_SQUARED - 1)) / ($factor * $radicand)))),
            ($z * $sin),
          ),
          ($p * $cos),
        );
        ($lat = ($lat - ($W / $D)));
      }
    }
    ($lat_deg = (v3_astronomy_RAD2DEG * $lat));
    dynamic $adjust = (v3_astronomy_EARTH_EQUATORIAL_RADIUS_KM / $denom);
    if (truth(relation(invoke(mathClass, "abs", <dynamic>[$sin]), ">", invoke(mathClass, "abs", <dynamic>[$cos])))) {
      ($height_km = (($z / $sin) - (v3_astronomy_EARTH_FLATTENING_SQUARED * $adjust)));
    } else {
      ($height_km = (($p / $cos) - $adjust));
    }
  }
  return construct(v3_astronomy_Observer, <dynamic>[$lat_deg, $lon_deg, (1000 * $height_km)]);
  return absent;
}

dynamic v3_astronomy_terra(dynamic self, List argv) {
  dynamic $observer = arg(argv, 0);
  dynamic $st = arg(argv, 1);
  dynamic $phi = (get($observer, "latitude") * v3_astronomy_DEG2RAD);
  dynamic $sinphi = orbitSin($phi);
  dynamic $cosphi = orbitCos($phi);
  dynamic $c = (1 / invoke(mathClass, "hypot", <dynamic>[$cosphi, (v3_astronomy_EARTH_FLATTENING * $sinphi)]));
  dynamic $s = (v3_astronomy_EARTH_FLATTENING_SQUARED * $c);
  dynamic $ht_km = (get($observer, "height") / 1000);
  dynamic $ach = plus((v3_astronomy_EARTH_EQUATORIAL_RADIUS_KM * $c), $ht_km);
  dynamic $ash = plus((v3_astronomy_EARTH_EQUATORIAL_RADIUS_KM * $s), $ht_km);
  dynamic $stlocl = (plus((15 * $st), get($observer, "longitude")) * v3_astronomy_DEG2RAD);
  dynamic $sinst = orbitSin($stlocl);
  dynamic $cosst = orbitCos($stlocl);
  return <String, dynamic>{
    "pos": <dynamic>[
      ((($ach * $cosphi) * $cosst) / v3_astronomy_KM_PER_AU),
      ((($ach * $cosphi) * $sinst) / v3_astronomy_KM_PER_AU),
      (($ash * $sinphi) / v3_astronomy_KM_PER_AU),
    ],
    "vel": <dynamic>[
      ((((((-v3_astronomy_ANGVEL) * $ach) * $cosphi) * $sinst) * 86400) / v3_astronomy_KM_PER_AU),
      (((((v3_astronomy_ANGVEL * $ach) * $cosphi) * $cosst) * 86400) / v3_astronomy_KM_PER_AU),
      0,
    ],
  };
  return absent;
}

dynamic v3_astronomy_nutation(dynamic self, List argv) {
  dynamic $pos = arg(argv, 0);
  dynamic $time = arg(argv, 1);
  dynamic $dir = arg(argv, 2);
  dynamic $r = callFn(v3_astronomy_nutation_rot, <dynamic>[$time, $dir]);
  return callFn(v3_astronomy_rotate, <dynamic>[$r, $pos]);
  return absent;
}

dynamic v3_astronomy_nutation_posvel(dynamic self, List argv) {
  dynamic $state = arg(argv, 0);
  dynamic $time = arg(argv, 1);
  dynamic $dir = arg(argv, 2);
  dynamic $r = callFn(v3_astronomy_nutation_rot, <dynamic>[$time, $dir]);
  return callFn(v3_astronomy_RotateState, <dynamic>[$r, $state]);
  return absent;
}

dynamic v3_astronomy_nutation_rot(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $dir = arg(argv, 1);
  dynamic $tilt = callFn(v3_astronomy_e_tilt, <dynamic>[$time]);
  dynamic $oblm = (get($tilt, "mobl") * v3_astronomy_DEG2RAD);
  dynamic $oblt = (get($tilt, "tobl") * v3_astronomy_DEG2RAD);
  dynamic $psi = (get($tilt, "dpsi") * v3_astronomy_ASEC2RAD);
  dynamic $cobm = orbitCos($oblm);
  dynamic $sobm = orbitSin($oblm);
  dynamic $cobt = orbitCos($oblt);
  dynamic $sobt = orbitSin($oblt);
  dynamic $cpsi = orbitCos($psi);
  dynamic $spsi = orbitSin($psi);
  dynamic $xx = $cpsi;
  dynamic $yx = ((-$spsi) * $cobm);
  dynamic $zx = ((-$spsi) * $sobm);
  dynamic $xy = ($spsi * $cobt);
  dynamic $yy = plus((($cpsi * $cobm) * $cobt), ($sobm * $sobt));
  dynamic $zy = ((($cpsi * $sobm) * $cobt) - ($cobm * $sobt));
  dynamic $xz = ($spsi * $sobt);
  dynamic $yz = ((($cpsi * $cobm) * $sobt) - ($sobm * $cobt));
  dynamic $zz = plus((($cpsi * $sobm) * $sobt), ($cobm * $cobt));
  if (truth(($dir == get(v3_astronomy_PrecessDirection, "From2000")))) {
    return construct(v3_astronomy_RotationMatrix, <dynamic>[
      <dynamic>[
        <dynamic>[$xx, $xy, $xz],
        <dynamic>[$yx, $yy, $yz],
        <dynamic>[$zx, $zy, $zz],
      ],
    ]);
  }
  if (truth(($dir == get(v3_astronomy_PrecessDirection, "Into2000")))) {
    return construct(v3_astronomy_RotationMatrix, <dynamic>[
      <dynamic>[
        <dynamic>[$xx, $yx, $zx],
        <dynamic>[$xy, $yy, $zy],
        <dynamic>[$xz, $yz, $zz],
      ],
    ]);
  }
  throw "Invalid precess direction";
  return absent;
}

dynamic v3_astronomy_gyration(dynamic self, List argv) {
  dynamic $pos = arg(argv, 0);
  dynamic $time = arg(argv, 1);
  dynamic $dir = arg(argv, 2);
  return (truth(($dir == get(v3_astronomy_PrecessDirection, "Into2000")))
      ? callFn(v3_astronomy_precession, <dynamic>[
          callFn(v3_astronomy_nutation, <dynamic>[$pos, $time, $dir]),
          $time,
          $dir,
        ])
      : callFn(v3_astronomy_nutation, <dynamic>[
          callFn(v3_astronomy_precession, <dynamic>[$pos, $time, $dir]),
          $time,
          $dir,
        ]));
  return absent;
}

dynamic v3_astronomy_gyration_posvel(dynamic self, List argv) {
  dynamic $state = arg(argv, 0);
  dynamic $time = arg(argv, 1);
  dynamic $dir = arg(argv, 2);
  return (truth(($dir == get(v3_astronomy_PrecessDirection, "Into2000")))
      ? callFn(v3_astronomy_precession_posvel, <dynamic>[
          callFn(v3_astronomy_nutation_posvel, <dynamic>[$state, $time, $dir]),
          $time,
          $dir,
        ])
      : callFn(v3_astronomy_nutation_posvel, <dynamic>[
          callFn(v3_astronomy_precession_posvel, <dynamic>[$state, $time, $dir]),
          $time,
          $dir,
        ]));
  return absent;
}

dynamic v3_astronomy_geo_pos(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $observer = arg(argv, 1);
  dynamic $gast = callFn(v3_astronomy_sidereal_time, <dynamic>[$time]);
  dynamic $pos = get(callFn(v3_astronomy_terra, <dynamic>[$observer, $gast]), "pos");
  return callFn(v3_astronomy_gyration, <dynamic>[$pos, $time, get(v3_astronomy_PrecessDirection, "Into2000")]);
  return absent;
}

dynamic v3_astronomy_Vector = DartClass(
  "Vector",
  (dynamic self, List argv) {
    dynamic $x = arg(argv, 0);
    dynamic $y = arg(argv, 1);
    dynamic $z = arg(argv, 2);
    dynamic $t = arg(argv, 3);
    put(self, "x", $x);
    put(self, "y", $y);
    put(self, "z", $z);
    put(self, "t", $t);
    return absent;
  },
  <String, dynamic>{
    "Length": (dynamic self, List argv) {
      return invoke(mathClass, "hypot", <dynamic>[get(self, "x"), get(self, "y"), get(self, "z")]);
      return absent;
    },
  },
  <String, dynamic>{},
);
dynamic v3_astronomy_StateVector = DartClass(
  "StateVector",
  (dynamic self, List argv) {
    dynamic $x = arg(argv, 0);
    dynamic $y = arg(argv, 1);
    dynamic $z = arg(argv, 2);
    dynamic $vx = arg(argv, 3);
    dynamic $vy = arg(argv, 4);
    dynamic $vz = arg(argv, 5);
    dynamic $t = arg(argv, 6);
    put(self, "x", $x);
    put(self, "y", $y);
    put(self, "z", $z);
    put(self, "vx", $vx);
    put(self, "vy", $vy);
    put(self, "vz", $vz);
    put(self, "t", $t);
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_Spherical = DartClass(
  "Spherical",
  (dynamic self, List argv) {
    dynamic $lat = arg(argv, 0);
    dynamic $lon = arg(argv, 1);
    dynamic $dist = arg(argv, 2);
    put(self, "lat", callFn(v3_astronomy_VerifyNumber, <dynamic>[$lat]));
    put(self, "lon", callFn(v3_astronomy_VerifyNumber, <dynamic>[$lon]));
    put(self, "dist", callFn(v3_astronomy_VerifyNumber, <dynamic>[$dist]));
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_EquatorialCoordinates = DartClass(
  "EquatorialCoordinates",
  (dynamic self, List argv) {
    dynamic $ra = arg(argv, 0);
    dynamic $dec = arg(argv, 1);
    dynamic $dist = arg(argv, 2);
    dynamic $vec = arg(argv, 3);
    put(self, "ra", callFn(v3_astronomy_VerifyNumber, <dynamic>[$ra]));
    put(self, "dec", callFn(v3_astronomy_VerifyNumber, <dynamic>[$dec]));
    put(self, "dist", callFn(v3_astronomy_VerifyNumber, <dynamic>[$dist]));
    put(self, "vec", $vec);
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_IsValidRotationArray(dynamic self, List argv) {
  dynamic $rot = arg(argv, 0);
  if ((!truth(isKind($rot, arrayFn)) || truth((get($rot, "length") != 3)))) {
    return false;
  }
  {
    dynamic $i = 0;
    for (; truth(relation($i, "<", 3)); (++$i)) {
      if ((!truth(isKind(get($rot, keyOf($i)), arrayFn)) || truth((get(get($rot, keyOf($i)), "length") != 3)))) {
        return false;
      }
      {
        dynamic $j = 0;
        for (; truth(relation($j, "<", 3)); (++$j)) {
          if (!truth(invoke(numberFn, "isFinite", <dynamic>[get(get($rot, keyOf($i)), keyOf($j))]))) {
            return false;
          }
        }
      }
    }
  }
  return true;
  return absent;
}

dynamic v3_astronomy_RotationMatrix = DartClass(
  "RotationMatrix",
  (dynamic self, List argv) {
    dynamic $rot = arg(argv, 0);
    put(self, "rot", $rot);
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_MakeRotation(dynamic self, List argv) {
  dynamic $rot = arg(argv, 0);
  if (!truth(callFn(v3_astronomy_IsValidRotationArray, <dynamic>[$rot]))) {
    throw "Argument must be a [3][3] array of numbers";
  }
  return construct(v3_astronomy_RotationMatrix, <dynamic>[$rot]);
  return absent;
}

dynamic v3_astronomy_HorizontalCoordinates = DartClass(
  "HorizontalCoordinates",
  (dynamic self, List argv) {
    dynamic $azimuth = arg(argv, 0);
    dynamic $altitude = arg(argv, 1);
    dynamic $ra = arg(argv, 2);
    dynamic $dec = arg(argv, 3);
    put(self, "azimuth", callFn(v3_astronomy_VerifyNumber, <dynamic>[$azimuth]));
    put(self, "altitude", callFn(v3_astronomy_VerifyNumber, <dynamic>[$altitude]));
    put(self, "ra", callFn(v3_astronomy_VerifyNumber, <dynamic>[$ra]));
    put(self, "dec", callFn(v3_astronomy_VerifyNumber, <dynamic>[$dec]));
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_EclipticCoordinates = DartClass(
  "EclipticCoordinates",
  (dynamic self, List argv) {
    dynamic $vec = arg(argv, 0);
    dynamic $elat = arg(argv, 1);
    dynamic $elon = arg(argv, 2);
    put(self, "vec", $vec);
    put(self, "elat", callFn(v3_astronomy_VerifyNumber, <dynamic>[$elat]));
    put(self, "elon", callFn(v3_astronomy_VerifyNumber, <dynamic>[$elon]));
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_VectorFromArray(dynamic self, List argv) {
  dynamic $av = arg(argv, 0);
  dynamic $time = arg(argv, 1);
  return construct(v3_astronomy_Vector, <dynamic>[get($av, keyOf(0)), get($av, keyOf(1)), get($av, keyOf(2)), $time]);
  return absent;
}

dynamic v3_astronomy_vector2radec(dynamic self, List argv) {
  dynamic $pos = arg(argv, 0);
  dynamic $time = arg(argv, 1);
  dynamic $vec = callFn(v3_astronomy_VectorFromArray, <dynamic>[$pos, $time]);
  dynamic $xyproj = plus((get($vec, "x") * get($vec, "x")), (get($vec, "y") * get($vec, "y")));
  dynamic $dist = math.sqrt(plus($xyproj, (get($vec, "z") * get($vec, "z"))));
  if (truth(($xyproj == 0))) {
    if (truth((get($vec, "z") == 0))) {
      throw "Indeterminate sky coordinates";
    }
    return construct(v3_astronomy_EquatorialCoordinates, <dynamic>[
      0,
      (truth(relation(get($vec, "z"), "<", 0)) ? (-90) : numberOf(90)),
      $dist,
      $vec,
    ]);
  }
  dynamic $ra = (v3_astronomy_RAD2HOUR * orbitAtan2(get($vec, "y"), get($vec, "x")));
  if (truth(relation($ra, "<", 0))) {
    ($ra = plus($ra, 24));
  }
  dynamic $dec = (v3_astronomy_RAD2DEG * orbitAtan2(get($pos, keyOf(2)), math.sqrt($xyproj)));
  return construct(v3_astronomy_EquatorialCoordinates, <dynamic>[$ra, $dec, $dist, $vec]);
  return absent;
}

dynamic v3_astronomy_spin(dynamic self, List argv) {
  dynamic $angle = arg(argv, 0);
  dynamic $pos = arg(argv, 1);
  dynamic $angr = ($angle * v3_astronomy_DEG2RAD);
  dynamic $c = orbitCos($angr);
  dynamic $s = orbitSin($angr);
  return <dynamic>[
    plus(($c * get($pos, keyOf(0))), ($s * get($pos, keyOf(1)))),
    (($c * get($pos, keyOf(1))) - ($s * get($pos, keyOf(0)))),
    get($pos, keyOf(2)),
  ];
  return absent;
}

dynamic v3_astronomy_Horizon(dynamic self, List argv) {
  dynamic $date = arg(argv, 0);
  dynamic $observer = arg(argv, 1);
  dynamic $ra = arg(argv, 2);
  dynamic $dec = arg(argv, 3);
  dynamic $refraction = arg(argv, 4);
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
  callFn(v3_astronomy_VerifyObserver, <dynamic>[$observer]);
  callFn(v3_astronomy_VerifyNumber, <dynamic>[$ra]);
  callFn(v3_astronomy_VerifyNumber, <dynamic>[$dec]);
  dynamic $sinlat = orbitSin((get($observer, "latitude") * v3_astronomy_DEG2RAD));
  dynamic $coslat = orbitCos((get($observer, "latitude") * v3_astronomy_DEG2RAD));
  dynamic $sinlon = orbitSin((get($observer, "longitude") * v3_astronomy_DEG2RAD));
  dynamic $coslon = orbitCos((get($observer, "longitude") * v3_astronomy_DEG2RAD));
  dynamic $sindc = orbitSin(($dec * v3_astronomy_DEG2RAD));
  dynamic $cosdc = orbitCos(($dec * v3_astronomy_DEG2RAD));
  dynamic $sinra = orbitSin(($ra * v3_astronomy_HOUR2RAD));
  dynamic $cosra = orbitCos(($ra * v3_astronomy_HOUR2RAD));
  dynamic $uze = <dynamic>[($coslat * $coslon), ($coslat * $sinlon), $sinlat];
  dynamic $une = <dynamic>[((-$sinlat) * $coslon), ((-$sinlat) * $sinlon), $coslat];
  dynamic $uwe = <dynamic>[$sinlon, (-$coslon), 0];
  dynamic $spin_angle = ((-15) * callFn(v3_astronomy_sidereal_time, <dynamic>[$time]));
  dynamic $uz = callFn(v3_astronomy_spin, <dynamic>[$spin_angle, $uze]);
  dynamic $un = callFn(v3_astronomy_spin, <dynamic>[$spin_angle, $une]);
  dynamic $uw = callFn(v3_astronomy_spin, <dynamic>[$spin_angle, $uwe]);
  dynamic $p = <dynamic>[($cosdc * $cosra), ($cosdc * $sinra), $sindc];
  dynamic $pz = plus(
    plus((get($p, keyOf(0)) * get($uz, keyOf(0))), (get($p, keyOf(1)) * get($uz, keyOf(1)))),
    (get($p, keyOf(2)) * get($uz, keyOf(2))),
  );
  dynamic $pn = plus(
    plus((get($p, keyOf(0)) * get($un, keyOf(0))), (get($p, keyOf(1)) * get($un, keyOf(1)))),
    (get($p, keyOf(2)) * get($un, keyOf(2))),
  );
  dynamic $pw = plus(
    plus((get($p, keyOf(0)) * get($uw, keyOf(0))), (get($p, keyOf(1)) * get($uw, keyOf(1)))),
    (get($p, keyOf(2)) * get($uw, keyOf(2))),
  );
  dynamic $proj = invoke(mathClass, "hypot", <dynamic>[$pn, $pw]);
  dynamic $az = absent;
  if (truth(relation($proj, ">", 0))) {
    ($az = ((-v3_astronomy_RAD2DEG) * orbitAtan2($pw, $pn)));
    if (truth(relation($az, "<", 0))) {
      ($az = plus($az, 360));
    }
  } else {
    ($az = 0);
  }
  dynamic $zd = (v3_astronomy_RAD2DEG * orbitAtan2($proj, $pz));
  dynamic $out_ra = $ra;
  dynamic $out_dec = $dec;
  if (truth($refraction)) {
    dynamic $zd0 = $zd;
    dynamic $refr = callFn(v3_astronomy_Refraction, <dynamic>[$refraction, (90 - $zd)]);
    ($zd = ($zd - $refr));
    if ((truth(relation($refr, ">", 0)) && truth(relation($zd, ">", 0.0003)))) {
      dynamic $sinzd = orbitSin(($zd * v3_astronomy_DEG2RAD));
      dynamic $coszd = orbitCos(($zd * v3_astronomy_DEG2RAD));
      dynamic $sinzd0 = orbitSin(($zd0 * v3_astronomy_DEG2RAD));
      dynamic $coszd0 = orbitCos(($zd0 * v3_astronomy_DEG2RAD));
      dynamic $pr = <dynamic>[];
      {
        dynamic $j = 0;
        for (; truth(relation($j, "<", 3)); (++$j)) {
          invoke($pr, "push", <dynamic>[
            plus(
              (((get($p, keyOf($j)) - ($coszd0 * get($uz, keyOf($j)))) / $sinzd0) * $sinzd),
              (get($uz, keyOf($j)) * $coszd),
            ),
          ]);
        }
      }
      ($proj = invoke(mathClass, "hypot", <dynamic>[get($pr, keyOf(0)), get($pr, keyOf(1))]));
      if (truth(relation($proj, ">", 0))) {
        ($out_ra = (v3_astronomy_RAD2HOUR * orbitAtan2(get($pr, keyOf(1)), get($pr, keyOf(0)))));
        if (truth(relation($out_ra, "<", 0))) {
          ($out_ra = plus($out_ra, 24));
        }
      } else {
        ($out_ra = 0);
      }
      ($out_dec = (v3_astronomy_RAD2DEG * orbitAtan2(get($pr, keyOf(2)), $proj)));
    }
  }
  return construct(v3_astronomy_HorizontalCoordinates, <dynamic>[$az, (90 - $zd), $out_ra, $out_dec]);
  return absent;
}

dynamic v3_astronomy_VerifyObserver(dynamic self, List argv) {
  dynamic $observer = arg(argv, 0);
  if (!truth(isKind($observer, v3_astronomy_Observer))) {
    throw ["Not an instance of the Observer class: ", textOf($observer), ""].join();
  }
  callFn(v3_astronomy_VerifyNumber, <dynamic>[get($observer, "latitude")]);
  callFn(v3_astronomy_VerifyNumber, <dynamic>[get($observer, "longitude")]);
  callFn(v3_astronomy_VerifyNumber, <dynamic>[get($observer, "height")]);
  if ((truth(relation(get($observer, "latitude"), "<", (-90))) ||
      truth(relation(get($observer, "latitude"), ">", numberOf(90))))) {
    throw ["Latitude ", textOf(get($observer, "latitude")), " is out of range. Must be -90..+90."].join();
  }
  return $observer;
  return absent;
}

dynamic v3_astronomy_Observer = DartClass(
  "Observer",
  (dynamic self, List argv) {
    dynamic $latitude = arg(argv, 0);
    dynamic $longitude = arg(argv, 1);
    dynamic $height = arg(argv, 2);
    put(self, "latitude", $latitude);
    put(self, "longitude", $longitude);
    put(self, "height", $height);
    callFn(v3_astronomy_VerifyObserver, <dynamic>[self]);
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_SunPosition(dynamic self, List argv) {
  dynamic $date = arg(argv, 0);
  dynamic $time = invoke(callFn(v3_astronomy_MakeTime, <dynamic>[$date]), "AddDays", <dynamic>[
    ((-1) / v3_astronomy_C_AUDAY),
  ]);
  dynamic $earth2000 = callFn(v3_astronomy_CalcVsop, <dynamic>[get(v3_astronomy_vsop, "Earth"), $time]);
  dynamic $sun2000 = <dynamic>[(-get($earth2000, "x")), (-get($earth2000, "y")), (-get($earth2000, "z"))];
  final temp1 = valuesOf(
    callFn(v3_astronomy_gyration, <dynamic>[$sun2000, $time, get(v3_astronomy_PrecessDirection, "From2000")]),
  ).toList();
  dynamic $gx = arg(temp1, 0);
  dynamic $gy = arg(temp1, 1);
  dynamic $gz = arg(temp1, 2);
  dynamic $true_obliq = (v3_astronomy_DEG2RAD * get(callFn(v3_astronomy_e_tilt, <dynamic>[$time]), "tobl"));
  dynamic $cos_ob = orbitCos($true_obliq);
  dynamic $sin_ob = orbitSin($true_obliq);
  dynamic $vec = construct(v3_astronomy_Vector, <dynamic>[$gx, $gy, $gz, $time]);
  dynamic $sun_ecliptic = callFn(v3_astronomy_RotateEquatorialToEcliptic, <dynamic>[$vec, $cos_ob, $sin_ob]);
  return $sun_ecliptic;
  return absent;
}

dynamic v3_astronomy_Equator(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $date = arg(argv, 1);
  dynamic $observer = arg(argv, 2);
  dynamic $ofdate = arg(argv, 3);
  dynamic $aberration = arg(argv, 4);
  callFn(v3_astronomy_VerifyObserver, <dynamic>[$observer]);
  callFn(v3_astronomy_VerifyBoolean, <dynamic>[$ofdate]);
  callFn(v3_astronomy_VerifyBoolean, <dynamic>[$aberration]);
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
  dynamic $gc_observer = callFn(v3_astronomy_geo_pos, <dynamic>[$time, $observer]);
  dynamic $gc = callFn(v3_astronomy_GeoVector, <dynamic>[$body, $time, $aberration]);
  dynamic $j2000 = <dynamic>[
    (get($gc, "x") - get($gc_observer, keyOf(0))),
    (get($gc, "y") - get($gc_observer, keyOf(1))),
    (get($gc, "z") - get($gc_observer, keyOf(2))),
  ];
  if (!truth($ofdate)) {
    return callFn(v3_astronomy_vector2radec, <dynamic>[$j2000, $time]);
  }
  dynamic $datevect = callFn(v3_astronomy_gyration, <dynamic>[
    $j2000,
    $time,
    get(v3_astronomy_PrecessDirection, "From2000"),
  ]);
  return callFn(v3_astronomy_vector2radec, <dynamic>[$datevect, $time]);
  return absent;
}

dynamic v3_astronomy_ObserverVector(dynamic self, List argv) {
  dynamic $date = arg(argv, 0);
  dynamic $observer = arg(argv, 1);
  dynamic $ofdate = arg(argv, 2);
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
  dynamic $gast = callFn(v3_astronomy_sidereal_time, <dynamic>[$time]);
  dynamic $ovec = get(callFn(v3_astronomy_terra, <dynamic>[$observer, $gast]), "pos");
  if (!truth($ofdate)) {
    ($ovec = callFn(v3_astronomy_gyration, <dynamic>[$ovec, $time, get(v3_astronomy_PrecessDirection, "Into2000")]));
  }
  return callFn(v3_astronomy_VectorFromArray, <dynamic>[$ovec, $time]);
  return absent;
}

dynamic v3_astronomy_ObserverState(dynamic self, List argv) {
  dynamic $date = arg(argv, 0);
  dynamic $observer = arg(argv, 1);
  dynamic $ofdate = arg(argv, 2);
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
  dynamic $gast = callFn(v3_astronomy_sidereal_time, <dynamic>[$time]);
  dynamic $svec = callFn(v3_astronomy_terra, <dynamic>[$observer, $gast]);
  dynamic $state = construct(v3_astronomy_StateVector, <dynamic>[
    get(get($svec, "pos"), keyOf(0)),
    get(get($svec, "pos"), keyOf(1)),
    get(get($svec, "pos"), keyOf(2)),
    get(get($svec, "vel"), keyOf(0)),
    get(get($svec, "vel"), keyOf(1)),
    get(get($svec, "vel"), keyOf(2)),
    $time,
  ]);
  if (!truth($ofdate)) {
    return callFn(v3_astronomy_gyration_posvel, <dynamic>[
      $state,
      $time,
      get(v3_astronomy_PrecessDirection, "Into2000"),
    ]);
  }
  return $state;
  return absent;
}

dynamic v3_astronomy_VectorObserver(dynamic self, List argv) {
  dynamic $vector = arg(argv, 0);
  dynamic $ofdate = arg(argv, 1);
  dynamic $gast = callFn(v3_astronomy_sidereal_time, <dynamic>[get($vector, "t")]);
  dynamic $ovec = <dynamic>[get($vector, "x"), get($vector, "y"), get($vector, "z")];
  if (!truth($ofdate)) {
    ($ovec = callFn(v3_astronomy_precession, <dynamic>[
      $ovec,
      get($vector, "t"),
      get(v3_astronomy_PrecessDirection, "From2000"),
    ]));
    ($ovec = callFn(v3_astronomy_nutation, <dynamic>[
      $ovec,
      get($vector, "t"),
      get(v3_astronomy_PrecessDirection, "From2000"),
    ]));
  }
  return callFn(v3_astronomy_inverse_terra, <dynamic>[$ovec, $gast]);
  return absent;
}

dynamic v3_astronomy_ObserverGravity(dynamic self, List argv) {
  dynamic $latitude = arg(argv, 0);
  dynamic $height = arg(argv, 1);
  dynamic $s = orbitSin(($latitude * v3_astronomy_DEG2RAD));
  dynamic $s2 = ($s * $s);
  dynamic $g0 = ((9.7803253359 * plus(1, (0.00193185265241 * $s2))) / math.sqrt((1 - (0.00669437999013 * $s2))));
  return ($g0 * plus((1 - ((3.15704e-7 - (2.10269e-9 * $s2)) * $height)), ((7.37452e-14 * $height) * $height)));
  return absent;
}

dynamic v3_astronomy_RotateEquatorialToEcliptic(dynamic self, List argv) {
  dynamic $equ = arg(argv, 0);
  dynamic $cos_ob = arg(argv, 1);
  dynamic $sin_ob = arg(argv, 2);
  dynamic $ex = get($equ, "x");
  dynamic $ey = plus((get($equ, "y") * $cos_ob), (get($equ, "z") * $sin_ob));
  dynamic $ez = plus(((-get($equ, "y")) * $sin_ob), (get($equ, "z") * $cos_ob));
  dynamic $xyproj = invoke(mathClass, "hypot", <dynamic>[$ex, $ey]);
  dynamic $elon = 0;
  if (truth(relation($xyproj, ">", 0))) {
    ($elon = (v3_astronomy_RAD2DEG * orbitAtan2($ey, $ex)));
    if (truth(relation($elon, "<", 0))) {
      ($elon = plus($elon, 360));
    }
  }
  dynamic $elat = (v3_astronomy_RAD2DEG * orbitAtan2($ez, $xyproj));
  dynamic $ecl = construct(v3_astronomy_Vector, <dynamic>[$ex, $ey, $ez, get($equ, "t")]);
  return construct(v3_astronomy_EclipticCoordinates, <dynamic>[$ecl, $elat, $elon]);
  return absent;
}

dynamic v3_astronomy_Ecliptic(dynamic self, List argv) {
  dynamic $eqj = arg(argv, 0);
  dynamic $et = callFn(v3_astronomy_e_tilt, <dynamic>[get($eqj, "t")]);
  dynamic $eqj_pos = <dynamic>[get($eqj, "x"), get($eqj, "y"), get($eqj, "z")];
  dynamic $mean_pos = callFn(v3_astronomy_precession, <dynamic>[
    $eqj_pos,
    get($eqj, "t"),
    get(v3_astronomy_PrecessDirection, "From2000"),
  ]);
  final temp2 = valuesOf(
    callFn(v3_astronomy_nutation, <dynamic>[$mean_pos, get($eqj, "t"), get(v3_astronomy_PrecessDirection, "From2000")]),
  ).toList();
  dynamic $x = arg(temp2, 0);
  dynamic $y = arg(temp2, 1);
  dynamic $z = arg(temp2, 2);
  dynamic $eqd = construct(v3_astronomy_Vector, <dynamic>[$x, $y, $z, get($eqj, "t")]);
  dynamic $tobl = (get($et, "tobl") * v3_astronomy_DEG2RAD);
  return callFn(v3_astronomy_RotateEquatorialToEcliptic, <dynamic>[$eqd, orbitCos($tobl), orbitSin($tobl)]);
  return absent;
}

dynamic v3_astronomy_GeoMoon(dynamic self, List argv) {
  dynamic $date = arg(argv, 0);
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
  dynamic $moon = callFn(v3_astronomy_CalcMoon, <dynamic>[$time]);
  dynamic $dist_cos_lat = (get($moon, "distance_au") * orbitCos(get($moon, "geo_eclip_lat")));
  dynamic $gepos = <dynamic>[
    ($dist_cos_lat * orbitCos(get($moon, "geo_eclip_lon"))),
    ($dist_cos_lat * orbitSin(get($moon, "geo_eclip_lon"))),
    (get($moon, "distance_au") * orbitSin(get($moon, "geo_eclip_lat"))),
  ];
  dynamic $mpos1 = callFn(v3_astronomy_ecl2equ_vec, <dynamic>[$time, $gepos]);
  dynamic $mpos2 = callFn(v3_astronomy_precession, <dynamic>[
    $mpos1,
    $time,
    get(v3_astronomy_PrecessDirection, "Into2000"),
  ]);
  return construct(v3_astronomy_Vector, <dynamic>[
    get($mpos2, keyOf(0)),
    get($mpos2, keyOf(1)),
    get($mpos2, keyOf(2)),
    $time,
  ]);
  return absent;
}

dynamic v3_astronomy_EclipticGeoMoon(dynamic self, List argv) {
  dynamic $date = arg(argv, 0);
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
  dynamic $moon = callFn(v3_astronomy_CalcMoon, <dynamic>[$time]);
  dynamic $dist_cos_lat = (get($moon, "distance_au") * orbitCos(get($moon, "geo_eclip_lat")));
  dynamic $ecm = <dynamic>[
    ($dist_cos_lat * orbitCos(get($moon, "geo_eclip_lon"))),
    ($dist_cos_lat * orbitSin(get($moon, "geo_eclip_lon"))),
    (get($moon, "distance_au") * orbitSin(get($moon, "geo_eclip_lat"))),
  ];
  dynamic $et = callFn(v3_astronomy_e_tilt, <dynamic>[$time]);
  dynamic $eqm = callFn(v3_astronomy_obl_ecl2equ_vec, <dynamic>[get($et, "mobl"), $ecm]);
  dynamic $eqd = callFn(v3_astronomy_nutation, <dynamic>[$eqm, $time, get(v3_astronomy_PrecessDirection, "From2000")]);
  dynamic $eqd_vec = callFn(v3_astronomy_VectorFromArray, <dynamic>[$eqd, $time]);
  dynamic $toblRad = (get($et, "tobl") * v3_astronomy_DEG2RAD);
  dynamic $cos_tobl = orbitCos($toblRad);
  dynamic $sin_tobl = orbitSin($toblRad);
  dynamic $eclip = callFn(v3_astronomy_RotateEquatorialToEcliptic, <dynamic>[$eqd_vec, $cos_tobl, $sin_tobl]);
  return construct(v3_astronomy_Spherical, <dynamic>[
    get($eclip, "elat"),
    get($eclip, "elon"),
    get($moon, "distance_au"),
  ]);
  return absent;
}

dynamic v3_astronomy_GeoMoonState(dynamic self, List argv) {
  dynamic $date = arg(argv, 0);
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
  dynamic $dt = 0.00001;
  dynamic $t1 = invoke($time, "AddDays", <dynamic>[(-$dt)]);
  dynamic $t2 = invoke($time, "AddDays", <dynamic>[numberOf($dt)]);
  dynamic $r1 = callFn(v3_astronomy_GeoMoon, <dynamic>[$t1]);
  dynamic $r2 = callFn(v3_astronomy_GeoMoon, <dynamic>[$t2]);
  return construct(v3_astronomy_StateVector, <dynamic>[
    (plus(get($r1, "x"), get($r2, "x")) / 2),
    (plus(get($r1, "y"), get($r2, "y")) / 2),
    (plus(get($r1, "z"), get($r2, "z")) / 2),
    ((get($r2, "x") - get($r1, "x")) / (2 * $dt)),
    ((get($r2, "y") - get($r1, "y")) / (2 * $dt)),
    ((get($r2, "z") - get($r1, "z")) / (2 * $dt)),
    $time,
  ]);
  return absent;
}

dynamic v3_astronomy_GeoEmbState(dynamic self, List argv) {
  dynamic $date = arg(argv, 0);
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
  dynamic $s = callFn(v3_astronomy_GeoMoonState, <dynamic>[$time]);
  dynamic $d = plus(1, v3_astronomy_EARTH_MOON_MASS_RATIO);
  return construct(v3_astronomy_StateVector, <dynamic>[
    (get($s, "x") / $d),
    (get($s, "y") / $d),
    (get($s, "z") / $d),
    (get($s, "vx") / $d),
    (get($s, "vy") / $d),
    (get($s, "vz") / $d),
    $time,
  ]);
  return absent;
}

final v3_astronomy_VsopFormula = vsopFormula;
final v3_astronomy_VsopDeriv = vsopDerivative;
dynamic v3_astronomy_DAYS_PER_MILLENNIUM = 365250;
dynamic v3_astronomy_LON_INDEX = 0;
dynamic v3_astronomy_LAT_INDEX = 1;
dynamic v3_astronomy_RAD_INDEX = 2;
dynamic v3_astronomy_VsopRotate(dynamic self, List argv) {
  dynamic $eclip = arg(argv, 0);
  return construct(v3_astronomy_TerseVector, <dynamic>[
    (plus(get($eclip, keyOf(0)), (4.4036e-7 * get($eclip, keyOf(1)))) - (1.90919e-7 * get($eclip, keyOf(2)))),
    (plus(((-4.79966e-7) * get($eclip, keyOf(0))), (0.917482137087 * get($eclip, keyOf(1)))) -
        (0.397776982902 * get($eclip, keyOf(2)))),
    plus((0.397776982902 * get($eclip, keyOf(1))), (0.917482137087 * get($eclip, keyOf(2)))),
  ]);
  return absent;
}

dynamic v3_astronomy_VsopSphereToRect(dynamic self, List argv) {
  dynamic $lon = arg(argv, 0);
  dynamic $lat = arg(argv, 1);
  dynamic $radius = arg(argv, 2);
  dynamic $r_coslat = ($radius * orbitCos($lat));
  dynamic $coslon = orbitCos($lon);
  dynamic $sinlon = orbitSin($lon);
  return <dynamic>[($r_coslat * $coslon), ($r_coslat * $sinlon), ($radius * orbitSin($lat))];
  return absent;
}

dynamic v3_astronomy_CalcVsop(dynamic self, List argv) {
  dynamic $model = arg(argv, 0);
  dynamic $time = arg(argv, 1);
  dynamic $t = (get($time, "tt") / v3_astronomy_DAYS_PER_MILLENNIUM);
  dynamic $lon = callFn(v3_astronomy_VsopFormula, <dynamic>[get($model, keyOf(v3_astronomy_LON_INDEX)), $t, true]);
  dynamic $lat = callFn(v3_astronomy_VsopFormula, <dynamic>[get($model, keyOf(v3_astronomy_LAT_INDEX)), $t, false]);
  dynamic $rad = callFn(v3_astronomy_VsopFormula, <dynamic>[get($model, keyOf(v3_astronomy_RAD_INDEX)), $t, false]);
  dynamic $eclip = callFn(v3_astronomy_VsopSphereToRect, <dynamic>[$lon, $lat, $rad]);
  return invoke(callFn(v3_astronomy_VsopRotate, <dynamic>[$eclip]), "ToAstroVector", <dynamic>[$time]);
  return absent;
}

dynamic v3_astronomy_CalcVsopPosVel(dynamic self, List argv) {
  dynamic $model = arg(argv, 0);
  dynamic $tt = arg(argv, 1);
  dynamic $t = ($tt / v3_astronomy_DAYS_PER_MILLENNIUM);
  dynamic $lon = callFn(v3_astronomy_VsopFormula, <dynamic>[get($model, keyOf(v3_astronomy_LON_INDEX)), $t, true]);
  dynamic $lat = callFn(v3_astronomy_VsopFormula, <dynamic>[get($model, keyOf(v3_astronomy_LAT_INDEX)), $t, false]);
  dynamic $rad = callFn(v3_astronomy_VsopFormula, <dynamic>[get($model, keyOf(v3_astronomy_RAD_INDEX)), $t, false]);
  dynamic $dlon_dt = callFn(v3_astronomy_VsopDeriv, <dynamic>[get($model, keyOf(v3_astronomy_LON_INDEX)), $t]);
  dynamic $dlat_dt = callFn(v3_astronomy_VsopDeriv, <dynamic>[get($model, keyOf(v3_astronomy_LAT_INDEX)), $t]);
  dynamic $drad_dt = callFn(v3_astronomy_VsopDeriv, <dynamic>[get($model, keyOf(v3_astronomy_RAD_INDEX)), $t]);
  dynamic $coslon = orbitCos($lon);
  dynamic $sinlon = orbitSin($lon);
  dynamic $coslat = orbitCos($lat);
  dynamic $sinlat = orbitSin($lat);
  dynamic $vx =
      ((numberOf((($drad_dt * $coslat) * $coslon)) - ((($rad * $sinlat) * $coslon) * $dlat_dt)) -
      ((($rad * $coslat) * $sinlon) * $dlon_dt));
  dynamic $vy = plus(
    (numberOf((($drad_dt * $coslat) * $sinlon)) - ((($rad * $sinlat) * $sinlon) * $dlat_dt)),
    ((($rad * $coslat) * $coslon) * $dlon_dt),
  );
  dynamic $vz = plus(numberOf(($drad_dt * $sinlat)), (($rad * $coslat) * $dlat_dt));
  dynamic $eclip_pos = callFn(v3_astronomy_VsopSphereToRect, <dynamic>[$lon, $lat, $rad]);
  dynamic $eclip_vel = <dynamic>[
    ($vx / v3_astronomy_DAYS_PER_MILLENNIUM),
    ($vy / v3_astronomy_DAYS_PER_MILLENNIUM),
    ($vz / v3_astronomy_DAYS_PER_MILLENNIUM),
  ];
  dynamic $equ_pos = callFn(v3_astronomy_VsopRotate, <dynamic>[$eclip_pos]);
  dynamic $equ_vel = callFn(v3_astronomy_VsopRotate, <dynamic>[$eclip_vel]);
  return construct(v3_astronomy_body_state_t, <dynamic>[$tt, $equ_pos, $equ_vel]);
  return absent;
}

dynamic v3_astronomy_AdjustBarycenter(dynamic self, List argv) {
  dynamic $ssb = arg(argv, 0);
  dynamic $time = arg(argv, 1);
  dynamic $body = arg(argv, 2);
  dynamic $pmass = arg(argv, 3);
  dynamic $shift = ($pmass / plus($pmass, v3_astronomy_SUN_GM));
  dynamic $planet = callFn(v3_astronomy_CalcVsop, <dynamic>[get(v3_astronomy_vsop, keyOf($body)), $time]);
  put($ssb, "x", plus(get($ssb, "x"), ($shift * get($planet, "x"))));
  put($ssb, "y", plus(get($ssb, "y"), ($shift * get($planet, "y"))));
  put($ssb, "z", plus(get($ssb, "z"), ($shift * get($planet, "z"))));
  return absent;
}

dynamic v3_astronomy_CalcSolarSystemBarycenter(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $ssb = construct(v3_astronomy_Vector, <dynamic>[0, 0, 0, $time]);
  callFn(v3_astronomy_AdjustBarycenter, <dynamic>[
    $ssb,
    $time,
    get(v3_astronomy_Body, "Jupiter"),
    v3_astronomy_JUPITER_GM,
  ]);
  callFn(v3_astronomy_AdjustBarycenter, <dynamic>[
    $ssb,
    $time,
    get(v3_astronomy_Body, "Saturn"),
    v3_astronomy_SATURN_GM,
  ]);
  callFn(v3_astronomy_AdjustBarycenter, <dynamic>[
    $ssb,
    $time,
    get(v3_astronomy_Body, "Uranus"),
    v3_astronomy_URANUS_GM,
  ]);
  callFn(v3_astronomy_AdjustBarycenter, <dynamic>[
    $ssb,
    $time,
    get(v3_astronomy_Body, "Neptune"),
    v3_astronomy_NEPTUNE_GM,
  ]);
  return $ssb;
  return absent;
}

dynamic v3_astronomy_PLUTO_NUM_STATES = 51;
dynamic v3_astronomy_PLUTO_TIME_STEP = 29200;
dynamic v3_astronomy_PLUTO_DT = 146;
dynamic v3_astronomy_PLUTO_NSTEPS = 201;
dynamic v3_astronomy_PlutoStateTable = <dynamic>[
  <dynamic>[
    (-730000),
    <dynamic>[(-26.118207232108), (-14.376168177825), 3.384402515299],
    <dynamic>[0.0016339372163656, (-0.0027861699588508), (-0.0013585880229445)],
  ],
  <dynamic>[
    (-700800),
    <dynamic>[41.974905202127, (-0.448502952929), (-12.770351505989)],
    <dynamic>[0.00073458569351457, 0.0022785014891658, 0.00048619778602049],
  ],
  <dynamic>[
    (-671600),
    <dynamic>[14.706930780744, 44.269110540027, 9.353698474772],
    <dynamic>[(-0.00210001479998), 0.00022295915939915, 0.00070143443551414],
  ],
  <dynamic>[
    (-642400),
    <dynamic>[(-29.441003929957), (-6.43016153057), 6.858481011305],
    <dynamic>[0.00084495803960544, (-0.0030783914758711), (-0.0012106305981192)],
  ],
  <dynamic>[
    (-613200),
    <dynamic>[39.444396946234, (-6.557989760571), (-13.913760296463)],
    <dynamic>[0.0011480029005873, 0.0022400006880665, 0.00035168075922288],
  ],
  <dynamic>[
    (-584000),
    <dynamic>[20.2303809507, 43.266966657189, 7.382966091923],
    <dynamic>[(-0.0019754081700585), 0.00053457141292226, 0.00075929169129793],
  ],
  <dynamic>[
    (-554800),
    <dynamic>[(-30.65832536462), 2.093818874552, 9.880531138071],
    <dynamic>[0.000061010603013347, (-0.0031326500935382), (-0.00099346125151067)],
  ],
  <dynamic>[
    (-525600),
    <dynamic>[35.737703251673, (-12.587706024764), (-14.677847247563)],
    <dynamic>[0.0015802939375649, 0.0021347678412429, 0.00019074436384343],
  ],
  <dynamic>[
    (-496400),
    <dynamic>[25.466295188546, 41.367478338417, 5.216476873382],
    <dynamic>[(-0.0018054401046468), 0.0008328308359951, 0.00080260156912107],
  ],
  <dynamic>[
    (-467200),
    <dynamic>[(-29.847174904071), 10.636426313081, 12.297904180106],
    <dynamic>[(-0.00063257063052907), (-0.0029969577578221), (-0.00074476074151596)],
  ],
  <dynamic>[
    (-438000),
    <dynamic>[30.774692107687, (-18.236637015304), (-14.945535879896)],
    <dynamic>[0.0020113162005465, 0.0019353827024189, (-0.0000020937793168297)],
  ],
  <dynamic>[
    (-408800),
    <dynamic>[30.243153324028, 38.656267888503, 2.938501750218],
    <dynamic>[(-0.0016052508674468), 0.0011183495337525, 0.00083333973416824],
  ],
  <dynamic>[
    (-379600),
    <dynamic>[(-27.288984772533), 18.643162147874, 14.023633623329],
    <dynamic>[(-0.0011856388898191), (-0.0027170609282181), (-0.00049015526126399)],
  ],
  <dynamic>[
    (-350400),
    <dynamic>[24.519605196774, (-23.245756064727), (-14.626862367368)],
    <dynamic>[0.0024322321483154, 0.0016062008146048, (-0.00023369181613312)],
  ],
  <dynamic>[
    (-321200),
    <dynamic>[34.505274805875, 35.125338586954, 0.557361475637],
    <dynamic>[(-0.0013824391637782), 0.0013833397561817, 0.00084823598806262],
  ],
  <dynamic>[
    (-292000),
    <dynamic>[(-23.275363915119), 25.818514298769, 15.055381588598],
    <dynamic>[(-0.0016062295460975), (-0.0023395961498533), (-0.00024377362639479)],
  ],
  <dynamic>[
    (-262800),
    <dynamic>[17.050384798092, (-27.180376290126), (-13.608963321694)],
    <dynamic>[0.0028175521080578, 0.0011358749093955, (-0.00049548725258825)],
  ],
  <dynamic>[
    (-233600),
    <dynamic>[38.093671910285, 30.880588383337, (-1.843688067413)],
    <dynamic>[(-0.0011317697153459), 0.0016128814698472, 0.00084177586176055],
  ],
  <dynamic>[
    (-204400),
    <dynamic>[(-18.197852930878), 31.932869934309, 15.438294826279],
    <dynamic>[(-0.0019117272501813), (-0.0019146495909842), (-0.000019657304369835)],
  ],
  <dynamic>[
    (-175200),
    <dynamic>[8.528924039997, (-29.618422200048), (-11.805400994258)],
    <dynamic>[0.0031034370787005, 0.0005139363329243, (-0.00077293066202546)],
  ],
  <dynamic>[
    (-146000),
    <dynamic>[40.94685725864, 25.904973592021, (-4.256336240499)],
    <dynamic>[(-0.00083652705194051), 0.0018129497136404, 0.0008156422827306],
  ],
  <dynamic>[
    (-116800),
    <dynamic>[(-12.326958895325), 36.881883446292, 15.217158258711],
    <dynamic>[(-0.0021166103705038), (-0.001481442003599), 0.00017401209844705],
  ],
  <dynamic>[
    (-87600),
    <dynamic>[(-0.633258375909), (-30.018759794709), (-9.17193287495)],
    <dynamic>[0.0032016994581737, (-0.00025279858672148), (-0.0010411088271861)],
  ],
  <dynamic>[
    (-58400),
    <dynamic>[42.936048423883, 20.344685584452, (-6.588027007912)],
    <dynamic>[(-0.00050525450073192), 0.0019910074335507, 0.00077440196540269],
  ],
  <dynamic>[
    (-29200),
    <dynamic>[(-5.975910552974), 40.61180995846, 14.470131723673],
    <dynamic>[(-0.0022184202156107), (-0.0010562361130164), 0.00033652250216211],
  ],
  <dynamic>[
    0,
    <dynamic>[(-9.875369580774), (-27.978926224737), (-5.753711824704)],
    <dynamic>[0.0030287533248818, (-0.0011276087003636), (-0.0012651326732361)],
  ],
  <dynamic>[
    29200,
    <dynamic>[43.958831986165, 14.214147973292, (-8.808306227163)],
    <dynamic>[(-0.00014717608981871), 0.0021404187242141, 0.00071486567806614],
  ],
  <dynamic>[
    58400,
    <dynamic>[0.67813676352, 43.094461639362, 13.243238780721],
    <dynamic>[(-0.0022358226110718), (-0.00063233636090933), 0.00047664798895648],
  ],
  <dynamic>[
    87600,
    <dynamic>[(-18.282602096834), (-23.30503958666), (-1.766620508028)],
    <dynamic>[0.0025567245263557, (-0.0019902940754171), (-0.0013943491701082)],
  ],
  <dynamic>[
    116800,
    <dynamic>[43.873338744526, 7.700705617215, (-10.814273666425)],
    <dynamic>[0.00023174803055677, 0.0022402163127924, 0.00062988756452032],
  ],
  <dynamic>[
    146000,
    <dynamic>[7.392949027906, 44.382678951534, 11.629500214854],
    <dynamic>[(-0.002193281545383), (-0.00021751799585364), 0.00059556516201114],
  ],
  <dynamic>[
    175200,
    <dynamic>[(-24.981690229261), (-16.204012851426), 2.466457544298],
    <dynamic>[0.001819398914958, (-0.0026765419531201), (-0.0013848283502247)],
  ],
  <dynamic>[
    204400,
    <dynamic>[42.530187039511, 0.845935508021, (-12.554907527683)],
    <dynamic>[0.00065059779150669, 0.0022725657282262, 0.00051133743202822],
  ],
  <dynamic>[
    233600,
    <dynamic>[13.999526486822, 44.462363044894, 9.669418486465],
    <dynamic>[(-0.0021079296569252), 0.00017533423831993, 0.00069128485798076],
  ],
  <dynamic>[
    262800,
    <dynamic>[(-29.184024803031), (-7.371243995762), 6.493275957928],
    <dynamic>[0.00093581363109681, (-0.0030610357109184), (-0.0012364201089345)],
  ],
  <dynamic>[
    292000,
    <dynamic>[39.831980671753, (-6.078405766765), (-13.909815358656)],
    <dynamic>[0.0011117769689167, 0.0022362097830152, 0.00036230548231153],
  ],
  <dynamic>[
    321200,
    <dynamic>[20.294955108476, 43.417190420251, 7.450091985932],
    <dynamic>[(-0.0019742157451535), 0.00053102050468554, 0.00075938408813008],
  ],
  <dynamic>[
    350400,
    <dynamic>[(-30.66999230216), 2.318743558955, 9.973480913858],
    <dynamic>[0.000045605107450676, (-0.0031308219926928), (-0.00099066533301924)],
  ],
  <dynamic>[
    379600,
    <dynamic>[35.626122155983, (-12.897647509224), (-14.777586508444)],
    <dynamic>[0.0016015684949743, 0.0021171931182284, 0.00018002516202204],
  ],
  <dynamic>[
    408800,
    <dynamic>[26.133186148561, 41.232139187599, 5.00640132622],
    <dynamic>[(-0.0017857704419579), 0.00086046232702817, 0.00080614690298954],
  ],
  <dynamic>[
    438000,
    <dynamic>[(-29.57674022923), 11.863535943587, 12.631323039872],
    <dynamic>[(-0.00072292830060955), (-0.0029587820140709), (-0.000708242964503)],
  ],
  <dynamic>[
    467200,
    <dynamic>[29.910805787391, (-19.159019294), (-15.013363865194)],
    <dynamic>[0.0020871080437997, 0.0018848372554514, (-0.000038528655083926)],
  ],
  <dynamic>[
    496400,
    <dynamic>[31.375957451819, 38.050372720763, 2.433138343754],
    <dynamic>[(-0.0015546055556611), 0.0011699815465629, 0.00083565439266001],
  ],
  <dynamic>[
    525600,
    <dynamic>[(-26.360071336928), 20.662505904952, 14.414696258958],
    <dynamic>[(-0.0013142373118349), (-0.0026236647854842), (-0.00042542017598193)],
  ],
  <dynamic>[
    554800,
    <dynamic>[22.599441488648, (-24.508879898306), (-14.484045731468)],
    <dynamic>[0.0025454108304806, 0.0014917058755191, (-0.00030243665086079)],
  ],
  <dynamic>[
    584000,
    <dynamic>[35.877864013014, 33.894226366071, (-0.224524636277)],
    <dynamic>[(-0.0012941245730845), 0.0014560427668319, 0.00084762160640137],
  ],
  <dynamic>[
    613200,
    <dynamic>[(-21.538149762417), 28.204068269761, 15.321973799534],
    <dynamic>[(-0.001731211740901), (-0.0021939631314577), (-0.0001631691327518)],
  ],
  <dynamic>[
    642400,
    <dynamic>[13.971521374415, (-28.339941764789), (-13.083792871886)],
    <dynamic>[0.0029334630526035, 0.00091860931752944, (-0.00059939422488627)],
  ],
  <dynamic>[
    671600,
    <dynamic>[39.526942044143, 28.93989736011, (-2.872799527539)],
    <dynamic>[(-0.0010068481658095), 0.001702113288809, 0.00083578230511981],
  ],
  <dynamic>[
    700800,
    <dynamic>[(-15.576200701394), 34.399412961275, 15.466033737854],
    <dynamic>[(-0.0020098814612884), (-0.0017191109825989), 0.000070414782780416],
  ],
  <dynamic>[
    730000,
    <dynamic>[4.24325283709, (-30.118201690825), (-10.707441231349)],
    <dynamic>[0.0031725847067411, 0.0001609846120227, (-0.00090672150593868)],
  ],
];
dynamic v3_astronomy_TerseVector = DartClass(
  "TerseVector",
  (dynamic self, List argv) {
    dynamic $x = arg(argv, 0);
    dynamic $y = arg(argv, 1);
    dynamic $z = arg(argv, 2);
    put(self, "x", $x);
    put(self, "y", $y);
    put(self, "z", $z);
    return absent;
  },
  <String, dynamic>{
    "clone": (dynamic self, List argv) {
      return construct(v3_astronomy_TerseVector, <dynamic>[get(self, "x"), get(self, "y"), get(self, "z")]);
      return absent;
    },
    "ToAstroVector": (dynamic self, List argv) {
      dynamic $t = arg(argv, 0);
      return construct(v3_astronomy_Vector, <dynamic>[get(self, "x"), get(self, "y"), get(self, "z"), $t]);
      return absent;
    },
    "quadrature": (dynamic self, List argv) {
      return plus(
        plus((get(self, "x") * get(self, "x")), (get(self, "y") * get(self, "y"))),
        (get(self, "z") * get(self, "z")),
      );
      return absent;
    },
    "add": (dynamic self, List argv) {
      dynamic $other = arg(argv, 0);
      return construct(v3_astronomy_TerseVector, <dynamic>[
        plus(get(self, "x"), get($other, "x")),
        plus(get(self, "y"), get($other, "y")),
        plus(get(self, "z"), get($other, "z")),
      ]);
      return absent;
    },
    "sub": (dynamic self, List argv) {
      dynamic $other = arg(argv, 0);
      return construct(v3_astronomy_TerseVector, <dynamic>[
        (get(self, "x") - get($other, "x")),
        (get(self, "y") - get($other, "y")),
        (get(self, "z") - get($other, "z")),
      ]);
      return absent;
    },
    "incr": (dynamic self, List argv) {
      dynamic $other = arg(argv, 0);
      put(self, "x", plus(get(self, "x"), get($other, "x")));
      put(self, "y", plus(get(self, "y"), get($other, "y")));
      put(self, "z", plus(get(self, "z"), get($other, "z")));
      return absent;
    },
    "decr": (dynamic self, List argv) {
      dynamic $other = arg(argv, 0);
      put(self, "x", (get(self, "x") - get($other, "x")));
      put(self, "y", (get(self, "y") - get($other, "y")));
      put(self, "z", (get(self, "z") - get($other, "z")));
      return absent;
    },
    "mul": (dynamic self, List argv) {
      dynamic $scalar = arg(argv, 0);
      return construct(v3_astronomy_TerseVector, <dynamic>[
        ($scalar * get(self, "x")),
        ($scalar * get(self, "y")),
        ($scalar * get(self, "z")),
      ]);
      return absent;
    },
    "div": (dynamic self, List argv) {
      dynamic $scalar = arg(argv, 0);
      return construct(v3_astronomy_TerseVector, <dynamic>[
        (get(self, "x") / $scalar),
        (get(self, "y") / $scalar),
        (get(self, "z") / $scalar),
      ]);
      return absent;
    },
    "mean": (dynamic self, List argv) {
      dynamic $other = arg(argv, 0);
      return construct(v3_astronomy_TerseVector, <dynamic>[
        (plus(get(self, "x"), get($other, "x")) / 2),
        (plus(get(self, "y"), get($other, "y")) / 2),
        (plus(get(self, "z"), get($other, "z")) / 2),
      ]);
      return absent;
    },
    "neg": (dynamic self, List argv) {
      return construct(v3_astronomy_TerseVector, <dynamic>[(-get(self, "x")), (-get(self, "y")), (-get(self, "z"))]);
      return absent;
    },
  },
  <String, dynamic>{
    "zero": (dynamic self, List argv) {
      return construct(v3_astronomy_TerseVector, <dynamic>[0, 0, 0]);
      return absent;
    },
  },
);
dynamic v3_astronomy_body_state_t = DartClass(
  "body_state_t",
  (dynamic self, List argv) {
    dynamic $tt = arg(argv, 0);
    dynamic $r = arg(argv, 1);
    dynamic $v = arg(argv, 2);
    put(self, "tt", $tt);
    put(self, "r", $r);
    put(self, "v", $v);
    return absent;
  },
  <String, dynamic>{
    "clone": (dynamic self, List argv) {
      return construct(v3_astronomy_body_state_t, <dynamic>[get(self, "tt"), get(self, "r"), get(self, "v")]);
      return absent;
    },
    "sub": (dynamic self, List argv) {
      dynamic $other = arg(argv, 0);
      return construct(v3_astronomy_body_state_t, <dynamic>[
        get(self, "tt"),
        invoke(get(self, "r"), "sub", <dynamic>[get($other, "r")]),
        invoke(get(self, "v"), "sub", <dynamic>[get($other, "v")]),
      ]);
      return absent;
    },
  },
  <String, dynamic>{},
);
dynamic v3_astronomy_BodyStateFromTable(dynamic self, List argv) {
  dynamic $entry = arg(argv, 0);
  final temp3 = valuesOf($entry).toList();
  dynamic $tt = arg(temp3, 0);
  final temp4 = valuesOf(arg(temp3, 1)).toList();
  dynamic $rx = arg(temp4, 0);
  dynamic $ry = arg(temp4, 1);
  dynamic $rz = arg(temp4, 2);
  final temp5 = valuesOf(arg(temp3, 2)).toList();
  dynamic $vx = arg(temp5, 0);
  dynamic $vy = arg(temp5, 1);
  dynamic $vz = arg(temp5, 2);
  return construct(v3_astronomy_body_state_t, <dynamic>[
    $tt,
    construct(v3_astronomy_TerseVector, <dynamic>[$rx, $ry, $rz]),
    construct(v3_astronomy_TerseVector, <dynamic>[$vx, $vy, $vz]),
  ]);
  return absent;
}

dynamic v3_astronomy_AdjustBarycenterPosVel(dynamic self, List argv) {
  dynamic $ssb = arg(argv, 0);
  dynamic $tt = arg(argv, 1);
  dynamic $body = arg(argv, 2);
  dynamic $planet_gm = arg(argv, 3);
  dynamic $shift = ($planet_gm / plus($planet_gm, v3_astronomy_SUN_GM));
  dynamic $planet = callFn(v3_astronomy_CalcVsopPosVel, <dynamic>[get(v3_astronomy_vsop, keyOf($body)), $tt]);
  invoke(get($ssb, "r"), "incr", <dynamic>[
    invoke(get($planet, "r"), "mul", <dynamic>[$shift]),
  ]);
  invoke(get($ssb, "v"), "incr", <dynamic>[
    invoke(get($planet, "v"), "mul", <dynamic>[$shift]),
  ]);
  return $planet;
  return absent;
}

dynamic v3_astronomy_AccelerationIncrement(dynamic self, List argv) {
  dynamic $small_pos = arg(argv, 0);
  dynamic $gm = arg(argv, 1);
  dynamic $major_pos = arg(argv, 2);
  dynamic $delta = invoke($major_pos, "sub", <dynamic>[$small_pos]);
  dynamic $r2 = invoke($delta, "quadrature", <dynamic>[]);
  return invoke($delta, "mul", <dynamic>[($gm / ($r2 * math.sqrt($r2)))]);
  return absent;
}

dynamic v3_astronomy_major_bodies_t = DartClass(
  "major_bodies_t",
  (dynamic self, List argv) {
    dynamic $tt = arg(argv, 0);
    dynamic $ssb = construct(v3_astronomy_body_state_t, <dynamic>[
      $tt,
      construct(v3_astronomy_TerseVector, <dynamic>[0, 0, 0]),
      construct(v3_astronomy_TerseVector, <dynamic>[0, 0, 0]),
    ]);
    put(
      self,
      "Jupiter",
      callFn(v3_astronomy_AdjustBarycenterPosVel, <dynamic>[
        $ssb,
        $tt,
        get(v3_astronomy_Body, "Jupiter"),
        v3_astronomy_JUPITER_GM,
      ]),
    );
    put(
      self,
      "Saturn",
      callFn(v3_astronomy_AdjustBarycenterPosVel, <dynamic>[
        $ssb,
        $tt,
        get(v3_astronomy_Body, "Saturn"),
        v3_astronomy_SATURN_GM,
      ]),
    );
    put(
      self,
      "Uranus",
      callFn(v3_astronomy_AdjustBarycenterPosVel, <dynamic>[
        $ssb,
        $tt,
        get(v3_astronomy_Body, "Uranus"),
        v3_astronomy_URANUS_GM,
      ]),
    );
    put(
      self,
      "Neptune",
      callFn(v3_astronomy_AdjustBarycenterPosVel, <dynamic>[
        $ssb,
        $tt,
        get(v3_astronomy_Body, "Neptune"),
        v3_astronomy_NEPTUNE_GM,
      ]),
    );
    invoke(get(get(self, "Jupiter"), "r"), "decr", <dynamic>[get($ssb, "r")]);
    invoke(get(get(self, "Jupiter"), "v"), "decr", <dynamic>[get($ssb, "v")]);
    invoke(get(get(self, "Saturn"), "r"), "decr", <dynamic>[get($ssb, "r")]);
    invoke(get(get(self, "Saturn"), "v"), "decr", <dynamic>[get($ssb, "v")]);
    invoke(get(get(self, "Uranus"), "r"), "decr", <dynamic>[get($ssb, "r")]);
    invoke(get(get(self, "Uranus"), "v"), "decr", <dynamic>[get($ssb, "v")]);
    invoke(get(get(self, "Neptune"), "r"), "decr", <dynamic>[get($ssb, "r")]);
    invoke(get(get(self, "Neptune"), "v"), "decr", <dynamic>[get($ssb, "v")]);
    put(
      self,
      "Sun",
      construct(v3_astronomy_body_state_t, <dynamic>[
        $tt,
        invoke(get($ssb, "r"), "mul", <dynamic>[(-1)]),
        invoke(get($ssb, "v"), "mul", <dynamic>[(-1)]),
      ]),
    );
    return absent;
  },
  <String, dynamic>{
    "Acceleration": (dynamic self, List argv) {
      dynamic $pos = arg(argv, 0);
      dynamic $acc = callFn(v3_astronomy_AccelerationIncrement, <dynamic>[
        $pos,
        v3_astronomy_SUN_GM,
        get(get(self, "Sun"), "r"),
      ]);
      invoke($acc, "incr", <dynamic>[
        callFn(v3_astronomy_AccelerationIncrement, <dynamic>[
          $pos,
          v3_astronomy_JUPITER_GM,
          get(get(self, "Jupiter"), "r"),
        ]),
      ]);
      invoke($acc, "incr", <dynamic>[
        callFn(v3_astronomy_AccelerationIncrement, <dynamic>[
          $pos,
          v3_astronomy_SATURN_GM,
          get(get(self, "Saturn"), "r"),
        ]),
      ]);
      invoke($acc, "incr", <dynamic>[
        callFn(v3_astronomy_AccelerationIncrement, <dynamic>[
          $pos,
          v3_astronomy_URANUS_GM,
          get(get(self, "Uranus"), "r"),
        ]),
      ]);
      invoke($acc, "incr", <dynamic>[
        callFn(v3_astronomy_AccelerationIncrement, <dynamic>[
          $pos,
          v3_astronomy_NEPTUNE_GM,
          get(get(self, "Neptune"), "r"),
        ]),
      ]);
      return $acc;
      return absent;
    },
  },
  <String, dynamic>{},
);
dynamic v3_astronomy_body_grav_calc_t = DartClass(
  "body_grav_calc_t",
  (dynamic self, List argv) {
    dynamic $tt = arg(argv, 0);
    dynamic $r = arg(argv, 1);
    dynamic $v = arg(argv, 2);
    dynamic $a = arg(argv, 3);
    put(self, "tt", $tt);
    put(self, "r", $r);
    put(self, "v", $v);
    put(self, "a", $a);
    return absent;
  },
  <String, dynamic>{
    "clone": (dynamic self, List argv) {
      return construct(v3_astronomy_body_grav_calc_t, <dynamic>[
        get(self, "tt"),
        invoke(get(self, "r"), "clone", <dynamic>[]),
        invoke(get(self, "v"), "clone", <dynamic>[]),
        invoke(get(self, "a"), "clone", <dynamic>[]),
      ]);
      return absent;
    },
  },
  <String, dynamic>{},
);
dynamic v3_astronomy_grav_sim_t = DartClass(
  "grav_sim_t",
  (dynamic self, List argv) {
    dynamic $bary = arg(argv, 0);
    dynamic $grav = arg(argv, 1);
    put(self, "bary", $bary);
    put(self, "grav", $grav);
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_UpdatePosition(dynamic self, List argv) {
  dynamic $dt = arg(argv, 0);
  dynamic $r = arg(argv, 1);
  dynamic $v = arg(argv, 2);
  dynamic $a = arg(argv, 3);
  return construct(v3_astronomy_TerseVector, <dynamic>[
    plus(get($r, "x"), ($dt * plus(get($v, "x"), (($dt * get($a, "x")) / 2)))),
    plus(get($r, "y"), ($dt * plus(get($v, "y"), (($dt * get($a, "y")) / 2)))),
    plus(get($r, "z"), ($dt * plus(get($v, "z"), (($dt * get($a, "z")) / 2)))),
  ]);
  return absent;
}

dynamic v3_astronomy_UpdateVelocity(dynamic self, List argv) {
  dynamic $dt = arg(argv, 0);
  dynamic $v = arg(argv, 1);
  dynamic $a = arg(argv, 2);
  return construct(v3_astronomy_TerseVector, <dynamic>[
    plus(get($v, "x"), ($dt * get($a, "x"))),
    plus(get($v, "y"), ($dt * get($a, "y"))),
    plus(get($v, "z"), ($dt * get($a, "z"))),
  ]);
  return absent;
}

dynamic v3_astronomy_GravSim(dynamic self, List argv) {
  dynamic $tt2 = arg(argv, 0);
  dynamic $calc1 = arg(argv, 1);
  dynamic $dt = ($tt2 - get($calc1, "tt"));
  dynamic $bary2 = construct(v3_astronomy_major_bodies_t, <dynamic>[$tt2]);
  dynamic $approx_pos = callFn(v3_astronomy_UpdatePosition, <dynamic>[
    $dt,
    get($calc1, "r"),
    get($calc1, "v"),
    get($calc1, "a"),
  ]);
  dynamic $mean_acc = invoke(invoke($bary2, "Acceleration", <dynamic>[$approx_pos]), "mean", <dynamic>[
    get($calc1, "a"),
  ]);
  dynamic $pos = callFn(v3_astronomy_UpdatePosition, <dynamic>[$dt, get($calc1, "r"), get($calc1, "v"), $mean_acc]);
  dynamic $vel = invoke(get($calc1, "v"), "add", <dynamic>[
    invoke($mean_acc, "mul", <dynamic>[$dt]),
  ]);
  dynamic $acc = invoke($bary2, "Acceleration", <dynamic>[$pos]);
  dynamic $grav = construct(v3_astronomy_body_grav_calc_t, <dynamic>[$tt2, $pos, $vel, $acc]);
  return construct(v3_astronomy_grav_sim_t, <dynamic>[$bary2, $grav]);
  return absent;
}

dynamic v3_astronomy_pluto_cache = <dynamic>[];
dynamic v3_astronomy_ClampIndex(dynamic self, List argv) {
  dynamic $frac = arg(argv, 0);
  dynamic $nsteps = arg(argv, 1);
  dynamic $index = invoke(mathClass, "floor", <dynamic>[$frac]);
  if (truth(relation($index, "<", 0))) {
    return 0;
  }
  if (truth(relation($index, ">=", $nsteps))) {
    return ($nsteps - 1);
  }
  return $index;
  return absent;
}

dynamic v3_astronomy_GravFromState(dynamic self, List argv) {
  dynamic $entry = arg(argv, 0);
  dynamic $state = callFn(v3_astronomy_BodyStateFromTable, <dynamic>[$entry]);
  dynamic $bary = construct(v3_astronomy_major_bodies_t, <dynamic>[get($state, "tt")]);
  dynamic $r = invoke(get($state, "r"), "add", <dynamic>[get(get($bary, "Sun"), "r")]);
  dynamic $v = invoke(get($state, "v"), "add", <dynamic>[get(get($bary, "Sun"), "v")]);
  dynamic $a = invoke($bary, "Acceleration", <dynamic>[$r]);
  dynamic $grav = construct(v3_astronomy_body_grav_calc_t, <dynamic>[get($state, "tt"), $r, $v, $a]);
  return construct(v3_astronomy_grav_sim_t, <dynamic>[$bary, $grav]);
  return absent;
}

dynamic v3_astronomy_GetSegment(dynamic self, List argv) {
  dynamic $cache = arg(argv, 0);
  dynamic $tt = arg(argv, 1);
  dynamic $t0 = get(get(v3_astronomy_PlutoStateTable, keyOf(0)), keyOf(0));
  if ((truth(relation($tt, "<", $t0)) ||
      truth(
        relation(
          $tt,
          ">",
          get(get(v3_astronomy_PlutoStateTable, keyOf((v3_astronomy_PLUTO_NUM_STATES - 1))), keyOf(0)),
        ),
      ))) {
    return null;
  }
  dynamic $seg_index = callFn(v3_astronomy_ClampIndex, <dynamic>[
    (($tt - $t0) / v3_astronomy_PLUTO_TIME_STEP),
    (v3_astronomy_PLUTO_NUM_STATES - 1),
  ]);
  if (!truth(get($cache, keyOf($seg_index)))) {
    dynamic $seg = put($cache, keyOf($seg_index), <dynamic>[]);
    put(
      $seg,
      keyOf(0),
      get(callFn(v3_astronomy_GravFromState, <dynamic>[get(v3_astronomy_PlutoStateTable, keyOf($seg_index))]), "grav"),
    );
    put(
      $seg,
      keyOf((v3_astronomy_PLUTO_NSTEPS - 1)),
      get(
        callFn(v3_astronomy_GravFromState, <dynamic>[get(v3_astronomy_PlutoStateTable, keyOf(plus($seg_index, 1)))]),
        "grav",
      ),
    );
    dynamic $i = absent;
    dynamic $step_tt = get(get($seg, keyOf(0)), "tt");
    {
      ($i = 1);
      for (; truth(relation($i, "<", (v3_astronomy_PLUTO_NSTEPS - 1))); (++$i)) {
        put(
          $seg,
          keyOf($i),
          get(
            callFn(v3_astronomy_GravSim, <dynamic>[
              ($step_tt = plus($step_tt, v3_astronomy_PLUTO_DT)),
              get($seg, keyOf(($i - 1))),
            ]),
            "grav",
          ),
        );
      }
    }
    ($step_tt = get(get($seg, keyOf((v3_astronomy_PLUTO_NSTEPS - 1))), "tt"));
    dynamic $reverse = <dynamic>[];
    put($reverse, keyOf((v3_astronomy_PLUTO_NSTEPS - 1)), get($seg, keyOf((v3_astronomy_PLUTO_NSTEPS - 1))));
    {
      ($i = (v3_astronomy_PLUTO_NSTEPS - 2));
      for (; truth(relation($i, ">", 0)); (--$i)) {
        put(
          $reverse,
          keyOf($i),
          get(
            callFn(v3_astronomy_GravSim, <dynamic>[
              ($step_tt = ($step_tt - v3_astronomy_PLUTO_DT)),
              get($reverse, keyOf(plus($i, 1))),
            ]),
            "grav",
          ),
        );
      }
    }
    {
      ($i = (v3_astronomy_PLUTO_NSTEPS - 2));
      for (; truth(relation($i, ">", 0)); (--$i)) {
        dynamic $ramp = ($i / (v3_astronomy_PLUTO_NSTEPS - 1));
        put(
          get($seg, keyOf($i)),
          "r",
          invoke(invoke(get(get($seg, keyOf($i)), "r"), "mul", <dynamic>[(1 - $ramp)]), "add", <dynamic>[
            invoke(get(get($reverse, keyOf($i)), "r"), "mul", <dynamic>[$ramp]),
          ]),
        );
        put(
          get($seg, keyOf($i)),
          "v",
          invoke(invoke(get(get($seg, keyOf($i)), "v"), "mul", <dynamic>[(1 - $ramp)]), "add", <dynamic>[
            invoke(get(get($reverse, keyOf($i)), "v"), "mul", <dynamic>[$ramp]),
          ]),
        );
        put(
          get($seg, keyOf($i)),
          "a",
          invoke(invoke(get(get($seg, keyOf($i)), "a"), "mul", <dynamic>[(1 - $ramp)]), "add", <dynamic>[
            invoke(get(get($reverse, keyOf($i)), "a"), "mul", <dynamic>[$ramp]),
          ]),
        );
      }
    }
  }
  return get($cache, keyOf($seg_index));
  return absent;
}

dynamic v3_astronomy_CalcPlutoOneWay(dynamic self, List argv) {
  dynamic $entry = arg(argv, 0);
  dynamic $target_tt = arg(argv, 1);
  dynamic $dt = arg(argv, 2);
  dynamic $sim = callFn(v3_astronomy_GravFromState, <dynamic>[$entry]);
  dynamic $n = invoke(mathClass, "ceil", <dynamic>[(($target_tt - get(get($sim, "grav"), "tt")) / $dt)]);
  {
    dynamic $i = 0;
    for (; truth(relation($i, "<", $n)); (++$i)) {
      ($sim = callFn(v3_astronomy_GravSim, <dynamic>[
        (truth((plus($i, 1) == $n)) ? $target_tt : plus(get(get($sim, "grav"), "tt"), $dt)),
        get($sim, "grav"),
      ]));
    }
  }
  return $sim;
  return absent;
}

dynamic v3_astronomy_CalcPluto(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $helio = arg(argv, 1);
  dynamic $r = absent;
  dynamic $v = absent;
  dynamic $bary = absent;
  dynamic $seg = callFn(v3_astronomy_GetSegment, <dynamic>[v3_astronomy_pluto_cache, get($time, "tt")]);
  if (!truth($seg)) {
    dynamic $sim = absent;
    if (truth(relation(get($time, "tt"), "<", get(get(v3_astronomy_PlutoStateTable, keyOf(0)), keyOf(0))))) {
      ($sim = callFn(v3_astronomy_CalcPlutoOneWay, <dynamic>[
        get(v3_astronomy_PlutoStateTable, keyOf(0)),
        get($time, "tt"),
        (-v3_astronomy_PLUTO_DT),
      ]));
    } else {
      ($sim = callFn(v3_astronomy_CalcPlutoOneWay, <dynamic>[
        get(v3_astronomy_PlutoStateTable, keyOf((v3_astronomy_PLUTO_NUM_STATES - 1))),
        get($time, "tt"),
        numberOf(v3_astronomy_PLUTO_DT),
      ]));
    }
    ($r = get(get($sim, "grav"), "r"));
    ($v = get(get($sim, "grav"), "v"));
    ($bary = get($sim, "bary"));
  } else {
    dynamic $left = callFn(v3_astronomy_ClampIndex, <dynamic>[
      ((get($time, "tt") - get(get($seg, keyOf(0)), "tt")) / v3_astronomy_PLUTO_DT),
      (v3_astronomy_PLUTO_NSTEPS - 1),
    ]);
    dynamic $s1 = get($seg, keyOf($left));
    dynamic $s2 = get($seg, keyOf(plus($left, 1)));
    dynamic $acc = invoke(get($s1, "a"), "mean", <dynamic>[get($s2, "a")]);
    dynamic $ra = callFn(v3_astronomy_UpdatePosition, <dynamic>[
      (get($time, "tt") - get($s1, "tt")),
      get($s1, "r"),
      get($s1, "v"),
      $acc,
    ]);
    dynamic $va = callFn(v3_astronomy_UpdateVelocity, <dynamic>[
      (get($time, "tt") - get($s1, "tt")),
      get($s1, "v"),
      $acc,
    ]);
    dynamic $rb = callFn(v3_astronomy_UpdatePosition, <dynamic>[
      (get($time, "tt") - get($s2, "tt")),
      get($s2, "r"),
      get($s2, "v"),
      $acc,
    ]);
    dynamic $vb = callFn(v3_astronomy_UpdateVelocity, <dynamic>[
      (get($time, "tt") - get($s2, "tt")),
      get($s2, "v"),
      $acc,
    ]);
    dynamic $ramp = ((get($time, "tt") - get($s1, "tt")) / v3_astronomy_PLUTO_DT);
    ($r = invoke(invoke($ra, "mul", <dynamic>[(1 - $ramp)]), "add", <dynamic>[
      invoke($rb, "mul", <dynamic>[$ramp]),
    ]));
    ($v = invoke(invoke($va, "mul", <dynamic>[(1 - $ramp)]), "add", <dynamic>[
      invoke($vb, "mul", <dynamic>[$ramp]),
    ]));
  }
  if (truth($helio)) {
    if (!truth($bary)) {
      ($bary = construct(v3_astronomy_major_bodies_t, <dynamic>[get($time, "tt")]));
    }
    ($r = invoke($r, "sub", <dynamic>[get(get($bary, "Sun"), "r")]));
    ($v = invoke($v, "sub", <dynamic>[get(get($bary, "Sun"), "v")]));
  }
  return construct(v3_astronomy_StateVector, <dynamic>[
    get($r, "x"),
    get($r, "y"),
    get($r, "z"),
    get($v, "x"),
    get($v, "y"),
    get($v, "z"),
    $time,
  ]);
  return absent;
}

dynamic v3_astronomy_Rotation_JUP_EQJ = construct(v3_astronomy_RotationMatrix, <dynamic>[
  <dynamic>[
    <dynamic>[0.999432765338654, (-0.0336771074697641), 0],
    <dynamic>[0.0303959428906285, 0.902057912352809, 0.430543388542295],
    <dynamic>[(-0.0144994559663353), (-0.430299169409101), 0.902569881273754],
  ],
]);
dynamic v3_astronomy_JupiterMoonModel = <dynamic>[
  <String, dynamic>{
    "mu": 2.82489428433814e-7,
    "al": <dynamic>[1.446213296021224, 3.5515522861824],
    "a": <dynamic>[
      <dynamic>[0.0028210960212903, 0, 0],
    ],
    "l": <dynamic>[
      <dynamic>[(-0.0001925258348666), 4.9369589722645, 0.01358483658305],
      <dynamic>[(-0.0000970803596076), 4.3188796477322, 0.01303413843243],
      <dynamic>[(-0.00008988174165), 1.9080016428617, 0.00305064867158],
      <dynamic>[(-0.0000553101050262), 1.4936156681569, 0.01293892891155],
    ],
    "z": <dynamic>[
      <dynamic>[0.0041510849668155, 4.089939635545, (-0.01290686414666)],
      <dynamic>[0.0006260521444113, 1.446188898627, 3.5515522949802],
      <dynamic>[0.0000352747346169, 2.1256287034578, 0.00012727416567],
    ],
    "zeta": <dynamic>[
      <dynamic>[0.0003142172466014, 2.7964219722923, (-0.002315096098)],
      <dynamic>[0.0000904169207946, 1.0477061879627, (-0.00056920638196)],
    ],
  },
  <String, dynamic>{
    "mu": 2.82483274392893e-7,
    "al": <dynamic>[(-0.3735263437471362), 1.76932271112347],
    "a": <dynamic>[
      <dynamic>[0.0044871037804314, 0, 0],
      <dynamic>[4.324367498e-7, 1.819645606291, 1.7822295777568],
    ],
    "l": <dynamic>[
      <dynamic>[0.0008576433172936, 4.3188693178264, 0.01303413830805],
      <dynamic>[0.0004549582875086, 1.4936531751079, 0.01293892881962],
      <dynamic>[0.0003248939825174, 1.8196494533458, 1.7822295777568],
      <dynamic>[(-0.0003074250079334), 4.9377037005911, 0.01358483286724],
      <dynamic>[0.0001982386144784, 1.907986905476, 0.00305101212869],
      <dynamic>[0.0001834063551804, 2.1402853388529, 0.00145009789338],
      <dynamic>[(-0.0001434383188452), 5.622214036663, 0.89111478887838],
      <dynamic>[(-0.0000771939140944), 4.300272437235, 2.6733443704266],
    ],
    "z": <dynamic>[
      <dynamic>[(-0.0093589104136341), 4.0899396509039, (-0.01290686414666)],
      <dynamic>[0.0002988994545555, 5.9097265185595, 1.7693227079462],
      <dynamic>[0.000213903639035, 2.1256289300016, 0.00012727418407],
      <dynamic>[0.0001980963564781, 2.743516829265, 0.00067797343009],
      <dynamic>[0.0001210388158965, 5.5839943711203, 0.0000320566149],
      <dynamic>[0.0000837042048393, 1.6094538368039, (-0.90402165808846)],
      <dynamic>[0.0000823525166369, 1.4461887708689, 3.5515522949802],
    ],
    "zeta": <dynamic>[
      <dynamic>[0.0040404917832303, 1.0477063169425, (-0.0005692064054)],
      <dynamic>[0.0002200421034564, 3.3368857864364, (-0.00012491307307)],
      <dynamic>[0.0001662544744719, 2.4134862374711, 0],
      <dynamic>[0.0000590282470983, 5.9719930968366, (-0.00003056160225)],
    ],
  },
  <String, dynamic>{
    "mu": 2.82498184184723e-7,
    "al": <dynamic>[0.2874089391143348, 0.878207923589328],
    "a": <dynamic>[
      <dynamic>[0.0071566594572575, 0, 0],
      <dynamic>[0.000001393029911, 1.1586745884981, 2.6733443704266],
    ],
    "l": <dynamic>[
      <dynamic>[0.0002310797886226, 2.1402987195942, 0.00145009784384],
      <dynamic>[(-0.0001828635964118), 4.3188672736968, 0.01303413828263],
      <dynamic>[0.0001512378778204, 4.9373102372298, 0.01358483481252],
      <dynamic>[(-0.0001163720969778), 4.300265986149, 2.6733443704266],
      <dynamic>[(-0.0000955478069846), 1.4936612842567, 0.01293892879857],
      <dynamic>[0.0000815246854464, 5.6222137132535, 0.89111478887838],
      <dynamic>[(-0.0000801219679602), 1.2995922951532, 1.0034433456729],
      <dynamic>[(-0.0000607017260182), 0.64978769669238, 0.50172167043264],
    ],
    "z": <dynamic>[
      <dynamic>[0.0014289811307319, 2.1256295942739, 0.00012727413029],
      <dynamic>[0.000771093122676, 5.5836330003496, 0.0000320643411],
      <dynamic>[0.0005925911780766, 4.0899396636448, (-0.01290686414666)],
      <dynamic>[0.0002045597496146, 5.2713683670372, (-0.12523544076106)],
      <dynamic>[0.0001785118648258, 0.28743156721063, 0.8782079244252],
      <dynamic>[0.0001131999784893, 1.4462127277818, 3.5515522949802],
      <dynamic>[(-0.000065877816921), 2.2702423990985, (-1.7951364394537)],
      <dynamic>[0.0000497058888328, 5.9096792204858, 1.7693227129285],
    ],
    "zeta": <dynamic>[
      <dynamic>[0.0015932721570848, 3.3368862796665, (-0.00012491307058)],
      <dynamic>[0.0008533093128905, 2.4133881688166, 0],
      <dynamic>[0.0003513347911037, 5.9720789850127, (-0.00003056101771)],
      <dynamic>[(-0.0001441929255483), 1.0477061764435, (-0.00056920632124)],
    ],
  },
  <String, dynamic>{
    "mu": 2.82492144889909e-7,
    "al": <dynamic>[(-0.3620341291375704), 0.376486233433828],
    "a": <dynamic>[
      <dynamic>[0.0125879701715314, 0, 0],
      <dynamic>[0.000003595204947, 0.64965776007116, 0.50172168165034],
      <dynamic>[0.0000027580210652, 1.808423578151, 3.1750660413359],
    ],
    "l": <dynamic>[
      <dynamic>[0.0005586040123824, 2.1404207189815, 0.00145009793231],
      <dynamic>[(-0.0003805813868176), 2.7358844897853, 0.00002972965062],
      <dynamic>[0.0002205152863262, 0.649796525964, 0.5017216724358],
      <dynamic>[0.0001877895151158, 1.8084787604005, 3.1750660413359],
      <dynamic>[0.0000766916975242, 6.2720114319755, 1.3928364636651],
      <dynamic>[0.0000747056855106, 1.2995916202344, 1.0034433456729],
    ],
    "z": <dynamic>[
      <dynamic>[0.0073755808467977, 5.5836071576084, 0.00003206509914],
      <dynamic>[0.0002065924169942, 5.9209831565786, 0.37648624194703],
      <dynamic>[0.0001589869764021, 0.28744006242623, 0.8782079244252],
      <dynamic>[(-0.0001561131605348), 2.1257397865089, 0.00012727441285],
      <dynamic>[0.0001486043380971, 1.4462134301023, 3.5515522949802],
      <dynamic>[0.0000635073108731, 5.9096803285954, 1.7693227129285],
      <dynamic>[0.0000599351698525, 4.1125517584798, (-2.7985797954589)],
      <dynamic>[0.0000540660842731, 5.5390350845569, 0.00286834082283],
      <dynamic>[(-0.0000489596900866), 4.6218149483338, (-0.62695712529519)],
    ],
    "zeta": <dynamic>[
      <dynamic>[0.0038422977898495, 2.4133922085557, 0],
      <dynamic>[0.0022453891791894, 5.9721736773277, (-0.00003056125525)],
      <dynamic>[(-0.0002604479450559), 3.3368746306409, (-0.00012491309972)],
      <dynamic>[0.000033211214323, 5.5604137742337, 0.00290037688507],
    ],
  },
];
dynamic v3_astronomy_JupiterMoonsInfo = DartClass(
  "JupiterMoonsInfo",
  (dynamic self, List argv) {
    dynamic $io = arg(argv, 0);
    dynamic $europa = arg(argv, 1);
    dynamic $ganymede = arg(argv, 2);
    dynamic $callisto = arg(argv, 3);
    put(self, "io", $io);
    put(self, "europa", $europa);
    put(self, "ganymede", $ganymede);
    put(self, "callisto", $callisto);
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_JupiterMoon_elem2pv(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $mu = arg(argv, 1);
  dynamic $elem = arg(argv, 2);
  dynamic $A = get($elem, keyOf(0));
  dynamic $AL = get($elem, keyOf(1));
  dynamic $K = get($elem, keyOf(2));
  dynamic $H = get($elem, keyOf(3));
  dynamic $Q = get($elem, keyOf(4));
  dynamic $P = get($elem, keyOf(5));
  dynamic $AN = math.sqrt(($mu / (($A * $A) * $A)));
  dynamic $CE = absent;
  dynamic $SE = absent;
  dynamic $DE = absent;
  dynamic $EE = (plus($AL, ($K * orbitSin($AL))) - ($H * orbitCos($AL)));
  do {
    ($CE = orbitCos($EE));
    ($SE = orbitSin($EE));
    ($DE = ((plus(($AL - $EE), ($K * $SE)) - ($H * $CE)) / ((1 - ($K * $CE)) - ($H * $SE))));
    ($EE = plus($EE, $DE));
  } while (truth(relation(invoke(mathClass, "abs", <dynamic>[$DE]), ">=", 1e-12)));
  ($CE = orbitCos($EE));
  ($SE = orbitSin($EE));
  dynamic $DLE = (($H * $CE) - ($K * $SE));
  dynamic $RSAM1 = (((-$K) * $CE) - ($H * $SE));
  dynamic $ASR = (1 / plus(1, $RSAM1));
  dynamic $PHI = math.sqrt(((1 - ($K * $K)) - ($H * $H)));
  dynamic $PSI = (1 / plus(1, $PHI));
  dynamic $X1 = ($A * (($CE - $K) - (($PSI * $H) * $DLE)));
  dynamic $Y1 = ($A * plus(($SE - $H), (($PSI * $K) * $DLE)));
  dynamic $VX1 = ((($AN * $ASR) * $A) * ((-$SE) - (($PSI * $H) * $RSAM1)));
  dynamic $VY1 = ((($AN * $ASR) * $A) * plus(numberOf($CE), (($PSI * $K) * $RSAM1)));
  dynamic $F2 = (2 * math.sqrt(((1 - ($Q * $Q)) - ($P * $P))));
  dynamic $P2 = (1 - ((2 * $P) * $P));
  dynamic $Q2 = (1 - ((2 * $Q) * $Q));
  dynamic $PQ = ((2 * $P) * $Q);
  return construct(v3_astronomy_StateVector, <dynamic>[
    plus(($X1 * $P2), ($Y1 * $PQ)),
    plus(($X1 * $PQ), ($Y1 * $Q2)),
    ((($Q * $Y1) - ($X1 * $P)) * $F2),
    plus(($VX1 * $P2), ($VY1 * $PQ)),
    plus(($VX1 * $PQ), ($VY1 * $Q2)),
    ((($Q * $VY1) - ($VX1 * $P)) * $F2),
    $time,
  ]);
  return absent;
}

dynamic v3_astronomy_CalcJupiterMoon(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $m = arg(argv, 1);
  dynamic $t = plus(get($time, "tt"), 18262.5);
  dynamic $elem = <dynamic>[0, plus(get(get($m, "al"), keyOf(0)), ($t * get(get($m, "al"), keyOf(1)))), 0, 0, 0, 0];
  for (final loop6 in valuesOf(get($m, "a"))) {
    final temp7 = valuesOf(loop6).toList();
    dynamic $amplitude = arg(temp7, 0);
    dynamic $phase = arg(temp7, 1);
    dynamic $frequency = arg(temp7, 2);
    {
      put($elem, keyOf(0), plus(get($elem, keyOf(0)), ($amplitude * orbitCos(plus($phase, ($t * $frequency))))));
    }
  }
  for (final loop8 in valuesOf(get($m, "l"))) {
    final temp9 = valuesOf(loop8).toList();
    dynamic $amplitude = arg(temp9, 0);
    dynamic $phase = arg(temp9, 1);
    dynamic $frequency = arg(temp9, 2);
    {
      put($elem, keyOf(1), plus(get($elem, keyOf(1)), ($amplitude * orbitSin(plus($phase, ($t * $frequency))))));
    }
  }
  put($elem, keyOf(1), remainder(get($elem, keyOf(1)), v3_astronomy_PI2));
  if (truth(relation(get($elem, keyOf(1)), "<", 0))) {
    put($elem, keyOf(1), plus(get($elem, keyOf(1)), v3_astronomy_PI2));
  }
  for (final loop10 in valuesOf(get($m, "z"))) {
    final temp11 = valuesOf(loop10).toList();
    dynamic $amplitude = arg(temp11, 0);
    dynamic $phase = arg(temp11, 1);
    dynamic $frequency = arg(temp11, 2);
    {
      dynamic $arg = plus($phase, ($t * $frequency));
      put($elem, keyOf(2), plus(get($elem, keyOf(2)), ($amplitude * orbitCos($arg))));
      put($elem, keyOf(3), plus(get($elem, keyOf(3)), ($amplitude * orbitSin($arg))));
    }
  }
  for (final loop12 in valuesOf(get($m, "zeta"))) {
    final temp13 = valuesOf(loop12).toList();
    dynamic $amplitude = arg(temp13, 0);
    dynamic $phase = arg(temp13, 1);
    dynamic $frequency = arg(temp13, 2);
    {
      dynamic $arg = plus($phase, ($t * $frequency));
      put($elem, keyOf(4), plus(get($elem, keyOf(4)), ($amplitude * orbitCos($arg))));
      put($elem, keyOf(5), plus(get($elem, keyOf(5)), ($amplitude * orbitSin($arg))));
    }
  }
  dynamic $state = callFn(v3_astronomy_JupiterMoon_elem2pv, <dynamic>[$time, get($m, "mu"), $elem]);
  return callFn(v3_astronomy_RotateState, <dynamic>[v3_astronomy_Rotation_JUP_EQJ, $state]);
  return absent;
}

dynamic v3_astronomy_JupiterMoons(dynamic self, List argv) {
  dynamic $date = arg(argv, 0);
  dynamic $time = construct(v3_astronomy_AstroTime, <dynamic>[$date]);
  return construct(v3_astronomy_JupiterMoonsInfo, <dynamic>[
    callFn(v3_astronomy_CalcJupiterMoon, <dynamic>[$time, get(v3_astronomy_JupiterMoonModel, keyOf(0))]),
    callFn(v3_astronomy_CalcJupiterMoon, <dynamic>[$time, get(v3_astronomy_JupiterMoonModel, keyOf(1))]),
    callFn(v3_astronomy_CalcJupiterMoon, <dynamic>[$time, get(v3_astronomy_JupiterMoonModel, keyOf(2))]),
    callFn(v3_astronomy_CalcJupiterMoon, <dynamic>[$time, get(v3_astronomy_JupiterMoonModel, keyOf(3))]),
  ]);
  return absent;
}

dynamic v3_astronomy_HelioVector(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $date = arg(argv, 1);
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
  if (truth(hasKey(v3_astronomy_vsop, $body))) {
    return callFn(v3_astronomy_CalcVsop, <dynamic>[get(v3_astronomy_vsop, keyOf($body)), $time]);
  }
  if (truth(($body == get(v3_astronomy_Body, "Pluto")))) {
    dynamic $p = callFn(v3_astronomy_CalcPluto, <dynamic>[$time, true]);
    return construct(v3_astronomy_Vector, <dynamic>[get($p, "x"), get($p, "y"), get($p, "z"), $time]);
  }
  if (truth(($body == get(v3_astronomy_Body, "Sun")))) {
    return construct(v3_astronomy_Vector, <dynamic>[0, 0, 0, $time]);
  }
  if (truth(($body == get(v3_astronomy_Body, "Moon")))) {
    dynamic $e = callFn(v3_astronomy_CalcVsop, <dynamic>[get(v3_astronomy_vsop, "Earth"), $time]);
    dynamic $m = callFn(v3_astronomy_GeoMoon, <dynamic>[$time]);
    return construct(v3_astronomy_Vector, <dynamic>[
      plus(get($e, "x"), get($m, "x")),
      plus(get($e, "y"), get($m, "y")),
      plus(get($e, "z"), get($m, "z")),
      $time,
    ]);
  }
  if (truth(($body == get(v3_astronomy_Body, "EMB")))) {
    dynamic $e = callFn(v3_astronomy_CalcVsop, <dynamic>[get(v3_astronomy_vsop, "Earth"), $time]);
    dynamic $m = callFn(v3_astronomy_GeoMoon, <dynamic>[$time]);
    dynamic $denom = plus(1, v3_astronomy_EARTH_MOON_MASS_RATIO);
    return construct(v3_astronomy_Vector, <dynamic>[
      plus(get($e, "x"), (get($m, "x") / $denom)),
      plus(get($e, "y"), (get($m, "y") / $denom)),
      plus(get($e, "z"), (get($m, "z") / $denom)),
      $time,
    ]);
  }
  if (truth(($body == get(v3_astronomy_Body, "SSB")))) {
    return callFn(v3_astronomy_CalcSolarSystemBarycenter, <dynamic>[$time]);
  }
  dynamic $star = callFn(v3_astronomy_UserDefinedStar, <dynamic>[$body]);
  if (truth($star)) {
    dynamic $sphere = construct(v3_astronomy_Spherical, <dynamic>[
      get($star, "dec"),
      (15 * get($star, "ra")),
      get($star, "dist"),
    ]);
    return callFn(v3_astronomy_VectorFromSphere, <dynamic>[$sphere, $time]);
  }
  throw ["HelioVector: Unknown body \"", textOf($body), "\""].join();
  return absent;
}

dynamic v3_astronomy_HelioDistance(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $date = arg(argv, 1);
  dynamic $star = callFn(v3_astronomy_UserDefinedStar, <dynamic>[$body]);
  if (truth($star)) {
    return get($star, "dist");
  }
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
  if (truth(hasKey(v3_astronomy_vsop, $body))) {
    return callFn(v3_astronomy_VsopFormula, <dynamic>[
      get(get(v3_astronomy_vsop, keyOf($body)), keyOf(v3_astronomy_RAD_INDEX)),
      (get($time, "tt") / v3_astronomy_DAYS_PER_MILLENNIUM),
      false,
    ]);
  }
  return invoke(callFn(v3_astronomy_HelioVector, <dynamic>[$body, $time]), "Length", <dynamic>[]);
  return absent;
}

dynamic v3_astronomy_CorrectLightTravel(dynamic self, List argv) {
  dynamic $func = arg(argv, 0);
  dynamic $time = arg(argv, 1);
  dynamic $ltime = $time;
  dynamic $dt = 0;
  {
    dynamic $iter = 0;
    for (; truth(relation($iter, "<", 10)); (++$iter)) {
      dynamic $pos = callFn($func, <dynamic>[$ltime]);
      dynamic $lt = (invoke($pos, "Length", <dynamic>[]) / v3_astronomy_C_AUDAY);
      if (truth(relation($lt, ">", 1))) {
        throw ["Object is too distant for light-travel solver."].join();
      }
      dynamic $ltime2 = invoke($time, "AddDays", <dynamic>[(-$lt)]);
      ($dt = invoke(mathClass, "abs", <dynamic>[(get($ltime2, "tt") - get($ltime, "tt"))]));
      if (truth(relation($dt, "<", 1e-9))) {
        return $pos;
      }
      ($ltime = $ltime2);
    }
  }
  throw ["Light-travel time solver did not converge: dt = ", textOf($dt), ""].join();
  return absent;
}

dynamic v3_astronomy_BodyPosition = DartClass(
  "BodyPosition",
  (dynamic self, List argv) {
    dynamic $observerBody = arg(argv, 0);
    dynamic $targetBody = arg(argv, 1);
    dynamic $aberration = arg(argv, 2);
    dynamic $observerPos = arg(argv, 3);
    put(self, "observerBody", $observerBody);
    put(self, "targetBody", $targetBody);
    put(self, "aberration", $aberration);
    put(self, "observerPos", $observerPos);
    return absent;
  },
  <String, dynamic>{
    "Position": (dynamic self, List argv) {
      dynamic $time = arg(argv, 0);
      if (truth(get(self, "aberration"))) {
        put(self, "observerPos", callFn(v3_astronomy_HelioVector, <dynamic>[get(self, "observerBody"), $time]));
      } else {}
      dynamic $targetPos = callFn(v3_astronomy_HelioVector, <dynamic>[get(self, "targetBody"), $time]);
      return construct(v3_astronomy_Vector, <dynamic>[
        (get($targetPos, "x") - get(get(self, "observerPos"), "x")),
        (get($targetPos, "y") - get(get(self, "observerPos"), "y")),
        (get($targetPos, "z") - get(get(self, "observerPos"), "z")),
        $time,
      ]);
      return absent;
    },
  },
  <String, dynamic>{},
);
dynamic v3_astronomy_BackdatePosition(dynamic self, List argv) {
  dynamic $date = arg(argv, 0);
  dynamic $observerBody = arg(argv, 1);
  dynamic $targetBody = arg(argv, 2);
  dynamic $aberration = arg(argv, 3);
  callFn(v3_astronomy_VerifyBoolean, <dynamic>[$aberration]);
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
  if (truth(callFn(v3_astronomy_UserDefinedStar, <dynamic>[$targetBody]))) {
    dynamic $tvec = callFn(v3_astronomy_HelioVector, <dynamic>[$targetBody, $time]);
    if (truth($aberration)) {
      dynamic $ostate = callFn(v3_astronomy_HelioState, <dynamic>[$observerBody, $time]);
      dynamic $rvec = construct(v3_astronomy_Vector, <dynamic>[
        (get($tvec, "x") - get($ostate, "x")),
        (get($tvec, "y") - get($ostate, "y")),
        (get($tvec, "z") - get($ostate, "z")),
        $time,
      ]);
      dynamic $s = (v3_astronomy_C_AUDAY / invoke($rvec, "Length", <dynamic>[]));
      return construct(v3_astronomy_Vector, <dynamic>[
        plus(get($rvec, "x"), (get($ostate, "vx") / $s)),
        plus(get($rvec, "y"), (get($ostate, "vy") / $s)),
        plus(get($rvec, "z"), (get($ostate, "vz") / $s)),
        $time,
      ]);
    }
    dynamic $ovec = callFn(v3_astronomy_HelioVector, <dynamic>[$observerBody, $time]);
    return construct(v3_astronomy_Vector, <dynamic>[
      (get($tvec, "x") - get($ovec, "x")),
      (get($tvec, "y") - get($ovec, "y")),
      (get($tvec, "z") - get($ovec, "z")),
      $time,
    ]);
  }
  dynamic $observerPos = absent;
  if (truth($aberration)) {
    ($observerPos = construct(v3_astronomy_Vector, <dynamic>[0, 0, 0, $time]));
  } else {
    ($observerPos = callFn(v3_astronomy_HelioVector, <dynamic>[$observerBody, $time]));
  }
  dynamic $bpos = construct(v3_astronomy_BodyPosition, <dynamic>[
    $observerBody,
    $targetBody,
    $aberration,
    $observerPos,
  ]);
  return callFn(v3_astronomy_CorrectLightTravel, <dynamic>[
    (dynamic self, List argv) {
      dynamic $t = arg(argv, 0);
      return invoke($bpos, "Position", <dynamic>[$t]);
    },
    $time,
  ]);
  return absent;
}

dynamic v3_astronomy_GeoVectorRaw(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $date = arg(argv, 1);
  dynamic $aberration = arg(argv, 2);
  callFn(v3_astronomy_VerifyBoolean, <dynamic>[$aberration]);
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
  switch ($body) {
    case "Earth":
      {
        return construct(v3_astronomy_Vector, <dynamic>[0, 0, 0, $time]);
      }
    case "Moon":
      {
        return callFn(v3_astronomy_GeoMoon, <dynamic>[$time]);
      }
    default:
      {
        dynamic $vec = callFn(v3_astronomy_BackdatePosition, <dynamic>[
          $time,
          get(v3_astronomy_Body, "Earth"),
          $body,
          $aberration,
        ]);
        put($vec, "t", $time);
        return $vec;
      }
  }
  return absent;
}

dynamic v3_astronomy_GeoVector(dynamic self, List a) => cachedPosition(v3_astronomy_GeoVectorRaw, a);
dynamic v3_astronomy_ExportState(dynamic self, List argv) {
  dynamic $terse = arg(argv, 0);
  dynamic $time = arg(argv, 1);
  return construct(v3_astronomy_StateVector, <dynamic>[
    get(get($terse, "r"), "x"),
    get(get($terse, "r"), "y"),
    get(get($terse, "r"), "z"),
    get(get($terse, "v"), "x"),
    get(get($terse, "v"), "y"),
    get(get($terse, "v"), "z"),
    $time,
  ]);
  return absent;
}

dynamic v3_astronomy_BaryState(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $date = arg(argv, 1);
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
  if (truth(($body == get(v3_astronomy_Body, "SSB")))) {
    return construct(v3_astronomy_StateVector, <dynamic>[0, 0, 0, 0, 0, 0, $time]);
  }
  if (truth(($body == get(v3_astronomy_Body, "Pluto")))) {
    return callFn(v3_astronomy_CalcPluto, <dynamic>[$time, false]);
  }
  dynamic $bary = construct(v3_astronomy_major_bodies_t, <dynamic>[get($time, "tt")]);
  switch ($body) {
    case "Sun":
      {
        return callFn(v3_astronomy_ExportState, <dynamic>[get($bary, "Sun"), $time]);
      }
    case "Jupiter":
      {
        return callFn(v3_astronomy_ExportState, <dynamic>[get($bary, "Jupiter"), $time]);
      }
    case "Saturn":
      {
        return callFn(v3_astronomy_ExportState, <dynamic>[get($bary, "Saturn"), $time]);
      }
    case "Uranus":
      {
        return callFn(v3_astronomy_ExportState, <dynamic>[get($bary, "Uranus"), $time]);
      }
    case "Neptune":
      {
        return callFn(v3_astronomy_ExportState, <dynamic>[get($bary, "Neptune"), $time]);
      }
    case "Moon":
    case "EMB":
      {
        dynamic $earth = callFn(v3_astronomy_CalcVsopPosVel, <dynamic>[
          get(v3_astronomy_vsop, keyOf(get(v3_astronomy_Body, "Earth"))),
          get($time, "tt"),
        ]);
        dynamic $state = (truth(($body == get(v3_astronomy_Body, "Moon")))
            ? callFn(v3_astronomy_GeoMoonState, <dynamic>[$time])
            : callFn(v3_astronomy_GeoEmbState, <dynamic>[$time]));
        return construct(v3_astronomy_StateVector, <dynamic>[
          plus(plus(get($state, "x"), get(get(get($bary, "Sun"), "r"), "x")), get(get($earth, "r"), "x")),
          plus(plus(get($state, "y"), get(get(get($bary, "Sun"), "r"), "y")), get(get($earth, "r"), "y")),
          plus(plus(get($state, "z"), get(get(get($bary, "Sun"), "r"), "z")), get(get($earth, "r"), "z")),
          plus(plus(get($state, "vx"), get(get(get($bary, "Sun"), "v"), "x")), get(get($earth, "v"), "x")),
          plus(plus(get($state, "vy"), get(get(get($bary, "Sun"), "v"), "y")), get(get($earth, "v"), "y")),
          plus(plus(get($state, "vz"), get(get(get($bary, "Sun"), "v"), "z")), get(get($earth, "v"), "z")),
          $time,
        ]);
      }
  }
  if (truth(hasKey(v3_astronomy_vsop, $body))) {
    dynamic $planet = callFn(v3_astronomy_CalcVsopPosVel, <dynamic>[
      get(v3_astronomy_vsop, keyOf($body)),
      get($time, "tt"),
    ]);
    return construct(v3_astronomy_StateVector, <dynamic>[
      plus(get(get(get($bary, "Sun"), "r"), "x"), get(get($planet, "r"), "x")),
      plus(get(get(get($bary, "Sun"), "r"), "y"), get(get($planet, "r"), "y")),
      plus(get(get(get($bary, "Sun"), "r"), "z"), get(get($planet, "r"), "z")),
      plus(get(get(get($bary, "Sun"), "v"), "x"), get(get($planet, "v"), "x")),
      plus(get(get(get($bary, "Sun"), "v"), "y"), get(get($planet, "v"), "y")),
      plus(get(get(get($bary, "Sun"), "v"), "z"), get(get($planet, "v"), "z")),
      $time,
    ]);
  }
  throw ["BaryState: Unsupported body \"", textOf($body), "\""].join();
  return absent;
}

dynamic v3_astronomy_HelioState(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $date = arg(argv, 1);
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
  switch ($body) {
    case "Sun":
      {
        return construct(v3_astronomy_StateVector, <dynamic>[0, 0, 0, 0, 0, 0, $time]);
      }
    case "SSB":
      {
        dynamic $bary = construct(v3_astronomy_major_bodies_t, <dynamic>[get($time, "tt")]);
        return construct(v3_astronomy_StateVector, <dynamic>[
          (-get(get(get($bary, "Sun"), "r"), "x")),
          (-get(get(get($bary, "Sun"), "r"), "y")),
          (-get(get(get($bary, "Sun"), "r"), "z")),
          (-get(get(get($bary, "Sun"), "v"), "x")),
          (-get(get(get($bary, "Sun"), "v"), "y")),
          (-get(get(get($bary, "Sun"), "v"), "z")),
          $time,
        ]);
      }
    case "Mercury":
    case "Venus":
    case "Earth":
    case "Mars":
    case "Jupiter":
    case "Saturn":
    case "Uranus":
    case "Neptune":
      {
        dynamic $planet = callFn(v3_astronomy_CalcVsopPosVel, <dynamic>[
          get(v3_astronomy_vsop, keyOf($body)),
          get($time, "tt"),
        ]);
        return callFn(v3_astronomy_ExportState, <dynamic>[$planet, $time]);
      }
    case "Pluto":
      {
        return callFn(v3_astronomy_CalcPluto, <dynamic>[$time, true]);
      }
    case "Moon":
    case "EMB":
      {
        dynamic $earth = callFn(v3_astronomy_CalcVsopPosVel, <dynamic>[
          get(v3_astronomy_vsop, "Earth"),
          get($time, "tt"),
        ]);
        dynamic $state = (truth(equalLoose($body, get(v3_astronomy_Body, "Moon")))
            ? callFn(v3_astronomy_GeoMoonState, <dynamic>[$time])
            : callFn(v3_astronomy_GeoEmbState, <dynamic>[$time]));
        return construct(v3_astronomy_StateVector, <dynamic>[
          plus(get($state, "x"), get(get($earth, "r"), "x")),
          plus(get($state, "y"), get(get($earth, "r"), "y")),
          plus(get($state, "z"), get(get($earth, "r"), "z")),
          plus(get($state, "vx"), get(get($earth, "v"), "x")),
          plus(get($state, "vy"), get(get($earth, "v"), "y")),
          plus(get($state, "vz"), get(get($earth, "v"), "z")),
          $time,
        ]);
      }
    default:
      {
        if (truth(callFn(v3_astronomy_UserDefinedStar, <dynamic>[$body]))) {
          dynamic $vec = callFn(v3_astronomy_HelioVector, <dynamic>[$body, $time]);
          return construct(v3_astronomy_StateVector, <dynamic>[
            get($vec, "x"),
            get($vec, "y"),
            get($vec, "z"),
            0,
            0,
            0,
            $time,
          ]);
        }
        throw ["HelioState: Unsupported body \"", textOf($body), "\""].join();
      }
  }
  return absent;
}

dynamic v3_astronomy_QuadInterp(dynamic self, List argv) {
  dynamic $tm = arg(argv, 0);
  dynamic $dt = arg(argv, 1);
  dynamic $fa = arg(argv, 2);
  dynamic $fm = arg(argv, 3);
  dynamic $fb = arg(argv, 4);
  dynamic $Q = ((plus($fb, $fa) / 2) - $fm);
  dynamic $R = (($fb - $fa) / 2);
  dynamic $S = $fm;
  dynamic $x = absent;
  if (truth(equalLoose($Q, 0))) {
    if (truth(equalLoose($R, 0))) {
      return null;
    }
    ($x = ((-$S) / $R));
    if ((truth(relation($x, "<", (-1))) || truth(relation($x, ">", numberOf(1))))) {
      return null;
    }
  } else {
    dynamic $u = (($R * $R) - ((4 * $Q) * $S));
    if (truth(relation($u, "<=", 0))) {
      return null;
    }
    dynamic $ru = math.sqrt($u);
    dynamic $x1 = (plus((-$R), $ru) / (2 * $Q));
    dynamic $x2 = (((-$R) - $ru) / (2 * $Q));
    if ((truth(relation((-1), "<=", $x1)) && truth(relation($x1, "<=", numberOf(1))))) {
      if ((truth(relation((-1), "<=", $x2)) && truth(relation($x2, "<=", numberOf(1))))) {
        return null;
      }
      ($x = $x1);
    } else {
      if ((truth(relation((-1), "<=", $x2)) && truth(relation($x2, "<=", numberOf(1))))) {
        ($x = $x2);
      } else {
        return null;
      }
    }
  }
  dynamic $t = plus($tm, ($x * $dt));
  dynamic $df_dt = (plus(((2 * $Q) * $x), $R) / $dt);
  return <String, dynamic>{"t": $t, "df_dt": $df_dt};
  return absent;
}

dynamic v3_astronomy_Search(dynamic self, List argv) {
  dynamic $f = arg(argv, 0);
  dynamic $t1 = arg(argv, 1);
  dynamic $t2 = arg(argv, 2);
  dynamic $options = arg(argv, 3);
  dynamic $dt_tolerance_seconds = callFn(v3_astronomy_VerifyNumber, <dynamic>[
    either(both($options, () => get($options, "dt_tolerance_seconds")), () => 1),
  ]);
  dynamic $dt_days = invoke(mathClass, "abs", <dynamic>[($dt_tolerance_seconds / v3_astronomy_SECONDS_PER_DAY)]);
  dynamic $f1 = either(both($options, () => get($options, "init_f1")), () => callFn($f, <dynamic>[$t1]));
  dynamic $f2 = either(both($options, () => get($options, "init_f2")), () => callFn($f, <dynamic>[$t2]));
  dynamic $fmid = double.nan;
  dynamic $iter = 0;
  dynamic $iter_limit = either(both($options, () => get($options, "iter_limit")), () => 20);
  dynamic $calc_fmid = true;
  while (truth(true)) {
    if (truth(relation((++$iter), ">", $iter_limit))) {
      throw ["Excessive iteration in Search()"].join();
    }
    dynamic $tmid = callFn(v3_astronomy_InterpolateTime, <dynamic>[$t1, $t2, 0.5]);
    dynamic $dt = (get($tmid, "ut") - get($t1, "ut"));
    if (truth(relation(invoke(mathClass, "abs", <dynamic>[$dt]), "<", $dt_days))) {
      return $tmid;
    }
    if (truth($calc_fmid)) {
      ($fmid = callFn($f, <dynamic>[$tmid]));
    } else {
      ($calc_fmid = true);
    }
    dynamic $q = callFn(v3_astronomy_QuadInterp, <dynamic>[
      get($tmid, "ut"),
      (get($t2, "ut") - get($tmid, "ut")),
      $f1,
      $fmid,
      $f2,
    ]);
    if (truth($q)) {
      dynamic $tq = callFn(v3_astronomy_MakeTime, <dynamic>[get($q, "t")]);
      dynamic $fq = callFn($f, <dynamic>[$tq]);
      if (truth((get($q, "df_dt") != 0))) {
        if (truth(relation(invoke(mathClass, "abs", <dynamic>[($fq / get($q, "df_dt"))]), "<", $dt_days))) {
          return $tq;
        }
        dynamic $dt_guess = (1.2 * invoke(mathClass, "abs", <dynamic>[($fq / get($q, "df_dt"))]));
        if (truth(relation($dt_guess, "<", ($dt / 10)))) {
          dynamic $tleft = invoke($tq, "AddDays", <dynamic>[(-$dt_guess)]);
          dynamic $tright = invoke($tq, "AddDays", <dynamic>[numberOf($dt_guess)]);
          if (truth(relation(((get($tleft, "ut") - get($t1, "ut")) * (get($tleft, "ut") - get($t2, "ut"))), "<", 0))) {
            if (truth(
              relation(((get($tright, "ut") - get($t1, "ut")) * (get($tright, "ut") - get($t2, "ut"))), "<", 0),
            )) {
              dynamic $fleft = callFn($f, <dynamic>[$tleft]);
              dynamic $fright = callFn($f, <dynamic>[$tright]);
              if ((truth(relation($fleft, "<", 0)) && truth(relation($fright, ">=", 0)))) {
                ($f1 = $fleft);
                ($f2 = $fright);
                ($t1 = $tleft);
                ($t2 = $tright);
                ($fmid = $fq);
                ($calc_fmid = false);
                continue;
              }
            }
          }
        }
      }
    }
    if ((truth(relation($f1, "<", 0)) && truth(relation($fmid, ">=", 0)))) {
      ($t2 = $tmid);
      ($f2 = $fmid);
      continue;
    }
    if ((truth(relation($fmid, "<", 0)) && truth(relation($f2, ">=", 0)))) {
      ($t1 = $tmid);
      ($f1 = $fmid);
      continue;
    }
    return null;
  }
  return absent;
}

dynamic v3_astronomy_LongitudeOffset(dynamic self, List argv) {
  dynamic $diff = arg(argv, 0);
  dynamic $offset = $diff;
  while (truth(relation($offset, "<=", (-180)))) {
    ($offset = plus($offset, 360));
  }
  while (truth(relation($offset, ">", 180))) {
    ($offset = ($offset - 360));
  }
  return $offset;
  return absent;
}

dynamic v3_astronomy_NormalizeLongitude(dynamic self, List argv) {
  dynamic $lon = arg(argv, 0);
  while (truth(relation($lon, "<", 0))) {
    ($lon = plus($lon, 360));
  }
  while (truth(relation($lon, ">=", 360))) {
    ($lon = ($lon - 360));
  }
  return $lon;
  return absent;
}

dynamic v3_astronomy_SearchSunLongitude(dynamic self, List argv) {
  dynamic $targetLon = arg(argv, 0);
  dynamic $dateStart = arg(argv, 1);
  dynamic $limitDays = arg(argv, 2);
  dynamic $sun_offset(dynamic self, List argv) {
    dynamic $t = arg(argv, 0);
    dynamic $pos = callFn(v3_astronomy_SunPosition, <dynamic>[$t]);
    return callFn(v3_astronomy_LongitudeOffset, <dynamic>[(get($pos, "elon") - $targetLon)]);
    return absent;
  }

  callFn(v3_astronomy_VerifyNumber, <dynamic>[$targetLon]);
  callFn(v3_astronomy_VerifyNumber, <dynamic>[$limitDays]);
  dynamic $t1 = callFn(v3_astronomy_MakeTime, <dynamic>[$dateStart]);
  dynamic $t2 = invoke($t1, "AddDays", <dynamic>[$limitDays]);
  return callFn(v3_astronomy_Search, <dynamic>[
    $sun_offset,
    $t1,
    $t2,
    <String, dynamic>{"dt_tolerance_seconds": 0.01},
  ]);
  return absent;
}

dynamic v3_astronomy_PairLongitude(dynamic self, List argv) {
  dynamic $body1 = arg(argv, 0);
  dynamic $body2 = arg(argv, 1);
  dynamic $date = arg(argv, 2);
  if ((truth(($body1 == get(v3_astronomy_Body, "Earth"))) || truth(($body2 == get(v3_astronomy_Body, "Earth"))))) {
    throw "The Earth does not have a longitude as seen from itself.";
  }
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
  dynamic $vector1 = callFn(v3_astronomy_GeoVector, <dynamic>[$body1, $time, false]);
  dynamic $eclip1 = callFn(v3_astronomy_Ecliptic, <dynamic>[$vector1]);
  dynamic $vector2 = callFn(v3_astronomy_GeoVector, <dynamic>[$body2, $time, false]);
  dynamic $eclip2 = callFn(v3_astronomy_Ecliptic, <dynamic>[$vector2]);
  return callFn(v3_astronomy_NormalizeLongitude, <dynamic>[(get($eclip1, "elon") - get($eclip2, "elon"))]);
  return absent;
}

dynamic v3_astronomy_AngleFromSun(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $date = arg(argv, 1);
  if (truth(equalLoose($body, get(v3_astronomy_Body, "Earth")))) {
    throw "The Earth does not have an angle as seen from itself.";
  }
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
  dynamic $sv = callFn(v3_astronomy_GeoVector, <dynamic>[get(v3_astronomy_Body, "Sun"), $time, true]);
  dynamic $bv = callFn(v3_astronomy_GeoVector, <dynamic>[$body, $time, true]);
  dynamic $angle = callFn(v3_astronomy_AngleBetween, <dynamic>[$sv, $bv]);
  return $angle;
  return absent;
}

dynamic v3_astronomy_EclipticLongitude(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $date = arg(argv, 1);
  if (truth(($body == get(v3_astronomy_Body, "Sun")))) {
    throw "Cannot calculate heliocentric longitude of the Sun.";
  }
  dynamic $hv = callFn(v3_astronomy_HelioVector, <dynamic>[$body, $date]);
  dynamic $eclip = callFn(v3_astronomy_Ecliptic, <dynamic>[$hv]);
  return get($eclip, "elon");
  return absent;
}

dynamic v3_astronomy_VisualMagnitude(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $phase = arg(argv, 1);
  dynamic $helio_dist = arg(argv, 2);
  dynamic $geo_dist = arg(argv, 3);
  dynamic $c0 = absent;
  dynamic $c1 = 0;
  dynamic $c2 = 0;
  dynamic $c3 = 0;
  switch ($body) {
    case "Mercury":
      {
        ($c0 = (-0.6));
        ($c1 = numberOf(4.98));
        ($c2 = (-4.88));
        ($c3 = numberOf(3.02));
        break;
      }
    case "Venus":
      {
        if (truth(relation($phase, "<", 163.6))) {
          ($c0 = (-4.47));
          ($c1 = numberOf(1.03));
          ($c2 = numberOf(0.57));
          ($c3 = numberOf(0.13));
        } else {
          ($c0 = 0.98);
          ($c1 = (-1.02));
        }
        break;
      }
    case "Mars":
      {
        ($c0 = (-1.52));
        ($c1 = numberOf(1.6));
        break;
      }
    case "Jupiter":
      {
        ($c0 = (-9.4));
        ($c1 = numberOf(0.5));
        break;
      }
    case "Uranus":
      {
        ($c0 = (-7.19));
        ($c1 = numberOf(0.25));
        break;
      }
    case "Neptune":
      {
        ($c0 = (-6.87));
        break;
      }
    case "Pluto":
      {
        ($c0 = (-1));
        ($c1 = numberOf(4));
        break;
      }
    default:
      {
        throw ["VisualMagnitude: unsupported body ", textOf($body), ""].join();
      }
  }
  dynamic $x = ($phase / 100);
  dynamic $mag = plus($c0, ($x * plus($c1, ($x * plus($c2, ($x * $c3))))));
  ($mag = plus($mag, (5 * invoke(mathClass, "log10", <dynamic>[($helio_dist * $geo_dist)]))));
  return $mag;
  return absent;
}

dynamic v3_astronomy_SaturnMagnitude(dynamic self, List argv) {
  dynamic $phase = arg(argv, 0);
  dynamic $helio_dist = arg(argv, 1);
  dynamic $geo_dist = arg(argv, 2);
  dynamic $gc = arg(argv, 3);
  dynamic $time = arg(argv, 4);
  dynamic $eclip = callFn(v3_astronomy_Ecliptic, <dynamic>[$gc]);
  dynamic $ir = (v3_astronomy_DEG2RAD * 28.06);
  dynamic $Nr = (v3_astronomy_DEG2RAD * plus(169.51, (0.0000382 * get($time, "tt"))));
  dynamic $lat = (v3_astronomy_DEG2RAD * get($eclip, "elat"));
  dynamic $lon = (v3_astronomy_DEG2RAD * get($eclip, "elon"));
  dynamic $tilt = math.asin(
    ((orbitSin($lat) * orbitCos($ir)) - ((orbitCos($lat) * orbitSin($ir)) * orbitSin(($lon - $Nr)))),
  );
  dynamic $sin_tilt = orbitSin(invoke(mathClass, "abs", <dynamic>[$tilt]));
  dynamic $mag = plus((-9), (0.044 * $phase));
  ($mag = plus($mag, ($sin_tilt * plus((-2.6), (1.2 * $sin_tilt)))));
  ($mag = plus($mag, (5 * invoke(mathClass, "log10", <dynamic>[($helio_dist * $geo_dist)]))));
  return <String, dynamic>{"mag": $mag, "ring_tilt": (v3_astronomy_RAD2DEG * $tilt)};
  return absent;
}

dynamic v3_astronomy_MoonMagnitude(dynamic self, List argv) {
  dynamic $phase = arg(argv, 0);
  dynamic $helio_dist = arg(argv, 1);
  dynamic $geo_dist = arg(argv, 2);
  dynamic $rad = ($phase * v3_astronomy_DEG2RAD);
  dynamic $rad2 = ($rad * $rad);
  dynamic $rad4 = ($rad2 * $rad2);
  dynamic $mag = plus(plus((-12.717), (1.49 * invoke(mathClass, "abs", <dynamic>[$rad]))), (0.0431 * $rad4));
  dynamic $moon_mean_distance_au = (385000.6 / v3_astronomy_KM_PER_AU);
  dynamic $geo_au = ($geo_dist / $moon_mean_distance_au);
  ($mag = plus($mag, (5 * invoke(mathClass, "log10", <dynamic>[($helio_dist * $geo_au)]))));
  return $mag;
  return absent;
}

dynamic v3_astronomy_IlluminationInfo = DartClass(
  "IlluminationInfo",
  (dynamic self, List argv) {
    dynamic $time = arg(argv, 0);
    dynamic $mag = arg(argv, 1);
    dynamic $phase_angle = arg(argv, 2);
    dynamic $helio_dist = arg(argv, 3);
    dynamic $geo_dist = arg(argv, 4);
    dynamic $gc = arg(argv, 5);
    dynamic $hc = arg(argv, 6);
    dynamic $ring_tilt = arg(argv, 7);
    put(self, "time", $time);
    put(self, "mag", $mag);
    put(self, "phase_angle", $phase_angle);
    put(self, "helio_dist", $helio_dist);
    put(self, "geo_dist", $geo_dist);
    put(self, "gc", $gc);
    put(self, "hc", $hc);
    put(self, "ring_tilt", $ring_tilt);
    put(self, "phase_fraction", (plus(1, orbitCos((v3_astronomy_DEG2RAD * $phase_angle))) / 2));
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_Illumination(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $date = arg(argv, 1);
  if (truth(($body == get(v3_astronomy_Body, "Earth")))) {
    throw ["The illumination of the Earth is not defined."].join();
  }
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
  dynamic $earth = callFn(v3_astronomy_CalcVsop, <dynamic>[get(v3_astronomy_vsop, "Earth"), $time]);
  dynamic $phase = absent;
  dynamic $hc = absent;
  dynamic $gc = absent;
  dynamic $mag = absent;
  if (truth(($body == get(v3_astronomy_Body, "Sun")))) {
    ($gc = construct(v3_astronomy_Vector, <dynamic>[
      (-get($earth, "x")),
      (-get($earth, "y")),
      (-get($earth, "z")),
      $time,
    ]));
    ($hc = construct(v3_astronomy_Vector, <dynamic>[0, 0, 0, $time]));
    ($phase = 0);
  } else {
    if (truth(($body == get(v3_astronomy_Body, "Moon")))) {
      ($gc = callFn(v3_astronomy_GeoMoon, <dynamic>[$time]));
      ($hc = construct(v3_astronomy_Vector, <dynamic>[
        plus(get($earth, "x"), get($gc, "x")),
        plus(get($earth, "y"), get($gc, "y")),
        plus(get($earth, "z"), get($gc, "z")),
        $time,
      ]));
    } else {
      ($hc = callFn(v3_astronomy_HelioVector, <dynamic>[$body, $date]));
      ($gc = construct(v3_astronomy_Vector, <dynamic>[
        (get($hc, "x") - get($earth, "x")),
        (get($hc, "y") - get($earth, "y")),
        (get($hc, "z") - get($earth, "z")),
        $time,
      ]));
    }
    ($phase = callFn(v3_astronomy_AngleBetween, <dynamic>[$gc, $hc]));
  }
  dynamic $geo_dist = invoke($gc, "Length", <dynamic>[]);
  dynamic $helio_dist = invoke($hc, "Length", <dynamic>[]);
  dynamic $ring_tilt = absent;
  if (truth(($body == get(v3_astronomy_Body, "Sun")))) {
    ($mag = plus(v3_astronomy_SUN_MAG_1AU, (5 * invoke(mathClass, "log10", <dynamic>[$geo_dist]))));
  } else {
    if (truth(($body == get(v3_astronomy_Body, "Moon")))) {
      ($mag = callFn(v3_astronomy_MoonMagnitude, <dynamic>[$phase, $helio_dist, $geo_dist]));
    } else {
      if (truth(($body == get(v3_astronomy_Body, "Saturn")))) {
        dynamic $saturn = callFn(v3_astronomy_SaturnMagnitude, <dynamic>[$phase, $helio_dist, $geo_dist, $gc, $time]);
        ($mag = get($saturn, "mag"));
        ($ring_tilt = get($saturn, "ring_tilt"));
      } else {
        ($mag = callFn(v3_astronomy_VisualMagnitude, <dynamic>[$body, $phase, $helio_dist, $geo_dist]));
      }
    }
  }
  return construct(v3_astronomy_IlluminationInfo, <dynamic>[
    $time,
    $mag,
    $phase,
    $helio_dist,
    $geo_dist,
    $gc,
    $hc,
    $ring_tilt,
  ]);
  return absent;
}

dynamic v3_astronomy_SynodicPeriod(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  if (truth(($body == get(v3_astronomy_Body, "Earth")))) {
    throw "The Earth does not have a synodic period as seen from itself.";
  }
  if (truth(($body == get(v3_astronomy_Body, "Moon")))) {
    return v3_astronomy_MEAN_SYNODIC_MONTH;
  }
  dynamic $planet = get(v3_astronomy_Planet, keyOf($body));
  if (!truth($planet)) {
    throw ["Not a valid planet name: ", textOf($body), ""].join();
  }
  dynamic $Te = get(get(v3_astronomy_Planet, "Earth"), "OrbitalPeriod");
  dynamic $Tp = get($planet, "OrbitalPeriod");
  dynamic $synodicPeriod = invoke(mathClass, "abs", <dynamic>[($Te / (($Te / $Tp) - 1))]);
  return $synodicPeriod;
  return absent;
}

dynamic v3_astronomy_SearchRelativeLongitude(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $targetRelLon = arg(argv, 1);
  dynamic $startDate = arg(argv, 2);
  callFn(v3_astronomy_VerifyNumber, <dynamic>[$targetRelLon]);
  dynamic $planet = get(v3_astronomy_Planet, keyOf($body));
  if (!truth($planet)) {
    throw ["Cannot search relative longitude because body is not a planet: ", textOf($body), ""].join();
  }
  if (truth(($body == get(v3_astronomy_Body, "Earth")))) {
    throw "Cannot search relative longitude for the Earth (it is always 0)";
  }
  dynamic $direction =
      (truth(relation(get($planet, "OrbitalPeriod"), ">", get(get(v3_astronomy_Planet, "Earth"), "OrbitalPeriod")))
      ? numberOf(1)
      : (-1));
  dynamic $offset(dynamic self, List argv) {
    dynamic $t = arg(argv, 0);
    dynamic $plon = callFn(v3_astronomy_EclipticLongitude, <dynamic>[$body, $t]);
    dynamic $elon = callFn(v3_astronomy_EclipticLongitude, <dynamic>[get(v3_astronomy_Body, "Earth"), $t]);
    dynamic $diff = ($direction * ($elon - $plon));
    return callFn(v3_astronomy_LongitudeOffset, <dynamic>[($diff - $targetRelLon)]);
    return absent;
  }

  dynamic $syn = callFn(v3_astronomy_SynodicPeriod, <dynamic>[$body]);
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$startDate]);
  dynamic $error_angle = callFn($offset, <dynamic>[$time]);
  if (truth(relation($error_angle, ">", 0))) {
    ($error_angle = ($error_angle - 360));
  }
  {
    dynamic $iter = 0;
    for (; truth(relation($iter, "<", 100)); (++$iter)) {
      dynamic $day_adjust = (((-$error_angle) / 360) * $syn);
      ($time = invoke($time, "AddDays", <dynamic>[$day_adjust]));
      if (truth(relation((invoke(mathClass, "abs", <dynamic>[$day_adjust]) * v3_astronomy_SECONDS_PER_DAY), "<", 1))) {
        return $time;
      }
      dynamic $prev_angle = $error_angle;
      ($error_angle = callFn($offset, <dynamic>[$time]));
      if (truth(relation(invoke(mathClass, "abs", <dynamic>[$prev_angle]), "<", 30))) {
        if (truth(($prev_angle != $error_angle))) {
          dynamic $ratio = ($prev_angle / ($prev_angle - $error_angle));
          if ((truth(relation($ratio, ">", 0.5)) && truth(relation($ratio, "<", 2)))) {
            ($syn = ($syn * $ratio));
          }
        }
      }
    }
  }
  throw [
    "Relative longitude search failed to converge for ",
    textOf($body),
    " near ",
    textOf(invoke($time, "toString", <dynamic>[])),
    " (error_angle = ",
    textOf($error_angle),
    ").",
  ].join();
  return absent;
}

dynamic v3_astronomy_MoonPhase(dynamic self, List argv) {
  dynamic $date = arg(argv, 0);
  return callFn(v3_astronomy_PairLongitude, <dynamic>[
    get(v3_astronomy_Body, "Moon"),
    get(v3_astronomy_Body, "Sun"),
    $date,
  ]);
  return absent;
}

dynamic v3_astronomy_SearchMoonPhase(dynamic self, List argv) {
  dynamic $targetLon = arg(argv, 0);
  dynamic $dateStart = arg(argv, 1);
  dynamic $limitDays = arg(argv, 2);
  dynamic $moon_offset(dynamic self, List argv) {
    dynamic $t = arg(argv, 0);
    dynamic $mlon = callFn(v3_astronomy_MoonPhase, <dynamic>[$t]);
    return callFn(v3_astronomy_LongitudeOffset, <dynamic>[($mlon - $targetLon)]);
    return absent;
  }

  callFn(v3_astronomy_VerifyNumber, <dynamic>[$targetLon]);
  callFn(v3_astronomy_VerifyNumber, <dynamic>[$limitDays]);
  dynamic $uncertainty = 1.5;
  dynamic $ta = callFn(v3_astronomy_MakeTime, <dynamic>[$dateStart]);
  dynamic $ya = callFn($moon_offset, <dynamic>[$ta]);
  dynamic $est_dt = absent;
  dynamic $dt1 = absent;
  dynamic $dt2 = absent;
  if (truth(relation($limitDays, "<", 0))) {
    if (truth(relation($ya, "<", 0))) {
      ($ya = plus($ya, 360));
    }
    ($est_dt = ((-(v3_astronomy_MEAN_SYNODIC_MONTH * $ya)) / 360));
    ($dt2 = plus($est_dt, $uncertainty));
    if (truth(relation($dt2, "<", $limitDays))) {
      return null;
    }
    ($dt1 = invoke(mathClass, "max", <dynamic>[$limitDays, ($est_dt - $uncertainty)]));
  } else {
    if (truth(relation($ya, ">", 0))) {
      ($ya = ($ya - 360));
    }
    ($est_dt = ((-(v3_astronomy_MEAN_SYNODIC_MONTH * $ya)) / 360));
    ($dt1 = ($est_dt - $uncertainty));
    if (truth(relation($dt1, ">", $limitDays))) {
      return null;
    }
    ($dt2 = invoke(mathClass, "min", <dynamic>[$limitDays, plus($est_dt, $uncertainty)]));
  }
  dynamic $t1 = invoke($ta, "AddDays", <dynamic>[$dt1]);
  dynamic $t2 = invoke($ta, "AddDays", <dynamic>[$dt2]);
  return callFn(v3_astronomy_Search, <dynamic>[
    $moon_offset,
    $t1,
    $t2,
    <String, dynamic>{"dt_tolerance_seconds": 0.1},
  ]);
  return absent;
}

dynamic v3_astronomy_MoonQuarter = DartClass(
  "MoonQuarter",
  (dynamic self, List argv) {
    dynamic $quarter = arg(argv, 0);
    dynamic $time = arg(argv, 1);
    put(self, "quarter", $quarter);
    put(self, "time", $time);
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_SearchMoonQuarter(dynamic self, List argv) {
  dynamic $dateStart = arg(argv, 0);
  dynamic $phaseStart = callFn(v3_astronomy_MoonPhase, <dynamic>[$dateStart]);
  dynamic $quarterStart = invoke(mathClass, "floor", <dynamic>[($phaseStart / 90)]);
  dynamic $quarter = remainder(plus($quarterStart, 1), 4);
  dynamic $time = callFn(v3_astronomy_SearchMoonPhase, <dynamic>[(90 * $quarter), $dateStart, 10]);
  if (!truth($time)) {
    throw "Cannot find moon quarter";
  }
  return construct(v3_astronomy_MoonQuarter, <dynamic>[$quarter, $time]);
  return absent;
}

dynamic v3_astronomy_NextMoonQuarter(dynamic self, List argv) {
  dynamic $mq = arg(argv, 0);
  dynamic $date = construct(dateFn, <dynamic>[
    plus(invoke(get(get($mq, "time"), "date"), "getTime", <dynamic>[]), (6 * v3_astronomy_MILLIS_PER_DAY)),
  ]);
  return callFn(v3_astronomy_SearchMoonQuarter, <dynamic>[$date]);
  return absent;
}

dynamic v3_astronomy_AtmosphereInfo = DartClass(
  "AtmosphereInfo",
  (dynamic self, List argv) {
    dynamic $pressure = arg(argv, 0);
    dynamic $temperature = arg(argv, 1);
    dynamic $density = arg(argv, 2);
    put(self, "pressure", $pressure);
    put(self, "temperature", $temperature);
    put(self, "density", $density);
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_Atmosphere(dynamic self, List argv) {
  dynamic $elevationMeters = arg(argv, 0);
  dynamic $P0 = 101325;
  dynamic $T0 = 288.15;
  dynamic $T1 = 216.65;
  if (((!truth(invoke(numberFn, "isFinite", <dynamic>[$elevationMeters])) ||
          truth(relation($elevationMeters, "<", (-500)))) ||
      truth(relation($elevationMeters, ">", 100000)))) {
    throw ["Invalid elevation: ", textOf($elevationMeters), ""].join();
  }
  dynamic $temperature = absent;
  dynamic $pressure = absent;
  if (truth(relation($elevationMeters, "<=", 11000))) {
    ($temperature = ($T0 - (0.0065 * $elevationMeters)));
    ($pressure = ($P0 * math.pow(($T0 / $temperature), (-5.25577))));
  } else {
    if (truth(relation($elevationMeters, "<=", 20000))) {
      ($temperature = $T1);
      ($pressure = (22632 * math.exp(((-0.00015768832) * ($elevationMeters - 11000)))));
    } else {
      ($temperature = plus($T1, (0.001 * ($elevationMeters - 20000))));
      ($pressure = (5474.87 * math.pow(($T1 / $temperature), 34.16319)));
    }
  }
  dynamic $density = (($pressure / $temperature) / ($P0 / $T0));
  return construct(v3_astronomy_AtmosphereInfo, <dynamic>[$pressure, $temperature, $density]);
  return absent;
}

dynamic v3_astronomy_HorizonDipAngle(dynamic self, List argv) {
  dynamic $observer = arg(argv, 0);
  dynamic $metersAboveGround = arg(argv, 1);
  dynamic $phi = (get($observer, "latitude") * v3_astronomy_DEG2RAD);
  dynamic $sinphi = orbitSin($phi);
  dynamic $cosphi = orbitCos($phi);
  dynamic $c = (1 / invoke(mathClass, "hypot", <dynamic>[$cosphi, ($sinphi * v3_astronomy_EARTH_FLATTENING)]));
  dynamic $s = ($c * (v3_astronomy_EARTH_FLATTENING * v3_astronomy_EARTH_FLATTENING));
  dynamic $ht_km = ((get($observer, "height") - $metersAboveGround) / 1000);
  dynamic $ach = plus((v3_astronomy_EARTH_EQUATORIAL_RADIUS_KM * $c), $ht_km);
  dynamic $ash = plus((v3_astronomy_EARTH_EQUATORIAL_RADIUS_KM * $s), $ht_km);
  dynamic $radius_m = (1000 * invoke(mathClass, "hypot", <dynamic>[($ach * $cosphi), ($ash * $sinphi)]));
  dynamic $k =
      (0.175 *
      math.pow((1 - ((0.0065 / 283.15) * (get($observer, "height") - ((2 / 3) * $metersAboveGround)))), 3.256));
  return (v3_astronomy_RAD2DEG * (-(math.sqrt((((2 * (1 - $k)) * $metersAboveGround) / $radius_m)) / (1 - $k))));
  return absent;
}

dynamic v3_astronomy_BodyRadiusAu(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  switch ($body) {
    case "Sun":
      {
        return v3_astronomy_SUN_RADIUS_AU;
      }
    case "Moon":
      {
        return v3_astronomy_MOON_EQUATORIAL_RADIUS_AU;
      }
    default:
      {
        return 0;
      }
  }
  return absent;
}

dynamic v3_astronomy_SearchRiseSet(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $observer = arg(argv, 1);
  dynamic $direction = arg(argv, 2);
  dynamic $dateStart = arg(argv, 3);
  dynamic $limitDays = arg(argv, 4);
  dynamic $metersAboveGround = defaultValue(arg(argv, 5), () => 0);
  if ((!truth(invoke(numberFn, "isFinite", <dynamic>[$metersAboveGround])) ||
      truth(relation($metersAboveGround, "<", 0)))) {
    throw ["Invalid value for metersAboveGround: ", textOf($metersAboveGround), ""].join();
  }
  dynamic $body_radius_au = callFn(v3_astronomy_BodyRadiusAu, <dynamic>[$body]);
  dynamic $atmos = callFn(v3_astronomy_Atmosphere, <dynamic>[(get($observer, "height") - $metersAboveGround)]);
  dynamic $dip = callFn(v3_astronomy_HorizonDipAngle, <dynamic>[$observer, $metersAboveGround]);
  dynamic $altitude = ($dip - (v3_astronomy_REFRACTION_NEAR_HORIZON * get($atmos, "density")));
  return callFn(v3_astronomy_InternalSearchAltitude, <dynamic>[
    $body,
    $observer,
    $direction,
    $dateStart,
    $limitDays,
    $body_radius_au,
    $altitude,
  ]);
  return absent;
}

dynamic v3_astronomy_SearchAltitude(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $observer = arg(argv, 1);
  dynamic $direction = arg(argv, 2);
  dynamic $dateStart = arg(argv, 3);
  dynamic $limitDays = arg(argv, 4);
  dynamic $altitude = arg(argv, 5);
  if (((!truth(invoke(numberFn, "isFinite", <dynamic>[$altitude])) || truth(relation($altitude, "<", (-90)))) ||
      truth(relation($altitude, ">", numberOf(90))))) {
    throw ["Invalid altitude angle: ", textOf($altitude), ""].join();
  }
  return callFn(v3_astronomy_InternalSearchAltitude, <dynamic>[
    $body,
    $observer,
    $direction,
    $dateStart,
    $limitDays,
    0,
    $altitude,
  ]);
  return absent;
}

dynamic v3_astronomy_AscentInfo = DartClass(
  "AscentInfo",
  (dynamic self, List argv) {
    dynamic $tx = arg(argv, 0);
    dynamic $ty = arg(argv, 1);
    dynamic $ax = arg(argv, 2);
    dynamic $ay = arg(argv, 3);
    put(self, "tx", $tx);
    put(self, "ty", $ty);
    put(self, "ax", $ax);
    put(self, "ay", $ay);
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_FindAscent(dynamic self, List argv) {
  dynamic $depth = arg(argv, 0);
  dynamic $altdiff = arg(argv, 1);
  dynamic $max_deriv_alt = arg(argv, 2);
  dynamic $t1 = arg(argv, 3);
  dynamic $t2 = arg(argv, 4);
  dynamic $a1 = arg(argv, 5);
  dynamic $a2 = arg(argv, 6);
  if ((truth(relation($a1, "<", 0)) && truth(relation($a2, ">=", 0)))) {
    return construct(v3_astronomy_AscentInfo, <dynamic>[$t1, $t2, $a1, $a2]);
  }
  if ((truth(relation($a1, ">=", 0)) && truth(relation($a2, "<", 0)))) {
    return null;
  }
  if (truth(relation($depth, ">", 17))) {
    throw ["Excessive recursion in rise/set ascent search."].join();
  }
  dynamic $dt = (get($t2, "ut") - get($t1, "ut"));
  if (truth(relation(($dt * v3_astronomy_SECONDS_PER_DAY), "<", 1))) {
    return null;
  }
  dynamic $da = invoke(mathClass, "min", <dynamic>[
    invoke(mathClass, "abs", <dynamic>[$a1]),
    invoke(mathClass, "abs", <dynamic>[$a2]),
  ]);
  if (truth(relation($da, ">", ($max_deriv_alt * ($dt / 2))))) {
    return null;
  }
  dynamic $tmid = construct(v3_astronomy_AstroTime, <dynamic>[(plus(get($t1, "ut"), get($t2, "ut")) / 2)]);
  dynamic $amid = callFn($altdiff, <dynamic>[$tmid]);
  return either(
    callFn(v3_astronomy_FindAscent, <dynamic>[plus(1, $depth), $altdiff, $max_deriv_alt, $t1, $tmid, $a1, $amid]),
    () => callFn(v3_astronomy_FindAscent, <dynamic>[plus(1, $depth), $altdiff, $max_deriv_alt, $tmid, $t2, $amid, $a2]),
  );
  return absent;
}

dynamic v3_astronomy_MaxAltitudeSlope(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $latitude = arg(argv, 1);
  if ((truth(relation($latitude, "<", (-90))) || truth(relation($latitude, ">", numberOf(90))))) {
    throw ["Invalid geographic latitude: ", textOf($latitude), ""].join();
  }
  dynamic $deriv_ra = absent;
  dynamic $deriv_dec = absent;
  switch ($body) {
    case "Moon":
      {
        ($deriv_ra = numberOf(4.5));
        ($deriv_dec = numberOf(8.2));
        break;
      }
    case "Sun":
      {
        ($deriv_ra = numberOf(0.8));
        ($deriv_dec = numberOf(0.5));
        break;
      }
    case "Mercury":
      {
        ($deriv_ra = (-1.6));
        ($deriv_dec = numberOf(1));
        break;
      }
    case "Venus":
      {
        ($deriv_ra = (-0.8));
        ($deriv_dec = numberOf(0.6));
        break;
      }
    case "Mars":
      {
        ($deriv_ra = (-0.5));
        ($deriv_dec = numberOf(0.4));
        break;
      }
    case "Jupiter":
    case "Saturn":
    case "Uranus":
    case "Neptune":
    case "Pluto":
      {
        ($deriv_ra = (-0.2));
        ($deriv_dec = numberOf(0.2));
        break;
      }
    case "Star1":
    case "Star2":
    case "Star3":
    case "Star4":
    case "Star5":
    case "Star6":
    case "Star7":
    case "Star8":
      {
        ($deriv_ra = (-0.008));
        ($deriv_dec = numberOf(0.008));
        break;
      }
    default:
      {
        throw ["Body not allowed for altitude search: ", textOf($body), ""].join();
      }
  }
  dynamic $latrad = (v3_astronomy_DEG2RAD * $latitude);
  return plus(
    invoke(mathClass, "abs", <dynamic>[
      (((360 / v3_astronomy_SOLAR_DAYS_PER_SIDEREAL_DAY) - $deriv_ra) * orbitCos($latrad)),
    ]),
    invoke(mathClass, "abs", <dynamic>[($deriv_dec * orbitSin($latrad))]),
  );
  return absent;
}

dynamic v3_astronomy_InternalSearchAltitude(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $observer = arg(argv, 1);
  dynamic $direction = arg(argv, 2);
  dynamic $dateStart = arg(argv, 3);
  dynamic $limitDays = arg(argv, 4);
  dynamic $bodyRadiusAu = arg(argv, 5);
  dynamic $targetAltitude = arg(argv, 6);
  callFn(v3_astronomy_VerifyObserver, <dynamic>[$observer]);
  callFn(v3_astronomy_VerifyNumber, <dynamic>[$limitDays]);
  callFn(v3_astronomy_VerifyNumber, <dynamic>[$bodyRadiusAu]);
  callFn(v3_astronomy_VerifyNumber, <dynamic>[$targetAltitude]);
  if ((truth(relation($targetAltitude, "<", (-90))) || truth(relation($targetAltitude, ">", numberOf(90))))) {
    throw ["Invalid target altitude angle: ", textOf($targetAltitude), ""].join();
  }
  dynamic $RISE_SET_DT = 0.42;
  dynamic $max_deriv_alt = callFn(v3_astronomy_MaxAltitudeSlope, <dynamic>[$body, get($observer, "latitude")]);
  dynamic $altdiff(dynamic self, List argv) {
    dynamic $time = arg(argv, 0);
    dynamic $ofdate = callFn(v3_astronomy_Equator, <dynamic>[$body, $time, $observer, true, true]);
    dynamic $hor = callFn(v3_astronomy_Horizon, <dynamic>[$time, $observer, get($ofdate, "ra"), get($ofdate, "dec")]);
    dynamic $altitude = plus(
      get($hor, "altitude"),
      (v3_astronomy_RAD2DEG * math.asin(($bodyRadiusAu / get($ofdate, "dist")))),
    );
    return ($direction * ($altitude - $targetAltitude));
    return absent;
  }

  dynamic $startTime = callFn(v3_astronomy_MakeTime, <dynamic>[$dateStart]);
  dynamic $t1 = $startTime;
  dynamic $t2 = $startTime;
  dynamic $a1 = callFn($altdiff, <dynamic>[$t1]);
  dynamic $a2 = $a1;
  {
    for (; true;) {
      if (truth(relation($limitDays, "<", 0))) {
        ($t1 = invoke($t2, "AddDays", <dynamic>[(-$RISE_SET_DT)]));
        ($a1 = callFn($altdiff, <dynamic>[$t1]));
      } else {
        ($t2 = invoke($t1, "AddDays", <dynamic>[numberOf($RISE_SET_DT)]));
        ($a2 = callFn($altdiff, <dynamic>[$t2]));
      }
      dynamic $ascent = callFn(v3_astronomy_FindAscent, <dynamic>[0, $altdiff, $max_deriv_alt, $t1, $t2, $a1, $a2]);
      if (truth($ascent)) {
        dynamic $time = callFn(v3_astronomy_Search, <dynamic>[
          $altdiff,
          get($ascent, "tx"),
          get($ascent, "ty"),
          <String, dynamic>{"dt_tolerance_seconds": 0.1, "init_f1": get($ascent, "ax"), "init_f2": get($ascent, "ay")},
        ]);
        if (truth($time)) {
          if (truth(relation($limitDays, "<", 0))) {
            if (truth(relation(get($time, "ut"), "<", plus(get($startTime, "ut"), $limitDays)))) {
              return null;
            }
          } else {
            if (truth(relation(get($time, "ut"), ">", plus(get($startTime, "ut"), $limitDays)))) {
              return null;
            }
          }
          return $time;
        }
        throw [
          "Rise/set search failed after finding ascent: t1=",
          textOf($t1),
          ", t2=",
          textOf($t2),
          ", a1=",
          textOf($a1),
          ", a2=",
          textOf($a2),
          "",
        ].join();
      }
      if (truth(relation($limitDays, "<", 0))) {
        if (truth(relation(get($t1, "ut"), "<", plus(get($startTime, "ut"), $limitDays)))) {
          return null;
        }
        ($t2 = $t1);
        ($a2 = $a1);
      } else {
        if (truth(relation(get($t2, "ut"), ">", plus(get($startTime, "ut"), $limitDays)))) {
          return null;
        }
        ($t1 = $t2);
        ($a1 = $a2);
      }
    }
  }
  return absent;
}

dynamic v3_astronomy_HourAngleEvent = DartClass(
  "HourAngleEvent",
  (dynamic self, List argv) {
    dynamic $time = arg(argv, 0);
    dynamic $hor = arg(argv, 1);
    put(self, "time", $time);
    put(self, "hor", $hor);
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_SearchHourAngle(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $observer = arg(argv, 1);
  dynamic $hourAngle = arg(argv, 2);
  dynamic $dateStart = arg(argv, 3);
  dynamic $direction = defaultValue(arg(argv, 4), () => numberOf(1));
  callFn(v3_astronomy_VerifyObserver, <dynamic>[$observer]);
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$dateStart]);
  dynamic $iter = 0;
  if (truth(($body == get(v3_astronomy_Body, "Earth")))) {
    throw "Cannot search for hour angle of the Earth.";
  }
  callFn(v3_astronomy_VerifyNumber, <dynamic>[$hourAngle]);
  if ((truth(relation($hourAngle, "<", 0)) || truth(relation($hourAngle, ">=", 24)))) {
    throw ["Invalid hour angle ", textOf($hourAngle), ""].join();
  }
  callFn(v3_astronomy_VerifyNumber, <dynamic>[$direction]);
  if (truth(($direction == 0))) {
    throw ["Direction must be positive or negative."].join();
  }
  while (truth(true)) {
    (++$iter);
    dynamic $gast = callFn(v3_astronomy_sidereal_time, <dynamic>[$time]);
    dynamic $ofdate = callFn(v3_astronomy_Equator, <dynamic>[$body, $time, $observer, true, true]);
    dynamic $delta_sidereal_hours = remainder(
      ((plus($hourAngle, get($ofdate, "ra")) - (get($observer, "longitude") / 15)) - $gast),
      24,
    );
    if (truth(($iter == 1))) {
      if (truth(relation($direction, ">", 0))) {
        if (truth(relation($delta_sidereal_hours, "<", 0))) {
          ($delta_sidereal_hours = plus($delta_sidereal_hours, 24));
        }
      } else {
        if (truth(relation($delta_sidereal_hours, ">", 0))) {
          ($delta_sidereal_hours = ($delta_sidereal_hours - 24));
        }
      }
    } else {
      if (truth(relation($delta_sidereal_hours, "<", (-12)))) {
        ($delta_sidereal_hours = plus($delta_sidereal_hours, 24));
      } else {
        if (truth(relation($delta_sidereal_hours, ">", numberOf(12)))) {
          ($delta_sidereal_hours = ($delta_sidereal_hours - 24));
        }
      }
    }
    if (truth(relation((invoke(mathClass, "abs", <dynamic>[$delta_sidereal_hours]) * 3600), "<", 0.1))) {
      dynamic $hor = callFn(v3_astronomy_Horizon, <dynamic>[
        $time,
        $observer,
        get($ofdate, "ra"),
        get($ofdate, "dec"),
        "normal",
      ]);
      return construct(v3_astronomy_HourAngleEvent, <dynamic>[$time, $hor]);
    }
    dynamic $delta_days = (($delta_sidereal_hours / 24) * v3_astronomy_SOLAR_DAYS_PER_SIDEREAL_DAY);
    ($time = invoke($time, "AddDays", <dynamic>[$delta_days]));
  }
  return absent;
}

dynamic v3_astronomy_HourAngle(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $date = arg(argv, 1);
  dynamic $observer = arg(argv, 2);
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
  dynamic $gast = callFn(v3_astronomy_SiderealTime, <dynamic>[$time]);
  dynamic $ofdate = callFn(v3_astronomy_Equator, <dynamic>[$body, $time, $observer, true, true]);
  dynamic $hourAngle = remainder((plus((get($observer, "longitude") / 15), $gast) - get($ofdate, "ra")), 24);
  if (truth(relation($hourAngle, "<", 0))) {
    ($hourAngle = plus($hourAngle, 24));
  }
  return $hourAngle;
  return absent;
}

dynamic v3_astronomy_SeasonInfo = DartClass(
  "SeasonInfo",
  (dynamic self, List argv) {
    dynamic $mar_equinox = arg(argv, 0);
    dynamic $jun_solstice = arg(argv, 1);
    dynamic $sep_equinox = arg(argv, 2);
    dynamic $dec_solstice = arg(argv, 3);
    put(self, "mar_equinox", $mar_equinox);
    put(self, "jun_solstice", $jun_solstice);
    put(self, "sep_equinox", $sep_equinox);
    put(self, "dec_solstice", $dec_solstice);
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_Seasons(dynamic self, List argv) {
  dynamic $year = arg(argv, 0);
  dynamic $find(dynamic self, List argv) {
    dynamic $targetLon = arg(argv, 0);
    dynamic $month = arg(argv, 1);
    dynamic $day = arg(argv, 2);
    dynamic $startDate = construct(dateFn, <dynamic>[
      invoke(dateFn, "UTC", <dynamic>[$year, ($month - 1), $day]),
    ]);
    dynamic $time = callFn(v3_astronomy_SearchSunLongitude, <dynamic>[$targetLon, $startDate, 20]);
    if (!truth($time)) {
      throw ["Cannot find season change near ", textOf(invoke($startDate, "toISOString", <dynamic>[])), ""].join();
    }
    return $time;
    return absent;
  }

  if ((truth(isKind($year, dateFn)) &&
      truth(invoke(numberFn, "isFinite", <dynamic>[invoke($year, "getTime", <dynamic>[])])))) {
    ($year = invoke($year, "getUTCFullYear", <dynamic>[]));
  }
  if (!truth(invoke(numberFn, "isSafeInteger", <dynamic>[$year]))) {
    throw [
      "Cannot calculate seasons because year argument ",
      textOf($year),
      " is neither a Date nor a safe integer.",
    ].join();
  }
  dynamic $mar_equinox = callFn($find, <dynamic>[0, 3, 10]);
  dynamic $jun_solstice = callFn($find, <dynamic>[90, 6, 10]);
  dynamic $sep_equinox = callFn($find, <dynamic>[180, 9, 10]);
  dynamic $dec_solstice = callFn($find, <dynamic>[270, 12, 10]);
  return construct(v3_astronomy_SeasonInfo, <dynamic>[$mar_equinox, $jun_solstice, $sep_equinox, $dec_solstice]);
  return absent;
}

dynamic v3_astronomy_ElongationEvent = DartClass(
  "ElongationEvent",
  (dynamic self, List argv) {
    dynamic $time = arg(argv, 0);
    dynamic $visibility = arg(argv, 1);
    dynamic $elongation = arg(argv, 2);
    dynamic $ecliptic_separation = arg(argv, 3);
    put(self, "time", $time);
    put(self, "visibility", $visibility);
    put(self, "elongation", $elongation);
    put(self, "ecliptic_separation", $ecliptic_separation);
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_Elongation(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $date = arg(argv, 1);
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
  dynamic $lon = callFn(v3_astronomy_PairLongitude, <dynamic>[$body, get(v3_astronomy_Body, "Sun"), $time]);
  dynamic $vis = absent;
  if (truth(relation($lon, ">", 180))) {
    ($vis = "morning");
    ($lon = (360 - $lon));
  } else {
    ($vis = "evening");
  }
  dynamic $angle = callFn(v3_astronomy_AngleFromSun, <dynamic>[$body, $time]);
  return construct(v3_astronomy_ElongationEvent, <dynamic>[$time, $vis, $angle, $lon]);
  return absent;
}

dynamic v3_astronomy_SearchMaxElongation(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $startDate = arg(argv, 1);
  dynamic $dt = 0.01;
  dynamic $neg_slope(dynamic self, List argv) {
    dynamic $t = arg(argv, 0);
    dynamic $t1 = invoke($t, "AddDays", <dynamic>[((-$dt) / 2)]);
    dynamic $t2 = invoke($t, "AddDays", <dynamic>[(numberOf($dt) / 2)]);
    dynamic $e1 = callFn(v3_astronomy_AngleFromSun, <dynamic>[$body, $t1]);
    dynamic $e2 = callFn(v3_astronomy_AngleFromSun, <dynamic>[$body, $t2]);
    dynamic $m = (($e1 - $e2) / $dt);
    return $m;
    return absent;
  }

  dynamic $startTime = callFn(v3_astronomy_MakeTime, <dynamic>[$startDate]);
  dynamic $table = <String, dynamic>{
    "Mercury": <String, dynamic>{"s1": 50, "s2": 85},
    "Venus": <String, dynamic>{"s1": 40, "s2": 50},
  };
  dynamic $planet = get($table, keyOf($body));
  if (!truth($planet)) {
    throw "SearchMaxElongation works for Mercury and Venus only.";
  }
  dynamic $iter = 0;
  while (truth(relation((++$iter), "<=", 2))) {
    dynamic $plon = callFn(v3_astronomy_EclipticLongitude, <dynamic>[$body, $startTime]);
    dynamic $elon = callFn(v3_astronomy_EclipticLongitude, <dynamic>[get(v3_astronomy_Body, "Earth"), $startTime]);
    dynamic $rlon = callFn(v3_astronomy_LongitudeOffset, <dynamic>[($plon - $elon)]);
    dynamic $rlon_lo = absent;
    dynamic $rlon_hi = absent;
    dynamic $adjust_days = absent;
    if ((truth(relation($rlon, ">=", (-get($planet, "s1")))) &&
        truth(relation($rlon, "<", numberOf(get($planet, "s1")))))) {
      ($adjust_days = 0);
      ($rlon_lo = numberOf(get($planet, "s1")));
      ($rlon_hi = numberOf(get($planet, "s2")));
    } else {
      if ((truth(relation($rlon, ">=", numberOf(get($planet, "s2")))) ||
          truth(relation($rlon, "<", (-get($planet, "s2")))))) {
        ($adjust_days = 0);
        ($rlon_lo = (-get($planet, "s2")));
        ($rlon_hi = (-get($planet, "s1")));
      } else {
        if (truth(relation($rlon, ">=", 0))) {
          ($adjust_days = ((-callFn(v3_astronomy_SynodicPeriod, <dynamic>[$body])) / 4));
          ($rlon_lo = numberOf(get($planet, "s1")));
          ($rlon_hi = numberOf(get($planet, "s2")));
        } else {
          ($adjust_days = ((-callFn(v3_astronomy_SynodicPeriod, <dynamic>[$body])) / 4));
          ($rlon_lo = (-get($planet, "s2")));
          ($rlon_hi = (-get($planet, "s1")));
        }
      }
    }
    dynamic $t_start = invoke($startTime, "AddDays", <dynamic>[$adjust_days]);
    dynamic $t1 = callFn(v3_astronomy_SearchRelativeLongitude, <dynamic>[$body, $rlon_lo, $t_start]);
    dynamic $t2 = callFn(v3_astronomy_SearchRelativeLongitude, <dynamic>[$body, $rlon_hi, $t1]);
    dynamic $m1 = callFn($neg_slope, <dynamic>[$t1]);
    if (truth(relation($m1, ">=", 0))) {
      throw ["SearchMaxElongation: internal error: m1 = ", textOf($m1), ""].join();
    }
    dynamic $m2 = callFn($neg_slope, <dynamic>[$t2]);
    if (truth(relation($m2, "<=", 0))) {
      throw ["SearchMaxElongation: internal error: m2 = ", textOf($m2), ""].join();
    }
    dynamic $tx = callFn(v3_astronomy_Search, <dynamic>[
      $neg_slope,
      $t1,
      $t2,
      <String, dynamic>{"init_f1": $m1, "init_f2": $m2, "dt_tolerance_seconds": 10},
    ]);
    if (!truth($tx)) {
      throw [
        "SearchMaxElongation: failed search iter ",
        textOf($iter),
        " (t1=",
        textOf(invoke($t1, "toString", <dynamic>[])),
        ", t2=",
        textOf(invoke($t2, "toString", <dynamic>[])),
        ")",
      ].join();
    }
    if (truth(relation(get($tx, "tt"), ">=", get($startTime, "tt")))) {
      return callFn(v3_astronomy_Elongation, <dynamic>[$body, $tx]);
    }
    ($startTime = invoke($t2, "AddDays", <dynamic>[1]));
  }
  throw ["SearchMaxElongation: failed to find event after 2 tries."].join();
  return absent;
}

dynamic v3_astronomy_SearchPeakMagnitude(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $startDate = arg(argv, 1);
  if (truth(($body != get(v3_astronomy_Body, "Venus")))) {
    throw "SearchPeakMagnitude currently works for Venus only.";
  }
  dynamic $dt = 0.01;
  dynamic $slope(dynamic self, List argv) {
    dynamic $t = arg(argv, 0);
    dynamic $t1 = invoke($t, "AddDays", <dynamic>[((-$dt) / 2)]);
    dynamic $t2 = invoke($t, "AddDays", <dynamic>[(numberOf($dt) / 2)]);
    dynamic $y1 = get(callFn(v3_astronomy_Illumination, <dynamic>[$body, $t1]), "mag");
    dynamic $y2 = get(callFn(v3_astronomy_Illumination, <dynamic>[$body, $t2]), "mag");
    dynamic $m = (($y2 - $y1) / $dt);
    return $m;
    return absent;
  }

  dynamic $startTime = callFn(v3_astronomy_MakeTime, <dynamic>[$startDate]);
  dynamic $s1 = 10;
  dynamic $s2 = 30;
  dynamic $iter = 0;
  while (truth(relation((++$iter), "<=", 2))) {
    dynamic $plon = callFn(v3_astronomy_EclipticLongitude, <dynamic>[$body, $startTime]);
    dynamic $elon = callFn(v3_astronomy_EclipticLongitude, <dynamic>[get(v3_astronomy_Body, "Earth"), $startTime]);
    dynamic $rlon = callFn(v3_astronomy_LongitudeOffset, <dynamic>[($plon - $elon)]);
    dynamic $rlon_lo = absent;
    dynamic $rlon_hi = absent;
    dynamic $adjust_days = absent;
    if ((truth(relation($rlon, ">=", (-$s1))) && truth(relation($rlon, "<", numberOf($s1))))) {
      ($adjust_days = 0);
      ($rlon_lo = numberOf($s1));
      ($rlon_hi = numberOf($s2));
    } else {
      if ((truth(relation($rlon, ">=", numberOf($s2))) || truth(relation($rlon, "<", (-$s2))))) {
        ($adjust_days = 0);
        ($rlon_lo = (-$s2));
        ($rlon_hi = (-$s1));
      } else {
        if (truth(relation($rlon, ">=", 0))) {
          ($adjust_days = ((-callFn(v3_astronomy_SynodicPeriod, <dynamic>[$body])) / 4));
          ($rlon_lo = numberOf($s1));
          ($rlon_hi = numberOf($s2));
        } else {
          ($adjust_days = ((-callFn(v3_astronomy_SynodicPeriod, <dynamic>[$body])) / 4));
          ($rlon_lo = (-$s2));
          ($rlon_hi = (-$s1));
        }
      }
    }
    dynamic $t_start = invoke($startTime, "AddDays", <dynamic>[$adjust_days]);
    dynamic $t1 = callFn(v3_astronomy_SearchRelativeLongitude, <dynamic>[$body, $rlon_lo, $t_start]);
    dynamic $t2 = callFn(v3_astronomy_SearchRelativeLongitude, <dynamic>[$body, $rlon_hi, $t1]);
    dynamic $m1 = callFn($slope, <dynamic>[$t1]);
    if (truth(relation($m1, ">=", 0))) {
      throw ["SearchPeakMagnitude: internal error: m1 = ", textOf($m1), ""].join();
    }
    dynamic $m2 = callFn($slope, <dynamic>[$t2]);
    if (truth(relation($m2, "<=", 0))) {
      throw ["SearchPeakMagnitude: internal error: m2 = ", textOf($m2), ""].join();
    }
    dynamic $tx = callFn(v3_astronomy_Search, <dynamic>[
      $slope,
      $t1,
      $t2,
      <String, dynamic>{"init_f1": $m1, "init_f2": $m2, "dt_tolerance_seconds": 10},
    ]);
    if (!truth($tx)) {
      throw [
        "SearchPeakMagnitude: failed search iter ",
        textOf($iter),
        " (t1=",
        textOf(invoke($t1, "toString", <dynamic>[])),
        ", t2=",
        textOf(invoke($t2, "toString", <dynamic>[])),
        ")",
      ].join();
    }
    if (truth(relation(get($tx, "tt"), ">=", get($startTime, "tt")))) {
      return callFn(v3_astronomy_Illumination, <dynamic>[$body, $tx]);
    }
    ($startTime = invoke($t2, "AddDays", <dynamic>[1]));
  }
  throw ["SearchPeakMagnitude: failed to find event after 2 tries."].join();
  return absent;
}

dynamic v3_astronomy_ApsisKind = <String, dynamic>{
  "0": "Pericenter",
  "1": "Apocenter",
  "Pericenter": 0,
  "Apocenter": 1,
};
dynamic v3_astronomy_Apsis = DartClass(
  "Apsis",
  (dynamic self, List argv) {
    dynamic $time = arg(argv, 0);
    dynamic $kind = arg(argv, 1);
    dynamic $dist_au = arg(argv, 2);
    put(self, "time", $time);
    put(self, "kind", $kind);
    put(self, "dist_au", $dist_au);
    put(self, "dist_km", ($dist_au * v3_astronomy_KM_PER_AU));
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_SearchLunarApsis(dynamic self, List argv) {
  dynamic $startDate = arg(argv, 0);
  dynamic $dt = 0.001;
  dynamic $distance_slope(dynamic self, List argv) {
    dynamic $t = arg(argv, 0);
    dynamic $t1 = invoke($t, "AddDays", <dynamic>[((-$dt) / 2)]);
    dynamic $t2 = invoke($t, "AddDays", <dynamic>[(numberOf($dt) / 2)]);
    dynamic $r1 = get(callFn(v3_astronomy_CalcMoon, <dynamic>[$t1]), "distance_au");
    dynamic $r2 = get(callFn(v3_astronomy_CalcMoon, <dynamic>[$t2]), "distance_au");
    dynamic $m = (($r2 - $r1) / $dt);
    return $m;
    return absent;
  }

  dynamic $negative_distance_slope(dynamic self, List argv) {
    dynamic $t = arg(argv, 0);
    return (-callFn($distance_slope, <dynamic>[$t]));
    return absent;
  }

  dynamic $t1 = callFn(v3_astronomy_MakeTime, <dynamic>[$startDate]);
  dynamic $m1 = callFn($distance_slope, <dynamic>[$t1]);
  dynamic $increment = 5;
  {
    dynamic $iter = 0;
    for (; truth(relation(($iter * $increment), "<", (2 * v3_astronomy_MEAN_SYNODIC_MONTH))); (++$iter)) {
      dynamic $t2 = invoke($t1, "AddDays", <dynamic>[$increment]);
      dynamic $m2 = callFn($distance_slope, <dynamic>[$t2]);
      if (truth(relation(($m1 * $m2), "<=", 0))) {
        if ((truth(relation($m1, "<", 0)) || truth(relation($m2, ">", 0)))) {
          dynamic $tx = callFn(v3_astronomy_Search, <dynamic>[
            $distance_slope,
            $t1,
            $t2,
            <String, dynamic>{"init_f1": $m1, "init_f2": $m2},
          ]);
          if (!truth($tx)) {
            throw "SearchLunarApsis INTERNAL ERROR: perigee search failed!";
          }
          dynamic $dist = get(callFn(v3_astronomy_CalcMoon, <dynamic>[$tx]), "distance_au");
          return construct(v3_astronomy_Apsis, <dynamic>[$tx, 0, $dist]);
        }
        if ((truth(relation($m1, ">", 0)) || truth(relation($m2, "<", 0)))) {
          dynamic $tx = callFn(v3_astronomy_Search, <dynamic>[
            $negative_distance_slope,
            $t1,
            $t2,
            <String, dynamic>{"init_f1": (-$m1), "init_f2": (-$m2)},
          ]);
          if (!truth($tx)) {
            throw "SearchLunarApsis INTERNAL ERROR: apogee search failed!";
          }
          dynamic $dist = get(callFn(v3_astronomy_CalcMoon, <dynamic>[$tx]), "distance_au");
          return construct(v3_astronomy_Apsis, <dynamic>[$tx, 1, $dist]);
        }
        throw "SearchLunarApsis INTERNAL ERROR: cannot classify apsis event!";
      }
      ($t1 = $t2);
      ($m1 = $m2);
    }
  }
  throw "SearchLunarApsis INTERNAL ERROR: could not find apsis within 2 synodic months of start date.";
  return absent;
}

dynamic v3_astronomy_NextLunarApsis(dynamic self, List argv) {
  dynamic $apsis = arg(argv, 0);
  dynamic $skip = 11;
  dynamic $next = callFn(v3_astronomy_SearchLunarApsis, <dynamic>[
    invoke(get($apsis, "time"), "AddDays", <dynamic>[$skip]),
  ]);
  if (truth((plus(get($next, "kind"), get($apsis, "kind")) != 1))) {
    throw [
      "NextLunarApsis INTERNAL ERROR: did not find alternating apogee/perigee: prev=",
      textOf(get($apsis, "kind")),
      " @ ",
      textOf(invoke(get($apsis, "time"), "toString", <dynamic>[])),
      ", next=",
      textOf(get($next, "kind")),
      " @ ",
      textOf(invoke(get($next, "time"), "toString", <dynamic>[])),
      "",
    ].join();
  }
  return $next;
  return absent;
}

dynamic v3_astronomy_PlanetExtreme(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $kind = arg(argv, 1);
  dynamic $start_time = arg(argv, 2);
  dynamic $dayspan = arg(argv, 3);
  dynamic $direction = (truth(($kind == get(v3_astronomy_ApsisKind, "Apocenter"))) ? numberOf(1) : (-1));
  dynamic $npoints = 10;
  {
    for (; true;) {
      dynamic $interval = ($dayspan / ($npoints - 1));
      if (truth(relation($interval, "<", (1 / 1440)))) {
        dynamic $apsis_time = invoke($start_time, "AddDays", <dynamic>[($interval / 2)]);
        dynamic $dist_au = callFn(v3_astronomy_HelioDistance, <dynamic>[$body, $apsis_time]);
        return construct(v3_astronomy_Apsis, <dynamic>[$apsis_time, $kind, $dist_au]);
      }
      dynamic $best_i = (-1);
      dynamic $best_dist = 0;
      {
        dynamic $i = 0;
        for (; truth(relation($i, "<", $npoints)); (++$i)) {
          dynamic $time = invoke($start_time, "AddDays", <dynamic>[($i * $interval)]);
          dynamic $dist = ($direction * callFn(v3_astronomy_HelioDistance, <dynamic>[$body, $time]));
          if ((truth(equalLoose($i, 0)) || truth(relation($dist, ">", $best_dist)))) {
            ($best_i = $i);
            ($best_dist = $dist);
          }
        }
      }
      ($start_time = invoke($start_time, "AddDays", <dynamic>[(($best_i - 1) * $interval)]));
      ($dayspan = (2 * $interval));
    }
  }
  return absent;
}

dynamic v3_astronomy_BruteSearchPlanetApsis(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $startTime = arg(argv, 1);
  dynamic $npoints = 100;
  dynamic $t1 = invoke($startTime, "AddDays", <dynamic>[
    (get(get(v3_astronomy_Planet, keyOf($body)), "OrbitalPeriod") * ((-30) / 360)),
  ]);
  dynamic $t2 = invoke($startTime, "AddDays", <dynamic>[
    (get(get(v3_astronomy_Planet, keyOf($body)), "OrbitalPeriod") * (numberOf(270) / 360)),
  ]);
  dynamic $t_min = $t1;
  dynamic $t_max = $t1;
  dynamic $min_dist = (-1);
  dynamic $max_dist = (-1);
  dynamic $interval = ((get($t2, "ut") - get($t1, "ut")) / ($npoints - 1));
  {
    dynamic $i = 0;
    for (; truth(relation($i, "<", $npoints)); (++$i)) {
      dynamic $time = invoke($t1, "AddDays", <dynamic>[($i * $interval)]);
      dynamic $dist = callFn(v3_astronomy_HelioDistance, <dynamic>[$body, $time]);
      if (truth(($i == 0))) {
        ($max_dist = ($min_dist = $dist));
      } else {
        if (truth(relation($dist, ">", $max_dist))) {
          ($max_dist = $dist);
          ($t_max = $time);
        }
        if (truth(relation($dist, "<", $min_dist))) {
          ($min_dist = $dist);
          ($t_min = $time);
        }
      }
    }
  }
  dynamic $perihelion = callFn(v3_astronomy_PlanetExtreme, <dynamic>[
    $body,
    0,
    invoke($t_min, "AddDays", <dynamic>[((-2) * $interval)]),
    (4 * $interval),
  ]);
  dynamic $aphelion = callFn(v3_astronomy_PlanetExtreme, <dynamic>[
    $body,
    1,
    invoke($t_max, "AddDays", <dynamic>[((-2) * $interval)]),
    (4 * $interval),
  ]);
  if (truth(relation(get(get($perihelion, "time"), "tt"), ">=", get($startTime, "tt")))) {
    if ((truth(relation(get(get($aphelion, "time"), "tt"), ">=", get($startTime, "tt"))) &&
        truth(relation(get(get($aphelion, "time"), "tt"), "<", get(get($perihelion, "time"), "tt"))))) {
      return $aphelion;
    }
    return $perihelion;
  }
  if (truth(relation(get(get($aphelion, "time"), "tt"), ">=", get($startTime, "tt")))) {
    return $aphelion;
  }
  throw "Internal error: failed to find Neptune apsis.";
  return absent;
}

dynamic v3_astronomy_SearchPlanetApsis(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $startTime = arg(argv, 1);
  ($startTime = callFn(v3_astronomy_MakeTime, <dynamic>[$startTime]));
  if ((truth(($body == get(v3_astronomy_Body, "Neptune"))) || truth(($body == get(v3_astronomy_Body, "Pluto"))))) {
    return callFn(v3_astronomy_BruteSearchPlanetApsis, <dynamic>[$body, $startTime]);
  }
  dynamic $positive_slope(dynamic self, List argv) {
    dynamic $t = arg(argv, 0);
    dynamic $dt = 0.001;
    dynamic $t1 = invoke($t, "AddDays", <dynamic>[((-$dt) / 2)]);
    dynamic $t2 = invoke($t, "AddDays", <dynamic>[(numberOf($dt) / 2)]);
    dynamic $r1 = callFn(v3_astronomy_HelioDistance, <dynamic>[$body, $t1]);
    dynamic $r2 = callFn(v3_astronomy_HelioDistance, <dynamic>[$body, $t2]);
    dynamic $m = (($r2 - $r1) / $dt);
    return $m;
    return absent;
  }

  dynamic $negative_slope(dynamic self, List argv) {
    dynamic $t = arg(argv, 0);
    return (-callFn($positive_slope, <dynamic>[$t]));
    return absent;
  }

  dynamic $orbit_period_days = get(get(v3_astronomy_Planet, keyOf($body)), "OrbitalPeriod");
  dynamic $increment = ($orbit_period_days / 6);
  dynamic $t1 = $startTime;
  dynamic $m1 = callFn($positive_slope, <dynamic>[$t1]);
  {
    dynamic $iter = 0;
    for (; truth(relation(($iter * $increment), "<", (2 * $orbit_period_days))); (++$iter)) {
      dynamic $t2 = invoke($t1, "AddDays", <dynamic>[$increment]);
      dynamic $m2 = callFn($positive_slope, <dynamic>[$t2]);
      if (truth(relation(($m1 * $m2), "<=", 0))) {
        dynamic $slope_func = absent;
        dynamic $kind = absent;
        if ((truth(relation($m1, "<", 0)) || truth(relation($m2, ">", 0)))) {
          ($slope_func = $positive_slope);
          ($kind = get(v3_astronomy_ApsisKind, "Pericenter"));
        } else {
          if ((truth(relation($m1, ">", 0)) || truth(relation($m2, "<", 0)))) {
            ($slope_func = $negative_slope);
            ($kind = get(v3_astronomy_ApsisKind, "Apocenter"));
          } else {
            throw "Internal error with slopes in SearchPlanetApsis";
          }
        }
        dynamic $search = callFn(v3_astronomy_Search, <dynamic>[$slope_func, $t1, $t2]);
        if (!truth($search)) {
          throw "Failed to find slope transition in planetary apsis search.";
        }
        dynamic $dist = callFn(v3_astronomy_HelioDistance, <dynamic>[$body, $search]);
        return construct(v3_astronomy_Apsis, <dynamic>[$search, $kind, $dist]);
      }
      ($t1 = $t2);
      ($m1 = $m2);
    }
  }
  throw "Internal error: should have found planetary apsis within 2 orbital periods.";
  return absent;
}

dynamic v3_astronomy_NextPlanetApsis(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $apsis = arg(argv, 1);
  if ((truth((get($apsis, "kind") != get(v3_astronomy_ApsisKind, "Pericenter"))) &&
      truth((get($apsis, "kind") != get(v3_astronomy_ApsisKind, "Apocenter"))))) {
    throw ["Invalid apsis kind: ", textOf(get($apsis, "kind")), ""].join();
  }
  dynamic $skip = (0.25 * get(get(v3_astronomy_Planet, keyOf($body)), "OrbitalPeriod"));
  dynamic $time = invoke(get($apsis, "time"), "AddDays", <dynamic>[$skip]);
  dynamic $next = callFn(v3_astronomy_SearchPlanetApsis, <dynamic>[$body, $time]);
  if (truth((plus(get($next, "kind"), get($apsis, "kind")) != 1))) {
    throw [
      "Internal error: previous apsis was ",
      textOf(get($apsis, "kind")),
      ", but found ",
      textOf(get($next, "kind")),
      " for next apsis.",
    ].join();
  }
  return $next;
  return absent;
}

dynamic v3_astronomy_InverseRotation(dynamic self, List argv) {
  dynamic $rotation = arg(argv, 0);
  return construct(v3_astronomy_RotationMatrix, <dynamic>[
    <dynamic>[
      <dynamic>[
        get(get(get($rotation, "rot"), keyOf(0)), keyOf(0)),
        get(get(get($rotation, "rot"), keyOf(1)), keyOf(0)),
        get(get(get($rotation, "rot"), keyOf(2)), keyOf(0)),
      ],
      <dynamic>[
        get(get(get($rotation, "rot"), keyOf(0)), keyOf(1)),
        get(get(get($rotation, "rot"), keyOf(1)), keyOf(1)),
        get(get(get($rotation, "rot"), keyOf(2)), keyOf(1)),
      ],
      <dynamic>[
        get(get(get($rotation, "rot"), keyOf(0)), keyOf(2)),
        get(get(get($rotation, "rot"), keyOf(1)), keyOf(2)),
        get(get(get($rotation, "rot"), keyOf(2)), keyOf(2)),
      ],
    ],
  ]);
  return absent;
}

dynamic v3_astronomy_CombineRotation(dynamic self, List argv) {
  dynamic $a = arg(argv, 0);
  dynamic $b = arg(argv, 1);
  return construct(v3_astronomy_RotationMatrix, <dynamic>[
    <dynamic>[
      <dynamic>[
        plus(
          plus(
            (get(get(get($b, "rot"), keyOf(0)), keyOf(0)) * get(get(get($a, "rot"), keyOf(0)), keyOf(0))),
            (get(get(get($b, "rot"), keyOf(1)), keyOf(0)) * get(get(get($a, "rot"), keyOf(0)), keyOf(1))),
          ),
          (get(get(get($b, "rot"), keyOf(2)), keyOf(0)) * get(get(get($a, "rot"), keyOf(0)), keyOf(2))),
        ),
        plus(
          plus(
            (get(get(get($b, "rot"), keyOf(0)), keyOf(1)) * get(get(get($a, "rot"), keyOf(0)), keyOf(0))),
            (get(get(get($b, "rot"), keyOf(1)), keyOf(1)) * get(get(get($a, "rot"), keyOf(0)), keyOf(1))),
          ),
          (get(get(get($b, "rot"), keyOf(2)), keyOf(1)) * get(get(get($a, "rot"), keyOf(0)), keyOf(2))),
        ),
        plus(
          plus(
            (get(get(get($b, "rot"), keyOf(0)), keyOf(2)) * get(get(get($a, "rot"), keyOf(0)), keyOf(0))),
            (get(get(get($b, "rot"), keyOf(1)), keyOf(2)) * get(get(get($a, "rot"), keyOf(0)), keyOf(1))),
          ),
          (get(get(get($b, "rot"), keyOf(2)), keyOf(2)) * get(get(get($a, "rot"), keyOf(0)), keyOf(2))),
        ),
      ],
      <dynamic>[
        plus(
          plus(
            (get(get(get($b, "rot"), keyOf(0)), keyOf(0)) * get(get(get($a, "rot"), keyOf(1)), keyOf(0))),
            (get(get(get($b, "rot"), keyOf(1)), keyOf(0)) * get(get(get($a, "rot"), keyOf(1)), keyOf(1))),
          ),
          (get(get(get($b, "rot"), keyOf(2)), keyOf(0)) * get(get(get($a, "rot"), keyOf(1)), keyOf(2))),
        ),
        plus(
          plus(
            (get(get(get($b, "rot"), keyOf(0)), keyOf(1)) * get(get(get($a, "rot"), keyOf(1)), keyOf(0))),
            (get(get(get($b, "rot"), keyOf(1)), keyOf(1)) * get(get(get($a, "rot"), keyOf(1)), keyOf(1))),
          ),
          (get(get(get($b, "rot"), keyOf(2)), keyOf(1)) * get(get(get($a, "rot"), keyOf(1)), keyOf(2))),
        ),
        plus(
          plus(
            (get(get(get($b, "rot"), keyOf(0)), keyOf(2)) * get(get(get($a, "rot"), keyOf(1)), keyOf(0))),
            (get(get(get($b, "rot"), keyOf(1)), keyOf(2)) * get(get(get($a, "rot"), keyOf(1)), keyOf(1))),
          ),
          (get(get(get($b, "rot"), keyOf(2)), keyOf(2)) * get(get(get($a, "rot"), keyOf(1)), keyOf(2))),
        ),
      ],
      <dynamic>[
        plus(
          plus(
            (get(get(get($b, "rot"), keyOf(0)), keyOf(0)) * get(get(get($a, "rot"), keyOf(2)), keyOf(0))),
            (get(get(get($b, "rot"), keyOf(1)), keyOf(0)) * get(get(get($a, "rot"), keyOf(2)), keyOf(1))),
          ),
          (get(get(get($b, "rot"), keyOf(2)), keyOf(0)) * get(get(get($a, "rot"), keyOf(2)), keyOf(2))),
        ),
        plus(
          plus(
            (get(get(get($b, "rot"), keyOf(0)), keyOf(1)) * get(get(get($a, "rot"), keyOf(2)), keyOf(0))),
            (get(get(get($b, "rot"), keyOf(1)), keyOf(1)) * get(get(get($a, "rot"), keyOf(2)), keyOf(1))),
          ),
          (get(get(get($b, "rot"), keyOf(2)), keyOf(1)) * get(get(get($a, "rot"), keyOf(2)), keyOf(2))),
        ),
        plus(
          plus(
            (get(get(get($b, "rot"), keyOf(0)), keyOf(2)) * get(get(get($a, "rot"), keyOf(2)), keyOf(0))),
            (get(get(get($b, "rot"), keyOf(1)), keyOf(2)) * get(get(get($a, "rot"), keyOf(2)), keyOf(1))),
          ),
          (get(get(get($b, "rot"), keyOf(2)), keyOf(2)) * get(get(get($a, "rot"), keyOf(2)), keyOf(2))),
        ),
      ],
    ],
  ]);
  return absent;
}

dynamic v3_astronomy_IdentityMatrix(dynamic self, List argv) {
  return construct(v3_astronomy_RotationMatrix, <dynamic>[
    <dynamic>[
      <dynamic>[1, 0, 0],
      <dynamic>[0, 1, 0],
      <dynamic>[0, 0, 1],
    ],
  ]);
  return absent;
}

dynamic v3_astronomy_Pivot(dynamic self, List argv) {
  dynamic $rotation = arg(argv, 0);
  dynamic $axis = arg(argv, 1);
  dynamic $angle = arg(argv, 2);
  if (((truth(($axis != 0)) && truth(($axis != 1))) && truth(($axis != 2)))) {
    throw ["Invalid axis ", textOf($axis), ". Must be [0, 1, 2]."].join();
  }
  dynamic $radians = (callFn(v3_astronomy_VerifyNumber, <dynamic>[$angle]) * v3_astronomy_DEG2RAD);
  dynamic $c = orbitCos($radians);
  dynamic $s = orbitSin($radians);
  dynamic $i = remainder(plus($axis, 1), 3);
  dynamic $j = remainder(plus($axis, 2), 3);
  dynamic $k = $axis;
  dynamic $rot = <dynamic>[
    <dynamic>[0, 0, 0],
    <dynamic>[0, 0, 0],
    <dynamic>[0, 0, 0],
  ];
  put(
    get($rot, keyOf($i)),
    keyOf($i),
    (($c * get(get(get($rotation, "rot"), keyOf($i)), keyOf($i))) -
        ($s * get(get(get($rotation, "rot"), keyOf($i)), keyOf($j)))),
  );
  put(
    get($rot, keyOf($i)),
    keyOf($j),
    plus(
      ($s * get(get(get($rotation, "rot"), keyOf($i)), keyOf($i))),
      ($c * get(get(get($rotation, "rot"), keyOf($i)), keyOf($j))),
    ),
  );
  put(get($rot, keyOf($i)), keyOf($k), get(get(get($rotation, "rot"), keyOf($i)), keyOf($k)));
  put(
    get($rot, keyOf($j)),
    keyOf($i),
    (($c * get(get(get($rotation, "rot"), keyOf($j)), keyOf($i))) -
        ($s * get(get(get($rotation, "rot"), keyOf($j)), keyOf($j)))),
  );
  put(
    get($rot, keyOf($j)),
    keyOf($j),
    plus(
      ($s * get(get(get($rotation, "rot"), keyOf($j)), keyOf($i))),
      ($c * get(get(get($rotation, "rot"), keyOf($j)), keyOf($j))),
    ),
  );
  put(get($rot, keyOf($j)), keyOf($k), get(get(get($rotation, "rot"), keyOf($j)), keyOf($k)));
  put(
    get($rot, keyOf($k)),
    keyOf($i),
    (($c * get(get(get($rotation, "rot"), keyOf($k)), keyOf($i))) -
        ($s * get(get(get($rotation, "rot"), keyOf($k)), keyOf($j)))),
  );
  put(
    get($rot, keyOf($k)),
    keyOf($j),
    plus(
      ($s * get(get(get($rotation, "rot"), keyOf($k)), keyOf($i))),
      ($c * get(get(get($rotation, "rot"), keyOf($k)), keyOf($j))),
    ),
  );
  put(get($rot, keyOf($k)), keyOf($k), get(get(get($rotation, "rot"), keyOf($k)), keyOf($k)));
  return construct(v3_astronomy_RotationMatrix, <dynamic>[$rot]);
  return absent;
}

dynamic v3_astronomy_VectorFromSphere(dynamic self, List argv) {
  dynamic $sphere = arg(argv, 0);
  dynamic $time = arg(argv, 1);
  ($time = callFn(v3_astronomy_MakeTime, <dynamic>[$time]));
  dynamic $radlat = (get($sphere, "lat") * v3_astronomy_DEG2RAD);
  dynamic $radlon = (get($sphere, "lon") * v3_astronomy_DEG2RAD);
  dynamic $rcoslat = (get($sphere, "dist") * orbitCos($radlat));
  return construct(v3_astronomy_Vector, <dynamic>[
    ($rcoslat * orbitCos($radlon)),
    ($rcoslat * orbitSin($radlon)),
    (get($sphere, "dist") * orbitSin($radlat)),
    $time,
  ]);
  return absent;
}

dynamic v3_astronomy_EquatorFromVector(dynamic self, List argv) {
  dynamic $vec = arg(argv, 0);
  dynamic $sphere = callFn(v3_astronomy_SphereFromVector, <dynamic>[$vec]);
  return construct(v3_astronomy_EquatorialCoordinates, <dynamic>[
    (get($sphere, "lon") / 15),
    get($sphere, "lat"),
    get($sphere, "dist"),
    $vec,
  ]);
  return absent;
}

dynamic v3_astronomy_SphereFromVector(dynamic self, List argv) {
  dynamic $vector = arg(argv, 0);
  dynamic $xyproj = plus((get($vector, "x") * get($vector, "x")), (get($vector, "y") * get($vector, "y")));
  dynamic $dist = math.sqrt(plus($xyproj, (get($vector, "z") * get($vector, "z"))));
  dynamic $lat = absent;
  dynamic $lon = absent;
  if (truth(($xyproj == 0))) {
    if (truth((get($vector, "z") == 0))) {
      throw "Zero-length vector not allowed.";
    }
    ($lon = 0);
    ($lat = (truth(relation(get($vector, "z"), "<", 0)) ? (-90) : numberOf(90)));
  } else {
    ($lon = (v3_astronomy_RAD2DEG * orbitAtan2(get($vector, "y"), get($vector, "x"))));
    if (truth(relation($lon, "<", 0))) {
      ($lon = plus($lon, 360));
    }
    ($lat = (v3_astronomy_RAD2DEG * orbitAtan2(get($vector, "z"), math.sqrt($xyproj))));
  }
  return construct(v3_astronomy_Spherical, <dynamic>[$lat, $lon, $dist]);
  return absent;
}

dynamic v3_astronomy_ToggleAzimuthDirection(dynamic self, List argv) {
  dynamic $az = arg(argv, 0);
  ($az = (360 - $az));
  if (truth(relation($az, ">=", 360))) {
    ($az = ($az - 360));
  } else {
    if (truth(relation($az, "<", 0))) {
      ($az = plus($az, 360));
    }
  }
  return $az;
  return absent;
}

dynamic v3_astronomy_HorizonFromVector(dynamic self, List argv) {
  dynamic $vector = arg(argv, 0);
  dynamic $refraction = arg(argv, 1);
  dynamic $sphere = callFn(v3_astronomy_SphereFromVector, <dynamic>[$vector]);
  put($sphere, "lon", callFn(v3_astronomy_ToggleAzimuthDirection, <dynamic>[get($sphere, "lon")]));
  put(
    $sphere,
    "lat",
    plus(get($sphere, "lat"), callFn(v3_astronomy_Refraction, <dynamic>[$refraction, get($sphere, "lat")])),
  );
  return $sphere;
  return absent;
}

dynamic v3_astronomy_VectorFromHorizon(dynamic self, List argv) {
  dynamic $sphere = arg(argv, 0);
  dynamic $time = arg(argv, 1);
  dynamic $refraction = arg(argv, 2);
  ($time = callFn(v3_astronomy_MakeTime, <dynamic>[$time]));
  dynamic $lon = callFn(v3_astronomy_ToggleAzimuthDirection, <dynamic>[get($sphere, "lon")]);
  dynamic $lat = plus(
    get($sphere, "lat"),
    callFn(v3_astronomy_InverseRefraction, <dynamic>[$refraction, get($sphere, "lat")]),
  );
  dynamic $xsphere = construct(v3_astronomy_Spherical, <dynamic>[$lat, $lon, get($sphere, "dist")]);
  return callFn(v3_astronomy_VectorFromSphere, <dynamic>[$xsphere, $time]);
  return absent;
}

dynamic v3_astronomy_Refraction(dynamic self, List argv) {
  dynamic $refraction = arg(argv, 0);
  dynamic $altitude = arg(argv, 1);
  dynamic $refr = absent;
  callFn(v3_astronomy_VerifyNumber, <dynamic>[$altitude]);
  if ((truth(relation($altitude, "<", (-90))) || truth(relation($altitude, ">", numberOf(90))))) {
    return 0;
  }
  if ((truth(($refraction == "normal")) || truth(($refraction == "jplhor")))) {
    dynamic $hd = $altitude;
    if (truth(relation($hd, "<", (-1)))) {
      ($hd = (-1));
    }
    ($refr = ((1.02 / math.tan((plus($hd, (10.3 / plus($hd, 5.11))) * v3_astronomy_DEG2RAD))) / 60));
    if ((truth(($refraction == "normal")) && truth(relation($altitude, "<", (-1))))) {
      ($refr = ($refr * (plus($altitude, 90) / 89)));
    }
  } else {
    if (!truth($refraction)) {
      ($refr = 0);
    } else {
      throw ["Invalid refraction option: ", textOf($refraction), ""].join();
    }
  }
  return $refr;
  return absent;
}

dynamic v3_astronomy_InverseRefraction(dynamic self, List argv) {
  dynamic $refraction = arg(argv, 0);
  dynamic $bent_altitude = arg(argv, 1);
  if ((truth(relation($bent_altitude, "<", (-90))) || truth(relation($bent_altitude, ">", numberOf(90))))) {
    return 0;
  }
  dynamic $altitude = ($bent_altitude - callFn(v3_astronomy_Refraction, <dynamic>[$refraction, $bent_altitude]));
  {
    for (; true;) {
      dynamic $diff =
          (plus($altitude, callFn(v3_astronomy_Refraction, <dynamic>[$refraction, $altitude])) - $bent_altitude);
      if (truth(relation(invoke(mathClass, "abs", <dynamic>[$diff]), "<", 1e-14))) {
        return ($altitude - $bent_altitude);
      }
      ($altitude = ($altitude - $diff));
    }
  }
  return absent;
}

dynamic v3_astronomy_RotateVector(dynamic self, List argv) {
  dynamic $rotation = arg(argv, 0);
  dynamic $vector = arg(argv, 1);
  return construct(v3_astronomy_Vector, <dynamic>[
    plus(
      plus(
        (get(get(get($rotation, "rot"), keyOf(0)), keyOf(0)) * get($vector, "x")),
        (get(get(get($rotation, "rot"), keyOf(1)), keyOf(0)) * get($vector, "y")),
      ),
      (get(get(get($rotation, "rot"), keyOf(2)), keyOf(0)) * get($vector, "z")),
    ),
    plus(
      plus(
        (get(get(get($rotation, "rot"), keyOf(0)), keyOf(1)) * get($vector, "x")),
        (get(get(get($rotation, "rot"), keyOf(1)), keyOf(1)) * get($vector, "y")),
      ),
      (get(get(get($rotation, "rot"), keyOf(2)), keyOf(1)) * get($vector, "z")),
    ),
    plus(
      plus(
        (get(get(get($rotation, "rot"), keyOf(0)), keyOf(2)) * get($vector, "x")),
        (get(get(get($rotation, "rot"), keyOf(1)), keyOf(2)) * get($vector, "y")),
      ),
      (get(get(get($rotation, "rot"), keyOf(2)), keyOf(2)) * get($vector, "z")),
    ),
    get($vector, "t"),
  ]);
  return absent;
}

dynamic v3_astronomy_RotateState(dynamic self, List argv) {
  dynamic $rotation = arg(argv, 0);
  dynamic $state = arg(argv, 1);
  return construct(v3_astronomy_StateVector, <dynamic>[
    plus(
      plus(
        (get(get(get($rotation, "rot"), keyOf(0)), keyOf(0)) * get($state, "x")),
        (get(get(get($rotation, "rot"), keyOf(1)), keyOf(0)) * get($state, "y")),
      ),
      (get(get(get($rotation, "rot"), keyOf(2)), keyOf(0)) * get($state, "z")),
    ),
    plus(
      plus(
        (get(get(get($rotation, "rot"), keyOf(0)), keyOf(1)) * get($state, "x")),
        (get(get(get($rotation, "rot"), keyOf(1)), keyOf(1)) * get($state, "y")),
      ),
      (get(get(get($rotation, "rot"), keyOf(2)), keyOf(1)) * get($state, "z")),
    ),
    plus(
      plus(
        (get(get(get($rotation, "rot"), keyOf(0)), keyOf(2)) * get($state, "x")),
        (get(get(get($rotation, "rot"), keyOf(1)), keyOf(2)) * get($state, "y")),
      ),
      (get(get(get($rotation, "rot"), keyOf(2)), keyOf(2)) * get($state, "z")),
    ),
    plus(
      plus(
        (get(get(get($rotation, "rot"), keyOf(0)), keyOf(0)) * get($state, "vx")),
        (get(get(get($rotation, "rot"), keyOf(1)), keyOf(0)) * get($state, "vy")),
      ),
      (get(get(get($rotation, "rot"), keyOf(2)), keyOf(0)) * get($state, "vz")),
    ),
    plus(
      plus(
        (get(get(get($rotation, "rot"), keyOf(0)), keyOf(1)) * get($state, "vx")),
        (get(get(get($rotation, "rot"), keyOf(1)), keyOf(1)) * get($state, "vy")),
      ),
      (get(get(get($rotation, "rot"), keyOf(2)), keyOf(1)) * get($state, "vz")),
    ),
    plus(
      plus(
        (get(get(get($rotation, "rot"), keyOf(0)), keyOf(2)) * get($state, "vx")),
        (get(get(get($rotation, "rot"), keyOf(1)), keyOf(2)) * get($state, "vy")),
      ),
      (get(get(get($rotation, "rot"), keyOf(2)), keyOf(2)) * get($state, "vz")),
    ),
    get($state, "t"),
  ]);
  return absent;
}

dynamic v3_astronomy_Rotation_EQJ_ECL(dynamic self, List argv) {
  dynamic $c = 0.9174821430670688;
  dynamic $s = 0.3977769691083922;
  return construct(v3_astronomy_RotationMatrix, <dynamic>[
    <dynamic>[
      <dynamic>[1, 0, 0],
      <dynamic>[0, numberOf($c), (-$s)],
      <dynamic>[0, numberOf($s), numberOf($c)],
    ],
  ]);
  return absent;
}

dynamic v3_astronomy_Rotation_ECL_EQJ(dynamic self, List argv) {
  dynamic $c = 0.9174821430670688;
  dynamic $s = 0.3977769691083922;
  return construct(v3_astronomy_RotationMatrix, <dynamic>[
    <dynamic>[
      <dynamic>[1, 0, 0],
      <dynamic>[0, numberOf($c), numberOf($s)],
      <dynamic>[0, (-$s), numberOf($c)],
    ],
  ]);
  return absent;
}

dynamic v3_astronomy_Rotation_EQJ_EQD(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  ($time = callFn(v3_astronomy_MakeTime, <dynamic>[$time]));
  dynamic $prec = callFn(v3_astronomy_precession_rot, <dynamic>[$time, get(v3_astronomy_PrecessDirection, "From2000")]);
  dynamic $nut = callFn(v3_astronomy_nutation_rot, <dynamic>[$time, get(v3_astronomy_PrecessDirection, "From2000")]);
  return callFn(v3_astronomy_CombineRotation, <dynamic>[$prec, $nut]);
  return absent;
}

dynamic v3_astronomy_Rotation_EQJ_ECT(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $t = callFn(v3_astronomy_MakeTime, <dynamic>[$time]);
  dynamic $rot = callFn(v3_astronomy_Rotation_EQJ_EQD, <dynamic>[$t]);
  dynamic $step = callFn(v3_astronomy_Rotation_EQD_ECT, <dynamic>[$t]);
  return callFn(v3_astronomy_CombineRotation, <dynamic>[$rot, $step]);
  return absent;
}

dynamic v3_astronomy_Rotation_ECT_EQJ(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $t = callFn(v3_astronomy_MakeTime, <dynamic>[$time]);
  dynamic $rot = callFn(v3_astronomy_Rotation_ECT_EQD, <dynamic>[$t]);
  dynamic $step = callFn(v3_astronomy_Rotation_EQD_EQJ, <dynamic>[$t]);
  return callFn(v3_astronomy_CombineRotation, <dynamic>[$rot, $step]);
  return absent;
}

dynamic v3_astronomy_Rotation_EQD_EQJ(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  ($time = callFn(v3_astronomy_MakeTime, <dynamic>[$time]));
  dynamic $nut = callFn(v3_astronomy_nutation_rot, <dynamic>[$time, get(v3_astronomy_PrecessDirection, "Into2000")]);
  dynamic $prec = callFn(v3_astronomy_precession_rot, <dynamic>[$time, get(v3_astronomy_PrecessDirection, "Into2000")]);
  return callFn(v3_astronomy_CombineRotation, <dynamic>[$nut, $prec]);
  return absent;
}

dynamic v3_astronomy_Rotation_EQD_HOR(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $observer = arg(argv, 1);
  ($time = callFn(v3_astronomy_MakeTime, <dynamic>[$time]));
  dynamic $sinlat = orbitSin((get($observer, "latitude") * v3_astronomy_DEG2RAD));
  dynamic $coslat = orbitCos((get($observer, "latitude") * v3_astronomy_DEG2RAD));
  dynamic $sinlon = orbitSin((get($observer, "longitude") * v3_astronomy_DEG2RAD));
  dynamic $coslon = orbitCos((get($observer, "longitude") * v3_astronomy_DEG2RAD));
  dynamic $uze = <dynamic>[($coslat * $coslon), ($coslat * $sinlon), $sinlat];
  dynamic $une = <dynamic>[((-$sinlat) * $coslon), ((-$sinlat) * $sinlon), $coslat];
  dynamic $uwe = <dynamic>[$sinlon, (-$coslon), 0];
  dynamic $spin_angle = ((-15) * callFn(v3_astronomy_sidereal_time, <dynamic>[$time]));
  dynamic $uz = callFn(v3_astronomy_spin, <dynamic>[$spin_angle, $uze]);
  dynamic $un = callFn(v3_astronomy_spin, <dynamic>[$spin_angle, $une]);
  dynamic $uw = callFn(v3_astronomy_spin, <dynamic>[$spin_angle, $uwe]);
  return construct(v3_astronomy_RotationMatrix, <dynamic>[
    <dynamic>[
      <dynamic>[get($un, keyOf(0)), get($uw, keyOf(0)), get($uz, keyOf(0))],
      <dynamic>[get($un, keyOf(1)), get($uw, keyOf(1)), get($uz, keyOf(1))],
      <dynamic>[get($un, keyOf(2)), get($uw, keyOf(2)), get($uz, keyOf(2))],
    ],
  ]);
  return absent;
}

dynamic v3_astronomy_Rotation_HOR_EQD(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $observer = arg(argv, 1);
  dynamic $rot = callFn(v3_astronomy_Rotation_EQD_HOR, <dynamic>[$time, $observer]);
  return callFn(v3_astronomy_InverseRotation, <dynamic>[$rot]);
  return absent;
}

dynamic v3_astronomy_Rotation_HOR_EQJ(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $observer = arg(argv, 1);
  ($time = callFn(v3_astronomy_MakeTime, <dynamic>[$time]));
  dynamic $hor_eqd = callFn(v3_astronomy_Rotation_HOR_EQD, <dynamic>[$time, $observer]);
  dynamic $eqd_eqj = callFn(v3_astronomy_Rotation_EQD_EQJ, <dynamic>[$time]);
  return callFn(v3_astronomy_CombineRotation, <dynamic>[$hor_eqd, $eqd_eqj]);
  return absent;
}

dynamic v3_astronomy_Rotation_EQJ_HOR(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $observer = arg(argv, 1);
  dynamic $rot = callFn(v3_astronomy_Rotation_HOR_EQJ, <dynamic>[$time, $observer]);
  return callFn(v3_astronomy_InverseRotation, <dynamic>[$rot]);
  return absent;
}

dynamic v3_astronomy_Rotation_EQD_ECL(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $eqd_eqj = callFn(v3_astronomy_Rotation_EQD_EQJ, <dynamic>[$time]);
  dynamic $eqj_ecl = callFn(v3_astronomy_Rotation_EQJ_ECL, <dynamic>[]);
  return callFn(v3_astronomy_CombineRotation, <dynamic>[$eqd_eqj, $eqj_ecl]);
  return absent;
}

dynamic v3_astronomy_Rotation_ECL_EQD(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $rot = callFn(v3_astronomy_Rotation_EQD_ECL, <dynamic>[$time]);
  return callFn(v3_astronomy_InverseRotation, <dynamic>[$rot]);
  return absent;
}

dynamic v3_astronomy_Rotation_ECL_HOR(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $observer = arg(argv, 1);
  ($time = callFn(v3_astronomy_MakeTime, <dynamic>[$time]));
  dynamic $ecl_eqd = callFn(v3_astronomy_Rotation_ECL_EQD, <dynamic>[$time]);
  dynamic $eqd_hor = callFn(v3_astronomy_Rotation_EQD_HOR, <dynamic>[$time, $observer]);
  return callFn(v3_astronomy_CombineRotation, <dynamic>[$ecl_eqd, $eqd_hor]);
  return absent;
}

dynamic v3_astronomy_Rotation_HOR_ECL(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $observer = arg(argv, 1);
  dynamic $rot = callFn(v3_astronomy_Rotation_ECL_HOR, <dynamic>[$time, $observer]);
  return callFn(v3_astronomy_InverseRotation, <dynamic>[$rot]);
  return absent;
}

dynamic v3_astronomy_Rotation_EQJ_GAL(dynamic self, List argv) {
  return construct(v3_astronomy_RotationMatrix, <dynamic>[
    <dynamic>[
      <dynamic>[(-0.0548624779711344), numberOf(0.4941095946388765), (-0.8676668813529025)],
      <dynamic>[(-0.8734572784246782), (-0.4447938112296831), (-0.1980677870294097)],
      <dynamic>[(-0.483800052994852), numberOf(0.7470034631630423), numberOf(0.4559861124470794)],
    ],
  ]);
  return absent;
}

dynamic v3_astronomy_Rotation_GAL_EQJ(dynamic self, List argv) {
  return construct(v3_astronomy_RotationMatrix, <dynamic>[
    <dynamic>[
      <dynamic>[(-0.0548624779711344), (-0.8734572784246782), (-0.483800052994852)],
      <dynamic>[numberOf(0.4941095946388765), (-0.4447938112296831), numberOf(0.7470034631630423)],
      <dynamic>[(-0.8676668813529025), (-0.1980677870294097), numberOf(0.4559861124470794)],
    ],
  ]);
  return absent;
}

dynamic v3_astronomy_Rotation_ECT_EQD(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $et = callFn(v3_astronomy_e_tilt, <dynamic>[
    callFn(v3_astronomy_MakeTime, <dynamic>[$time]),
  ]);
  dynamic $tobl = (get($et, "tobl") * v3_astronomy_DEG2RAD);
  dynamic $c = orbitCos($tobl);
  dynamic $s = orbitSin($tobl);
  return construct(v3_astronomy_RotationMatrix, <dynamic>[
    <dynamic>[
      <dynamic>[1, 0, 0],
      <dynamic>[0, numberOf($c), numberOf($s)],
      <dynamic>[0, (-$s), numberOf($c)],
    ],
  ]);
  return absent;
}

dynamic v3_astronomy_Rotation_EQD_ECT(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $et = callFn(v3_astronomy_e_tilt, <dynamic>[
    callFn(v3_astronomy_MakeTime, <dynamic>[$time]),
  ]);
  dynamic $tobl = (get($et, "tobl") * v3_astronomy_DEG2RAD);
  dynamic $c = orbitCos($tobl);
  dynamic $s = orbitSin($tobl);
  return construct(v3_astronomy_RotationMatrix, <dynamic>[
    <dynamic>[
      <dynamic>[1, 0, 0],
      <dynamic>[0, numberOf($c), (-$s)],
      <dynamic>[0, numberOf($s), numberOf($c)],
    ],
  ]);
  return absent;
}

dynamic v3_astronomy_ConstelNames = <dynamic>[
  <dynamic>["And", "Andromeda"],
  <dynamic>["Ant", "Antila"],
  <dynamic>["Aps", "Apus"],
  <dynamic>["Aql", "Aquila"],
  <dynamic>["Aqr", "Aquarius"],
  <dynamic>["Ara", "Ara"],
  <dynamic>["Ari", "Aries"],
  <dynamic>["Aur", "Auriga"],
  <dynamic>["Boo", "Bootes"],
  <dynamic>["Cae", "Caelum"],
  <dynamic>["Cam", "Camelopardis"],
  <dynamic>["Cap", "Capricornus"],
  <dynamic>["Car", "Carina"],
  <dynamic>["Cas", "Cassiopeia"],
  <dynamic>["Cen", "Centaurus"],
  <dynamic>["Cep", "Cepheus"],
  <dynamic>["Cet", "Cetus"],
  <dynamic>["Cha", "Chamaeleon"],
  <dynamic>["Cir", "Circinus"],
  <dynamic>["CMa", "Canis Major"],
  <dynamic>["CMi", "Canis Minor"],
  <dynamic>["Cnc", "Cancer"],
  <dynamic>["Col", "Columba"],
  <dynamic>["Com", "Coma Berenices"],
  <dynamic>["CrA", "Corona Australis"],
  <dynamic>["CrB", "Corona Borealis"],
  <dynamic>["Crt", "Crater"],
  <dynamic>["Cru", "Crux"],
  <dynamic>["Crv", "Corvus"],
  <dynamic>["CVn", "Canes Venatici"],
  <dynamic>["Cyg", "Cygnus"],
  <dynamic>["Del", "Delphinus"],
  <dynamic>["Dor", "Dorado"],
  <dynamic>["Dra", "Draco"],
  <dynamic>["Equ", "Equuleus"],
  <dynamic>["Eri", "Eridanus"],
  <dynamic>["For", "Fornax"],
  <dynamic>["Gem", "Gemini"],
  <dynamic>["Gru", "Grus"],
  <dynamic>["Her", "Hercules"],
  <dynamic>["Hor", "Horologium"],
  <dynamic>["Hya", "Hydra"],
  <dynamic>["Hyi", "Hydrus"],
  <dynamic>["Ind", "Indus"],
  <dynamic>["Lac", "Lacerta"],
  <dynamic>["Leo", "Leo"],
  <dynamic>["Lep", "Lepus"],
  <dynamic>["Lib", "Libra"],
  <dynamic>["LMi", "Leo Minor"],
  <dynamic>["Lup", "Lupus"],
  <dynamic>["Lyn", "Lynx"],
  <dynamic>["Lyr", "Lyra"],
  <dynamic>["Men", "Mensa"],
  <dynamic>["Mic", "Microscopium"],
  <dynamic>["Mon", "Monoceros"],
  <dynamic>["Mus", "Musca"],
  <dynamic>["Nor", "Norma"],
  <dynamic>["Oct", "Octans"],
  <dynamic>["Oph", "Ophiuchus"],
  <dynamic>["Ori", "Orion"],
  <dynamic>["Pav", "Pavo"],
  <dynamic>["Peg", "Pegasus"],
  <dynamic>["Per", "Perseus"],
  <dynamic>["Phe", "Phoenix"],
  <dynamic>["Pic", "Pictor"],
  <dynamic>["PsA", "Pisces Austrinus"],
  <dynamic>["Psc", "Pisces"],
  <dynamic>["Pup", "Puppis"],
  <dynamic>["Pyx", "Pyxis"],
  <dynamic>["Ret", "Reticulum"],
  <dynamic>["Scl", "Sculptor"],
  <dynamic>["Sco", "Scorpius"],
  <dynamic>["Sct", "Scutum"],
  <dynamic>["Ser", "Serpens"],
  <dynamic>["Sex", "Sextans"],
  <dynamic>["Sge", "Sagitta"],
  <dynamic>["Sgr", "Sagittarius"],
  <dynamic>["Tau", "Taurus"],
  <dynamic>["Tel", "Telescopium"],
  <dynamic>["TrA", "Triangulum Australe"],
  <dynamic>["Tri", "Triangulum"],
  <dynamic>["Tuc", "Tucana"],
  <dynamic>["UMa", "Ursa Major"],
  <dynamic>["UMi", "Ursa Minor"],
  <dynamic>["Vel", "Vela"],
  <dynamic>["Vir", "Virgo"],
  <dynamic>["Vol", "Volans"],
  <dynamic>["Vul", "Vulpecula"],
];
dynamic v3_astronomy_ConstelBounds = <dynamic>[
  <dynamic>[83, 0, 8640, 2112],
  <dynamic>[83, 2880, 5220, 2076],
  <dynamic>[83, 7560, 8280, 2068],
  <dynamic>[83, 6480, 7560, 2064],
  <dynamic>[15, 0, 2880, 2040],
  <dynamic>[10, 3300, 3840, 1968],
  <dynamic>[15, 0, 1800, 1920],
  <dynamic>[10, 3840, 5220, 1920],
  <dynamic>[83, 6300, 6480, 1920],
  <dynamic>[33, 7260, 7560, 1920],
  <dynamic>[15, 0, 1263, 1848],
  <dynamic>[10, 4140, 4890, 1848],
  <dynamic>[83, 5952, 6300, 1800],
  <dynamic>[15, 7260, 7440, 1800],
  <dynamic>[10, 2868, 3300, 1764],
  <dynamic>[33, 3300, 4080, 1764],
  <dynamic>[83, 4680, 5952, 1680],
  <dynamic>[13, 1116, 1230, 1632],
  <dynamic>[33, 7350, 7440, 1608],
  <dynamic>[33, 4080, 4320, 1596],
  <dynamic>[15, 0, 120, 1584],
  <dynamic>[83, 5040, 5640, 1584],
  <dynamic>[15, 8490, 8640, 1584],
  <dynamic>[33, 4320, 4860, 1536],
  <dynamic>[33, 4860, 5190, 1512],
  <dynamic>[15, 8340, 8490, 1512],
  <dynamic>[10, 2196, 2520, 1488],
  <dynamic>[33, 7200, 7350, 1476],
  <dynamic>[15, 7393.2, 7416, 1462],
  <dynamic>[10, 2520, 2868, 1440],
  <dynamic>[82, 2868, 3030, 1440],
  <dynamic>[33, 7116, 7200, 1428],
  <dynamic>[15, 7200, 7393.2, 1428],
  <dynamic>[15, 8232, 8340, 1418],
  <dynamic>[13, 0, 876, 1404],
  <dynamic>[33, 6990, 7116, 1392],
  <dynamic>[13, 612, 687, 1380],
  <dynamic>[13, 876, 1116, 1368],
  <dynamic>[10, 1116, 1140, 1368],
  <dynamic>[15, 8034, 8232, 1350],
  <dynamic>[10, 1800, 2196, 1344],
  <dynamic>[82, 5052, 5190, 1332],
  <dynamic>[33, 5190, 6990, 1332],
  <dynamic>[10, 1140, 1200, 1320],
  <dynamic>[15, 7968, 8034, 1320],
  <dynamic>[15, 7416, 7908, 1316],
  <dynamic>[13, 0, 612, 1296],
  <dynamic>[50, 2196, 2340, 1296],
  <dynamic>[82, 4350, 4860, 1272],
  <dynamic>[33, 5490, 5670, 1272],
  <dynamic>[15, 7908, 7968, 1266],
  <dynamic>[10, 1200, 1800, 1260],
  <dynamic>[13, 8232, 8400, 1260],
  <dynamic>[33, 5670, 6120, 1236],
  <dynamic>[62, 735, 906, 1212],
  <dynamic>[33, 6120, 6564, 1212],
  <dynamic>[13, 0, 492, 1200],
  <dynamic>[62, 492, 600, 1200],
  <dynamic>[50, 2340, 2448, 1200],
  <dynamic>[13, 8400, 8640, 1200],
  <dynamic>[82, 4860, 5052, 1164],
  <dynamic>[13, 0, 402, 1152],
  <dynamic>[13, 8490, 8640, 1152],
  <dynamic>[39, 6543, 6564, 1140],
  <dynamic>[33, 6564, 6870, 1140],
  <dynamic>[30, 6870, 6900, 1140],
  <dynamic>[62, 600, 735, 1128],
  <dynamic>[82, 3030, 3300, 1128],
  <dynamic>[13, 60, 312, 1104],
  <dynamic>[82, 4320, 4350, 1080],
  <dynamic>[50, 2448, 2652, 1068],
  <dynamic>[30, 7887, 7908, 1056],
  <dynamic>[30, 7875, 7887, 1050],
  <dynamic>[30, 6900, 6984, 1044],
  <dynamic>[82, 3300, 3660, 1008],
  <dynamic>[82, 3660, 3882, 960],
  <dynamic>[8, 5556, 5670, 960],
  <dynamic>[39, 5670, 5880, 960],
  <dynamic>[50, 3330, 3450, 954],
  <dynamic>[0, 0, 906, 882],
  <dynamic>[62, 906, 924, 882],
  <dynamic>[51, 6969, 6984, 876],
  <dynamic>[62, 1620, 1689, 864],
  <dynamic>[30, 7824, 7875, 864],
  <dynamic>[44, 7875, 7920, 864],
  <dynamic>[7, 2352, 2652, 852],
  <dynamic>[50, 2652, 2790, 852],
  <dynamic>[0, 0, 720, 840],
  <dynamic>[44, 7920, 8214, 840],
  <dynamic>[44, 8214, 8232, 828],
  <dynamic>[0, 8232, 8460, 828],
  <dynamic>[62, 924, 978, 816],
  <dynamic>[82, 3882, 3960, 816],
  <dynamic>[29, 4320, 4440, 816],
  <dynamic>[50, 2790, 3330, 804],
  <dynamic>[48, 3330, 3558, 804],
  <dynamic>[0, 258, 507, 792],
  <dynamic>[8, 5466, 5556, 792],
  <dynamic>[0, 8460, 8550, 770],
  <dynamic>[29, 4440, 4770, 768],
  <dynamic>[0, 8550, 8640, 752],
  <dynamic>[29, 5025, 5052, 738],
  <dynamic>[80, 870, 978, 736],
  <dynamic>[62, 978, 1620, 736],
  <dynamic>[7, 1620, 1710, 720],
  <dynamic>[51, 6543, 6969, 720],
  <dynamic>[82, 3960, 4320, 696],
  <dynamic>[30, 7080, 7530, 696],
  <dynamic>[7, 1710, 2118, 684],
  <dynamic>[48, 3558, 3780, 684],
  <dynamic>[29, 4770, 5025, 684],
  <dynamic>[0, 0, 24, 672],
  <dynamic>[80, 507, 600, 672],
  <dynamic>[7, 2118, 2352, 672],
  <dynamic>[37, 2838, 2880, 672],
  <dynamic>[30, 7530, 7824, 672],
  <dynamic>[30, 6933, 7080, 660],
  <dynamic>[80, 690, 870, 654],
  <dynamic>[25, 5820, 5880, 648],
  <dynamic>[8, 5430, 5466, 624],
  <dynamic>[25, 5466, 5820, 624],
  <dynamic>[51, 6612, 6792, 624],
  <dynamic>[48, 3870, 3960, 612],
  <dynamic>[51, 6792, 6933, 612],
  <dynamic>[80, 600, 690, 600],
  <dynamic>[66, 258, 306, 570],
  <dynamic>[48, 3780, 3870, 564],
  <dynamic>[87, 7650, 7710, 564],
  <dynamic>[77, 2052, 2118, 548],
  <dynamic>[0, 24, 51, 528],
  <dynamic>[73, 5730, 5772, 528],
  <dynamic>[37, 2118, 2238, 516],
  <dynamic>[87, 7140, 7290, 510],
  <dynamic>[87, 6792, 6930, 506],
  <dynamic>[0, 51, 306, 504],
  <dynamic>[87, 7290, 7404, 492],
  <dynamic>[37, 2811, 2838, 480],
  <dynamic>[87, 7404, 7650, 468],
  <dynamic>[87, 6930, 7140, 460],
  <dynamic>[6, 1182, 1212, 456],
  <dynamic>[75, 6792, 6840, 444],
  <dynamic>[59, 2052, 2076, 432],
  <dynamic>[37, 2238, 2271, 420],
  <dynamic>[75, 6840, 7140, 388],
  <dynamic>[77, 1788, 1920, 384],
  <dynamic>[39, 5730, 5790, 384],
  <dynamic>[75, 7140, 7290, 378],
  <dynamic>[77, 1662, 1788, 372],
  <dynamic>[77, 1920, 2016, 372],
  <dynamic>[23, 4620, 4860, 360],
  <dynamic>[39, 6210, 6570, 344],
  <dynamic>[23, 4272, 4620, 336],
  <dynamic>[37, 2700, 2811, 324],
  <dynamic>[39, 6030, 6210, 308],
  <dynamic>[61, 0, 51, 300],
  <dynamic>[77, 2016, 2076, 300],
  <dynamic>[37, 2520, 2700, 300],
  <dynamic>[61, 7602, 7680, 300],
  <dynamic>[37, 2271, 2496, 288],
  <dynamic>[39, 6570, 6792, 288],
  <dynamic>[31, 7515, 7578, 284],
  <dynamic>[61, 7578, 7602, 284],
  <dynamic>[45, 4146, 4272, 264],
  <dynamic>[59, 2247, 2271, 240],
  <dynamic>[37, 2496, 2520, 240],
  <dynamic>[21, 2811, 2853, 240],
  <dynamic>[61, 8580, 8640, 240],
  <dynamic>[6, 600, 1182, 238],
  <dynamic>[31, 7251, 7308, 204],
  <dynamic>[8, 4860, 5430, 192],
  <dynamic>[61, 8190, 8580, 180],
  <dynamic>[21, 2853, 3330, 168],
  <dynamic>[45, 3330, 3870, 168],
  <dynamic>[58, 6570, 6718.4, 150],
  <dynamic>[3, 6718.4, 6792, 150],
  <dynamic>[31, 7500, 7515, 144],
  <dynamic>[20, 2520, 2526, 132],
  <dynamic>[73, 6570, 6633, 108],
  <dynamic>[39, 5790, 6030, 96],
  <dynamic>[58, 6570, 6633, 72],
  <dynamic>[61, 7728, 7800, 66],
  <dynamic>[66, 0, 720, 48],
  <dynamic>[73, 6690, 6792, 48],
  <dynamic>[31, 7308, 7500, 48],
  <dynamic>[34, 7500, 7680, 48],
  <dynamic>[61, 7680, 7728, 48],
  <dynamic>[61, 7920, 8190, 48],
  <dynamic>[61, 7800, 7920, 42],
  <dynamic>[20, 2526, 2592, 36],
  <dynamic>[77, 1290, 1662, 0],
  <dynamic>[59, 1662, 1680, 0],
  <dynamic>[20, 2592, 2910, 0],
  <dynamic>[85, 5280, 5430, 0],
  <dynamic>[58, 6420, 6570, 0],
  <dynamic>[16, 954, 1182, (-42)],
  <dynamic>[77, 1182, 1290, (-42)],
  <dynamic>[73, 5430, 5856, (-78)],
  <dynamic>[59, 1680, 1830, (-96)],
  <dynamic>[59, 2100, 2247, (-96)],
  <dynamic>[73, 6420, 6468, (-96)],
  <dynamic>[73, 6570, 6690, (-96)],
  <dynamic>[3, 6690, 6792, (-96)],
  <dynamic>[66, 8190, 8580, (-96)],
  <dynamic>[45, 3870, 4146, (-144)],
  <dynamic>[85, 4146, 4260, (-144)],
  <dynamic>[66, 0, 120, (-168)],
  <dynamic>[66, 8580, 8640, (-168)],
  <dynamic>[85, 5130, 5280, (-192)],
  <dynamic>[58, 5730, 5856, (-192)],
  <dynamic>[3, 7200, 7392, (-216)],
  <dynamic>[4, 7680, 7872, (-216)],
  <dynamic>[58, 6180, 6468, (-240)],
  <dynamic>[54, 2100, 2910, (-264)],
  <dynamic>[35, 1770, 1830, (-264)],
  <dynamic>[59, 1830, 2100, (-264)],
  <dynamic>[41, 2910, 3012, (-264)],
  <dynamic>[74, 3450, 3870, (-264)],
  <dynamic>[85, 4260, 4620, (-264)],
  <dynamic>[58, 6330, 6360, (-280)],
  <dynamic>[3, 6792, 7200, (-288.8)],
  <dynamic>[35, 1740, 1770, (-348)],
  <dynamic>[4, 7392, 7680, (-360)],
  <dynamic>[73, 6180, 6570, (-384)],
  <dynamic>[72, 6570, 6792, (-384)],
  <dynamic>[41, 3012, 3090, (-408)],
  <dynamic>[58, 5856, 5895, (-438)],
  <dynamic>[41, 3090, 3270, (-456)],
  <dynamic>[26, 3870, 3900, (-456)],
  <dynamic>[71, 5856, 5895, (-462)],
  <dynamic>[47, 5640, 5730, (-480)],
  <dynamic>[28, 4530, 4620, (-528)],
  <dynamic>[85, 4620, 5130, (-528)],
  <dynamic>[41, 3270, 3510, (-576)],
  <dynamic>[16, 600, 954, (-585.2)],
  <dynamic>[35, 954, 1350, (-585.2)],
  <dynamic>[26, 3900, 4260, (-588)],
  <dynamic>[28, 4260, 4530, (-588)],
  <dynamic>[47, 5130, 5370, (-588)],
  <dynamic>[58, 5856, 6030, (-590)],
  <dynamic>[16, 0, 600, (-612)],
  <dynamic>[11, 7680, 7872, (-612)],
  <dynamic>[4, 7872, 8580, (-612)],
  <dynamic>[16, 8580, 8640, (-612)],
  <dynamic>[41, 3510, 3690, (-636)],
  <dynamic>[35, 1692, 1740, (-654)],
  <dynamic>[46, 1740, 2202, (-654)],
  <dynamic>[11, 7200, 7680, (-672)],
  <dynamic>[41, 3690, 3810, (-700)],
  <dynamic>[41, 4530, 5370, (-708)],
  <dynamic>[47, 5370, 5640, (-708)],
  <dynamic>[71, 5640, 5760, (-708)],
  <dynamic>[35, 1650, 1692, (-720)],
  <dynamic>[58, 6030, 6336, (-720)],
  <dynamic>[76, 6336, 6420, (-720)],
  <dynamic>[41, 3810, 3900, (-748)],
  <dynamic>[19, 2202, 2652, (-792)],
  <dynamic>[41, 4410, 4530, (-792)],
  <dynamic>[41, 3900, 4410, (-840)],
  <dynamic>[36, 1260, 1350, (-864)],
  <dynamic>[68, 3012, 3372, (-882)],
  <dynamic>[35, 1536, 1650, (-888)],
  <dynamic>[76, 6420, 6900, (-888)],
  <dynamic>[65, 7680, 8280, (-888)],
  <dynamic>[70, 8280, 8400, (-888)],
  <dynamic>[36, 1080, 1260, (-950)],
  <dynamic>[1, 3372, 3960, (-954)],
  <dynamic>[70, 0, 600, (-960)],
  <dynamic>[36, 600, 1080, (-960)],
  <dynamic>[35, 1392, 1536, (-960)],
  <dynamic>[70, 8400, 8640, (-960)],
  <dynamic>[14, 5100, 5370, (-1008)],
  <dynamic>[49, 5640, 5760, (-1008)],
  <dynamic>[71, 5760, 5911.5, (-1008)],
  <dynamic>[9, 1740, 1800, (-1032)],
  <dynamic>[22, 1800, 2370, (-1032)],
  <dynamic>[67, 2880, 3012, (-1032)],
  <dynamic>[35, 1230, 1392, (-1056)],
  <dynamic>[71, 5911.5, 6420, (-1092)],
  <dynamic>[24, 6420, 6900, (-1092)],
  <dynamic>[76, 6900, 7320, (-1092)],
  <dynamic>[53, 7320, 7680, (-1092)],
  <dynamic>[35, 1080, 1230, (-1104)],
  <dynamic>[9, 1620, 1740, (-1116)],
  <dynamic>[49, 5520, 5640, (-1152)],
  <dynamic>[63, 0, 840, (-1156)],
  <dynamic>[35, 960, 1080, (-1176)],
  <dynamic>[40, 1470, 1536, (-1176)],
  <dynamic>[9, 1536, 1620, (-1176)],
  <dynamic>[38, 7680, 7920, (-1200)],
  <dynamic>[67, 2160, 2880, (-1218)],
  <dynamic>[84, 2880, 2940, (-1218)],
  <dynamic>[35, 870, 960, (-1224)],
  <dynamic>[40, 1380, 1470, (-1224)],
  <dynamic>[63, 0, 660, (-1236)],
  <dynamic>[12, 2160, 2220, (-1260)],
  <dynamic>[84, 2940, 3042, (-1272)],
  <dynamic>[40, 1260, 1380, (-1276)],
  <dynamic>[32, 1380, 1440, (-1276)],
  <dynamic>[63, 0, 570, (-1284)],
  <dynamic>[35, 780, 870, (-1296)],
  <dynamic>[64, 1620, 1800, (-1296)],
  <dynamic>[49, 5418, 5520, (-1296)],
  <dynamic>[84, 3042, 3180, (-1308)],
  <dynamic>[12, 2220, 2340, (-1320)],
  <dynamic>[14, 4260, 4620, (-1320)],
  <dynamic>[49, 5100, 5418, (-1320)],
  <dynamic>[56, 5418, 5520, (-1320)],
  <dynamic>[32, 1440, 1560, (-1356)],
  <dynamic>[84, 3180, 3960, (-1356)],
  <dynamic>[14, 3960, 4050, (-1356)],
  <dynamic>[5, 6300, 6480, (-1368)],
  <dynamic>[78, 6480, 7320, (-1368)],
  <dynamic>[38, 7920, 8400, (-1368)],
  <dynamic>[40, 1152, 1260, (-1380)],
  <dynamic>[64, 1800, 1980, (-1380)],
  <dynamic>[12, 2340, 2460, (-1392)],
  <dynamic>[63, 0, 480, (-1404)],
  <dynamic>[35, 480, 780, (-1404)],
  <dynamic>[63, 8400, 8640, (-1404)],
  <dynamic>[32, 1560, 1650, (-1416)],
  <dynamic>[56, 5520, 5911.5, (-1440)],
  <dynamic>[43, 7320, 7680, (-1440)],
  <dynamic>[64, 1980, 2160, (-1464)],
  <dynamic>[18, 5460, 5520, (-1464)],
  <dynamic>[5, 5911.5, 5970, (-1464)],
  <dynamic>[18, 5370, 5460, (-1526)],
  <dynamic>[5, 5970, 6030, (-1526)],
  <dynamic>[64, 2160, 2460, (-1536)],
  <dynamic>[12, 2460, 3252, (-1536)],
  <dynamic>[14, 4050, 4260, (-1536)],
  <dynamic>[27, 4260, 4620, (-1536)],
  <dynamic>[14, 4620, 5232, (-1536)],
  <dynamic>[18, 4860, 4920, (-1560)],
  <dynamic>[5, 6030, 6060, (-1560)],
  <dynamic>[40, 780, 1152, (-1620)],
  <dynamic>[69, 1152, 1650, (-1620)],
  <dynamic>[18, 5310, 5370, (-1620)],
  <dynamic>[5, 6060, 6300, (-1620)],
  <dynamic>[60, 6300, 6480, (-1620)],
  <dynamic>[81, 7920, 8400, (-1620)],
  <dynamic>[32, 1650, 2370, (-1680)],
  <dynamic>[18, 4920, 5310, (-1680)],
  <dynamic>[79, 5310, 6120, (-1680)],
  <dynamic>[81, 0, 480, (-1800)],
  <dynamic>[42, 1260, 1650, (-1800)],
  <dynamic>[86, 2370, 3252, (-1800)],
  <dynamic>[12, 3252, 4050, (-1800)],
  <dynamic>[55, 4050, 4920, (-1800)],
  <dynamic>[60, 6480, 7680, (-1800)],
  <dynamic>[43, 7680, 8400, (-1800)],
  <dynamic>[81, 8400, 8640, (-1800)],
  <dynamic>[81, 270, 480, (-1824)],
  <dynamic>[42, 0, 1260, (-1980)],
  <dynamic>[17, 2760, 4920, (-1980)],
  <dynamic>[2, 4920, 6480, (-1980)],
  <dynamic>[52, 1260, 2760, (-2040)],
  <dynamic>[57, 0, 8640, (-2160)],
];
dynamic v3_astronomy_ConstelRot = absent;
dynamic v3_astronomy_Epoch2000 = absent;
dynamic v3_astronomy_ConstellationInfo = DartClass(
  "ConstellationInfo",
  (dynamic self, List argv) {
    dynamic $symbol = arg(argv, 0);
    dynamic $name = arg(argv, 1);
    dynamic $ra1875 = arg(argv, 2);
    dynamic $dec1875 = arg(argv, 3);
    put(self, "symbol", $symbol);
    put(self, "name", $name);
    put(self, "ra1875", $ra1875);
    put(self, "dec1875", $dec1875);
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_Constellation(dynamic self, List argv) {
  dynamic $ra = arg(argv, 0);
  dynamic $dec = arg(argv, 1);
  callFn(v3_astronomy_VerifyNumber, <dynamic>[$ra]);
  callFn(v3_astronomy_VerifyNumber, <dynamic>[$dec]);
  if ((truth(relation($dec, "<", (-90))) || truth(relation($dec, ">", numberOf(90))))) {
    throw "Invalid declination angle. Must be -90..+90.";
  }
  ($ra = remainder($ra, 24));
  if (truth(relation($ra, "<", 0))) {
    ($ra = plus($ra, 24));
  }
  if (!truth(v3_astronomy_ConstelRot)) {
    (v3_astronomy_ConstelRot = callFn(v3_astronomy_Rotation_EQJ_EQD, <dynamic>[
      construct(v3_astronomy_AstroTime, <dynamic>[(-45655.74141261017)]),
    ]));
    (v3_astronomy_Epoch2000 = construct(v3_astronomy_AstroTime, <dynamic>[0]));
  }
  dynamic $sph2000 = construct(v3_astronomy_Spherical, <dynamic>[$dec, (15 * $ra), 1]);
  dynamic $vec2000 = callFn(v3_astronomy_VectorFromSphere, <dynamic>[$sph2000, v3_astronomy_Epoch2000]);
  dynamic $vec1875 = callFn(v3_astronomy_RotateVector, <dynamic>[v3_astronomy_ConstelRot, $vec2000]);
  dynamic $equ1875 = callFn(v3_astronomy_EquatorFromVector, <dynamic>[$vec1875]);
  dynamic $fd = (10 / (4 * 60));
  dynamic $fr = ($fd / 15);
  for (final loop14 in valuesOf(v3_astronomy_ConstelBounds)) {
    dynamic $b = loop14;
    {
      dynamic $dec = (get($b, keyOf(3)) * $fd);
      dynamic $ra_lo = (get($b, keyOf(1)) * $fr);
      dynamic $ra_hi = (get($b, keyOf(2)) * $fr);
      if (((truth(relation($dec, "<=", get($equ1875, "dec"))) && truth(relation($ra_lo, "<=", get($equ1875, "ra")))) &&
          truth(relation(get($equ1875, "ra"), "<", $ra_hi)))) {
        dynamic $c = get(v3_astronomy_ConstelNames, keyOf(get($b, keyOf(0))));
        return construct(v3_astronomy_ConstellationInfo, <dynamic>[
          get($c, keyOf(0)),
          get($c, keyOf(1)),
          get($equ1875, "ra"),
          get($equ1875, "dec"),
        ]);
      }
    }
  }
  throw "Unable to find constellation for given coordinates.";
  return absent;
}

dynamic v3_astronomy_EclipseKind = <String, dynamic>{
  "Penumbral": "penumbral",
  "Partial": "partial",
  "Annular": "annular",
  "Total": "total",
};
dynamic v3_astronomy_LunarEclipseInfo = DartClass(
  "LunarEclipseInfo",
  (dynamic self, List argv) {
    dynamic $kind = arg(argv, 0);
    dynamic $obscuration = arg(argv, 1);
    dynamic $peak = arg(argv, 2);
    dynamic $sd_penum = arg(argv, 3);
    dynamic $sd_partial = arg(argv, 4);
    dynamic $sd_total = arg(argv, 5);
    put(self, "kind", $kind);
    put(self, "obscuration", $obscuration);
    put(self, "peak", $peak);
    put(self, "sd_penum", $sd_penum);
    put(self, "sd_partial", $sd_partial);
    put(self, "sd_total", $sd_total);
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_ShadowInfo = DartClass(
  "ShadowInfo",
  (dynamic self, List argv) {
    dynamic $time = arg(argv, 0);
    dynamic $u = arg(argv, 1);
    dynamic $r = arg(argv, 2);
    dynamic $k = arg(argv, 3);
    dynamic $p = arg(argv, 4);
    dynamic $target = arg(argv, 5);
    dynamic $dir = arg(argv, 6);
    put(self, "time", $time);
    put(self, "u", $u);
    put(self, "r", $r);
    put(self, "k", $k);
    put(self, "p", $p);
    put(self, "target", $target);
    put(self, "dir", $dir);
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_CalcShadow(dynamic self, List argv) {
  dynamic $body_radius_km = arg(argv, 0);
  dynamic $time = arg(argv, 1);
  dynamic $target = arg(argv, 2);
  dynamic $dir = arg(argv, 3);
  dynamic $u =
      (plus(
        plus((get($dir, "x") * get($target, "x")), (get($dir, "y") * get($target, "y"))),
        (get($dir, "z") * get($target, "z")),
      ) /
      plus(
        plus((get($dir, "x") * get($dir, "x")), (get($dir, "y") * get($dir, "y"))),
        (get($dir, "z") * get($dir, "z")),
      ));
  dynamic $dx = (($u * get($dir, "x")) - get($target, "x"));
  dynamic $dy = (($u * get($dir, "y")) - get($target, "y"));
  dynamic $dz = (($u * get($dir, "z")) - get($target, "z"));
  dynamic $r = (v3_astronomy_KM_PER_AU * invoke(mathClass, "hypot", <dynamic>[$dx, $dy, $dz]));
  dynamic $k = (numberOf(v3_astronomy_SUN_RADIUS_KM) - (plus(1, $u) * (v3_astronomy_SUN_RADIUS_KM - $body_radius_km)));
  dynamic $p = plus((-v3_astronomy_SUN_RADIUS_KM), (plus(1, $u) * plus(v3_astronomy_SUN_RADIUS_KM, $body_radius_km)));
  return construct(v3_astronomy_ShadowInfo, <dynamic>[$time, $u, $r, $k, $p, $target, $dir]);
  return absent;
}

dynamic v3_astronomy_EarthShadow(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $s = callFn(v3_astronomy_GeoVector, <dynamic>[get(v3_astronomy_Body, "Sun"), $time, true]);
  dynamic $e = construct(v3_astronomy_Vector, <dynamic>[
    (-get($s, "x")),
    (-get($s, "y")),
    (-get($s, "z")),
    get($s, "t"),
  ]);
  dynamic $m = callFn(v3_astronomy_GeoMoon, <dynamic>[$time]);
  return callFn(v3_astronomy_CalcShadow, <dynamic>[v3_astronomy_EARTH_ECLIPSE_RADIUS_KM, $time, $m, $e]);
  return absent;
}

dynamic v3_astronomy_MoonShadow(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $s = callFn(v3_astronomy_GeoVector, <dynamic>[get(v3_astronomy_Body, "Sun"), $time, true]);
  dynamic $m = callFn(v3_astronomy_GeoMoon, <dynamic>[$time]);
  dynamic $e = construct(v3_astronomy_Vector, <dynamic>[
    (-get($m, "x")),
    (-get($m, "y")),
    (-get($m, "z")),
    get($m, "t"),
  ]);
  put($m, "x", (get($m, "x") - get($s, "x")));
  put($m, "y", (get($m, "y") - get($s, "y")));
  put($m, "z", (get($m, "z") - get($s, "z")));
  return callFn(v3_astronomy_CalcShadow, <dynamic>[v3_astronomy_MOON_MEAN_RADIUS_KM, $time, $e, $m]);
  return absent;
}

dynamic v3_astronomy_LocalMoonShadow(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $observer = arg(argv, 1);
  dynamic $pos = callFn(v3_astronomy_geo_pos, <dynamic>[$time, $observer]);
  dynamic $s = callFn(v3_astronomy_GeoVector, <dynamic>[get(v3_astronomy_Body, "Sun"), $time, true]);
  dynamic $m = callFn(v3_astronomy_GeoMoon, <dynamic>[$time]);
  dynamic $o = construct(v3_astronomy_Vector, <dynamic>[
    (get($pos, keyOf(0)) - get($m, "x")),
    (get($pos, keyOf(1)) - get($m, "y")),
    (get($pos, keyOf(2)) - get($m, "z")),
    $time,
  ]);
  put($m, "x", (get($m, "x") - get($s, "x")));
  put($m, "y", (get($m, "y") - get($s, "y")));
  put($m, "z", (get($m, "z") - get($s, "z")));
  return callFn(v3_astronomy_CalcShadow, <dynamic>[v3_astronomy_MOON_MEAN_RADIUS_KM, $time, $o, $m]);
  return absent;
}

dynamic v3_astronomy_PlanetShadow(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $planet_radius_km = arg(argv, 1);
  dynamic $time = arg(argv, 2);
  dynamic $g = callFn(v3_astronomy_GeoVector, <dynamic>[$body, $time, true]);
  dynamic $e = callFn(v3_astronomy_GeoVector, <dynamic>[get(v3_astronomy_Body, "Sun"), $time, true]);
  dynamic $p = construct(v3_astronomy_Vector, <dynamic>[
    (get($g, "x") - get($e, "x")),
    (get($g, "y") - get($e, "y")),
    (get($g, "z") - get($e, "z")),
    $time,
  ]);
  put($e, "x", (-get($g, "x")));
  put($e, "y", (-get($g, "y")));
  put($e, "z", (-get($g, "z")));
  return callFn(v3_astronomy_CalcShadow, <dynamic>[$planet_radius_km, $time, $e, $p]);
  return absent;
}

dynamic v3_astronomy_ShadowDistanceSlope(dynamic self, List argv) {
  dynamic $shadowfunc = arg(argv, 0);
  dynamic $time = arg(argv, 1);
  dynamic $dt = (1 / 86400);
  dynamic $t1 = invoke($time, "AddDays", <dynamic>[(-$dt)]);
  dynamic $t2 = invoke($time, "AddDays", <dynamic>[numberOf($dt)]);
  dynamic $shadow1 = callFn($shadowfunc, <dynamic>[$t1]);
  dynamic $shadow2 = callFn($shadowfunc, <dynamic>[$t2]);
  return ((get($shadow2, "r") - get($shadow1, "r")) / $dt);
  return absent;
}

dynamic v3_astronomy_PlanetShadowSlope(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $planet_radius_km = arg(argv, 1);
  dynamic $time = arg(argv, 2);
  dynamic $dt = (1 / 86400);
  dynamic $shadow1 = callFn(v3_astronomy_PlanetShadow, <dynamic>[
    $body,
    $planet_radius_km,
    invoke($time, "AddDays", <dynamic>[(-$dt)]),
  ]);
  dynamic $shadow2 = callFn(v3_astronomy_PlanetShadow, <dynamic>[
    $body,
    $planet_radius_km,
    invoke($time, "AddDays", <dynamic>[numberOf($dt)]),
  ]);
  return ((get($shadow2, "r") - get($shadow1, "r")) / $dt);
  return absent;
}

dynamic v3_astronomy_PeakEarthShadow(dynamic self, List argv) {
  dynamic $search_center_time = arg(argv, 0);
  dynamic $window = 0.03;
  dynamic $t1 = invoke($search_center_time, "AddDays", <dynamic>[(-$window)]);
  dynamic $t2 = invoke($search_center_time, "AddDays", <dynamic>[numberOf($window)]);
  dynamic $tx = callFn(v3_astronomy_Search, <dynamic>[
    (dynamic self, List argv) {
      dynamic $time = arg(argv, 0);
      return callFn(v3_astronomy_ShadowDistanceSlope, <dynamic>[v3_astronomy_EarthShadow, $time]);
    },
    $t1,
    $t2,
  ]);
  if (!truth($tx)) {
    throw "Failed to find peak Earth shadow time.";
  }
  return callFn(v3_astronomy_EarthShadow, <dynamic>[$tx]);
  return absent;
}

dynamic v3_astronomy_PeakMoonShadow(dynamic self, List argv) {
  dynamic $search_center_time = arg(argv, 0);
  dynamic $window = 0.03;
  dynamic $t1 = invoke($search_center_time, "AddDays", <dynamic>[(-$window)]);
  dynamic $t2 = invoke($search_center_time, "AddDays", <dynamic>[numberOf($window)]);
  dynamic $tx = callFn(v3_astronomy_Search, <dynamic>[
    (dynamic self, List argv) {
      dynamic $time = arg(argv, 0);
      return callFn(v3_astronomy_ShadowDistanceSlope, <dynamic>[v3_astronomy_MoonShadow, $time]);
    },
    $t1,
    $t2,
  ]);
  if (!truth($tx)) {
    throw "Failed to find peak Moon shadow time.";
  }
  return callFn(v3_astronomy_MoonShadow, <dynamic>[$tx]);
  return absent;
}

dynamic v3_astronomy_PeakPlanetShadow(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $planet_radius_km = arg(argv, 1);
  dynamic $search_center_time = arg(argv, 2);
  dynamic $window = 1;
  dynamic $t1 = invoke($search_center_time, "AddDays", <dynamic>[(-$window)]);
  dynamic $t2 = invoke($search_center_time, "AddDays", <dynamic>[numberOf($window)]);
  dynamic $tx = callFn(v3_astronomy_Search, <dynamic>[
    (dynamic self, List argv) {
      dynamic $time = arg(argv, 0);
      return callFn(v3_astronomy_PlanetShadowSlope, <dynamic>[$body, $planet_radius_km, $time]);
    },
    $t1,
    $t2,
  ]);
  if (!truth($tx)) {
    throw "Failed to find peak planet shadow time.";
  }
  return callFn(v3_astronomy_PlanetShadow, <dynamic>[$body, $planet_radius_km, $tx]);
  return absent;
}

dynamic v3_astronomy_PeakLocalMoonShadow(dynamic self, List argv) {
  dynamic $search_center_time = arg(argv, 0);
  dynamic $observer = arg(argv, 1);
  dynamic $window = 0.2;
  dynamic $t1 = invoke($search_center_time, "AddDays", <dynamic>[(-$window)]);
  dynamic $t2 = invoke($search_center_time, "AddDays", <dynamic>[numberOf($window)]);
  dynamic $shadowfunc(dynamic self, List argv) {
    dynamic $time = arg(argv, 0);
    return callFn(v3_astronomy_LocalMoonShadow, <dynamic>[$time, $observer]);
    return absent;
  }

  dynamic $time = callFn(v3_astronomy_Search, <dynamic>[
    (dynamic self, List argv) {
      dynamic $time = arg(argv, 0);
      return callFn(v3_astronomy_ShadowDistanceSlope, <dynamic>[$shadowfunc, $time]);
    },
    $t1,
    $t2,
  ]);
  if (!truth($time)) {
    throw ["PeakLocalMoonShadow: search failure for search_center_time = ", textOf($search_center_time), ""].join();
  }
  return callFn(v3_astronomy_LocalMoonShadow, <dynamic>[$time, $observer]);
  return absent;
}

dynamic v3_astronomy_ShadowSemiDurationMinutes(dynamic self, List argv) {
  dynamic $center_time = arg(argv, 0);
  dynamic $radius_limit = arg(argv, 1);
  dynamic $window_minutes = arg(argv, 2);
  dynamic $window = ($window_minutes / (24 * 60));
  dynamic $before = invoke($center_time, "AddDays", <dynamic>[(-$window)]);
  dynamic $after = invoke($center_time, "AddDays", <dynamic>[numberOf($window)]);
  dynamic $t1 = callFn(v3_astronomy_Search, <dynamic>[
    (dynamic self, List argv) {
      dynamic $time = arg(argv, 0);
      return (-(get(callFn(v3_astronomy_EarthShadow, <dynamic>[$time]), "r") - $radius_limit));
    },
    $before,
    $center_time,
  ]);
  dynamic $t2 = callFn(v3_astronomy_Search, <dynamic>[
    (dynamic self, List argv) {
      dynamic $time = arg(argv, 0);
      return numberOf((get(callFn(v3_astronomy_EarthShadow, <dynamic>[$time]), "r") - $radius_limit));
    },
    $center_time,
    $after,
  ]);
  if ((!truth($t1) || !truth($t2))) {
    throw "Failed to find shadow semiduration";
  }
  return ((get($t2, "ut") - get($t1, "ut")) * ((24 * 60) / 2));
  return absent;
}

dynamic v3_astronomy_MoonEclipticLatitudeDegrees(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $moon = callFn(v3_astronomy_CalcMoon, <dynamic>[$time]);
  return (v3_astronomy_RAD2DEG * get($moon, "geo_eclip_lat"));
  return absent;
}

dynamic v3_astronomy_Obscuration(dynamic self, List argv) {
  dynamic $a = arg(argv, 0);
  dynamic $b = arg(argv, 1);
  dynamic $c = arg(argv, 2);
  if (truth(relation($a, "<=", 0))) {
    throw "Radius of first disc must be positive.";
  }
  if (truth(relation($b, "<=", 0))) {
    throw "Radius of second disc must be positive.";
  }
  if (truth(relation($c, "<", 0))) {
    throw "Distance between discs is not allowed to be negative.";
  }
  if (truth(relation($c, ">=", plus($a, $b)))) {
    return 0;
  }
  if (truth(equalLoose($c, 0))) {
    return (truth(relation($a, "<=", $b)) ? 1 : (($b * $b) / ($a * $a)));
  }
  dynamic $x = (plus((($a * $a) - ($b * $b)), ($c * $c)) / (2 * $c));
  dynamic $radicand = (($a * $a) - ($x * $x));
  if (truth(relation($radicand, "<=", 0))) {
    return (truth(relation($a, "<=", $b)) ? 1 : (($b * $b) / ($a * $a)));
  }
  dynamic $y = math.sqrt($radicand);
  dynamic $lens1 = ((($a * $a) * math.acos(($x / $a))) - ($x * $y));
  dynamic $lens2 = ((($b * $b) * math.acos((($c - $x) / $b))) - (($c - $x) * $y));
  return (plus($lens1, $lens2) / ((get(mathClass, "PI") * $a) * $a));
  return absent;
}

dynamic v3_astronomy_SolarEclipseObscuration(dynamic self, List argv) {
  dynamic $hm = arg(argv, 0);
  dynamic $lo = arg(argv, 1);
  dynamic $ho = construct(v3_astronomy_Vector, <dynamic>[
    plus(get($hm, "x"), get($lo, "x")),
    plus(get($hm, "y"), get($lo, "y")),
    plus(get($hm, "z"), get($lo, "z")),
    get($hm, "t"),
  ]);
  dynamic $sun_radius = math.asin((v3_astronomy_SUN_RADIUS_AU / invoke($ho, "Length", <dynamic>[])));
  dynamic $moon_radius = math.asin((v3_astronomy_MOON_POLAR_RADIUS_AU / invoke($lo, "Length", <dynamic>[])));
  dynamic $sun_moon_separation = callFn(v3_astronomy_AngleBetween, <dynamic>[$lo, $ho]);
  dynamic $obscuration = callFn(v3_astronomy_Obscuration, <dynamic>[
    $sun_radius,
    $moon_radius,
    ($sun_moon_separation * v3_astronomy_DEG2RAD),
  ]);
  return invoke(mathClass, "min", <dynamic>[0.9999, $obscuration]);
  return absent;
}

dynamic v3_astronomy_SearchLunarEclipse(dynamic self, List argv) {
  dynamic $date = arg(argv, 0);
  dynamic $PruneLatitude = 1.8;
  dynamic $fmtime = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
  {
    dynamic $fmcount = 0;
    for (; truth(relation($fmcount, "<", 12)); (++$fmcount)) {
      dynamic $fullmoon = callFn(v3_astronomy_SearchMoonPhase, <dynamic>[180, $fmtime, 40]);
      if (!truth($fullmoon)) {
        throw "Cannot find full moon.";
      }
      dynamic $eclip_lat = callFn(v3_astronomy_MoonEclipticLatitudeDegrees, <dynamic>[$fullmoon]);
      if (truth(relation(invoke(mathClass, "abs", <dynamic>[$eclip_lat]), "<", $PruneLatitude))) {
        dynamic $shadow = callFn(v3_astronomy_PeakEarthShadow, <dynamic>[$fullmoon]);
        if (truth(relation(get($shadow, "r"), "<", plus(get($shadow, "p"), v3_astronomy_MOON_MEAN_RADIUS_KM)))) {
          dynamic $kind = get(v3_astronomy_EclipseKind, "Penumbral");
          dynamic $obscuration = 0;
          dynamic $sd_total = 0;
          dynamic $sd_partial = 0;
          dynamic $sd_penum = callFn(v3_astronomy_ShadowSemiDurationMinutes, <dynamic>[
            get($shadow, "time"),
            plus(get($shadow, "p"), v3_astronomy_MOON_MEAN_RADIUS_KM),
            200,
          ]);
          if (truth(relation(get($shadow, "r"), "<", plus(get($shadow, "k"), v3_astronomy_MOON_MEAN_RADIUS_KM)))) {
            ($kind = get(v3_astronomy_EclipseKind, "Partial"));
            ($sd_partial = callFn(v3_astronomy_ShadowSemiDurationMinutes, <dynamic>[
              get($shadow, "time"),
              plus(get($shadow, "k"), v3_astronomy_MOON_MEAN_RADIUS_KM),
              $sd_penum,
            ]));
            if (truth(relation(plus(get($shadow, "r"), v3_astronomy_MOON_MEAN_RADIUS_KM), "<", get($shadow, "k")))) {
              ($kind = get(v3_astronomy_EclipseKind, "Total"));
              ($obscuration = 1);
              ($sd_total = callFn(v3_astronomy_ShadowSemiDurationMinutes, <dynamic>[
                get($shadow, "time"),
                (get($shadow, "k") - v3_astronomy_MOON_MEAN_RADIUS_KM),
                $sd_partial,
              ]));
            } else {
              ($obscuration = callFn(v3_astronomy_Obscuration, <dynamic>[
                v3_astronomy_MOON_MEAN_RADIUS_KM,
                get($shadow, "k"),
                get($shadow, "r"),
              ]));
            }
          }
          return construct(v3_astronomy_LunarEclipseInfo, <dynamic>[
            $kind,
            $obscuration,
            get($shadow, "time"),
            $sd_penum,
            $sd_partial,
            $sd_total,
          ]);
        }
      }
      ($fmtime = invoke($fullmoon, "AddDays", <dynamic>[10]));
    }
  }
  throw "Failed to find lunar eclipse within 12 full moons.";
  return absent;
}

dynamic v3_astronomy_GlobalSolarEclipseInfo = DartClass(
  "GlobalSolarEclipseInfo",
  (dynamic self, List argv) {
    dynamic $kind = arg(argv, 0);
    dynamic $obscuration = arg(argv, 1);
    dynamic $peak = arg(argv, 2);
    dynamic $distance = arg(argv, 3);
    dynamic $latitude = arg(argv, 4);
    dynamic $longitude = arg(argv, 5);
    put(self, "kind", $kind);
    put(self, "obscuration", $obscuration);
    put(self, "peak", $peak);
    put(self, "distance", $distance);
    put(self, "latitude", $latitude);
    put(self, "longitude", $longitude);
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_EclipseKindFromUmbra(dynamic self, List argv) {
  dynamic $k = arg(argv, 0);
  return (truth(relation($k, ">", 0.014))
      ? get(v3_astronomy_EclipseKind, "Total")
      : get(v3_astronomy_EclipseKind, "Annular"));
  return absent;
}

dynamic v3_astronomy_GeoidIntersect(dynamic self, List argv) {
  dynamic $shadow = arg(argv, 0);
  dynamic $kind = get(v3_astronomy_EclipseKind, "Partial");
  dynamic $peak = get($shadow, "time");
  dynamic $distance = get($shadow, "r");
  dynamic $latitude = absent;
  dynamic $longitude = absent;
  dynamic $rot = callFn(v3_astronomy_Rotation_EQJ_EQD, <dynamic>[get($shadow, "time")]);
  dynamic $v = callFn(v3_astronomy_RotateVector, <dynamic>[$rot, get($shadow, "dir")]);
  dynamic $e = callFn(v3_astronomy_RotateVector, <dynamic>[$rot, get($shadow, "target")]);
  put($v, "x", (get($v, "x") * v3_astronomy_KM_PER_AU));
  put($v, "y", (get($v, "y") * v3_astronomy_KM_PER_AU));
  put($v, "z", (get($v, "z") * (v3_astronomy_KM_PER_AU / v3_astronomy_EARTH_FLATTENING)));
  put($e, "x", (get($e, "x") * v3_astronomy_KM_PER_AU));
  put($e, "y", (get($e, "y") * v3_astronomy_KM_PER_AU));
  put($e, "z", (get($e, "z") * (v3_astronomy_KM_PER_AU / v3_astronomy_EARTH_FLATTENING)));
  dynamic $R = v3_astronomy_EARTH_EQUATORIAL_RADIUS_KM;
  dynamic $A = plus(plus((get($v, "x") * get($v, "x")), (get($v, "y") * get($v, "y"))), (get($v, "z") * get($v, "z")));
  dynamic $B =
      ((-2) * plus(plus((get($v, "x") * get($e, "x")), (get($v, "y") * get($e, "y"))), (get($v, "z") * get($e, "z"))));
  dynamic $C =
      (plus(plus((get($e, "x") * get($e, "x")), (get($e, "y") * get($e, "y"))), (get($e, "z") * get($e, "z"))) -
      ($R * $R));
  dynamic $radic = (($B * $B) - ((4 * $A) * $C));
  dynamic $obscuration = absent;
  if (truth(relation($radic, ">", 0))) {
    dynamic $u = (((-$B) - math.sqrt($radic)) / (2 * $A));
    dynamic $px = (($u * get($v, "x")) - get($e, "x"));
    dynamic $py = (($u * get($v, "y")) - get($e, "y"));
    dynamic $pz = ((($u * get($v, "z")) - get($e, "z")) * v3_astronomy_EARTH_FLATTENING);
    dynamic $proj = (invoke(mathClass, "hypot", <dynamic>[$px, $py]) * v3_astronomy_EARTH_FLATTENING_SQUARED);
    if (truth(equalLoose($proj, 0))) {
      ($latitude = (truth(relation($pz, ">", 0)) ? numberOf(90) : (-90)));
    } else {
      ($latitude = (v3_astronomy_RAD2DEG * orbitAtan(($pz / $proj))));
    }
    dynamic $gast = callFn(v3_astronomy_sidereal_time, <dynamic>[$peak]);
    ($longitude = remainder(((v3_astronomy_RAD2DEG * orbitAtan2($py, $px)) - (15 * $gast)), 360));
    if (truth(relation($longitude, "<=", (-180)))) {
      ($longitude = plus($longitude, 360));
    } else {
      if (truth(relation($longitude, ">", numberOf(180)))) {
        ($longitude = ($longitude - 360));
      }
    }
    dynamic $inv = callFn(v3_astronomy_InverseRotation, <dynamic>[$rot]);
    dynamic $o = construct(v3_astronomy_Vector, <dynamic>[
      ($px / v3_astronomy_KM_PER_AU),
      ($py / v3_astronomy_KM_PER_AU),
      ($pz / v3_astronomy_KM_PER_AU),
      get($shadow, "time"),
    ]);
    ($o = callFn(v3_astronomy_RotateVector, <dynamic>[$inv, $o]));
    put($o, "x", plus(get($o, "x"), get(get($shadow, "target"), "x")));
    put($o, "y", plus(get($o, "y"), get(get($shadow, "target"), "y")));
    put($o, "z", plus(get($o, "z"), get(get($shadow, "target"), "z")));
    dynamic $surface = callFn(v3_astronomy_CalcShadow, <dynamic>[
      v3_astronomy_MOON_POLAR_RADIUS_KM,
      get($shadow, "time"),
      $o,
      get($shadow, "dir"),
    ]);
    if ((truth(relation(get($surface, "r"), ">", 1e-9)) || truth(relation(get($surface, "r"), "<", 0)))) {
      throw ["Unexpected shadow distance from geoid intersection = ", textOf(get($surface, "r")), ""].join();
    }
    ($kind = callFn(v3_astronomy_EclipseKindFromUmbra, <dynamic>[get($surface, "k")]));
    ($obscuration = (truth(($kind == get(v3_astronomy_EclipseKind, "Total")))
        ? 1
        : callFn(v3_astronomy_SolarEclipseObscuration, <dynamic>[get($shadow, "dir"), $o])));
  } else {
    ($obscuration = absent);
  }
  return construct(v3_astronomy_GlobalSolarEclipseInfo, <dynamic>[
    $kind,
    $obscuration,
    $peak,
    $distance,
    $latitude,
    $longitude,
  ]);
  return absent;
}

dynamic v3_astronomy_NextLunarEclipse(dynamic self, List argv) {
  dynamic $prevEclipseTime = arg(argv, 0);
  ($prevEclipseTime = callFn(v3_astronomy_MakeTime, <dynamic>[$prevEclipseTime]));
  dynamic $startTime = invoke($prevEclipseTime, "AddDays", <dynamic>[10]);
  return callFn(v3_astronomy_SearchLunarEclipse, <dynamic>[$startTime]);
  return absent;
}

dynamic v3_astronomy_SearchGlobalSolarEclipse(dynamic self, List argv) {
  dynamic $startTime = arg(argv, 0);
  ($startTime = callFn(v3_astronomy_MakeTime, <dynamic>[$startTime]));
  dynamic $PruneLatitude = 1.8;
  dynamic $nmtime = $startTime;
  dynamic $nmcount = absent;
  {
    ($nmcount = 0);
    for (; truth(relation($nmcount, "<", 12)); (++$nmcount)) {
      dynamic $newmoon = callFn(v3_astronomy_SearchMoonPhase, <dynamic>[0, $nmtime, 40]);
      if (!truth($newmoon)) {
        throw "Cannot find new moon";
      }
      dynamic $eclip_lat = callFn(v3_astronomy_MoonEclipticLatitudeDegrees, <dynamic>[$newmoon]);
      if (truth(relation(invoke(mathClass, "abs", <dynamic>[$eclip_lat]), "<", $PruneLatitude))) {
        dynamic $shadow = callFn(v3_astronomy_PeakMoonShadow, <dynamic>[$newmoon]);
        if (truth(relation(get($shadow, "r"), "<", plus(get($shadow, "p"), v3_astronomy_EARTH_MEAN_RADIUS_KM)))) {
          return callFn(v3_astronomy_GeoidIntersect, <dynamic>[$shadow]);
        }
      }
      ($nmtime = invoke($newmoon, "AddDays", <dynamic>[10]));
    }
  }
  throw "Failed to find solar eclipse within 12 full moons.";
  return absent;
}

dynamic v3_astronomy_NextGlobalSolarEclipse(dynamic self, List argv) {
  dynamic $prevEclipseTime = arg(argv, 0);
  ($prevEclipseTime = callFn(v3_astronomy_MakeTime, <dynamic>[$prevEclipseTime]));
  dynamic $startTime = invoke($prevEclipseTime, "AddDays", <dynamic>[10]);
  return callFn(v3_astronomy_SearchGlobalSolarEclipse, <dynamic>[$startTime]);
  return absent;
}

dynamic v3_astronomy_EclipseEvent = DartClass(
  "EclipseEvent",
  (dynamic self, List argv) {
    dynamic $time = arg(argv, 0);
    dynamic $altitude = arg(argv, 1);
    put(self, "time", $time);
    put(self, "altitude", $altitude);
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_LocalSolarEclipseInfo = DartClass(
  "LocalSolarEclipseInfo",
  (dynamic self, List argv) {
    dynamic $kind = arg(argv, 0);
    dynamic $obscuration = arg(argv, 1);
    dynamic $partial_begin = arg(argv, 2);
    dynamic $total_begin = arg(argv, 3);
    dynamic $peak = arg(argv, 4);
    dynamic $total_end = arg(argv, 5);
    dynamic $partial_end = arg(argv, 6);
    put(self, "kind", $kind);
    put(self, "obscuration", $obscuration);
    put(self, "partial_begin", $partial_begin);
    put(self, "total_begin", $total_begin);
    put(self, "peak", $peak);
    put(self, "total_end", $total_end);
    put(self, "partial_end", $partial_end);
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_local_partial_distance(dynamic self, List argv) {
  dynamic $shadow = arg(argv, 0);
  return (get($shadow, "p") - get($shadow, "r"));
  return absent;
}

dynamic v3_astronomy_local_total_distance(dynamic self, List argv) {
  dynamic $shadow = arg(argv, 0);
  return (invoke(mathClass, "abs", <dynamic>[get($shadow, "k")]) - get($shadow, "r"));
  return absent;
}

dynamic v3_astronomy_LocalEclipse(dynamic self, List argv) {
  dynamic $shadow = arg(argv, 0);
  dynamic $observer = arg(argv, 1);
  dynamic $PARTIAL_WINDOW = 0.2;
  dynamic $TOTAL_WINDOW = 0.01;
  dynamic $peak = callFn(v3_astronomy_CalcEvent, <dynamic>[$observer, get($shadow, "time")]);
  dynamic $t1 = invoke(get($shadow, "time"), "AddDays", <dynamic>[(-$PARTIAL_WINDOW)]);
  dynamic $t2 = invoke(get($shadow, "time"), "AddDays", <dynamic>[numberOf($PARTIAL_WINDOW)]);
  dynamic $partial_begin = callFn(v3_astronomy_LocalEclipseTransition, <dynamic>[
    $observer,
    numberOf(1),
    v3_astronomy_local_partial_distance,
    $t1,
    get($shadow, "time"),
  ]);
  dynamic $partial_end = callFn(v3_astronomy_LocalEclipseTransition, <dynamic>[
    $observer,
    (-1),
    v3_astronomy_local_partial_distance,
    get($shadow, "time"),
    $t2,
  ]);
  dynamic $total_begin = absent;
  dynamic $total_end = absent;
  dynamic $kind = absent;
  if (truth(relation(get($shadow, "r"), "<", invoke(mathClass, "abs", <dynamic>[get($shadow, "k")])))) {
    ($t1 = invoke(get($shadow, "time"), "AddDays", <dynamic>[(-$TOTAL_WINDOW)]));
    ($t2 = invoke(get($shadow, "time"), "AddDays", <dynamic>[numberOf($TOTAL_WINDOW)]));
    ($total_begin = callFn(v3_astronomy_LocalEclipseTransition, <dynamic>[
      $observer,
      numberOf(1),
      v3_astronomy_local_total_distance,
      $t1,
      get($shadow, "time"),
    ]));
    ($total_end = callFn(v3_astronomy_LocalEclipseTransition, <dynamic>[
      $observer,
      (-1),
      v3_astronomy_local_total_distance,
      get($shadow, "time"),
      $t2,
    ]));
    ($kind = callFn(v3_astronomy_EclipseKindFromUmbra, <dynamic>[get($shadow, "k")]));
  } else {
    ($kind = get(v3_astronomy_EclipseKind, "Partial"));
  }
  dynamic $obscuration = (truth(($kind == get(v3_astronomy_EclipseKind, "Total")))
      ? 1
      : callFn(v3_astronomy_SolarEclipseObscuration, <dynamic>[get($shadow, "dir"), get($shadow, "target")]));
  return construct(v3_astronomy_LocalSolarEclipseInfo, <dynamic>[
    $kind,
    $obscuration,
    $partial_begin,
    $total_begin,
    $peak,
    $total_end,
    $partial_end,
  ]);
  return absent;
}

dynamic v3_astronomy_LocalEclipseTransition(dynamic self, List argv) {
  dynamic $observer = arg(argv, 0);
  dynamic $direction = arg(argv, 1);
  dynamic $func = arg(argv, 2);
  dynamic $t1 = arg(argv, 3);
  dynamic $t2 = arg(argv, 4);
  dynamic $evaluate(dynamic self, List argv) {
    dynamic $time = arg(argv, 0);
    dynamic $shadow = callFn(v3_astronomy_LocalMoonShadow, <dynamic>[$time, $observer]);
    return ($direction * callFn($func, <dynamic>[$shadow]));
    return absent;
  }

  dynamic $search = callFn(v3_astronomy_Search, <dynamic>[$evaluate, $t1, $t2]);
  if (!truth($search)) {
    throw "Local eclipse transition search failed.";
  }
  return callFn(v3_astronomy_CalcEvent, <dynamic>[$observer, $search]);
  return absent;
}

dynamic v3_astronomy_CalcEvent(dynamic self, List argv) {
  dynamic $observer = arg(argv, 0);
  dynamic $time = arg(argv, 1);
  dynamic $altitude = callFn(v3_astronomy_SunAltitude, <dynamic>[$time, $observer]);
  return construct(v3_astronomy_EclipseEvent, <dynamic>[$time, $altitude]);
  return absent;
}

dynamic v3_astronomy_SunAltitude(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $observer = arg(argv, 1);
  dynamic $equ = callFn(v3_astronomy_Equator, <dynamic>[get(v3_astronomy_Body, "Sun"), $time, $observer, true, true]);
  dynamic $hor = callFn(v3_astronomy_Horizon, <dynamic>[$time, $observer, get($equ, "ra"), get($equ, "dec"), "normal"]);
  return get($hor, "altitude");
  return absent;
}

dynamic v3_astronomy_SearchLocalSolarEclipse(dynamic self, List argv) {
  dynamic $startTime = arg(argv, 0);
  dynamic $observer = arg(argv, 1);
  ($startTime = callFn(v3_astronomy_MakeTime, <dynamic>[$startTime]));
  callFn(v3_astronomy_VerifyObserver, <dynamic>[$observer]);
  dynamic $PruneLatitude = 1.8;
  dynamic $nmtime = $startTime;
  {
    for (; true;) {
      dynamic $newmoon = callFn(v3_astronomy_SearchMoonPhase, <dynamic>[0, $nmtime, 40]);
      if (!truth($newmoon)) {
        throw "Cannot find next new moon";
      }
      dynamic $eclip_lat = callFn(v3_astronomy_MoonEclipticLatitudeDegrees, <dynamic>[$newmoon]);
      if (truth(relation(invoke(mathClass, "abs", <dynamic>[$eclip_lat]), "<", $PruneLatitude))) {
        dynamic $shadow = callFn(v3_astronomy_PeakLocalMoonShadow, <dynamic>[$newmoon, $observer]);
        if (truth(relation(get($shadow, "r"), "<", get($shadow, "p")))) {
          dynamic $eclipse = callFn(v3_astronomy_LocalEclipse, <dynamic>[$shadow, $observer]);
          if ((truth(relation(get(get($eclipse, "partial_begin"), "altitude"), ">", 0)) ||
              truth(relation(get(get($eclipse, "partial_end"), "altitude"), ">", 0)))) {
            return $eclipse;
          }
        }
      }
      ($nmtime = invoke($newmoon, "AddDays", <dynamic>[10]));
    }
  }
  return absent;
}

dynamic v3_astronomy_NextLocalSolarEclipse(dynamic self, List argv) {
  dynamic $prevEclipseTime = arg(argv, 0);
  dynamic $observer = arg(argv, 1);
  ($prevEclipseTime = callFn(v3_astronomy_MakeTime, <dynamic>[$prevEclipseTime]));
  dynamic $startTime = invoke($prevEclipseTime, "AddDays", <dynamic>[10]);
  return callFn(v3_astronomy_SearchLocalSolarEclipse, <dynamic>[$startTime, $observer]);
  return absent;
}

dynamic v3_astronomy_TransitInfo = DartClass(
  "TransitInfo",
  (dynamic self, List argv) {
    dynamic $start = arg(argv, 0);
    dynamic $peak = arg(argv, 1);
    dynamic $finish = arg(argv, 2);
    dynamic $separation = arg(argv, 3);
    put(self, "start", $start);
    put(self, "peak", $peak);
    put(self, "finish", $finish);
    put(self, "separation", $separation);
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_PlanetShadowBoundary(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $body = arg(argv, 1);
  dynamic $planet_radius_km = arg(argv, 2);
  dynamic $direction = arg(argv, 3);
  dynamic $shadow = callFn(v3_astronomy_PlanetShadow, <dynamic>[$body, $planet_radius_km, $time]);
  return ($direction * (get($shadow, "r") - get($shadow, "p")));
  return absent;
}

dynamic v3_astronomy_PlanetTransitBoundary(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $planet_radius_km = arg(argv, 1);
  dynamic $t1 = arg(argv, 2);
  dynamic $t2 = arg(argv, 3);
  dynamic $direction = arg(argv, 4);
  dynamic $tx = callFn(v3_astronomy_Search, <dynamic>[
    (dynamic self, List argv) {
      dynamic $time = arg(argv, 0);
      return callFn(v3_astronomy_PlanetShadowBoundary, <dynamic>[$time, $body, $planet_radius_km, $direction]);
    },
    $t1,
    $t2,
  ]);
  if (!truth($tx)) {
    throw "Planet transit boundary search failed";
  }
  return $tx;
  return absent;
}

dynamic v3_astronomy_SearchTransit(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $startTime = arg(argv, 1);
  ($startTime = callFn(v3_astronomy_MakeTime, <dynamic>[$startTime]));
  dynamic $threshold_angle = 0.4;
  dynamic $dt_days = 1;
  dynamic $planet_radius_km = absent;
  switch ($body) {
    case "Mercury":
      {
        ($planet_radius_km = 2439.7);
        break;
      }
    case "Venus":
      {
        ($planet_radius_km = 6051.8);
        break;
      }
    default:
      {
        throw ["Invalid body: ", textOf($body), ""].join();
      }
  }
  dynamic $search_time = $startTime;
  {
    for (; true;) {
      dynamic $conj = callFn(v3_astronomy_SearchRelativeLongitude, <dynamic>[$body, 0, $search_time]);
      dynamic $conj_separation = callFn(v3_astronomy_AngleFromSun, <dynamic>[$body, $conj]);
      if (truth(relation($conj_separation, "<", $threshold_angle))) {
        dynamic $shadow = callFn(v3_astronomy_PeakPlanetShadow, <dynamic>[$body, $planet_radius_km, $conj]);
        if (truth(relation(get($shadow, "r"), "<", get($shadow, "p")))) {
          dynamic $time_before = invoke(get($shadow, "time"), "AddDays", <dynamic>[(-$dt_days)]);
          dynamic $start = callFn(v3_astronomy_PlanetTransitBoundary, <dynamic>[
            $body,
            $planet_radius_km,
            $time_before,
            get($shadow, "time"),
            (-1),
          ]);
          dynamic $time_after = invoke(get($shadow, "time"), "AddDays", <dynamic>[numberOf($dt_days)]);
          dynamic $finish = callFn(v3_astronomy_PlanetTransitBoundary, <dynamic>[
            $body,
            $planet_radius_km,
            get($shadow, "time"),
            $time_after,
            numberOf(1),
          ]);
          dynamic $min_separation = (60 * callFn(v3_astronomy_AngleFromSun, <dynamic>[$body, get($shadow, "time")]));
          return construct(v3_astronomy_TransitInfo, <dynamic>[$start, get($shadow, "time"), $finish, $min_separation]);
        }
      }
      ($search_time = invoke($conj, "AddDays", <dynamic>[10]));
    }
  }
  return absent;
}

dynamic v3_astronomy_NextTransit(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $prevTransitTime = arg(argv, 1);
  ($prevTransitTime = callFn(v3_astronomy_MakeTime, <dynamic>[$prevTransitTime]));
  dynamic $startTime = invoke($prevTransitTime, "AddDays", <dynamic>[100]);
  return callFn(v3_astronomy_SearchTransit, <dynamic>[$body, $startTime]);
  return absent;
}

dynamic v3_astronomy_NodeEventKind = <String, dynamic>{
  "0": "Invalid",
  "1": "Ascending",
  "Invalid": 0,
  "Ascending": 1,
  "Descending": (-1),
  "-1": "Descending",
};
dynamic v3_astronomy_NodeEventInfo = DartClass(
  "NodeEventInfo",
  (dynamic self, List argv) {
    dynamic $kind = arg(argv, 0);
    dynamic $time = arg(argv, 1);
    put(self, "kind", $kind);
    put(self, "time", $time);
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_MoonNodeStepDays = numberOf(10);
dynamic v3_astronomy_SearchMoonNode(dynamic self, List argv) {
  dynamic $startTime = arg(argv, 0);
  dynamic $time1 = callFn(v3_astronomy_MakeTime, <dynamic>[$startTime]);
  dynamic $eclip1 = callFn(v3_astronomy_EclipticGeoMoon, <dynamic>[$time1]);
  {
    for (; true;) {
      dynamic $time2 = invoke($time1, "AddDays", <dynamic>[v3_astronomy_MoonNodeStepDays]);
      dynamic $eclip2 = callFn(v3_astronomy_EclipticGeoMoon, <dynamic>[$time2]);
      if (truth(relation((get($eclip1, "lat") * get($eclip2, "lat")), "<=", 0))) {
        dynamic $kind = (truth(relation(get($eclip2, "lat"), ">", get($eclip1, "lat")))
            ? get(v3_astronomy_NodeEventKind, "Ascending")
            : get(v3_astronomy_NodeEventKind, "Descending"));
        dynamic $result = callFn(v3_astronomy_Search, <dynamic>[
          (dynamic self, List argv) {
            dynamic $t = arg(argv, 0);
            return ($kind * get(callFn(v3_astronomy_EclipticGeoMoon, <dynamic>[$t]), "lat"));
          },
          $time1,
          $time2,
        ]);
        if (!truth($result)) {
          throw ["Could not find moon node."].join();
        }
        return construct(v3_astronomy_NodeEventInfo, <dynamic>[$kind, $result]);
      }
      ($time1 = $time2);
      ($eclip1 = $eclip2);
    }
  }
  return absent;
}

dynamic v3_astronomy_NextMoonNode(dynamic self, List argv) {
  dynamic $prevNode = arg(argv, 0);
  dynamic $time = invoke(get($prevNode, "time"), "AddDays", <dynamic>[v3_astronomy_MoonNodeStepDays]);
  dynamic $node = callFn(v3_astronomy_SearchMoonNode, <dynamic>[$time]);
  switch (get($prevNode, "kind")) {
    case 1:
      {
        if (truth((get($node, "kind") != get(v3_astronomy_NodeEventKind, "Descending")))) {
          throw [
            "Internal error: previous node was ascending, but this node was: ",
            textOf(get($node, "kind")),
            "",
          ].join();
        }
        break;
      }
    case -1:
      {
        if (truth((get($node, "kind") != get(v3_astronomy_NodeEventKind, "Ascending")))) {
          throw [
            "Internal error: previous node was descending, but this node was: ",
            textOf(get($node, "kind")),
            "",
          ].join();
        }
        break;
      }
    default:
      {
        throw ["Previous node has an invalid node kind: ", textOf(get($prevNode, "kind")), ""].join();
      }
  }
  return $node;
  return absent;
}

dynamic v3_astronomy_AxisInfo = DartClass(
  "AxisInfo",
  (dynamic self, List argv) {
    dynamic $ra = arg(argv, 0);
    dynamic $dec = arg(argv, 1);
    dynamic $spin = arg(argv, 2);
    dynamic $north = arg(argv, 3);
    put(self, "ra", $ra);
    put(self, "dec", $dec);
    put(self, "spin", $spin);
    put(self, "north", $north);
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
dynamic v3_astronomy_EarthRotationAxis(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  dynamic $pos2 = callFn(v3_astronomy_nutation, <dynamic>[
    <dynamic>[0, 0, 1],
    $time,
    get(v3_astronomy_PrecessDirection, "Into2000"),
  ]);
  dynamic $nvec = callFn(v3_astronomy_precession, <dynamic>[
    $pos2,
    $time,
    get(v3_astronomy_PrecessDirection, "Into2000"),
  ]);
  dynamic $north = construct(v3_astronomy_Vector, <dynamic>[
    get($nvec, keyOf(0)),
    get($nvec, keyOf(1)),
    get($nvec, keyOf(2)),
    $time,
  ]);
  dynamic $equ = callFn(v3_astronomy_EquatorFromVector, <dynamic>[$north]);
  dynamic $spin = plus(190.41375788700253, (360.9856122880876 * get($time, "ut")));
  return construct(v3_astronomy_AxisInfo, <dynamic>[get($equ, "ra"), get($equ, "dec"), $spin, $north]);
  return absent;
}

dynamic v3_astronomy_RotationAxis(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $date = arg(argv, 1);
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
  dynamic $d = get($time, "tt");
  dynamic $T = ($d / 36525);
  dynamic $ra = absent;
  dynamic $dec = absent;
  dynamic $w = absent;
  switch ($body) {
    case "Sun":
      {
        ($ra = 286.13);
        ($dec = 63.87);
        ($w = plus(84.176, (14.1844 * $d)));
        break;
      }
    case "Mercury":
      {
        ($ra = (281.0103 - (0.0328 * $T)));
        ($dec = (61.4155 - (0.0049 * $T)));
        ($w =
            ((((plus(
                          plus(329.5988, (6.1385108 * $d)),
                          (0.01067257 * orbitSin((v3_astronomy_DEG2RAD * plus(174.7910857, (4.092335 * $d))))),
                        ) -
                        (0.00112309 * orbitSin((v3_astronomy_DEG2RAD * plus(349.5821714, (8.18467 * $d)))))) -
                    (0.0001104 * orbitSin((v3_astronomy_DEG2RAD * plus(164.3732571, (12.277005 * $d)))))) -
                (0.00002539 * orbitSin((v3_astronomy_DEG2RAD * plus(339.1643429, (16.36934 * $d)))))) -
            (0.00000571 * orbitSin((v3_astronomy_DEG2RAD * plus(153.9554286, (20.461675 * $d)))))));
        break;
      }
    case "Venus":
      {
        ($ra = 272.76);
        ($dec = 67.16);
        ($w = (160.2 - (1.4813688 * $d)));
        break;
      }
    case "Earth":
      {
        return callFn(v3_astronomy_EarthRotationAxis, <dynamic>[$time]);
      }
    case "Moon":
      {
        dynamic $E1 = (v3_astronomy_DEG2RAD * (125.045 - (0.0529921 * $d)));
        dynamic $E2 = (v3_astronomy_DEG2RAD * (250.089 - (0.1059842 * $d)));
        dynamic $E3 = (v3_astronomy_DEG2RAD * plus(260.008, (13.0120009 * $d)));
        dynamic $E4 = (v3_astronomy_DEG2RAD * plus(176.625, (13.3407154 * $d)));
        dynamic $E5 = (v3_astronomy_DEG2RAD * plus(357.529, (0.9856003 * $d)));
        dynamic $E6 = (v3_astronomy_DEG2RAD * plus(311.589, (26.4057084 * $d)));
        dynamic $E7 = (v3_astronomy_DEG2RAD * plus(134.963, (13.064993 * $d)));
        dynamic $E8 = (v3_astronomy_DEG2RAD * plus(276.617, (0.3287146 * $d)));
        dynamic $E9 = (v3_astronomy_DEG2RAD * plus(34.226, (1.7484877 * $d)));
        dynamic $E10 = (v3_astronomy_DEG2RAD * (15.134 - (0.1589763 * $d)));
        dynamic $E11 = (v3_astronomy_DEG2RAD * plus(119.743, (0.0036096 * $d)));
        dynamic $E12 = (v3_astronomy_DEG2RAD * plus(239.961, (0.1643573 * $d)));
        dynamic $E13 = (v3_astronomy_DEG2RAD * plus(25.053, (12.9590088 * $d)));
        ($ra = plus(
          (plus(
                (plus(
                      ((plus(269.9949, (0.0031 * $T)) - (3.8787 * orbitSin($E1))) - (0.1204 * orbitSin($E2))),
                      (0.07 * orbitSin($E3)),
                    ) -
                    (0.0172 * orbitSin($E4))),
                (0.0072 * orbitSin($E6)),
              ) -
              (0.0052 * orbitSin($E10))),
          (0.0043 * orbitSin($E13)),
        ));
        ($dec =
            (plus(
              plus(
                (plus(
                      (plus(plus(plus(66.5392, (0.013 * $T)), (1.5419 * orbitCos($E1))), (0.0239 * orbitCos($E2))) -
                          (0.0278 * orbitCos($E3))),
                      (0.0068 * orbitCos($E4)),
                    ) -
                    (0.0029 * orbitCos($E6))),
                (0.0009 * orbitCos($E7)),
              ),
              (0.0008 * orbitCos($E10)),
            ) -
            (0.0009 * orbitCos($E13))));
        ($w =
            (plus(
              plus(
                plus(
                  plus(
                    (((plus(
                                  plus(
                                    (plus(
                                          plus(
                                            plus(38.3213, ((13.17635815 - (1.4e-12 * $d)) * $d)),
                                            (3.561 * orbitSin($E1)),
                                          ),
                                          (0.1208 * orbitSin($E2)),
                                        ) -
                                        (0.0642 * orbitSin($E3))),
                                    (0.0158 * orbitSin($E4)),
                                  ),
                                  (0.0252 * orbitSin($E5)),
                                ) -
                                (0.0066 * orbitSin($E6))) -
                            (0.0047 * orbitSin($E7))) -
                        (0.0046 * orbitSin($E8))),
                    (0.0028 * orbitSin($E9)),
                  ),
                  (0.0052 * orbitSin($E10)),
                ),
                (0.004 * orbitSin($E11)),
              ),
              (0.0019 * orbitSin($E12)),
            ) -
            (0.0044 * orbitSin($E13))));
        break;
      }
    case "Mars":
      {
        ($ra = plus(
          plus(
            plus(
              plus(
                plus(
                  (317.269202 - (0.10927547 * $T)),
                  (0.000068 * orbitSin((v3_astronomy_DEG2RAD * plus(198.991226, (19139.4819985 * $T))))),
                ),
                (0.000238 * orbitSin((v3_astronomy_DEG2RAD * plus(226.292679, (38280.8511281 * $T))))),
              ),
              (0.000052 * orbitSin((v3_astronomy_DEG2RAD * plus(249.663391, (57420.7251593 * $T))))),
            ),
            (0.000009 * orbitSin((v3_astronomy_DEG2RAD * plus(266.18351, (76560.636795 * $T))))),
          ),
          (0.419057 * orbitSin((v3_astronomy_DEG2RAD * plus(79.398797, (0.5042615 * $T))))),
        ));
        ($dec = plus(
          plus(
            plus(
              plus(
                plus(
                  (54.432516 - (0.05827105 * $T)),
                  (0.000051 * orbitCos((v3_astronomy_DEG2RAD * plus(122.433576, (19139.9407476 * $T))))),
                ),
                (0.000141 * orbitCos((v3_astronomy_DEG2RAD * plus(43.058401, (38280.8753272 * $T))))),
              ),
              (0.000031 * orbitCos((v3_astronomy_DEG2RAD * plus(57.663379, (57420.7517205 * $T))))),
            ),
            (0.000005 * orbitCos((v3_astronomy_DEG2RAD * plus(79.476401, (76560.6495004 * $T))))),
          ),
          (1.591274 * orbitCos((v3_astronomy_DEG2RAD * plus(166.325722, (0.5042615 * $T))))),
        ));
        ($w = plus(
          plus(
            plus(
              plus(
                plus(
                  plus(
                    plus(176.049863, (350.891982443297 * $d)),
                    (0.000145 * orbitSin((v3_astronomy_DEG2RAD * plus(129.071773, (19140.0328244 * $T))))),
                  ),
                  (0.000157 * orbitSin((v3_astronomy_DEG2RAD * plus(36.352167, (38281.0473591 * $T))))),
                ),
                (0.00004 * orbitSin((v3_astronomy_DEG2RAD * plus(56.668646, (57420.929536 * $T))))),
              ),
              (0.000001 * orbitSin((v3_astronomy_DEG2RAD * plus(67.364003, (76560.2552215 * $T))))),
            ),
            (0.000001 * orbitSin((v3_astronomy_DEG2RAD * plus(104.79268, (95700.4387578 * $T))))),
          ),
          (0.584542 * orbitSin((v3_astronomy_DEG2RAD * plus(95.391654, (0.5042615 * $T))))),
        ));
        break;
      }
    case "Jupiter":
      {
        dynamic $Ja = (v3_astronomy_DEG2RAD * plus(99.360714, (4850.4046 * $T)));
        dynamic $Jb = (v3_astronomy_DEG2RAD * plus(175.895369, (1191.9605 * $T)));
        dynamic $Jc = (v3_astronomy_DEG2RAD * plus(300.323162, (262.5475 * $T)));
        dynamic $Jd = (v3_astronomy_DEG2RAD * plus(114.012305, (6070.2476 * $T)));
        dynamic $Je = (v3_astronomy_DEG2RAD * plus(49.511251, (64.3 * $T)));
        ($ra = plus(
          plus(
            plus(
              plus(plus((268.056595 - (0.006499 * $T)), (0.000117 * orbitSin($Ja))), (0.000938 * orbitSin($Jb))),
              (0.001432 * orbitSin($Jc)),
            ),
            (0.00003 * orbitSin($Jd)),
          ),
          (0.00215 * orbitSin($Je)),
        ));
        ($dec = plus(
          (plus(
                plus(plus(plus(64.495303, (0.002413 * $T)), (0.00005 * orbitCos($Ja))), (0.000404 * orbitCos($Jb))),
                (0.000617 * orbitCos($Jc)),
              ) -
              (0.000013 * orbitCos($Jd))),
          (0.000926 * orbitCos($Je)),
        ));
        ($w = plus(284.95, (870.536 * $d)));
        break;
      }
    case "Saturn":
      {
        ($ra = (40.589 - (0.036 * $T)));
        ($dec = (83.537 - (0.004 * $T)));
        ($w = plus(38.9, (810.7939024 * $d)));
        break;
      }
    case "Uranus":
      {
        ($ra = 257.311);
        ($dec = (-15.175));
        ($w = (203.81 - (501.1600928 * $d)));
        break;
      }
    case "Neptune":
      {
        dynamic $N = (v3_astronomy_DEG2RAD * plus(357.85, (52.316 * $T)));
        ($ra = plus(299.36, (0.7 * orbitSin($N))));
        ($dec = (43.46 - (0.51 * orbitCos($N))));
        ($w = (plus(249.978, (541.1397757 * $d)) - (0.48 * orbitSin($N))));
        break;
      }
    case "Pluto":
      {
        ($ra = 132.993);
        ($dec = (-6.163));
        ($w = plus(302.695, (56.3625225 * $d)));
        break;
      }
    default:
      {
        throw ["Invalid body: ", textOf($body), ""].join();
      }
  }
  dynamic $radlat = ($dec * v3_astronomy_DEG2RAD);
  dynamic $radlon = ($ra * v3_astronomy_DEG2RAD);
  dynamic $rcoslat = orbitCos($radlat);
  dynamic $north = construct(v3_astronomy_Vector, <dynamic>[
    ($rcoslat * orbitCos($radlon)),
    ($rcoslat * orbitSin($radlon)),
    orbitSin($radlat),
    $time,
  ]);
  return construct(v3_astronomy_AxisInfo, <dynamic>[($ra / 15), $dec, $w, $north]);
  return absent;
}

dynamic v3_astronomy_LagrangePoint(dynamic self, List argv) {
  dynamic $point = arg(argv, 0);
  dynamic $date = arg(argv, 1);
  dynamic $major_body = arg(argv, 2);
  dynamic $minor_body = arg(argv, 3);
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
  dynamic $major_mass = callFn(v3_astronomy_MassProduct, <dynamic>[$major_body]);
  dynamic $minor_mass = callFn(v3_astronomy_MassProduct, <dynamic>[$minor_body]);
  dynamic $major_state = absent;
  dynamic $minor_state = absent;
  if ((truth(($major_body == get(v3_astronomy_Body, "Earth"))) &&
      truth(($minor_body == get(v3_astronomy_Body, "Moon"))))) {
    ($major_state = construct(v3_astronomy_StateVector, <dynamic>[0, 0, 0, 0, 0, 0, $time]));
    ($minor_state = callFn(v3_astronomy_GeoMoonState, <dynamic>[$time]));
  } else {
    ($major_state = callFn(v3_astronomy_HelioState, <dynamic>[$major_body, $time]));
    ($minor_state = callFn(v3_astronomy_HelioState, <dynamic>[$minor_body, $time]));
  }
  return callFn(v3_astronomy_LagrangePointFast, <dynamic>[
    $point,
    $major_state,
    $major_mass,
    $minor_state,
    $minor_mass,
  ]);
  return absent;
}

dynamic v3_astronomy_LagrangePointFast(dynamic self, List argv) {
  dynamic $point = arg(argv, 0);
  dynamic $major_state = arg(argv, 1);
  dynamic $major_mass = arg(argv, 2);
  dynamic $minor_state = arg(argv, 3);
  dynamic $minor_mass = arg(argv, 4);
  dynamic $cos_60 = 0.5;
  dynamic $sin_60 = 0.8660254037844386;
  if ((truth(relation($point, "<", 1)) || truth(relation($point, ">", 5)))) {
    throw ["Invalid lagrange point ", textOf($point), ""].join();
  }
  if ((!truth(invoke(numberFn, "isFinite", <dynamic>[$major_mass])) || truth(relation($major_mass, "<=", 0)))) {
    throw "Major mass must be a positive number.";
  }
  if ((!truth(invoke(numberFn, "isFinite", <dynamic>[$minor_mass])) || truth(relation($minor_mass, "<=", 0)))) {
    throw "Minor mass must be a negative number.";
  }
  dynamic $dx = (get($minor_state, "x") - get($major_state, "x"));
  dynamic $dy = (get($minor_state, "y") - get($major_state, "y"));
  dynamic $dz = (get($minor_state, "z") - get($major_state, "z"));
  dynamic $R2 = plus(plus(($dx * $dx), ($dy * $dy)), ($dz * $dz));
  dynamic $R = math.sqrt($R2);
  dynamic $vx = (get($minor_state, "vx") - get($major_state, "vx"));
  dynamic $vy = (get($minor_state, "vy") - get($major_state, "vy"));
  dynamic $vz = (get($minor_state, "vz") - get($major_state, "vz"));
  dynamic $p = absent;
  if ((truth(($point == 4)) || truth(($point == 5)))) {
    dynamic $nx = (($dy * $vz) - ($dz * $vy));
    dynamic $ny = (($dz * $vx) - ($dx * $vz));
    dynamic $nz = (($dx * $vy) - ($dy * $vx));
    dynamic $ux = (($ny * $dz) - ($nz * $dy));
    dynamic $uy = (($nz * $dx) - ($nx * $dz));
    dynamic $uz = (($nx * $dy) - ($ny * $dx));
    dynamic $U = math.sqrt(plus(plus(($ux * $ux), ($uy * $uy)), ($uz * $uz)));
    ($ux = ($ux / $U));
    ($uy = ($uy / $U));
    ($uz = ($uz / $U));
    ($dx = ($dx / $R));
    ($dy = ($dy / $R));
    ($dz = ($dz / $R));
    dynamic $vert = (truth(equalLoose($point, 4)) ? numberOf($sin_60) : (-$sin_60));
    dynamic $Dx = plus(($cos_60 * $dx), ($vert * $ux));
    dynamic $Dy = plus(($cos_60 * $dy), ($vert * $uy));
    dynamic $Dz = plus(($cos_60 * $dz), ($vert * $uz));
    dynamic $Ux = (($cos_60 * $ux) - ($vert * $dx));
    dynamic $Uy = (($cos_60 * $uy) - ($vert * $dy));
    dynamic $Uz = (($cos_60 * $uz) - ($vert * $dz));
    dynamic $px = ($R * $Dx);
    dynamic $py = ($R * $Dy);
    dynamic $pz = ($R * $Dz);
    dynamic $vrad = plus(plus(($vx * $dx), ($vy * $dy)), ($vz * $dz));
    dynamic $vtan = plus(plus(($vx * $ux), ($vy * $uy)), ($vz * $uz));
    dynamic $pvx = plus(($vrad * $Dx), ($vtan * $Ux));
    dynamic $pvy = plus(($vrad * $Dy), ($vtan * $Uy));
    dynamic $pvz = plus(($vrad * $Dz), ($vtan * $Uz));
    ($p = construct(v3_astronomy_StateVector, <dynamic>[$px, $py, $pz, $pvx, $pvy, $pvz, get($major_state, "t")]));
  } else {
    dynamic $r1 = ((-$R) * ($minor_mass / plus($major_mass, $minor_mass)));
    dynamic $r2 = (numberOf($R) * ($major_mass / plus($major_mass, $minor_mass)));
    dynamic $omega2 = (plus($major_mass, $minor_mass) / ($R2 * $R));
    dynamic $scale = absent;
    dynamic $numer1 = absent;
    dynamic $numer2 = absent;
    if ((truth(($point == 1)) || truth(($point == 2)))) {
      ($scale =
          (($major_mass / plus($major_mass, $minor_mass)) *
          invoke(mathClass, "cbrt", <dynamic>[($minor_mass / (3 * $major_mass))])));
      ($numer1 = (-$major_mass));
      if (truth(equalLoose($point, 1))) {
        ($scale = (1 - $scale));
        ($numer2 = numberOf($minor_mass));
      } else {
        ($scale = plus(1, $scale));
        ($numer2 = (-$minor_mass));
      }
    } else {
      if (truth(($point == 3))) {
        ($scale = ((((7 / 12) * $minor_mass) - $major_mass) / plus($minor_mass, $major_mass)));
        ($numer1 = numberOf($major_mass));
        ($numer2 = numberOf($minor_mass));
      } else {
        throw ["Invalid Langrage point ", textOf($point), ". Must be an integer 1..5."].join();
      }
    }
    dynamic $x = (($R * $scale) - $r1);
    dynamic $deltax = absent;
    do {
      dynamic $dr1 = ($x - $r1);
      dynamic $dr2 = ($x - $r2);
      dynamic $accel = plus(plus(($omega2 * $x), ($numer1 / ($dr1 * $dr1))), ($numer2 / ($dr2 * $dr2)));
      dynamic $deriv =
          (($omega2 - ((2 * $numer1) / (($dr1 * $dr1) * $dr1))) - ((2 * $numer2) / (($dr2 * $dr2) * $dr2)));
      ($deltax = ($accel / $deriv));
      ($x = ($x - $deltax));
    } while (truth(relation(invoke(mathClass, "abs", <dynamic>[($deltax / $R)]), ">", 1e-14)));
    ($scale = (($x - $r1) / $R));
    ($p = construct(v3_astronomy_StateVector, <dynamic>[
      ($scale * $dx),
      ($scale * $dy),
      ($scale * $dz),
      ($scale * $vx),
      ($scale * $vy),
      ($scale * $vz),
      get($major_state, "t"),
    ]));
  }
  return $p;
  return absent;
}

dynamic v3_astronomy_GravitySimulator = DartClass(
  "GravitySimulator",
  (dynamic self, List argv) {
    dynamic $originBody = arg(argv, 0);
    dynamic $date = arg(argv, 1);
    dynamic $bodyStates = arg(argv, 2);
    dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
    put(self, "originBody", $originBody);
    for (final loop15 in valuesOf($bodyStates)) {
      dynamic $b = loop15;
      {
        if (truth((get(get($b, "t"), "tt") != get($time, "tt")))) {
          throw "Inconsistent times in bodyStates";
        }
      }
    }
    dynamic $smallBodyList = <dynamic>[];
    dynamic $largeBodyDict = invoke(v3_astronomy_GravitySimulator, "CalcSolarSystem", <dynamic>[$time]);
    put(self, "curr", construct(v3_astronomy_GravSimEndpoint, <dynamic>[$time, $largeBodyDict, $smallBodyList]));
    dynamic $o = invoke(self, "InternalBodyState", <dynamic>[$originBody]);
    for (final loop16 in valuesOf($bodyStates)) {
      dynamic $b = loop16;
      {
        dynamic $r = construct(v3_astronomy_TerseVector, <dynamic>[
          plus(get($b, "x"), get(get($o, "r"), "x")),
          plus(get($b, "y"), get(get($o, "r"), "y")),
          plus(get($b, "z"), get(get($o, "r"), "z")),
        ]);
        dynamic $v = construct(v3_astronomy_TerseVector, <dynamic>[
          plus(get($b, "vx"), get(get($o, "v"), "x")),
          plus(get($b, "vy"), get(get($o, "v"), "y")),
          plus(get($b, "vz"), get(get($o, "v"), "z")),
        ]);
        dynamic $a = invoke(v3_astronomy_TerseVector, "zero", <dynamic>[]);
        invoke($smallBodyList, "push", <dynamic>[
          construct(v3_astronomy_body_grav_calc_t, <dynamic>[get($time, "tt"), $r, $v, $a]),
        ]);
      }
    }
    invoke(self, "CalcBodyAccelerations", <dynamic>[]);
    put(self, "prev", invoke(self, "Duplicate", <dynamic>[]));
    return absent;
  },
  <String, dynamic>{
    "OriginBody": (dynamic self, List argv) {
      return get(self, "originBody");
      return absent;
    },
    "Time": (dynamic self, List argv) {
      return get(get(self, "curr"), "time");
      return absent;
    },
    "Update": (dynamic self, List argv) {
      dynamic $date = arg(argv, 0);
      dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
      dynamic $dt = (get($time, "tt") - get(get(get(self, "curr"), "time"), "tt"));
      if (truth(($dt == 0))) {
        put(self, "prev", invoke(self, "Duplicate", <dynamic>[]));
      } else {
        invoke(self, "Swap", <dynamic>[]);
        put(get(self, "curr"), "time", $time);
        put(
          get(self, "curr"),
          "gravitators",
          invoke(v3_astronomy_GravitySimulator, "CalcSolarSystem", <dynamic>[$time]),
        );
        {
          dynamic $i = 0;
          for (; truth(relation($i, "<", get(get(get(self, "curr"), "bodies"), "length"))); (++$i)) {
            dynamic $p = get(get(get(self, "prev"), "bodies"), keyOf($i));
            put(
              get(get(get(self, "curr"), "bodies"), keyOf($i)),
              "r",
              callFn(v3_astronomy_UpdatePosition, <dynamic>[$dt, get($p, "r"), get($p, "v"), get($p, "a")]),
            );
          }
        }
        invoke(self, "CalcBodyAccelerations", <dynamic>[]);
        {
          dynamic $i = 0;
          for (; truth(relation($i, "<", get(get(get(self, "curr"), "bodies"), "length"))); (++$i)) {
            dynamic $p = get(get(get(self, "prev"), "bodies"), keyOf($i));
            dynamic $c = get(get(get(self, "curr"), "bodies"), keyOf($i));
            dynamic $acc = invoke(get($p, "a"), "mean", <dynamic>[get($c, "a")]);
            put($c, "tt", get($time, "tt"));
            put($c, "r", callFn(v3_astronomy_UpdatePosition, <dynamic>[$dt, get($p, "r"), get($p, "v"), $acc]));
            put($c, "v", callFn(v3_astronomy_UpdateVelocity, <dynamic>[$dt, get($p, "v"), $acc]));
          }
        }
        invoke(self, "CalcBodyAccelerations", <dynamic>[]);
      }
      dynamic $bodyStates = <dynamic>[];
      dynamic $ostate = invoke(self, "InternalBodyState", <dynamic>[get(self, "originBody")]);
      for (final loop17 in valuesOf(get(get(self, "curr"), "bodies"))) {
        dynamic $bcalc = loop17;
        {
          invoke($bodyStates, "push", <dynamic>[
            construct(v3_astronomy_StateVector, <dynamic>[
              (get(get($bcalc, "r"), "x") - get(get($ostate, "r"), "x")),
              (get(get($bcalc, "r"), "y") - get(get($ostate, "r"), "y")),
              (get(get($bcalc, "r"), "z") - get(get($ostate, "r"), "z")),
              (get(get($bcalc, "v"), "x") - get(get($ostate, "v"), "x")),
              (get(get($bcalc, "v"), "y") - get(get($ostate, "v"), "y")),
              (get(get($bcalc, "v"), "z") - get(get($ostate, "v"), "z")),
              $time,
            ]),
          ]);
        }
      }
      return $bodyStates;
      return absent;
    },
    "Swap": (dynamic self, List argv) {
      dynamic $swap = get(self, "curr");
      put(self, "curr", get(self, "prev"));
      put(self, "prev", $swap);
      return absent;
    },
    "SolarSystemBodyState": (dynamic self, List argv) {
      dynamic $body = arg(argv, 0);
      dynamic $bstate = invoke(self, "InternalBodyState", <dynamic>[$body]);
      dynamic $ostate = invoke(self, "InternalBodyState", <dynamic>[get(self, "originBody")]);
      return callFn(v3_astronomy_ExportState, <dynamic>[
        invoke($bstate, "sub", <dynamic>[$ostate]),
        get(get(self, "curr"), "time"),
      ]);
      return absent;
    },
    "InternalBodyState": (dynamic self, List argv) {
      dynamic $body = arg(argv, 0);
      if (truth(($body == get(v3_astronomy_Body, "SSB")))) {
        return construct(v3_astronomy_body_state_t, <dynamic>[
          get(get(get(self, "curr"), "time"), "tt"),
          invoke(v3_astronomy_TerseVector, "zero", <dynamic>[]),
          invoke(v3_astronomy_TerseVector, "zero", <dynamic>[]),
        ]);
      }
      dynamic $bstate = get(get(get(self, "curr"), "gravitators"), keyOf($body));
      if (truth($bstate)) {
        return $bstate;
      }
      throw ["Invalid body: ", textOf($body), ""].join();
      return absent;
    },
    "CalcBodyAccelerations": (dynamic self, List argv) {
      for (final loop18 in valuesOf(get(get(self, "curr"), "bodies"))) {
        dynamic $b = loop18;
        {
          put($b, "a", invoke(v3_astronomy_TerseVector, "zero", <dynamic>[]));
          invoke(v3_astronomy_GravitySimulator, "AddAcceleration", <dynamic>[
            get($b, "a"),
            get($b, "r"),
            get(get(get(get(self, "curr"), "gravitators"), keyOf(get(v3_astronomy_Body, "Sun"))), "r"),
            v3_astronomy_SUN_GM,
          ]);
          invoke(v3_astronomy_GravitySimulator, "AddAcceleration", <dynamic>[
            get($b, "a"),
            get($b, "r"),
            get(get(get(get(self, "curr"), "gravitators"), keyOf(get(v3_astronomy_Body, "Mercury"))), "r"),
            v3_astronomy_MERCURY_GM,
          ]);
          invoke(v3_astronomy_GravitySimulator, "AddAcceleration", <dynamic>[
            get($b, "a"),
            get($b, "r"),
            get(get(get(get(self, "curr"), "gravitators"), keyOf(get(v3_astronomy_Body, "Venus"))), "r"),
            v3_astronomy_VENUS_GM,
          ]);
          invoke(v3_astronomy_GravitySimulator, "AddAcceleration", <dynamic>[
            get($b, "a"),
            get($b, "r"),
            get(get(get(get(self, "curr"), "gravitators"), keyOf(get(v3_astronomy_Body, "Earth"))), "r"),
            plus(v3_astronomy_EARTH_GM, v3_astronomy_MOON_GM),
          ]);
          invoke(v3_astronomy_GravitySimulator, "AddAcceleration", <dynamic>[
            get($b, "a"),
            get($b, "r"),
            get(get(get(get(self, "curr"), "gravitators"), keyOf(get(v3_astronomy_Body, "Mars"))), "r"),
            v3_astronomy_MARS_GM,
          ]);
          invoke(v3_astronomy_GravitySimulator, "AddAcceleration", <dynamic>[
            get($b, "a"),
            get($b, "r"),
            get(get(get(get(self, "curr"), "gravitators"), keyOf(get(v3_astronomy_Body, "Jupiter"))), "r"),
            v3_astronomy_JUPITER_GM,
          ]);
          invoke(v3_astronomy_GravitySimulator, "AddAcceleration", <dynamic>[
            get($b, "a"),
            get($b, "r"),
            get(get(get(get(self, "curr"), "gravitators"), keyOf(get(v3_astronomy_Body, "Saturn"))), "r"),
            v3_astronomy_SATURN_GM,
          ]);
          invoke(v3_astronomy_GravitySimulator, "AddAcceleration", <dynamic>[
            get($b, "a"),
            get($b, "r"),
            get(get(get(get(self, "curr"), "gravitators"), keyOf(get(v3_astronomy_Body, "Uranus"))), "r"),
            v3_astronomy_URANUS_GM,
          ]);
          invoke(v3_astronomy_GravitySimulator, "AddAcceleration", <dynamic>[
            get($b, "a"),
            get($b, "r"),
            get(get(get(get(self, "curr"), "gravitators"), keyOf(get(v3_astronomy_Body, "Neptune"))), "r"),
            v3_astronomy_NEPTUNE_GM,
          ]);
        }
      }
      return absent;
    },
    "Duplicate": (dynamic self, List argv) {
      dynamic $gravitators = <String, dynamic>{};
      for (final loop19 in keysOf(get(get(self, "curr"), "gravitators"))) {
        dynamic $body = loop19;
        {
          put(
            $gravitators,
            keyOf($body),
            invoke(get(get(get(self, "curr"), "gravitators"), keyOf($body)), "clone", <dynamic>[]),
          );
        }
      }
      dynamic $bodies = <dynamic>[];
      for (final loop20 in valuesOf(get(get(self, "curr"), "bodies"))) {
        dynamic $b = loop20;
        {
          invoke($bodies, "push", <dynamic>[invoke($b, "clone", <dynamic>[])]);
        }
      }
      return construct(v3_astronomy_GravSimEndpoint, <dynamic>[get(get(self, "curr"), "time"), $gravitators, $bodies]);
      return absent;
    },
  },
  <String, dynamic>{
    "CalcSolarSystem": (dynamic self, List argv) {
      dynamic $time = arg(argv, 0);
      dynamic $dict = <String, dynamic>{};
      dynamic $ssb = construct(v3_astronomy_body_state_t, <dynamic>[
        get($time, "tt"),
        invoke(v3_astronomy_TerseVector, "zero", <dynamic>[]),
        invoke(v3_astronomy_TerseVector, "zero", <dynamic>[]),
      ]);
      put(
        $dict,
        keyOf(get(v3_astronomy_Body, "Mercury")),
        callFn(v3_astronomy_AdjustBarycenterPosVel, <dynamic>[
          $ssb,
          get($time, "tt"),
          get(v3_astronomy_Body, "Mercury"),
          v3_astronomy_MERCURY_GM,
        ]),
      );
      put(
        $dict,
        keyOf(get(v3_astronomy_Body, "Venus")),
        callFn(v3_astronomy_AdjustBarycenterPosVel, <dynamic>[
          $ssb,
          get($time, "tt"),
          get(v3_astronomy_Body, "Venus"),
          v3_astronomy_VENUS_GM,
        ]),
      );
      put(
        $dict,
        keyOf(get(v3_astronomy_Body, "Earth")),
        callFn(v3_astronomy_AdjustBarycenterPosVel, <dynamic>[
          $ssb,
          get($time, "tt"),
          get(v3_astronomy_Body, "Earth"),
          plus(v3_astronomy_EARTH_GM, v3_astronomy_MOON_GM),
        ]),
      );
      put(
        $dict,
        keyOf(get(v3_astronomy_Body, "Mars")),
        callFn(v3_astronomy_AdjustBarycenterPosVel, <dynamic>[
          $ssb,
          get($time, "tt"),
          get(v3_astronomy_Body, "Mars"),
          v3_astronomy_MARS_GM,
        ]),
      );
      put(
        $dict,
        keyOf(get(v3_astronomy_Body, "Jupiter")),
        callFn(v3_astronomy_AdjustBarycenterPosVel, <dynamic>[
          $ssb,
          get($time, "tt"),
          get(v3_astronomy_Body, "Jupiter"),
          v3_astronomy_JUPITER_GM,
        ]),
      );
      put(
        $dict,
        keyOf(get(v3_astronomy_Body, "Saturn")),
        callFn(v3_astronomy_AdjustBarycenterPosVel, <dynamic>[
          $ssb,
          get($time, "tt"),
          get(v3_astronomy_Body, "Saturn"),
          v3_astronomy_SATURN_GM,
        ]),
      );
      put(
        $dict,
        keyOf(get(v3_astronomy_Body, "Uranus")),
        callFn(v3_astronomy_AdjustBarycenterPosVel, <dynamic>[
          $ssb,
          get($time, "tt"),
          get(v3_astronomy_Body, "Uranus"),
          v3_astronomy_URANUS_GM,
        ]),
      );
      put(
        $dict,
        keyOf(get(v3_astronomy_Body, "Neptune")),
        callFn(v3_astronomy_AdjustBarycenterPosVel, <dynamic>[
          $ssb,
          get($time, "tt"),
          get(v3_astronomy_Body, "Neptune"),
          v3_astronomy_NEPTUNE_GM,
        ]),
      );
      for (final loop21 in keysOf($dict)) {
        dynamic $body = loop21;
        {
          invoke(get(get($dict, keyOf($body)), "r"), "decr", <dynamic>[get($ssb, "r")]);
          invoke(get(get($dict, keyOf($body)), "v"), "decr", <dynamic>[get($ssb, "v")]);
        }
      }
      put(
        $dict,
        keyOf(get(v3_astronomy_Body, "Sun")),
        construct(v3_astronomy_body_state_t, <dynamic>[
          get($time, "tt"),
          invoke(get($ssb, "r"), "neg", <dynamic>[]),
          invoke(get($ssb, "v"), "neg", <dynamic>[]),
        ]),
      );
      return $dict;
      return absent;
    },
    "AddAcceleration": (dynamic self, List argv) {
      dynamic $acc = arg(argv, 0);
      dynamic $smallPos = arg(argv, 1);
      dynamic $majorPos = arg(argv, 2);
      dynamic $gm = arg(argv, 3);
      dynamic $dx = (get($majorPos, "x") - get($smallPos, "x"));
      dynamic $dy = (get($majorPos, "y") - get($smallPos, "y"));
      dynamic $dz = (get($majorPos, "z") - get($smallPos, "z"));
      dynamic $r2 = plus(plus(($dx * $dx), ($dy * $dy)), ($dz * $dz));
      dynamic $pull = ($gm / ($r2 * math.sqrt($r2)));
      put($acc, "x", plus(get($acc, "x"), ($dx * $pull)));
      put($acc, "y", plus(get($acc, "y"), ($dy * $pull)));
      put($acc, "z", plus(get($acc, "z"), ($dz * $pull)));
      return absent;
    },
  },
);
dynamic v3_astronomy_GravSimEndpoint = DartClass(
  "GravSimEndpoint",
  (dynamic self, List argv) {
    dynamic $time = arg(argv, 0);
    dynamic $gravitators = arg(argv, 1);
    dynamic $bodies = arg(argv, 2);
    put(self, "time", $time);
    put(self, "gravitators", $gravitators);
    put(self, "bodies", $bodies);
    return absent;
  },
  <String, dynamic>{},
  <String, dynamic>{},
);
