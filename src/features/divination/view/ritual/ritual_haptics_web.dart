import 'dart:js_interop';

import 'package:web/web.dart' as web;

void _vibrate(int milliseconds) {
  if (web.document.hidden) return;
  try {
    web.window.navigator.vibrate(milliseconds.toJS);
  } catch (_) {
    // Browsers without vibration support still allow the gesture.
  }
}

void impact() => _vibrate(36);

void shufflePulse() => _vibrate(12);
