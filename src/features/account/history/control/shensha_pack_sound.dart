import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

const _soundFolder = 'src/features/account/history/assets/shensha-cards';
const _clips = ['tear', 'glow', 'flip', 'burst'];

class ShenPackSound {
  static final _cache = AudioCache(prefix: '', cacheId: 'jovian-shen-pack');
  final _players = <String, Future<AudioPlayer?>>{};
  bool _disposed = false;

  void prepare() {
    if (_disposed) return;
    for (final clip in _clips) {
      _players.putIfAbsent(clip, () => _load(clip));
    }
  }

  Future<AudioPlayer?> _load(String clip) async {
    final player = AudioPlayer()..audioCache = _cache;
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        await player.setPlayerMode(PlayerMode.lowLatency);
      }
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setSource(AssetSource('$_soundFolder/$clip.wav'));
      return player;
    } catch (_) {
      await _close(player);
      return null;
    }
  }

  void play(String name) {
    prepare();
    unawaited(_play(name));
  }

  Future<void> _play(String name) async {
    try {
      final player = await _players[name];
      if (_disposed || player == null) return;
      await player.stop();
      if (!_disposed) await player.resume();
    } catch (_) {
      // The animation continues if the audio session has been interrupted.
    }
  }

  Future<void> _close(AudioPlayer? player) async {
    try {
      await player?.dispose();
    } catch (_) {}
  }

  void dispose() {
    _disposed = true;
    for (final player in _players.values) {
      unawaited(player.then(_close));
    }
    _players.clear();
  }
}
