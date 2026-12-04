import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/services.dart';
import 'package:web/web.dart' as web;

class RelationshipWheelAudio {
  RelationshipWheelAudio({required this.asset, required this.volume});

  final String asset;
  final double volume;
  web.AudioContext? _context;
  web.GainNode? _gain;
  web.AudioBuffer? _clip;
  bool _disposed = false;

  void prepare() => unawaited(_prepare());

  Future<void> _prepare() async {
    try {
      final context = _context = web.AudioContext();
      final gain = _gain = context.createGain()..gain.value = volume;
      gain.connect(context.destination);
      // The picker calls this directly from its opening gesture.
      if (context.state != 'running') await context.resume().toDart;
      if (_disposed) return;
      final bytes = await rootBundle.load(asset);
      if (_disposed) return;
      final buffer = Uint8List.fromList(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
      _clip = await context.decodeAudioData(buffer.buffer.toJS).toDart;
    } catch (_) {
      // The picker also works when the browser blocks audio.
    }
  }

  void tick() {
    final context = _context;
    final clip = _clip;
    if (_disposed ||
        context == null ||
        clip == null ||
        context.state != 'running' ||
        web.document.hidden) {
      return;
    }
    final source = context.createBufferSource()..buffer = clip;
    source.connect(_gain!);
    source.start();
  }

  void dispose() {
    _disposed = true;
    if (_context case final context?) {
      unawaited(
        context.close().toDart.then<void>((_) {}).catchError((Object _) {}),
      );
    }
  }
}
