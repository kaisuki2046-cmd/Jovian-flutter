import 'dart:math' as math;

/// Geocentric Moon–Sun longitude difference in turns, in [0, 1).
/// New, first quarter, full and last quarter occur at 0, .25, .5 and .75.
/// This low-order approximation uses UTC for the display, not for predicting
/// exact times of astronomical events.
double tarotLunarPhase(DateTime instant) {
  final days =
      instant.toUtc().difference(DateTime.utc(2000, 1, 1, 12)).inMicroseconds /
      Duration.microsecondsPerDay;
  final t = days / 36525;
  double radians(double degrees) => (degrees % 360) * math.pi / 180;

  // Meeus, Astronomical Algorithms, ch. 47, truncated lunar arguments
  // and the 14 largest longitude terms from table 47.A.
  // https://pymeeus.readthedocs.io/en/latest/_modules/pymeeus/Moon.html
  final meanMoon = 218.3164477 + (481267.88123421 - .0015786 * t) * t;
  final d = radians(297.8501921 + (445267.1114034 - .0018819 * t) * t);
  final moonAnomaly = radians(
    134.9633964 + (477198.8675055 + .0087414 * t) * t,
  );
  final latitudeArgument = radians(
    93.272095 + (483202.0175233 - .0036539 * t) * t,
  );
  final e = 1 - (.002516 + .0000074 * t) * t;

  // US Naval Observatory, approximate solar longitude, epoch J2000.0.
  // https://aa.usno.navy.mil/faq/sun_approx
  final sunAnomaly = radians(357.529 + .98560028 * days);
  final sun =
      280.459 +
      .98564736 * days +
      1.915 * math.sin(sunAnomaly) +
      .020 * math.sin(2 * sunAnomaly);

  final moon =
      meanMoon +
      6.288774 * math.sin(moonAnomaly) +
      1.274027 * math.sin(2 * d - moonAnomaly) +
      .658314 * math.sin(2 * d) +
      .213618 * math.sin(2 * moonAnomaly) -
      .185116 * e * math.sin(sunAnomaly) -
      .114332 * math.sin(2 * latitudeArgument) +
      .058793 * math.sin(2 * d - 2 * moonAnomaly) +
      .057066 * e * math.sin(2 * d - sunAnomaly - moonAnomaly) +
      .053322 * math.sin(2 * d + moonAnomaly) +
      .045758 * e * math.sin(2 * d - sunAnomaly) -
      .040923 * e * math.sin(sunAnomaly - moonAnomaly) -
      .034720 * math.sin(d) -
      .030383 * e * math.sin(sunAnomaly + moonAnomaly) +
      .015327 * math.sin(2 * d - 2 * latitudeArgument);

  return ((moon - sun) % 360) / 360;
}
