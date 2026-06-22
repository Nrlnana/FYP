import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class MusicService {
  static final MusicService _instance = MusicService._internal();
  factory MusicService() => _instance;
  MusicService._internal();

  AudioPlayer? _player;
  bool _isMuted = false;
  bool _isPlaying = false;
  bool _hasFailed = false;

  bool get isMuted   => _isMuted;
  bool get isPlaying => _isPlaying;

  Future<void> play() async {
    if (_isMuted || _hasFailed) return;
    if (_isPlaying) return;
    try {
      _player ??= AudioPlayer();
      await _player!.setVolume(0.45);
      await _player!.setReleaseMode(ReleaseMode.loop);
      await _player!.play(AssetSource('audio/bgm.wav'));
      _isPlaying = true;
      debugPrint('[Music] ✅ Muzik bermula');
    } catch (e) {
      debugPrint('[Music] ❌ $e');
      _isPlaying = false;
      _hasFailed = true;
    }
  }

  Future<void> pause() async {
    try { await _player?.pause(); _isPlaying = false; } catch (_) {}
  }

  Future<void> resume() async {
    if (_isMuted) return;
    _hasFailed = false;
    if (_isPlaying) return;
    try {
      await _player?.resume();
      _isPlaying = true;
    } catch (_) { await play(); }
  }

  Future<bool> toggleMute() async {
    _isMuted = !_isMuted;
    _hasFailed = false;
    if (_isMuted) { await pause(); } else { await play(); }
    return _isMuted;
  }

  Future<void> stop() async {
    try { await _player?.stop(); _isPlaying = false; } catch (_) {}
  }
}

final musicService = MusicService();
