import 'dart:math' as math;

import 'package:web/web.dart' as web;

import 'coin_shake.dart';

final Stream<CoinMotionSample> coinMotionSamples = web
    .EventStreamProviders
    .deviceMotionEvent
    .forTarget(web.window)
    .map((event) {
      final a = event.accelerationIncludingGravity;
      final x = a?.x, y = a?.y, z = a?.z;
      if (x == null || y == null || z == null) return null;
      return (
        ms: event.timeStamp.round(),
        g: math.sqrt(x * x + y * y + z * z) / 9.80665,
      );
    })
    .where((sample) => sample != null)
    .cast<CoinMotionSample>();
