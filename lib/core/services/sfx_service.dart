import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'prefs_service.dart';

class SfxService {
  SfxService(this._prefs) : _player = AudioPlayer();

  final PrefsService _prefs;
  final AudioPlayer _player;

  Future<void> _play(String assetRelativePath) async {
    if (!_prefs.soundEnabled) return;
    try {
      await _player.stop();
      await _player.play(AssetSource(assetRelativePath));
    } catch (e) {
      debugPrint('SFX play error: $e');
    }
  }

  Future<void> playCorrect() async {
    if (_prefs.hapticsEnabled) {
      await HapticFeedback.lightImpact();
    }
    await _play('audio/sfx_correct.wav');
  }

  Future<void> playWrong() async {
    if (_prefs.hapticsEnabled) {
      await HapticFeedback.mediumImpact();
    }
    await _play('audio/sfx_wrong.wav');
  }

  Future<void> playComplete() async {
    if (_prefs.hapticsEnabled) {
      await HapticFeedback.heavyImpact();
    }
    await _play('audio/sfx_complete.wav');
  }

  void dispose() {
    _player.dispose();
  }
}

final sfxServiceProvider = Provider<SfxService>((ref) {
  final service = SfxService(ref.watch(prefsServiceProvider));
  ref.onDispose(service.dispose);
  return service;
});
