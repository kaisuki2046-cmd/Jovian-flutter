import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// A single preloaded shot, owned by the issue sheet. Missing audio must
/// never interrupt signing, including on hosts without the player plugin.
class BadgeSound {
  static final _cache = AudioCache(prefix: '', cacheId: 'jovian-badge');
  AudioPlayer? _player;
  Future<void>? _ready;
  bool _disposed = false;

  Future<void> prepare() => _ready ??= _load();

  Future<void> _load() async {
    if (_disposed) return;
    final player = AudioPlayer()..audioCache = _cache;
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        await player.setPlayerMode(PlayerMode.lowLatency);
      }
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setSource(
        AssetSource('src/features/synastry/assets/badge-stamp.wav'),
      );
      if (!_disposed) {
        _player = player;
        return;
      }
    } catch (_) {
      // The visual stamp still lands.
    }
    await _release(player);
  }

  Future<void> strike() async {
    await prepare();
    if (_disposed) return;
    try {
      await _player?.resume();
    } catch (_) {
      // The system may have taken back the audio session.
    }
  }

  Future<void> _release(AudioPlayer player) async {
    try {
      await player.dispose();
    } catch (_) {
      // A missing host player also has no resources to release.
    }
  }

  void dispose() {
    _disposed = true;
    if (_player case final player?) unawaited(_release(player));
  }
}
