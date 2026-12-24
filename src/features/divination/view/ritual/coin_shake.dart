/// Monotonic device time in milliseconds and acceleration in units of g,
/// including gravity (a stationary phone measures about 1 g in any orientation).
typedef CoinMotionSample = ({int ms, double g});

class CoinShakeDetector {
  int? _firstPeak;
  int? _lastMotion;
  bool _aboveThreshold = false;
  bool _locked = false;

  bool add(CoinMotionSample sample) {
    final (:ms, :g) = sample;
    if (!g.isFinite || g < 0) return false;
    // One burst counts once, even when shaking lasts longer than a toss.
    if (_lastMotion != null && ms - _lastMotion! >= 450) {
      _locked = false;
      _aboveThreshold = false;
      _firstPeak = null;
    }
    if ((g - 1).abs() > .25) _lastMotion = ms;
    if (g < 1.25) _aboveThreshold = false;
    if (_locked || _aboveThreshold || g < 1.65) return false;
    _aboveThreshold = true;

    // Require two distinct peaks, rejecting a single bump or setting it down.
    final first = _firstPeak;
    if (first == null || ms - first > 520) {
      _firstPeak = ms;
      return false;
    }
    if (ms - first < 75) return false;
    _locked = true;
    return true;
  }
}
