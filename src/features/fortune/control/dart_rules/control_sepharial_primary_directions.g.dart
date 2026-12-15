// GENERATED from src/features/fortune/control/sepharial-primary-directions.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v65_sepharial_primary_directions_rad = (get(mathClass, "PI") / 180);
dynamic v65_sepharial_primary_directions_signedArc = (dynamic self, List argv) {
  dynamic $degrees = arg(argv, 0);
  return (remainder(plus(remainder(plus($degrees, 180), 360), 360), 360) - 180);
};
dynamic v65_sepharial_primary_directions_sepharialSphericalPrimaryProfile = "sepharial-1901-mundane-natal-semiarc-v1";
dynamic v65_sepharial_primary_directions_sepharialNatalEquatorialPosition(dynamic self, List argv) {
  dynamic $body = arg(argv, 0);
  dynamic $birthAt = arg(argv, 1);
  dynamic $date = construct(dateFn, <dynamic>[$birthAt]);
  dynamic $vector = callFn(v3_astronomy_RotateVector, <dynamic>[
    callFn(v3_astronomy_Rotation_EQJ_EQD, <dynamic>[$date]),
    callFn(v3_astronomy_GeoVector, <dynamic>[get(v3_astronomy_Body, keyOf($body)), $date, true]),
  ]);
  final temp1 = callFn(v3_astronomy_EquatorFromVector, <dynamic>[$vector]);
  dynamic $ra = get(temp1, "ra");
  dynamic $dec = get(temp1, "dec");
  return <String, dynamic>{"rightAscension": (15 * $ra), "declination": $dec};
  return absent;
}

dynamic v65_sepharial_primary_directions_diurnalSemiArc(dynamic self, List argv) {
  dynamic $declination = arg(argv, 0);
  dynamic $latitude = arg(argv, 1);
  dynamic $cosine =
      ((-math.tan(($latitude * v65_sepharial_primary_directions_rad))) *
      math.tan(($declination * v65_sepharial_primary_directions_rad)));
  return (truth(relation(invoke(mathClass, "abs", <dynamic>[$cosine]), "<", 1))
      ? (math.acos($cosine) / v65_sepharial_primary_directions_rad)
      : absent);
  return absent;
}

dynamic v65_sepharial_primary_directions_sepharialMundaneAngleArcs(dynamic self, List argv) {
  dynamic $frame = arg(argv, 0);
  dynamic $position = arg(argv, 1);
  dynamic $meridian = (get($position, "rightAscension") - get($frame, "armc"));
  dynamic $semiArc = callFn(v65_sepharial_primary_directions_diurnalSemiArc, <dynamic>[
    get($position, "declination"),
    get($frame, "latitude"),
  ]);
  dynamic $angles = <dynamic>[
    <String, dynamic>{
      "indicator": "MC",
      "aspect": "conjunction",
      "sphericalPoint": "upper-meridian",
      "arc": callFn(v65_sepharial_primary_directions_signedArc, <dynamic>[$meridian]),
    },
    <String, dynamic>{
      "indicator": "MC",
      "aspect": "opposition",
      "sphericalPoint": "lower-meridian",
      "arc": callFn(v65_sepharial_primary_directions_signedArc, <dynamic>[plus($meridian, 180)]),
    },
  ];
  if (truth(($semiArc == absent))) {
    return <dynamic>[...valuesOf($angles)];
  }
  return <dynamic>[
    ...valuesOf($angles),
    <String, dynamic>{
      "indicator": "ASC",
      "aspect": "conjunction",
      "sphericalPoint": "east-horizon",
      "arc": callFn(v65_sepharial_primary_directions_signedArc, <dynamic>[($meridian - $semiArc)]),
    },
    <String, dynamic>{
      "indicator": "ASC",
      "aspect": "opposition",
      "sphericalPoint": "west-horizon",
      "arc": callFn(v65_sepharial_primary_directions_signedArc, <dynamic>[plus($meridian, $semiArc)]),
    },
  ];
  return absent;
}

dynamic v65_sepharial_primary_directions_sepharialMundaneConjunctionArc(dynamic self, List argv) {
  dynamic $frame = arg(argv, 0);
  dynamic $moving = arg(argv, 1);
  dynamic $stationary = arg(argv, 2);
  dynamic $stationaryDay = callFn(v65_sepharial_primary_directions_diurnalSemiArc, <dynamic>[
    get($stationary, "declination"),
    get($frame, "latitude"),
  ]);
  dynamic $movingDay = callFn(v65_sepharial_primary_directions_diurnalSemiArc, <dynamic>[
    get($moving, "declination"),
    get($frame, "latitude"),
  ]);
  if ((truth(($stationaryDay == absent)) || truth(($movingDay == absent)))) {
    return absent;
  }
  dynamic $targetHour = callFn(v65_sepharial_primary_directions_signedArc, <dynamic>[
    (get($frame, "armc") - get($stationary, "rightAscension")),
  ]);
  dynamic $above = relation(invoke(mathClass, "abs", <dynamic>[$targetHour]), "<=", $stationaryDay);
  dynamic $meridian = (truth($above) ? 0 : 180);
  dynamic $targetDistance = callFn(v65_sepharial_primary_directions_signedArc, <dynamic>[($targetHour - $meridian)]);
  dynamic $ratio = (truth($above) ? ($movingDay / $stationaryDay) : ((180 - $movingDay) / (180 - $stationaryDay)));
  dynamic $movingHour = (get($frame, "armc") - get($moving, "rightAscension"));
  return callFn(v65_sepharial_primary_directions_signedArc, <dynamic>[
    (plus($meridian, ($ratio * $targetDistance)) - $movingHour),
  ]);
  return absent;
}
