import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;

class RelationshipWheelAudio {
  RelationshipWheelAudio({required this.asset, required this.volume});

  final String asset;
  final double volume;
  static final _assets = AudioCache(prefix: '');
  late final _player = AudioPlayer()..audioCache = _assets;
  Future<void>? _preparation;
  bool _ready = false;
  bool _playingTick = false;
  bool _disposed = false;

  void prepare() => unawaited(_preparation ??= _prepare());

  Future<void> _prepare() async {
    try {
      await _player.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            audioFocus: AndroidAudioFocus.none,
          ),
          iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
        ),
      );
      if (defaultTargetPlatform == TargetPlatform.android) {
        await _player.setPlayerMode(PlayerMode.lowLatency);
      }
      await _player.setReleaseMode(ReleaseMode.stop);
      await _player.setVolume(volume);
      await _player.setSource(AssetSource(asset));
      _ready = true;
    } catch (_) {
      // Sound is optional on hosts without an audio device or plugin.
    }
  }

  void tick() {
    if (_ready && !_playingTick && !_disposed) unawaited(_playTick());
  }

  Future<void> _playTick() async {
    _playingTick = true;
    try {
      await _player.stop();
      if (!_disposed) await _player.resume();
    } catch (_) {
      // The wheel stays responsive if native playback is interrupted.
    } finally {
      _playingTick = false;
    }
  }

  void dispose() {
    _disposed = true;
    if (_preparation case final pending?) {
      unawaited(
        pending.then((_) => _player.dispose()).catchError((Object _) {}),
      );
    }
  }
}
