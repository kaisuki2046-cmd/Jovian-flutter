import 'dart:io';

import 'package:flutter/services.dart';

import 'coin_shake.dart';

final Stream<CoinMotionSample> coinMotionSamples =
    Platform.isAndroid || Platform.isIOS
    ? const EventChannel('jovian/coin_motion').receiveBroadcastStream().map((
        event,
      ) {
        final sample = event as List;
        return (ms: sample[0] as int, g: (sample[1] as num).toDouble());
      })
    : const Stream.empty();
