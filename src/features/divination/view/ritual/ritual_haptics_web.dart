import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

bool _vibrate(int milliseconds) {
  if (milliseconds > 0 && web.document.hidden) return false;
  try {
    return web.window.navigator.vibrate(milliseconds.toJS);
  } catch (_) {
    return false;
  }
}

void impact() => _vibrate(36);

class ShuffleMotor {
  Timer? _renew;

  void start() {
    if (!_vibrate(1200)) return;
    _renew = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_vibrate(1200)) stop();
    });
  }

  void stop() {
    _renew?.cancel();
    _renew = null;
    _vibrate(0);
  }
}
