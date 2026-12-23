import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const _channel = MethodChannel('jovian/ritual_haptics');
bool get _mobile =>
    defaultTargetPlatform == TargetPlatform.android ||
    defaultTargetPlatform == TargetPlatform.iOS;

Future<bool> _send(String method) async {
  try {
    return await _channel.invokeMethod<bool>(method) ?? false;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}

Future<void> impact() async {
  if (!_mobile) return;
  if (defaultTargetPlatform == TargetPlatform.android &&
      await _send('impact')) {
    return;
  }
  await HapticFeedback.mediumImpact().catchError((Object _) {});
}

class ShuffleMotor {
  Timer? _pulses;
  int _generation = 0;

  Future<void> start() async {
    if (!_mobile) return;
    final generation = ++_generation;
    if (await _send('startShuffle') || generation != _generation) return;
    // Some phones only provide discrete feedback. Never start a delayed
    // fallback after the finger has lifted or a new gesture has begun.
    void pulse() =>
        unawaited(HapticFeedback.lightImpact().catchError((Object _) {}));
    pulse();
    _pulses = Timer.periodic(const Duration(milliseconds: 85), (_) => pulse());
  }

  void stop() {
    _generation++;
    _pulses?.cancel();
    _pulses = null;
    if (_mobile) unawaited(_send('stopShuffle'));
  }
}
