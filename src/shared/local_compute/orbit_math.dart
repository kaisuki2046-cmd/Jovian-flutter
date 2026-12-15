// Polynomial coefficients and argument reduction adapted from fdlibm.
// Copyright (C) 1993 by Sun Microsystems, Inc. All rights reserved.
// Developed at SunPro, a Sun Microsystems, Inc. business.
// Permission to use, copy, modify, and distribute this software is freely
// granted, provided that this notice is preserved.

import 'dart:math' as math;
import 'dart:typed_data';

/// The lunar node uses the difference of two observations 1.728 seconds apart.
/// One bit of platform sin/cos error can move its longitude past the parity limit.
/// Use the same two-part argument reduction and kernels for these small angles.
// On Web, Dart math uses exactly the same browser primitives as the old worker.
const _browser = bool.fromEnvironment('dart.library.js_interop');
double orbitSin(num x) => _browser ? math.sin(x) : _trig(x.toDouble(), false);
double orbitCos(num x) => _browser ? math.cos(x) : _trig(x.toDouble(), true);
final _bits = ByteData(8);
double _trig(double x, bool cosine) {
  final a = x.abs();
  if (a > 823549 || !a.isFinite) return cosine ? math.cos(x) : math.sin(x);
  var quadrant = 0;
  var high = a, low = 0.0;
  if (a > math.pi / 4) {
    quadrant = (a * 0.63661977236758134308 + 0.5).floor();
    final n = quadrant.toDouble();
    var r = a - n * 1.57079632673412561417;
    var w = n * 6.07710050650619224932e-11;
    high = r - w;
    if (high.abs() * 65536 < a) {
      final t = r;
      w = n * 6.07710050630396597660e-11;
      r = t - w;
      w = n * 2.02226624879595063154e-21 - ((t - r) - w);
      high = r - w;
      if (high.abs() * 17592186044416 < a) {
        final t = r;
        w = n * 2.02226624871116645580e-21;
        r = t - w;
        w = n * 8.47842766036889956997e-32 - ((t - r) - w);
        high = r - w;
      }
    }
    low = (r - high) - w;
  }
  final z = high * high;
  double result;
  if (cosine == quadrant.isEven) {
    final r =
        z *
        (4.16666666666666019037e-2 +
            z *
                (-1.38888888888741095749e-3 +
                    z *
                        (2.48015872894767294178e-5 +
                            z *
                                (-2.75573143513906633035e-7 +
                                    z *
                                        (2.08757232129817482790e-9 +
                                            z * (-1.13596475577881948265e-11))))));
    var offset = 0.0;
    if (high.abs() > 0.78125) {
      offset = 0.28125;
    } else if (high.abs() >= 0.2999999523162842) {
      _bits.setFloat64(0, high.abs() * 0.25);
      _bits.setUint32(4, 0);
      offset = _bits.getFloat64(0);
    }
    result = (1 - offset) - ((0.5 * z - offset) - (z * r - high * low));
  } else {
    const s1 = -1.66666666666666324348e-1;
    final r =
        8.33333333332248946124e-3 +
        z *
            (-1.98412698298579493134e-4 +
                z *
                    (2.75573137070700676789e-6 +
                        z *
                            (-2.50507602534068634195e-8 +
                                z * 1.58969099521155010221e-10)));
    final v = z * high;
    result = quadrant == 0
        ? high + v * (s1 + z * r)
        : high - ((z * (0.5 * low - v * r) - low) - v * s1);
  }
  final negate = ((quadrant + (cosine ? 1 : 0)) & 2) != 0;
  return negate != (!cosine && x.isNegative) ? -result : result;
}

/// Reduce to the nearest atan anchor before evaluating the odd polynomial.
/// This is also used for ecliptic longitudes that contribute to synastry IDs.
double orbitAtan(num input) {
  if (_browser) return math.atan(input);
  final v = input.toDouble(), a = v.abs();
  if (!a.isFinite || a < 1.862645149230957e-9) return math.atan(v);
  const hi = [
    0.463647609000806093515,
    0.785398163397448278999,
    0.982793723247329054082,
    1.570796326794896558,
  ];
  const lo = [
    2.26987774529616870924e-17,
    3.06161699786838301793e-17,
    1.39033110312309984516e-17,
    6.12323399573676603587e-17,
  ];
  final int id = a < 0.4375
      ? -1
      : a < 0.6875
      ? 0
      : a < 1.1875
      ? 1
      : a < 2.4375
      ? 2
      : 3;
  final x = switch (id) {
    0 => (2 * a - 1) / (2 + a),
    1 => (a - 1) / (a + 1),
    2 => (a - 1.5) / (1 + 1.5 * a),
    3 => -1 / a,
    _ => a,
  };
  final z = x * x, w = z * z;
  final even =
      z *
      (3.33333333333329318027e-1 +
          w *
              (1.42857142725034663711e-1 +
                  w *
                      (9.09088713343650656196e-2 +
                          w *
                              (6.66107313738753120669e-2 +
                                  w *
                                      (4.97687799461593236017e-2 +
                                          w * 1.62858201153657823623e-2)))));
  final odd =
      w *
      (-1.99999999998764832476e-1 +
          w *
              (-1.11111104054623557880e-1 +
                  w *
                      (-7.69187620504482999495e-2 +
                          w *
                              (-5.83357013379057348645e-2 +
                                  w * (-3.65315727442169155270e-2)))));
  final result = id < 0
      ? x - x * (even + odd)
      : hi[id] - ((x * (even + odd) - lo[id]) - x);
  return v.isNegative ? -result : result;
}

double orbitAtan2(num y, num x) {
  if (_browser || x == 0 || y == 0 || !x.isFinite || !y.isFinite)
    return math.atan2(y, x);
  final angle = orbitAtan((y / x).abs());
  final positive = x > 0
      ? angle
      : math.pi - (angle - 1.2246467991473531772e-16);
  return y < 0 ? -positive : positive;
}

/// Scale before squaring and compensate lost low bits of the sum.
double orbitHypot(List values) {
  double scale = 0;
  for (final num value in values) {
    scale = math.max(scale, value.abs().toDouble());
  }
  if (scale == 0 || !scale.isFinite) return scale;
  double sum = 0, correction = 0;
  for (final num value in values) {
    final ratio = value / scale;
    final term = ratio * ratio - correction;
    final next = sum + term;
    correction = (next - sum) - term;
    sum = next;
  }
  return math.sqrt(sum) * scale;
}
