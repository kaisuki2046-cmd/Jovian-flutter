import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sensors_plus/sensors_plus.dart';

export 'package:sensors_plus/sensors_plus.dart' show AccelerometerEvent;

typedef CoinMotionSource = Stream<AccelerometerEvent>? Function();

Stream<AccelerometerEvent>? coinMotionEvents() {
  if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) return null;
  return accelerometerEventStream(
    samplingPeriod: const Duration(milliseconds: 20),
  );
}

/// A back-and-forth shake has three alternating peaks. Track gravity during
/// a toss, but only count strokes while the next line can be started.
class CoinShakeDetector {
  static const _minAcceleration = 8.0; // m/s², excluding gravity.
  static const _minStrength = _minAcceleration * _minAcceleration;

  double _gx = 0, _gy = 0, _gz = 0;
  DateTime? _last, _peak;
  late DateTime _started;
  double _dx = 0, _dy = 0, _dz = 0;
  int _peaks = 0;

  void reset() {
    _last = null;
    _peaks = 0;
  }

  bool add(AccelerometerEvent sample, {bool ready = true}) {
    final time = sample.timestamp;
    final gap = _last == null ? null : time.difference(_last!);
    _last = time;
    if (gap == null || gap.isNegative || gap.inMilliseconds > 250) {
      _gx = sample.x;
      _gy = sample.y;
      _gz = sample.z;
      _started = time;
      _peaks = 0;
    }

    // Track gravity slowly to allow any grip without requiring a gyroscope.
    final x = sample.x - _gx, y = sample.y - _gy, z = sample.z - _gz;
    final dt = gap?.inMicroseconds ?? 0;
    final weight = dt <= 0 ? 0.0 : dt / (240000 + dt);
    _gx += weight * x;
    _gy += weight * y;
    _gz += weight * z;
    final strength = x * x + y * y + z * z;
    // Let gravity settle on entry or resume. No pause in movement is needed.
    if (!ready || time.difference(_started).inMilliseconds < 300) {
      _peaks = 0;
      return false;
    }
    // Acceleration in m/s². Ignore walking, small bumps and same-direction
    // samples from one stroke. Reject abrupt impacts with very short echoes.
    if (strength < _minStrength) return false;
    if (_peaks > 0) {
      final elapsed = time.difference(_peak!).inMilliseconds;
      if (elapsed > 320) {
        _peaks = 0;
      } else if (elapsed < 50 ||
          x * _dx + y * _dy + z * _dz > -0.5 * _minStrength) {
        return false;
      }
    }
    _dx = x;
    _dy = y;
    _dz = z;
    _peak = time;
    if (++_peaks < 3) return false;
    _peaks = 0;
    return true;
  }
}
