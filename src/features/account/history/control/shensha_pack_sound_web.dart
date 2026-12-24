import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/services.dart';
import 'package:web/web.dart' as web;

const _soundFolder = 'src/features/account/history/assets/shensha-cards';
const _clips = ['tear', 'glow', 'flip', 'burst'];

class ShenPackSound {
  web.AudioContext? _context;
  final _buffers = <String, Future<web.AudioBuffer?>>{};
  bool _disposed = false;

  // Resume in the pointer gesture so later animation cues are allowed.
  void prepare() {
    if (_disposed || web.document.hidden) return;
    try {
      final ctx = _context ??= web.AudioContext();
      if (ctx.state != 'running') unawaited(_resume(ctx));
      for (final clip in _clips) {
        _buffers.putIfAbsent(clip, () => _decode(ctx, clip));
      }
    } catch (_) {
      // Web views may not expose an audio context.
    }
  }

  Future<void> _resume(web.AudioContext ctx) async {
    try {
      await ctx.resume().toDart;
    } catch (_) {}
  }

  Future<web.AudioBuffer?> _decode(web.AudioContext ctx, String name) async {
    try {
      final data = await rootBundle.load('$_soundFolder/$name.wav');
      final bytes = Uint8List.fromList(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
      return await ctx.decodeAudioData(bytes.buffer.toJS).toDart;
    } catch (_) {
      return null;
    }
  }

  void play(String name) {
    prepare();
    unawaited(_play(name));
  }

  Future<void> _play(String name) async {
    final ctx = _context;
    if (ctx == null || _disposed) return;
    try {
      final buffer = await _buffers[name];
      if (buffer == null || _disposed || web.document.hidden) return;
      final source = ctx.createBufferSource()..buffer = buffer;
      source.connect(ctx.destination);
      source.start();
    } catch (_) {
      // No sound on a closed or muted web view.
    }
  }

  void dispose() {
    _disposed = true;
    _buffers.clear();
    final ctx = _context;
    if (ctx != null) unawaited(_close(ctx));
  }

  Future<void> _close(web.AudioContext ctx) async {
    try {
      await ctx.close().toDart;
    } catch (_) {}
  }
}
