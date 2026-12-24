import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleListener;

import 'ritual_haptics_mobile.dart'
    if (dart.library.js_interop) 'ritual_haptics_web.dart'
    as platform;

void ritualImpact() => platform.impact();

void shufflePulse() => platform.shufflePulse();

/// Only a moving finger (or the repeat animation) keeps the motor running.
class ShuffleHaptics {
  Timer? _pulses;
  Timer? _idle;
  AppLifecycleListener? _lifecycle;

  void start() {
    if (_lifecycle != null) return;
    // A paused app may not render another frame to update the dialog.
    _lifecycle = AppLifecycleListener(onInactive: stop, onPause: stop);
    shufflePulse();
    _pulses = Timer.periodic(
      const Duration(milliseconds: 85),
      (_) => shufflePulse(),
    );
  }

  void stroke() {
    start();
    _idle?.cancel();
    _idle = Timer(const Duration(milliseconds: 140), stop);
  }

  void stop() {
    if (_lifecycle == null) return;
    _lifecycle!.dispose();
    _lifecycle = null;
    _idle?.cancel();
    _idle = null;
    _pulses?.cancel();
    _pulses = null;
  }
}
