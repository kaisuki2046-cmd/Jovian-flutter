import 'dart:js_interop';

import 'package:flutter/services.dart';
import 'package:web/web.dart' as web;

class BadgeSound {
  web.AudioContext? _context;
  Future<web.AudioBuffer>? _buffer;

  // Unlock synchronously during the tap and decode while the badge falls.
  Future<void> prepare() async {
    try {
      final context = _context ??= web.AudioContext();
      if (context.state != 'running') await context.resume().toDart;
      if (context == _context) await (_buffer ??= _decode(context));
    } catch (_) {
      _buffer = null;
    }
  }

  Future<web.AudioBuffer> _decode(web.AudioContext context) async {
    final data = await rootBundle.load(
      'src/features/synastry/assets/badge-stamp.wav',
    );
    final bytes = Uint8List.fromList(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    return context.decodeAudioData(bytes.buffer.toJS).toDart;
  }

  Future<void> strike() async {
    if (_context == null) await prepare();
    final context = _context;
    if (context == null || context.state != 'running' || web.document.hidden)
      return;
    try {
      final buffer = await _buffer;
      if (buffer == null || context != _context || web.document.hidden) return;
      final hit = context.createBufferSource()..buffer = buffer;
      hit.connect(context.destination);
      hit.start();
    } catch (_) {
      // Signing still works with muted or unavailable browser audio.
    }
  }

  Future<void> dispose() async {
    final context = _context;
    _context = null;
    _buffer = null;
    try {
      if (context != null) await context.close().toDart;
    } catch (_) {
      // Some hosts have already closed audio when navigating away.
    }
  }
}
