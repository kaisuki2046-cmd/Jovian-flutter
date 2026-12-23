import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleListener;

import 'ritual_haptics_mobile.dart'
    if (dart.library.js_interop) 'ritual_haptics_web.dart'
    as platform;

void ritualImpact() => platform.impact();

/// Only a moving finger (or the repeat animation) keeps the motor running.
class ShuffleHaptics {
  final _motor = platform.ShuffleMotor();
  Timer? _idle;
  AppLifecycleListener? _lifecycle;

  void start() {
    if (_lifecycle != null) return;
    // A paused app may not render another frame to update the dialog.
    _lifecycle = AppLifecycleListener(onInactive: stop, onPause: stop);
    _motor.start();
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
    _motor.stop();
  }
}
