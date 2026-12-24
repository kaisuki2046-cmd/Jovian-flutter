import 'package:web/web.dart' as web;

import 'coin_shake.dart';

final Stream<AccelerometerEvent> coinMotionSamples = web
    .EventStreamProviders
    .deviceMotionEvent
    .forTarget(web.window)
    .map((event) {
      final a = event.accelerationIncludingGravity;
      final x = a?.x, y = a?.y, z = a?.z;
      if (x == null || y == null || z == null) return null;
      return AccelerometerEvent(
        x,
        y,
        z,
        DateTime.fromMillisecondsSinceEpoch(
          event.timeStamp.round(),
          isUtc: true,
        ),
      );
    })
    .where((sample) => sample != null)
    .cast<AccelerometerEvent>();
