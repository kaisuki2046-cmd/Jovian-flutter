import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const _channel = MethodChannel('jovian/ritual_haptics');
bool get _mobile =>
    defaultTargetPlatform == TargetPlatform.android ||
    defaultTargetPlatform == TargetPlatform.iOS;

Future<bool> _androidImpact() async {
  try {
    return await _channel.invokeMethod<bool>('impact') ?? false;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}

Future<void> impact() async {
  if (!_mobile) return;
  if (defaultTargetPlatform == TargetPlatform.android &&
      await _androidImpact()) {
    return;
  }
  await HapticFeedback.mediumImpact().catchError((Object _) {});
}

void shufflePulse() {
  if (!_mobile) return;
  unawaited(HapticFeedback.lightImpact().catchError((Object _) {}));
}
