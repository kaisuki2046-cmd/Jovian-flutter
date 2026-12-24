import 'dart:io';

import 'package:flutter/services.dart';

import 'coin_shake.dart';

final Stream<AccelerometerEvent> coinMotionSamples =
    Platform.isAndroid || Platform.isIOS
    ? const EventChannel('jovian/coin_motion').receiveBroadcastStream().map((
        event,
      ) {
        final sample = event as List;
        return AccelerometerEvent(
          (sample[1] as num).toDouble(),
          (sample[2] as num).toDouble(),
          (sample[3] as num).toDouble(),
          DateTime.fromMillisecondsSinceEpoch(sample[0] as int, isUtc: true),
        );
      })
    : const Stream.empty();
