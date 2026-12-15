part of 'engine.dart';

// Ported from astronomy-engine 2.1.19, Copyright 2019–2023 Don Cross, MIT.
// Keep the order of the original sums. Reducing angles early changes event times.
num vsopFormula(dynamic self, List a) {
  final List formula = a[0];
  final num t = a[1];
  final bool clampAngle = a[2];
  num power = 1, coordinate = 0;
  for (final List series in formula) {
    num sum = 0;
    for (final List row in series) {
      final num amplitude = row[0], phase = row[1], frequency = row[2];
      sum += amplitude * orbitCos(phase + t * frequency);
    }
    final increment = power * sum;
    coordinate += clampAngle ? increment.remainder(math.pi * 2) : increment;
    power *= t;
  }
  return coordinate;
}

num vsopDerivative(dynamic self, List a) {
  final List formula = a[0];
  final num t = a[1];
  num power = 1, previous = 0, derivative = 0;
  int order = 0;
  for (final List series in formula) {
    num sine = 0, cosine = 0;
    for (final List row in series) {
      final num amplitude = row[0], phase = row[1], frequency = row[2];
      final angle = phase + t * frequency;
      sine += amplitude * frequency * orbitSin(angle);
      if (order > 0) cosine += amplitude * orbitCos(angle);
    }
    derivative += order * previous * cosine - power * sine;
    previous = power;
    power *= t;
    order++;
  }
  return derivative;
}

/// Combine four lunar argument harmonics using the original signed array origins.
Map<String, num> lunarTerm(Map co, Map si, List args) {
  num x = 1, y = 0;
  for (int i = 0; i < 4; i++) {
    final int h = args[i];
    if (h == 0) continue;
    final cRow = co['array'][h - co['min']], sRow = si['array'][h - si['min']];
    final num c = cRow['array'][i + 1 - cRow['min']],
        s = sRow['array'][i + 1 - sRow['min']];
    final next = x * c - y * s;
    y = y * c + x * s;
    x = next;
  }
  return {'x': x, 'y': y};
}

// Only identical observation instants are reused. No interpolation or rounding.
// The cache lives for a single isolate/worker request and contains no profiles.
final _positions = <(String, int, bool), dynamic>{};
dynamic cachedPosition(Function compute, List args) {
  // SunPosition updates the nutation cache during root finding. Preserve those calls.
  final date = args[1];
  if (date is! _Date) return compute(absent, args);
  final key = (
    args.first as String,
    date.value.millisecondsSinceEpoch,
    args[2] as bool,
  );
  if (_positions.length >= 8192) _positions.clear();
  return _positions.putIfAbsent(key, () => compute(absent, args));
}
